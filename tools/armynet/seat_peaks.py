#!/usr/bin/env python3
"""Each seat's peak army per game, from tools/replay_orders.py recordings (Fable 12-04, sizing the group model):
army = finished mobile units of the 'army' and 'air' classes, counted every 10 s; air also on its own. Gaia (the
last team, alone on its allyteam) is left out.

    python tools/armynet/seat_peaks.py rows <recordings dir> <out.tsv>      one row per seat-game
    python tools/armynet/seat_peaks.py table <rows.tsv>                      the centiles and shares, as markdown
"""
import csv
import gzip
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

STEP = 300   # frames between counts (10 s)


def one(path):
    teams, cls = {}, {}
    count = defaultdict(lambda: defaultdict(lambda: [set(), set()]))
    with gzip.open(path, "rt", errors="replace") as f:
        for ln in f:
            c = ln[:2]
            if c == "U ":
                p = ln.split()
                fr = int(p[1])
                if fr % STEP >= 30:
                    continue
                k = cls.get(int(p[3]))
                if k in ("army", "air") and float(p[10]) >= 1.0:
                    s = count[fr // STEP][int(p[4])]
                    s[0].add(int(p[2]))
                    if k == "air":
                        s[1].add(int(p[2]))
            elif c == "T ":
                p = ln.split()
                teams[int(p[1])] = (int(p[2]), p[3] == "true")
            elif c == "D ":
                p = ln.split()
                cls[int(p[1])] = p[3]
    if not teams:
        return []
    last = max(teams)
    if sum(1 for a, _ in teams.values() if a == teams[last][0]) == 1:
        del teams[last]
    per_side = defaultdict(int)
    for a, _ in teams.values():
        per_side[a] += 1
    size = "%dv%d" % tuple(sorted(per_side.values(), reverse=True)[:2]) if len(per_side) >= 2 else "1side"
    big = max(per_side.values())
    peak = defaultdict(lambda: [0, 0])
    for by in count.values():
        for t, (army, air) in by.items():
            peak[t][0] = max(peak[t][0], len(army))
            peak[t][1] = max(peak[t][1], len(air))
    mins = (max(count) * STEP / 1800) if count else 0
    return [(path.parent.name, t, int(ai), size, big, round(mins, 1), peak[t][0], peak[t][1])
            for t, (a, ai) in sorted(teams.items())]


def rows(a):
    root, out = Path(a[0]), a[1]
    with open(out, "w", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["game", "team", "ai", "size", "per_side", "minutes", "peak_army", "peak_air"])
        for p in sorted(root.glob("*/orders.txt.gz")):
            for r in one(p):
                w.writerow(r)
            f.flush()


def table(a):
    r = list(csv.DictReader(open(a[0]), delimiter="\t"))
    r = [x for x in r if float(x["minutes"]) >= 5]   # games that ended in the first minutes say nothing of size

    def line(name, sel):
        v = np.array([int(x["peak_army"]) for x in sel])
        air = np.array([int(x["peak_air"]) for x in sel])
        if not len(v):
            return "| %s | 0 |" % name
        q = np.percentile(v, [50, 90, 95, 99])
        return "| %s | %d | %d | %d | %d | %d | %d | %s | %d / %d / %d |" % (
            name, len(v), q[0], q[1], q[2], q[3], v.max(),
            " / ".join("%.1f%%" % (100 * (v > k).mean()) for k in (160, 320, 640, 1000)),
            np.percentile(air, 50), np.percentile(air, 99), air.max())
    print("| seats | seat-games | median | 90th | 95th | 99th | max | over 160 / 320 / 640 / 1,000 | air median / 99th / max |")
    print("|---|---|---|---|---|---|---|---|---|")
    for who, ai in (("human", "0"), ("AI", "1")):
        print(line("%s, 8+ a side" % who, [x for x in r if x["ai"] == ai and int(x["per_side"]) >= 8]))
        print(line("%s, under 8 a side" % who, [x for x in r if x["ai"] == ai and int(x["per_side"]) < 8]))
        print(line("%s, all" % who, [x for x in r if x["ai"] == ai]))
    print("\ngames %d (5 min or longer); sizes: %s" % (len({x["game"] for x in r}), dict(sorted(
        defaultdict(int, {s: len({x["game"] for x in r if x["size"] == s}) for s in {x["size"] for x in r}}).items()))))


if __name__ == "__main__":
    {"rows": rows, "table": table}[sys.argv[1]](sys.argv[2:])
