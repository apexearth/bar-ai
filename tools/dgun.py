#!/usr/bin/env python3
"""How often commanders d-gun (12-23): python tools/dgun.py <name>=<views.txt or folder glob> ...

Chances: 5 s blocks where an enemy unit or building its side sees stands within the d-gun's reach + 60 of a living commander. Used: a
manual-fire order (105) in the block or the 2 s after. First 20 minutes. What it was aimed at: a unit, or a place."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(p):
    g, n = ex.Game(p), Counter()
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    com = c("commander") > 0
    for t in g.players():
        n["sides"] += 1
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] == 105) & (g.orders[:, 0] < 36000)]
        n["orders"] += len(o)
        n["at a unit"] += int((o[:, 16] == 1).sum())
        n["of kind other"] += int((~com[o[:, 3].astype(int)]).sum())
        u = g.units[(g.units[:, 3] == t) & com[g.units[:, 2].astype(int)] & (g.units[:, 0] < 36000)]
        for b in np.unique(u[:, 0] // 150):
            r = u[u[:, 0] // 150 == b][0]
            e, seen, known, _, _ = g.enemies(t, int(r[0]))
            if not len(e):
                continue
            near = e[seen.astype(bool) & (c("fly")[e[:, 2].astype(int)] <= 0)]
            reach = c("manual_range")[int(r[2])]
            if len(near) and (np.hypot(near[:, 4] - r[4], near[:, 5] - r[5]) < reach + 60).any():
                n["chances"] += 1
                n["used"] += bool(((o[:, 0] >= r[0]) & (o[:, 0] < r[0] + 210)).any())
    return n


if __name__ == "__main__":
    print("order kinds:", [k for k in ex.ORDER_KINDS if k in (105, "dgun")], "| d-gun in the kinds:", 105 in ex.ORDER_KINDS)
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[1:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n = sum(pool.map(one, files), Counter())
            print("%-15s %3d sides: %.1f d-gun orders a side (%.0f%% at a unit); an enemy in its reach %.1f times a side (5 s each), d-gun used in %.0f%% of them" % (
                name, n["sides"], n["orders"] / n["sides"], 100 * n["at a unit"] / max(n["orders"], 1), n["chances"] / n["sides"], 100 * n["used"] / max(n["chances"], 1)), flush=True)
