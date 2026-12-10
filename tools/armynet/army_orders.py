"""Two behaviour checks on a game's recording (orders.txt.gz), per seat, for tools/contract.py:

waves keep their spread
    A wave is the units the helper logged as sent to one zone in one decision (zone-wave lines), or, in games before
    that log, a seat's armed ground units whose command became a fight to the same zone centre within one 10-s
    decision. Its spread is the root-mean-square distance of its living units from their centroid: when ordered, and
    at the first second the centroid stands in the destination zone. A wave has collapsed when its spread on arrival is under
    the largest blast radius among the enemy's armed units in the game while its spread when ordered was over it: one
    shell then catches a bunch that no shell could before. Metal lost bunched = units of a collapsed wave killed by a
    weapon whose blast radius reaches the wave's spread at that second.

armed units never stand without a command
    Per armed ground unit (not on the bridge's keep list), the seconds sampled with an empty command, after its first
    command. Split by whether a seen enemy armed unit or building could hit it then (its range plus what both close in
    one second). Stretches longer than one zone decision (10 s) are the ones the check counts.

    python tools/armynet/army_orders.py <orders.txt.gz> [--keep a,b,...]     prints both, per seat
"""
from __future__ import annotations

import collections
import gzip
import json
import re
import sys
from functools import lru_cache
from pathlib import Path

import numpy as np

ZONE = 512
DECISION_S = 10
MIN_WAVE = 5
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
DEFAULT_KEEP = set("armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy,legaspy,"
                   "legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper".split(","))


@lru_cache(maxsize=1)
def blast_radius() -> dict[str, float]:
    """Unit name -> its largest weapon blast radius (areaofeffect / 2), from the game tree's unit files."""
    import bar_env
    units = Path(bar_env.games_dir()) / "BAR.sdd" / "units" if hasattr(bar_env, "games_dir") else None
    if units is None or not units.is_dir():
        units = Path("C:/Users/apexe/AppData/Local/Programs/Beyond-All-Reason/data/games/BAR.sdd/units")
    out = {}
    pat = re.compile(r"^\s*areaofeffect\s*=\s*([\d.]+)", re.I | re.M)
    for f in units.rglob("*.lua"):
        vals = [float(v) for v in pat.findall(f.read_text(errors="replace"))]
        if vals:
            out[f.stem.lower()] = max(vals) / 2
    return out


def parse(path: Path):
    """D: def -> (name, class, metal, speed, range, ground dps, aa dps); U: second -> (uid, def, team, x, z, sight, cmd,
    tx, tz) of finished units, one sample a second; K: (second, uid, def, killer def)."""
    D, team_ally, allies = {}, {}, []
    U = collections.defaultdict(list)
    K = []
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            p = line.split()
            if not p:
                continue
            k = p[0]
            if k == "U" and len(p) >= 15:
                f = int(p[1])
                if f % 30 or float(p[10]) < 1:
                    continue
                U[f // 30].append((int(p[2]), int(p[3]), int(p[4]), float(p[5]), float(p[6]), int(float(p[11])),
                                   int(float(p[12])), float(p[13]), float(p[14])))
            elif k == "K" and len(p) >= 10:
                K.append((int(p[1]) // 30, int(p[2]), int(p[3]), int(p[8])))
            elif k == "D" and len(p) >= 10:
                D[int(p[1])] = (p[2], p[3], float(p[4]), float(p[6]), float(p[7]), float(p[8]), float(p[9]))
            elif k == "T":
                team_ally[int(p[1])] = int(p[2])
            elif k == "A":
                allies = [int(x) for x in p[1:]]
    return D, team_ally, allies, U, K


def logged_waves(match) -> list:
    """(team, cell x, cell z, frame, ids) from the helper serve logs' zone-wave lines in a match folder."""
    out = []
    pat = re.compile(r"^zone-wave t=(\d+) f=(\d+) cell=(\d+),(\d+) n=\d+ .*ids=([\d,]+)")
    for f in Path(match).glob("*-serve.log"):
        for line in open(f, errors="replace"):
            m = pat.match(line)
            if m:
                out.append((int(m.group(1)), int(m.group(3)), int(m.group(4)), int(m.group(2)),
                            [int(x) for x in m.group(5).split(",")]))
    return out


def logged_orders(match) -> list:
    """(team, frame, idle, zones moved, alone, ids) from the helper serve logs' zone-order lines in a match folder."""
    out = []
    pat = re.compile(r"^zone-order t=(\d+) f=(\d+) g=\d+ idle=(\d) d=(\d+) src=\S+ dst=\S+ alone=(\d)(?: \w+=\S+)* ids=([\d,]+)")
    for f in Path(match).glob("*-serve.log"):
        for line in open(f, errors="replace"):
            m = pat.match(line)
            if m:
                out.append((int(m.group(1)), int(m.group(2)), int(m.group(3)), int(m.group(4)), int(m.group(5)),
                            [int(x) for x in m.group(6).split(",")]))
    return out


def logged_air(match) -> dict[int, list]:
    """team -> [(frame, 1 when its aircraft became the model's, 0 when they went back to the rules)], from the helper
    serve logs' air lines; a seat with none never had its air under the model."""
    out = collections.defaultdict(list)
    pat = re.compile(r"^air: t=(\d+) aircraft (to the model|kept) .*at f=(\d+)")
    for f in Path(match).glob("*-serve.log"):
        for line in open(f, errors="replace"):
            m = pat.match(line)
            if m:
                out[int(m.group(1))].append((int(m.group(3)), 1 if m.group(2) == "to the model" else 0))
    return {t: sorted(v) for t, v in out.items()}


def _air_on(ev, frame) -> bool:
    on = False
    for f, v in ev or ():
        if f > frame:
            break
        on = bool(v)
    return on


def check(path: Path, keep=frozenset(), logged=None, orders=None, air=None) -> dict[int, dict]:
    D, team_ally, allies, U, K = parse(path)
    blast = blast_radius()
    secs = sorted(U)
    ok = {d for d, x in D.items() if x[1] == "army" and x[5] > 0 and x[0] not in keep}
    air_ok = {d for d, x in D.items() if x[1] == "air" and (x[5] > 0 or x[6] > 0)}
    res = {t: {"waves": 0, "arrived": 0, "collapsed": 0, "bunched_metal": 0.0, "spread_order": [], "spread_arrive": [],
               "idle_s": 0, "idle_threat_s": 0, "idle_long_s": 0, "idle_long_threat_s": 0, "idle_metal_lost": 0.0,
               "unit_s": 0, "metal_s": 0.0, "idle_long_safe_metal_s": 0.0, "worst": [],
               "idle_out": 0, "idle_out_alone": 0, "lone_sent": 0.0, "lone_lost": 0.0, "joined_sent": 0.0,
               "joined_lost": 0.0, "minutes": 0.0, "air_s": 0, "air_idle_s": 0} for t in team_ally}
    rmax = collections.defaultdict(float)  # ally -> the enemy's largest blast radius in play
    for s in secs[::10]:
        for r in U[s]:
            x = D.get(r[1])
            if x and x[5] > 0:
                for a in set(team_ally.values()):
                    if a != team_ally.get(r[2]):
                        rmax[a] = max(rmax[a], blast.get(x[0].lower(), 0.0))
    killed = {uid: (s, kd) for s, uid, d, kd in K}
    for t in res:
        res[t]["minutes"] = (secs[-1] - secs[0]) / 60 if secs else 0.0
    # idle groups sent out of their zone: alone (no other group ordered to within a zone of the destination) or not,
    # and what their units lost in the next 120 s
    defs_of = {}
    for s_ in secs[::5]:
        for r in U[s_]:
            defs_of.setdefault(r[0], r[1])
    for t, f, idle, dz, alone, ids in orders or ():
        if t not in res or not idle or dz < 1:
            continue
        v = res[t]
        v["idle_out"] += 1
        v["idle_out_alone"] += alone
        s0 = f // 30
        for u in ids:
            d = defs_of.get(u)
            if d not in D:
                continue
            m = D[d][2]
            v["lone_sent" if alone else "joined_sent"] += m
            k = killed.get(u)
            if k and s0 <= k[0] <= s0 + 120:
                v["lone_lost" if alone else "joined_lost"] += m
    udef = {}
    pos_at = {}
    for s in secs:
        pos_at[s] = {}
        for r in U[s]:
            pos_at[s][r[0]] = r
            udef[r[0]] = r[1]

    # waves: from the helper's own wave log when there is one (each unit's destination then carries its offset in the
    # formation, so the zone centre no longer marks a zone order), else by the zone-centre target
    cur = {}
    waves = collections.defaultdict(dict)
    for t, cx, cz, f, ids in logged or ():
        s0 = f // 30
        ps = pos_at.get(s0) or pos_at.get(s0 + 1) or {}
        tgt = ((cx + 0.5) * ZONE, (cz + 0.5) * ZONE)
        for u in ids:
            if u in ps and ps[u][1] in ok:
                waves[(t, tgt, s0 // DECISION_S)][u] = (ps[u][3], ps[u][4])
    for s in secs if not logged else ():
        for uid, d, t, x, z, sight, cmd, tx, tz in U[s]:
            if d not in ok:
                continue
            tgt = (tx, tz) if cmd == 16 and abs(tx % ZONE - ZONE / 2) < 1 and abs(tz % ZONE - ZONE / 2) < 1 else None
            if tgt is None:
                cur.pop(uid, None)
            elif cur.get(uid) != tgt:
                cur[uid] = tgt
                waves[(t, tgt, s // DECISION_S)][uid] = (x, z)
    for (t, tgt, w), units in waves.items():
        if len(units) < MIN_WAVE or t not in res:
            continue
        xy = np.array(list(units.values()))
        rms0 = float(np.sqrt(((xy - xy.mean(0)) ** 2).sum(1).mean()))
        r_blast = rmax[team_ally[t]]
        res[t]["waves"] += 1
        ids = list(units)
        arrived = collapsed = False
        for s in range(w * DECISION_S, w * DECISION_S + 600):
            ps = pos_at.get(s)
            if ps is None:
                continue
            alive = [u for u in ids if u in ps]
            if len(alive) < 2:
                break
            p = np.array([(ps[u][3], ps[u][4]) for u in alive])
            c = p.mean(0)
            if not (abs(c[0] - tgt[0]) < ZONE / 2 and abs(c[1] - tgt[1]) < ZONE / 2):
                continue
            rms = float(np.sqrt(((p - c) ** 2).sum(1).mean()))
            if not arrived:
                arrived = True
                res[t]["arrived"] += 1
                res[t]["spread_order"].append(rms0)
                res[t]["spread_arrive"].append(rms)
                res[t]["blast"] = r_blast
                collapsed = rms < r_blast <= rms0
                res[t]["collapsed"] += collapsed
                if collapsed:  # members killed within 30 s by a weapon whose blast covers the bunch
                    for u in alive:
                        ka = killed.get(u)
                        if ka and s <= ka[0] <= s + 30 and ka[1] in D and blast.get(D[ka[1]][0].lower(), 0.0) >= rms:
                            res[t]["bunched_metal"] += D[udef[u]][2]
                break

    # armed units standing without a command
    seen_cmd = set()
    run = {}
    bit = {a: 2 * allies.index(a) for a in allies}
    for s in secs:
        rows = U[s]
        foes = collections.defaultdict(list)
        for uid, d, t, x, z, sight, *_ in rows:
            xd = D.get(d)
            if xd and xd[5] > 0:
                foes[team_ally.get(t)].append((x, z, xd[3], xd[4], sight))
        arr = {a: np.array(v) for a, v in foes.items()}
        live = set()
        for uid, d, t, x, z, sight, cmd, *_ in rows:
            if d in air_ok:
                if t in res and _air_on((air or {}).get(t), s * 30):
                    res[t]["air_s"] += 1
                    res[t]["air_idle_s"] += cmd < 0
                continue
            if t not in res or d not in ok:
                continue
            live.add(uid)
            res[t]["unit_s"] += 1
            res[t]["metal_s"] += D[d][2]
            if cmd >= 0:
                seen_cmd.add(uid)
                if uid in run:
                    _close(res[t], run.pop(uid), s, uid, D[d][0])
                continue
            if uid not in seen_cmd:
                continue
            res[t]["idle_s"] += 1
            a_me = team_ally.get(t)
            threat = False
            for a, e in arr.items():
                if a == a_me or not len(e):
                    continue
                vis = (e[:, 4].astype(np.int64) >> bit.get(a_me, 0)) & 1
                dist = np.hypot(e[:, 0] - x, e[:, 1] - z)
                if ((dist <= e[:, 3] + e[:, 2] + D[d][3]) & (vis > 0)).any():
                    threat = True
                    break
            res[t]["idle_threat_s"] += threat
            st = run.setdefault(uid, [s, 0, 0.0])
            st[1] += threat
            st[2] += 0.0 if threat else D[d][2]
            ka = killed.get(uid)
            if ka and ka[0] in (s, s + 1):
                res[t]["idle_metal_lost"] += D[d][2]
        for uid in [u for u in run if u not in live]:
            t = next((r[2] for r in U.get(s - 1, ()) if r[0] == uid), None)
            st = run.pop(uid)
            if t in res:
                _close(res[t], st, s, uid, D[udef[uid]][0])
    for t in res:
        res[t]["worst"] = sorted(res[t]["worst"], key=lambda w: -w[2])[:5]
    return res


def _close(r, st, s, uid, name):
    n = s - st[0]
    if n > DECISION_S:
        r["idle_long_s"] += n
        r["idle_long_threat_s"] += st[1]
        r["idle_long_safe_metal_s"] += st[2]
        r["worst"].append((uid, name, n, st[1], st[0]))


def recording_for(match) -> Path | None:
    m = Path(match)
    if (m / "orders.txt.gz").is_file():
        return m / "orders.txt.gz"
    for p in (ROOT / "runtime" / "armynet" / "own-games").glob(f"*/{m.name}/orders.txt.gz"):
        return p
    return None


def cached(match) -> dict[int, dict] | None:
    """check() once per match, kept beside the match as army_orders.json; None without a recording."""
    m = Path(match)
    rec = recording_for(m)
    if rec is None:
        return None
    c = m / "army_orders.json"
    if c.is_file() and c.stat().st_mtime >= rec.stat().st_mtime:
        return {int(k): v for k, v in json.loads(c.read_text()).items()}
    r = check(rec, DEFAULT_KEEP, logged_waves(m), logged_orders(m), logged_air(m))
    if m.is_dir():
        c.write_text(json.dumps(r))
    return r


def main():
    keep = set(sys.argv[sys.argv.index("--keep") + 1].split(",")) if "--keep" in sys.argv else DEFAULT_KEEP
    mt = sys.argv[sys.argv.index("--match") + 1] if "--match" in sys.argv else None
    r = check(Path(sys.argv[1]), keep, logged_waves(mt) if mt else None, logged_orders(mt) if mt else None,
              logged_air(mt) if mt else None)
    for t, v in sorted(r.items()):
        so, sa = v["spread_order"], v["spread_arrive"]
        print(f"t{t} waves of {MIN_WAVE}+ {v['waves']}, arrived {v['arrived']}, collapsed {v['collapsed']}"
              f" | median spread ordered {np.median(so) if so else 0:.0f}, on arrival {np.median(sa) if sa else 0:.0f}"
              f" | enemy blast radius {v.get('blast', 0):.0f} | metal lost bunched to blasts {v['bunched_metal']:.0f}")
        us = max(v["unit_s"], 1)
        print(f"t{t} armed unit-s without a command {v['idle_s']} ({100 * v['idle_s'] / us:.1f}% of {us}), under threat"
              f" {v['idle_threat_s']} | in stretches over {DECISION_S} s {v['idle_long_s']} (under threat"
              f" {v['idle_long_threat_s']}) | metal lost while idle {v['idle_metal_lost']:.0f}"
              f" | with no enemy in reach {100 * v['idle_long_safe_metal_s'] / max(v['metal_s'], 1):.1f}% of army metal-s")
        if v["air_s"]:
            print(f"t{t} armed aircraft-s under the model without a command {v['air_idle_s']} of {v['air_s']}"
                  f" ({100 * v['air_idle_s'] / v['air_s']:.1f}%)")
        if v["idle_out"]:
            print(f"t{t} idle groups sent out of their zone {v['idle_out'] / max(v['minutes'], 1e-9):.2f}/min, alone"
                  f" {100 * v['idle_out_alone'] / v['idle_out']:.0f}% | lost within 120 s: alone"
                  f" {v['lone_lost']:.0f} of {v['lone_sent']:.0f} metal ({100 * v['lone_lost'] / max(v['lone_sent'], 1):.0f}%),"
                  f" with others {v['joined_lost']:.0f} of {v['joined_sent']:.0f}"
                  f" ({100 * v['joined_lost'] / max(v['joined_sent'], 1):.0f}%)")
        for uid, name, n, th, s0 in v["worst"][:3]:
            print(f"     #{uid} {name} {n} s from {s0 // 60}:{s0 % 60:02d}, {th} s of it under threat")


if __name__ == "__main__":
    main()
