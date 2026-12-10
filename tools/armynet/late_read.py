#!/usr/bin/env python3
"""Why serve's orders run late (Fable 11-30: up to 32% of decisions late in the long WRDistilled games). Per game
minute of one serve log: decisions, late share (serve's own minute lines), and the mean units and new orders per
decision (its 'units N new orders' lines). Decisions per minute fall when serve takes longer per decision; if that
follows the unit count across games, the cost is the model's, if it follows the wall clock, it is the machine's load.

    python tools/armynet/late_read.py runtime/armynet/mvr-<set>-sN-serve.log [...]
"""
import re
import sys
from collections import defaultdict

LATE = re.compile(r"^minute (\d+) late orders (\d+) of (\d+)")
UNITS = re.compile(r"^frame (\d+) units (\d+) new orders (\d+)")


def main(paths):
    for p in paths:
        per = defaultdict(list)
        late = {}
        for ln in open(p, encoding="utf-8", errors="replace"):
            m = UNITS.match(ln)
            if m:
                per[int(m.group(1)) // 1800].append(int(m.group(2)))
                continue
            m = LATE.match(ln)
            if m:
                late[int(m.group(1))] = (int(m.group(2)), int(m.group(3)))
        print(p)
        for mn in sorted(late):
            a, n = late[mn]
            u = per.get(mn, [])
            print("  min %2d: decisions %3d, late %3d (%3.0f%%), units per decision %5.1f" % (
                mn, n, a, 100.0 * a / max(n, 1), sum(u) / max(len(u), 1)))


if __name__ == "__main__":
    main(sys.argv[1:])
