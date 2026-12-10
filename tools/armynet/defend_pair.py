#!/usr/bin/env python3
"""Two arms of a defend scenario paired on the same seed and try (the Fable session 11-30: does the contact rule
regress against the idle grid rule?): per cell, net(a) - net(b), 90% bootstrap over tries, n.

    python tools/armynet/defend_pair.py --scenario s6_task --a g2gridc --b g2grid
"""
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from defend_table import cell_of, ci, load, net  # noqa: E402


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    scen, x, y = opt("--scenario", "s6_task"), opt("--a", "g2gridc"), opt("--b", "g2grid")
    by = defaultdict(dict)
    for (s, t, arm), r in load(scen).items():
        by[(s, t)][arm] = r
    cells = defaultdict(list)
    for p in by.values():
        if x in p and y in p:
            r = p[y]
            cells[(r["feint"],) + cell_of(r)].append(net(p[x]) - net(p[y]))
    rng = np.random.default_rng(0)
    print("%s: %s minus %s on the same seed and try, net [90%%], n" % (scen, x, y))
    allv = []
    for k in sorted(cells):
        v = cells[k]
        allv += v
        c = ci(v, rng)
        print("  %-5s %+4.0f %4.1f %4.1f n %3d: %+6.0f [%+6.0f, %+6.0f]" % ("feint" if k[0] else "real", k[1], k[2], k[3],
                                                                         len(v), np.mean(v), c[0], c[1]))
    c = ci(allv, rng)
    print("  all n %d: %+.0f [%+.0f, %+.0f]" % (len(allv), np.mean(allv), c[0], c[1]))


if __name__ == "__main__":
    main(sys.argv[1:])
