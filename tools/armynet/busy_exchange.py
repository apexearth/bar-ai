#!/usr/bin/env python3
"""Is a group busy shooting a building a better fight? (the Fable session 11-30, for the fight guards' pricing.) From the
defend grid (s6_defend), the sent arm at ours 1x and 2x, real attacks: the exchange (their metal killed over ours lost,
summed over tries; 90% bootstrap over tries) when we arrive 30 s before the group (we meet them first) against 0 and
+30 s after (they are on the building when we arrive), per attacker size.

    python tools/armynet/busy_exchange.py
"""
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from defend_table import load  # noqa: E402


def exch(rows, rng):
    k = np.array([r[0] for r in rows], float)
    lo = np.array([r[1] for r in rows], float)
    v = k.sum() / max(lo.sum(), 1.0)
    bs = []
    for _ in range(1000):
        i = rng.integers(0, len(rows), len(rows))
        bs.append(k[i].sum() / max(lo[i].sum(), 1.0))
    return v, np.percentile(bs, 5), np.percentile(bs, 95)


def main():
    rng = np.random.default_rng(0)
    cells = defaultdict(list)
    for (_s, _t, arm), r in load("s6_defend").items():
        if arm == "sent" and r["feint"] == 0 and r["ours"] in (1.0, 2.0):
            phase = "first" if r["timing"] < 0 else ("busy" if r["timing"] in (0, 30) else None)
            if phase:
                cells[(r["ours"], r["size"], phase)].append((r["killed"], r["lost"]))
    print("exchange = their metal killed / ours lost, summed over tries [90%], n; sent arm, real attacks")
    print("%5s %5s | %-30s | %-30s | busy / first" % ("ours", "size", "meet first (-30 s)", "on the building (0, +30 s)"))
    for o in (1.0, 2.0):
        for s in (0.5, 1.0, 2.0, 3.0):
            f, b = cells.get((o, s, "first")), cells.get((o, s, "busy"))
            if not f or not b:
                continue
            ef, eb = exch(f, rng), exch(b, rng)
            print("%5.1f %5.1f | %5.2f [%5.2f, %5.2f] n%-4d | %5.2f [%5.2f, %5.2f] n%-4d | %.2f" % (
                o, s, ef[0], ef[1], ef[2], len(f), eb[0], eb[1], eb[2], len(b), eb[0] / max(ef[0], 1e-6)))


if __name__ == "__main__":
    main()
