#!/usr/bin/env python3
"""A team game's sides minute by minute, from BARAI_PROD / BARAI_DEATH: metal built and buildings lost so far per
ally, every 5 minutes, and the minute of each army-cell strike (`air strike -- ... cell=army`).

    python tools/armynet/side_curve.py <match dir>
"""
import collections
import re
import sys
from pathlib import Path

PROD = re.compile(r"\[BARAI_PROD\] team=(\d+) ally=(\d+) .*cost=([\d.]+)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) .*cost=([\d.]+) .*built=(\d) mob=(\d)")
FRAME = re.compile(r"\[f=(\d+)\]")
ARMY = re.compile(r"\[[\d.]+m t(\d+)\] apex: air strike -- .*?cell=army")


def main(a):
    m = Path(a[0])
    ally, built, lost, army = {}, collections.defaultdict(float), collections.defaultdict(float), []
    for ln in (m / "infolog.txt").open(errors="replace"):
        f = FRAME.search(ln)
        fr = int(f.group(1)) if f else 0
        p = PROD.search(ln)
        if p:
            ally[int(p.group(1))] = int(p.group(2))
            built[(int(p.group(2)), fr // 9000)] += float(p.group(3))
            continue
        d = DEATH.search(ln)
        if d and int(d.group(2)) in ally and d.group(4) == "1" and d.group(5) == "0":
            lost[(ally[int(d.group(2))], int(d.group(1)) // 9000)] += float(d.group(3))
            continue
        s = ARMY.search(ln)
        if s:
            army.append((fr / 1800.0, ally.get(int(s.group(1)), -1)))
    end = max(k[1] for k in built) + 1
    for al in sorted(set(ally.values())):
        cb = cl = 0.0
        row = []
        for b in range(end):
            cb += built[(al, b)]
            cl += lost[(al, b)]
            row.append("%dk/%dk" % (cb / 1000, cl / 1000))
        print("ally %d built/buildings lost by 5-min: %s" % (al, " ".join(row)))
    print("army-cell strikes (minute, ally): " + " ".join("%.1f:%d" % x for x in army))


if __name__ == "__main__":
    main(sys.argv[1:])
