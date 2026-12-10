#!/usr/bin/env python3
"""Territory per side, from a recorder dump (orders.txt.gz: tools/replay_orders_widget.lua, public replays and his
online games played back alike). Fable 12-02: our side lets the humans take most of the map in team games.

Per side (ally team) every 10 s (the dump's full snapshots, frame % 300 == 0):
  spots  share of the map's metal spots with a finished building of that side within 64 elmos (the nearer side's)
  area   share of the map's 128-elmo cells nearer that side's standing buildings or ground army (finished statics,
         class army and commander) than the other side's
And basic towers' deaths: a static ground gun of 50-500 metal and 300-650 range (LLT, beamer, HLLT, HLT, claw, maw
and the like; no torpedo, depth-charge or floating guns), by what killed it: a mobile unit with a longer ground range
(outranged), a mobile unit without one, a static, or no attacker named.

    python tools/armynet/territory.py game <orders.txt.gz> [...] --out games.jsonl     one line per game
    python tools/armynet/territory.py table <games.jsonl> [--side 8] [--by won|ai]     shares at minutes 5/10/15/20
"""
import collections
import gzip
import json
import re
import statistics
import sys
import time
from pathlib import Path

import numpy as np
from scipy.spatial import cKDTree

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import mp_archive  # noqa: E402

CELL = 128
SPOT_R = 64
NOT_BASIC = re.compile(r"(tl$|ctl$|fhlt|fmg|gplat|navaldef|dl$|loot|nuke|meteor|scav|raptor|chicken)")


def parse(path):
    defs, team_ally, team_ai, spots, kills, snaps = {}, {}, {}, [], [], collections.defaultdict(list)
    size, winners = None, None
    with gzip.open(path, "rt", errors="replace") as f:
        for ln in f:
            c = ln[0]
            if c == "U":
                p = ln.split(None, 11)
                fr = int(p[1])
                if fr % 300:
                    continue
                snaps[fr].append((int(p[4]), int(p[3]), float(p[5]), float(p[6]), float(p[10])))
            elif c == "K":
                p = ln.split()
                kills.append(tuple(int(float(v)) for v in p[1:10]))
            elif c == "D":
                p = ln.split()
                defs[int(p[1])] = {"name": p[2], "cls": p[3], "cost": float(p[4]), "range": float(p[7]),
                                   "ground": float(p[8])}
            elif c == "T":
                p = ln.split()
                team_ally[int(p[1])] = int(p[2])
                team_ai[int(p[1])] = p[3] == "true"
            elif c == "S":
                p = ln.split()
                if float(p[2]) >= 0:
                    spots.append((float(p[2]), float(p[3])))
            elif c == "V":
                p = ln.split()
                size = (float(p[2]), float(p[3]))
            elif c == "W":
                p = ln.split()
                winners = [int(v) for v in p[2].split(",") if v] if len(p) > 2 else []
    return defs, team_ally, team_ai, spots, kills, snaps, size, winners


def basic_tower(d):
    return (d and d["cls"] == "static" and d["ground"] > 0 and 50 <= d["cost"] <= 500 and 300 <= d["range"] <= 650
            and not NOT_BASIC.search(d["name"]))


def game(path):
    defs, team_ally, team_ai, spots, kills, snaps, size, winners = parse(path)
    # the gaia team is the last team and sits on its own ally
    gaia = max(team_ally) if team_ally else None
    sides = sorted({a for t, a in team_ally.items() if t != gaia})
    if len(sides) != 2 or not size:
        return None
    players = collections.Counter(team_ally[t] for t in team_ally if t != gaia)
    xs = np.arange(CELL / 2, size[0], CELL)
    zs = np.arange(CELL / 2, size[1], CELL)
    grid = np.array([(x, z) for z in zs for x in xs])
    sp = np.array(spots) if spots else None
    series = {a: [] for a in sides}
    for fr in sorted(snaps):
        pts = {a: [] for a in sides}
        stat = {a: [] for a in sides}
        for team, d, x, z, bp in snaps[fr]:
            a = team_ally.get(team)
            dd = defs.get(d)
            if a not in pts or not dd or x < 0:
                continue
            if dd["cls"] == "static":
                if bp >= 0.999:
                    pts[a].append((x, z))
                    stat[a].append((x, z))
            elif dd["cls"] in ("army", "com"):
                pts[a].append((x, z))
        dist = {}
        for a in sides:
            dist[a] = cKDTree(pts[a]).query(grid)[0] if pts[a] else np.full(len(grid), np.inf)
        a0, a1 = sides
        area0 = float(np.mean(dist[a0] < dist[a1])) if np.isfinite(dist[a0]).any() or np.isfinite(dist[a1]).any() else 0.5
        area = {a0: area0, a1: float(np.mean(dist[a1] < dist[a0]))}
        held = {a0: None, a1: None}
        if sp is not None:
            sd = {a: (cKDTree(stat[a]).query(sp)[0] if stat[a] else np.full(len(sp), np.inf)) for a in sides}
            held[a0] = float(np.mean((sd[a0] <= SPOT_R) & (sd[a0] <= sd[a1])))
            held[a1] = float(np.mean((sd[a1] <= SPOT_R) & (sd[a1] < sd[a0])))
        for a in sides:
            series[a].append((fr // 30, held[a], round(area[a], 4)))
    ally_of = team_ally
    towers = {a: collections.Counter() for a in sides}
    tower_defs = collections.Counter()
    for fr, uid, vdef, vteam, x, z, aid, adef, ateam in kills:
        vd = defs.get(vdef)
        if not basic_tower(vd) or ally_of.get(vteam) not in towers:
            continue
        tower_defs[vd["name"]] += 1
        ad = defs.get(adef)
        if ally_of.get(ateam) == ally_of.get(vteam):
            k = "own side"
        elif not ad:
            k = "no attacker"
        elif ad["cls"] == "static":
            k = "static"
        elif ad["ground"] > 0 and ad["range"] > vd["range"]:
            k = "outranged"
        else:
            k = "in range"
        towers[ally_of[vteam]][k] += 1
    return {"file": str(path), "stem": Path(path).parent.name, "size": size, "spots": len(spots),
            "end_s": max(snaps) // 30 if snaps else 0, "winners": winners,
            "sides": [{"ally": a, "players": players[a], "won": None if winners is None else a in winners,
                       "ai": any(team_ai.get(t) for t in team_ally if team_ally[t] == a and t != gaia),
                       "series": series[a], "tower_deaths": dict(towers[a])} for a in sides],
            "tower_defs": dict(tower_defs)}


def at(series, sec):
    best = [s for s in series if abs(s[0] - sec) <= 15]
    return best[0] if best else None


def table(path, side, by):
    rows = [json.loads(x) for x in open(path, encoding="utf-8") if x.strip()]
    lo, hi = (int(side.split("-")[0]), int(side.split("-")[-1])) if side else (0, 99)
    groups = collections.defaultdict(lambda: collections.defaultdict(list))
    towers = collections.defaultdict(collections.Counter)
    n = collections.Counter()
    ahead = collections.defaultdict(list)
    games = 0
    for g in rows:
        if not all(lo <= s["players"] <= hi for s in g["sides"]):
            continue
        games += 1
        if by == "won" and all(s["won"] is not None for s in g["sides"]):
            w = next((s for s in g["sides"] if s["won"]), None)
            o = next((s for s in g["sides"] if not s["won"]), None)
            for m in (5, 10, 15, 20):
                a, b = (at(w["series"], m * 60), at(o["series"], m * 60)) if w and o else (None, None)
                if a and b:
                    ahead[m].append(a[2] > b[2])
        for s in g["sides"]:
            key = {"won": "winners" if s["won"] else "losers" if s["won"] is not None else "no result",
                   "ai": "AI side" if s["ai"] else "human side"}[by]
            n[key] += 1
            for m in (5, 10, 15, 20):
                v = at(s["series"], m * 60)
                if v:
                    groups[key][m].append(v)
            # deaths of the OTHER side's towers are this side's kills
            other = next(o for o in g["sides"] if o is not s)
            towers[key].update(other.get("tower_deaths") or {})
    print("| group | sides | min 5 spots / area | min 10 | min 15 | min 20 |")
    print("|---|---|---|---|---|---|")
    for key in sorted(groups):
        cells = []
        for m in (5, 10, 15, 20):
            vs = groups[key][m]
            sp = [v[1] for v in vs if v[1] is not None]
            cells.append("%s / %.2f (n %d)" % ("%.2f" % statistics.mean(sp) if sp else "-",
                                               statistics.mean(v[2] for v in vs), len(vs)) if vs else "-")
        print("| %s | %d | %s |" % (key, n[key], " | ".join(cells)))
        q = []
        for m in (5, 10, 15, 20):
            ar = sorted(v[2] for v in groups[key][m])
            q.append("%.2f-%.2f" % (ar[len(ar) // 4], ar[3 * len(ar) // 4]) if ar else "-")
        print("| %s, area middle half | | %s |" % (key, " | ".join(q)))
    if ahead:
        print("| winner ahead on area | %d games | %s |" % (games, " | ".join(
            "%.0f%%" % (100 * statistics.mean(ahead[m])) if ahead[m] else "-" for m in (5, 10, 15, 20))))
    print()
    print("| group | enemy basic towers killed (per side-game) | by units outranging them | by units in their range |"
          " by statics | no attacker |")
    print("|---|---|---|---|---|---|")
    for key in sorted(towers):
        t = towers[key]
        tot = sum(v for k, v in t.items() if k != "own side")
        print("| %s | %d (%.1f) | %d (%.0f%%) | %d | %d | %d |" % (
            key, tot, tot / max(n[key], 1), t["outranged"], 100 * t["outranged"] / max(tot, 1), t["in range"],
            t["static"], t["no attacker"]))


def main(a):
    if a[0] == "game":
        out = Path(a[a.index("--out") + 1])
        done = {json.loads(x)["file"] for x in open(out, encoding="utf-8")} if out.exists() else set()
        files = [x for i, x in enumerate(a[1:], 1) if x != "--out" and a[i - 1] != "--out"]
        with open(out, "a", encoding="utf-8") as f:
            for p in files:
                if str(p) in done:
                    continue
                while mp_archive.his_game_running():  # Fable 12-02: none of this while his game runs
                    time.sleep(60)
                try:
                    g = game(p)
                except Exception as e:  # noqa: BLE001  (a truncated dump)
                    print("skip", p, e, flush=True)
                    continue
                if g:
                    f.write(json.dumps(g) + "\n")
                    f.flush()
                    print(g["stem"], [(s["players"], s["won"], s["series"][-1] if s["series"] else None)
                                      for s in g["sides"]], flush=True)
    else:
        table(a[1], a[a.index("--side") + 1] if "--side" in a else "", a[a.index("--by") + 1] if "--by" in a else "won")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
