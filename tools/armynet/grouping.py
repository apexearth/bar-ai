"""How the army holds together in play (Fable L136; his 12-09 report: the army never groups up and is spent in fights
at bad odds). From a replay recording (tools/replay_orders.py), for every side and seat, per minute:

(1) concentration: share of the army metal within two zones (512-elmo zones, Chebyshev) of its largest body; bodies =
    groups of touching occupied zones, counted when they hold 5% or more of the army metal.
(2) orders: per seat and 10-s window, the distinct destination zones of move/fight/attack orders given to army units,
    and the share of the ordered metal sent to the most-chosen one (recorded commands: the same measure for every AI).
    With the match dir, the model's own zone-order lines are measured the same way per decision.
(3) contact: a contact starts at the first hit between the sides within two zones of a place quiet for 60 s; at its
    start our army metal within two zones against theirs actual and known to us (seen, kept 300 s); our army metal
    dying within two zones in the next 120 s is the contact's loss. Share of our army metal lost in contacts entered
    below 1:1 and below 1:2 (actual).
Army = armed mobile ground/sea units (recording class "army"); aircraft, builders and commanders out.

    python tools/armynet/grouping.py <recording dir> [--match <match dir>] [--json out.json]
"""
import bisect
import collections
import json
import re
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from odds_orders import load, zone, MEM_F  # noqa: E402

ZO = re.compile(r"^zone-order t=(\d+) f=(\d+) .* dst=(\d+),(\d+) .* ids=(\S+)")
MOVE_CMDS = (10, 16, 20)   # move, fight, attack


def bodies(pts):
    """pts: [(x, z, metal)] -> (share within two zones of the largest body, bodies at 5%+, total metal)."""
    tot = sum(p[2] for p in pts)
    if tot <= 0:
        return None, 0, 0.0
    cell = collections.Counter()
    for x, z, m in pts:
        cell[zone(x, z)] += m
    best = max(sum(v for (cz, cx), v in cell.items() if abs(cz - q[0]) <= 2 and abs(cx - q[1]) <= 2) for q in cell)
    seen, n5 = set(), 0
    for q in cell:
        if q in seen:
            continue
        stack, m = [q], 0.0
        seen.add(q)
        while stack:
            c = stack.pop()
            m += cell[c]
            for dz in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    nb = (c[0] + dz, c[1] + dx)
                    if nb in cell and nb not in seen:
                        seen.add(nb)
                        stack.append(nb)
        n5 += m >= 0.05 * tot
    return best / tot, n5, tot


def analyse(rec, match=None):
    rec = Path(rec)
    per_team = {}
    D, ally_of, allies, U, K, C = load(rec)
    X = []
    import gzip
    with gzip.open(rec / "orders.txt.gz", "rt", errors="replace") as fh:
        for ln in fh:
            if ln.startswith("X "):
                t = ln.split()
                X.append((int(t[1]), int(t[2]), int(t[3]), float(t[4])))
    frames = sorted(U)
    army = {d for d, v in D.items() if v["cls"] == "army" and v["g"] > 0}
    metal = {d: v["metal"] for d, v in D.items()}
    teams_of = collections.defaultdict(list)
    for t, a in ally_of.items():
        if a in allies:
            teams_of[a].append(t)
    out = {"per_minute": collections.defaultdict(dict), "orders": {}, "contact": {}, "zone_orders": {}}

    # (1)
    last_min = frames[-1] // 1800
    for mi in range(1, last_min + 1):
        i = bisect.bisect_right(frames, mi * 1800) - 1
        if i < 0:
            continue
        rows = U[frames[i]]
        for a in teams_of:
            pts = [(r[3], r[4], metal[r[1]]) for r in rows if r[1] in army and ally_of.get(r[2]) == a]
            sh, n5, tot = bodies(pts)
            row = {"team": [sh, n5, tot]}
            for t in teams_of[a]:
                sh_t, n5_t, tot_t = bodies([(r[3], r[4], metal[r[1]]) for r in rows if r[1] in army and r[2] == t])
                row["t%d" % t] = [sh_t, n5_t, tot_t]
            out["per_minute"][mi]["ally%d" % a] = row

    # (2) recorded orders
    unit_def = {}
    for fr in frames:
        for r in U[fr]:
            unit_def[r[0]] = r[1]
    win = collections.defaultdict(lambda: collections.defaultdict(float))
    for f, team, uid, cmd, x, z in C:
        d = unit_def.get(uid)
        if d in army and cmd in MOVE_CMDS and 0 <= x and 0 <= z:
            win[(team, f // 300)][zone(x, z)] += metal[d]
    per = collections.defaultdict(lambda: ([], []))
    for (team, w), dst in win.items():
        tot = sum(dst.values())
        per[team][0].append(len(dst))
        per[team][1].append(max(dst.values()) / tot)
    for team, (nd, top) in sorted(per.items()):
        out["orders"]["t%d" % team] = {"ally": ally_of.get(team), "windows": len(nd), "dest_mean": statistics.mean(nd),
                                       "dest_median": statistics.median(nd), "top_share": statistics.mean(top)}
    if match:
        dec = collections.defaultdict(lambda: collections.defaultdict(float))
        for p in sorted(match.glob("*-armynet-t*-serve.log")):
            for ln in open(p, errors="replace"):
                m = ZO.match(ln)
                if m:
                    m_ = sum(metal.get(unit_def.get(int(u)), 0.0) for u in m[5].split(",") if u)
                    dec[(p.name.split("-armynet-")[0], int(m[1]), int(m[2]))][(int(m[4]), int(m[3]))] += m_
        zp = collections.defaultdict(lambda: ([], []))
        for (who, t, f), dst in dec.items():
            tot = sum(dst.values())
            if tot > 0:
                zp[(who, t)][0].append(len(dst))
                zp[(who, t)][1].append(max(dst.values()) / tot)
        for (who, t), (nd, top) in sorted(zp.items()):
            out["zone_orders"]["%s t%d" % (who, t)] = {"decisions": len(nd), "dest_mean": statistics.mean(nd),
                                                     "top_share": statistics.mean(top)}

    # (3) contact, per unit: an army unit's engagement starts at its first hit given or taken after 60 s with none
    team_of_uid = {}
    for fr in frames[::10]:
        for r in U[fr]:
            team_of_uid[r[0]] = r[2]
    dead_at = {}
    for kf, kuid, *_ in K:
        dead_at.setdefault(kuid, kf)
    armed_any = army |{d for d, v in D.items() if v["cls"] == "static" and v["g"] > 0}

    def rows_at(f):
        i = bisect.bisect_right(frames, f) - 1
        return U[frames[max(i, 0)]]
    for a in teams_of:
        k = allies.index(a)
        mem, fi, last_x, eng, cache = {}, 0, {}, {}, {}
        n_eng, m_eng, m_below1, m_below2, m_below1_known = 0, 0.0, 0.0, 0.0, 0.0
        for f, att, vic, dmg in X:
            while fi < len(frames) and frames[fi] <= f:
                for uid, d, team, x, z, hp, sight in U[frames[fi]]:
                    if ally_of.get(team) != a and (sight >> (2 * k)) & 1:
                        mem[uid] = (frames[fi], x, z, d)
                fi += 1
            ta, tv = team_of_uid.get(att), team_of_uid.get(vic)
            if ta is None or tv is None or (ally_of.get(ta) == a) == (ally_of.get(tv) == a):
                continue
            u = att if ally_of.get(ta) == a else vic
            fresh = f - last_x.get(u, -10 ** 9) > 60 * 30
            last_x[u] = f
            if not fresh:
                continue
            rows = rows_at(f)
            me = next((r for r in rows if r[0] == u), None)
            if not me or me[1] not in army:
                continue
            q = zone(me[3], me[4])
            key = (f, q)
            if key not in cache:
                near = [r for r in rows if abs(zone(r[3], r[4])[0] - q[0]) <= 2 and abs(zone(r[3], r[4])[1] - q[1]) <= 2]
                ours = sum(metal[r[1]] for r in near if r[1] in army and ally_of.get(r[2]) == a)
                theirs = sum(metal[r[1]] for r in near if r[1] in armed_any and ally_of.get(r[2]) != a)
                known = sum(metal[d] for _u, (lf, x, z, d) in mem.items() if d in armed_any
                            and (f - lf <= MEM_F or D[d]["cls"] == "static") and dead_at.get(_u, 1 << 40) > f
                            and abs(zone(x, z)[0] - q[0]) <= 2 and abs(zone(x, z)[1] - q[1]) <= 2)
                cache[key] = (ours, theirs, known)
            ours, theirs, known = cache[key]
            eng[u] = (f, ours, theirs, known)
            m = metal[me[1]]
            n_eng += 1
            m_eng += m
            m_below1 += m * (ours < theirs)
            m_below2 += m * (ours < theirs / 2)
            m_below1_known += m * (ours < known)
            pt = per_team.setdefault(me[2], [0.0, 0.0, 0.0, 0.0])
            pt[0] += m
            pt[1] += m * (ours < theirs)
        lost_tot = 0.0
        lost_by = [0.0, 0.0, 0.0, 0.0]   # entered <1:2, 1:2..1:1, >=1:1, never engaged
        for f, uid, d, team, x, z, att in K:
            if ally_of.get(team) != a or d not in army:
                continue
            lost_tot += metal[d]
            e = eng.get(uid)
            if not e or e[0] > f:
                lost_by[3] += metal[d]
            else:
                lost_by[0 if e[1] < e[2] / 2 else 1 if e[1] < e[2] else 2] += metal[d]
            pt = per_team.setdefault(team, [0.0, 0.0, 0.0, 0.0])
            pt[2] += metal[d]
            pt[3] += metal[d] if e and e[0] <= f and e[1] < e[2] else 0.0
        out["contact"]["ally%d" % a] = {
            "engagements": n_eng, "army_lost": lost_tot,
            "lost_share_entered_below_1to2": lost_by[0] / lost_tot if lost_tot else None,
            "lost_share_entered_below_1to1": (lost_by[0] + lost_by[1]) / lost_tot if lost_tot else None,
            "lost_share_no_engagement": lost_by[3] / lost_tot if lost_tot else None,
            "metal_entering_below_1to1": m_below1 / m_eng if m_eng else None,
            "metal_entering_below_1to2": m_below2 / m_eng if m_eng else None,
            "metal_entering_below_1to1_known": m_below1_known / m_eng if m_eng else None}
    summ = {}
    for a in teams_of:
        key = "ally%d" % a
        ms = [out["per_minute"][m][key] for m in sorted(out["per_minute"]) if key in out["per_minute"][m]]
        team = [r["team"] for r in ms if r["team"][0] is not None]
        seats = [r[s] for r in ms for s in r if s != "team" and r[s][0] is not None]
        summ[key] = {"teams": teams_of[a],
                     "team_conc": statistics.mean(x[0] for x in team) if team else None,
                     "team_bodies5": statistics.mean(x[1] for x in team) if team else None,
                     "seat_conc": statistics.mean(x[0] for x in seats) if seats else None,
                     "seat_bodies5": statistics.mean(x[1] for x in seats) if seats else None,
                     "army_metal_by_min": {m: round(out["per_minute"][m][key]["team"][2]) for m in sorted(out["per_minute"])
                                           if key in out["per_minute"][m] and m % 5 == 0}}
    out["summary"] = summ
    seat = {}
    for t, (me_, mb1, lt, lb1) in per_team.items():
        cs = [out["per_minute"][m]["ally%d" % ally_of[t]].get("t%d" % t) for m in out["per_minute"]
              if "ally%d" % ally_of[t] in out["per_minute"][m]]
        cs = [c for c in cs if c and c[0] is not None]
        seat[t] = {"entering_below_1to1": mb1 / me_ if me_ else None, "lost_entered_below_1to1": lb1 / lt if lt else None,
                   "conc": statistics.mean(c[0] for c in cs) if cs else None,
                   "bodies5": statistics.mean(c[1] for c in cs) if cs else None}
    out["per_team"] = seat
    return out


def cached(match):
    """analyse() once per match, kept beside it as grouping.json (per seat); None without a recording."""
    from army_orders import recording_for
    m = Path(match)
    rec = recording_for(m)
    if rec is None:
        return None
    c = m / "grouping.json"
    if c.is_file() and c.stat().st_mtime >= rec.stat().st_mtime:
        return {int(k): v for k, v in json.loads(c.read_text()).items()}
    r = analyse(rec.parent, m if m.is_dir() else None)["per_team"]
    if m.is_dir():
        c.write_text(json.dumps(r))
    return r


def main(argv):
    out = analyse(Path(argv[0]), Path(argv[argv.index("--match") + 1]) if "--match" in argv else None)
    print(json.dumps({"summary": out["summary"], "orders": out["orders"], "zone_orders": out["zone_orders"],
                      "contact": out["contact"], "per_team": out["per_team"]}, indent=1))
    if "--json" in argv:
        Path(argv[argv.index("--json") + 1]).write_text(json.dumps(out, indent=1, default=str))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
