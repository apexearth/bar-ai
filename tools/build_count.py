#!/usr/bin/env python3
"""Building orders builders are given, by five minutes, and buildings begun: recorded sides of 20 minutes and more, or our games.

    python tools/build_count.py [--views <npz>:<seat,seat> ...]"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

M = (0, 5, 10, 15, 20)


def one(a):
    p, seats = a
    with np.load(p) as z:
        e = z["econ"]
        if not len(e) or (seats is None and (e[-1, 0] < 36000 or len(np.unique(e[:, 1])) > 3)):
            return []
    g, out = ex.Game(p), []
    k, fac = np.array([g.sort_of(d) for d in range(len(g.raw))]), g.raw[:, ex.STAT_NAMES.index("factory")] > 0
    for t in (seats or g.players()):
        d = [x for x in g.decisions(int(t), 1 << 30) if x[1] is not None and x[1][0, 4] < 0 and x[1][0, 16] >= 3 and not fac[int(x[1][0, 3])]]
        f = np.array([x[0] / 1800 for x in d])
        u = g.units[(g.units[:, 3] == t) & np.isin(k[g.units[:, 2].astype(int)], (0, 1, 2, 4, 6, -1))]
        _, i = np.unique(u[:, 1], return_index=True)
        b = u[i, 0] / 1800
        c = g.units[(g.units[:, 3] == t) & (k[g.units[:, 2].astype(int)] == 3)]
        out.append((bool(g.teams[int(t)].get("won")), [int(((f >= m) & (f < m + 5)).sum()) for m in M[:4]], [int(((b >= m) & (b < m + 5)).sum()) for m in M[:4]],
                    [len(np.unique(c[abs(c[:, 0] - m * 1800) <= 60, 1])) for m in M[1:]]))
    return out


def show(n, r):
    if r:
        q = [np.array([x[i] for x in r], float) for i in (1, 2, 3)]
        print("%-8s %3d sides | building orders by 5 min, middle side %s | buildings begun %s | constructors at 5, 10, 15, 20: %s" % (n, len(r), *(np.round(np.median(x, 0), 1).tolist() for x in q)))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--views"]:
        show("ours", [x for v in a[1:] for x in one((v.rsplit(":", 1)[0], [int(s) for s in v.rsplit(":", 1)[1].split(",")]))])
    else:
        L = sorted(Path("G:/bar-ai-archive/views-full").glob("2*.npz"))
        with ProcessPoolExecutor(3) as pool:
            r = [x for y in pool.map(one, [(str(L[i]), None) for i in np.random.default_rng(2).permutation(len(L))[:220]], chunksize=6) for x in y]
        show("winners", [x for x in r if x[0]])
        show("losers", [x for x in r if not x[0]])
