#!/usr/bin/env python3
"""Build orders given to several builders at once, the commander among them (12-23): python tools/com_along.py <minutes> <name>=<views.txt or glob> ...

Per side: build orders to 2+ builders; of those with the commander in: how far he is from the nearest other builder of the order, and from the
site; how many have him over 1,000 elmos from the others. Same for constructors taken along (the one furthest from its nearest other). BARb's side left out."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, last, ours = a
    g, n, far, con = ex.Game(p), Counter(), [], []
    com = g.raw[:, ex.STAT_NAMES.index("commander")] > 0
    for t in g.players():
        if ours and "BARb" in str(g.teams[t]):
            continue
        n["sides"] += 1
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] < 0) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] <= last)]
        key = np.stack([o[:, 0], o[:, 4], o[:, 8], o[:, 10]], 1)
        _, inv, cnt = np.unique(key, axis=0, return_inverse=True, return_counts=True)
        n["orders"] += len(cnt)
        for i in np.nonzero(cnt > 1)[0]:
            r = o[inv.ravel() == i]
            n["several"] += 1
            d = np.hypot(r[:, 6, None] - r[None, :, 6], r[:, 7, None] - r[None, :, 7]) + np.eye(len(r)) * 1e9
            c = com[r[:, 3].astype(int)]
            if c.any() and not c.all():
                k = int(np.nonzero(c)[0][0])
                far.append((d[k][~c].min(), np.hypot(r[k, 6] - r[k, 8], r[k, 7] - r[k, 10])))
            if (~c).sum() > 1:
                con.append(d[~c][:, ~c].min(1).max())
    return n, far, con


if __name__ == "__main__":
    m = float(sys.argv[1])
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[2:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            R = list(pool.map(one, [(f, m * 1800, not src.endswith(".txt")) for f in files]))
            n, F, C = sum((r[0] for r in R), Counter()), np.array([x for r in R for x in r[1]] or [(0, 0)]), np.array([x for r in R for x in r[2]] or [0])
            print("%-15s %3d sides: %.0f build orders a side, %.1f%% to several | commander with others %.1f a side: %4.0f from them (middle), %4.0f (furthest tenth), over 1,000 in %.0f%% = %.2f a side | constructors together: %4.0f, %4.0f, over 1,000 in %.0f%%" % (
                name, n["sides"], n["orders"] / n["sides"], 100 * n["several"] / n["orders"], len(F) / n["sides"], *np.percentile(F[:, 0], (50, 90)), 100 * (F[:, 0] > 1000).mean(), (F[:, 0] > 1000).sum() / n["sides"],
                *np.percentile(C, (50, 90)), 100 * (C > 1000).mean()), flush=True)
