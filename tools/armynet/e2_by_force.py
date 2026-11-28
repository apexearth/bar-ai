#!/usr/bin/env python3
"""Sum serve.py's last "objectives-E2 by force" line of each game (--force-idle's forced answers, by force size, place
and whether the force is new to the model: same / deeper / sideways / back) over a set of serve logs.

    python tools/armynet/e2_by_force.py <serve log> [...]
"""
import sys
from collections import defaultdict


def last_line(path):
    out = None
    for ln in open(path, encoding="utf-8", errors="replace"):
        if "objectives-E2 by force:" in ln:
            out = ln
    return out


def main(a):
    tot = defaultdict(lambda: [0, 0, 0, 0])
    games = 0
    for p in a:
        ln = last_line(p)
        if ln is None:
            continue
        games += 1
        for part in ln.split("objectives-E2 by force:", 1)[1].split("|"):
            bits = part.split()
            if len(bits) < 4:
                continue
            key = " ".join(bits[:3])
            for i, v in enumerate(bits[3].split("/")[:4]):
                tot[key][i] += int(v)
    print("%d games" % games)
    for group, pick in (("size", 0), ("place", 1), ("new/old", 2)):
        agg = defaultdict(lambda: [0, 0, 0, 0])
        for k, v in tot.items():
            g = k.split()[pick]
            for i in range(4):
                agg[g][i] += v[i]
        print("by %s:" % group)
        for g in sorted(agg):
            v = agg[g]
            n = sum(v) or 1
            print("   %-8s %5d answers: same %.2f  deeper %.2f  sideways %.2f  back %.2f" % (
                g, sum(v), v[0] / n, v[1] / n, v[2] / n, v[3] / n))


if __name__ == "__main__":
    main(sys.argv[1:])
