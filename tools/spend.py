#!/usr/bin/env python3
"""Where a side's metal goes, five minutes at a time: made, wasted (bank full), and spent on finished army, turrets, economy, build power (constructors, nano turrets, labs); army alive, army lost,
and how far forward the army stands (0 own start, 1 the enemy's).

    python tools/spend.py <view.npz> <seat,seat>  |  --players [--games 60]      (1v1 recordings that reach minute 20: winners and losers)"""
import glob
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

COLS = ("made", "full%", "army", "turret", "eco", "power", "alive", "lost", "forward", "orders", "army orders")


def one(a):
    p, seats = a
    if seats is None:
        e = np.load(p)["econ"]
        if not len(e) or e[-1, 0] < 36000 or len(np.unique(e[:, 1])) > 3:
            return []
    g = ex.Game(p)
    T = [int(t) for t in g.players()]
    if seats is None and len(T) != 2:
        return []
    c, R, out = ex.STAT_NAMES.index, g.raw, []
    k = np.array([g.sort_of(d) for d in range(len(R))])
    m = R[:, c("metal")]
    for t in seats if seats is not None else T:
        foe = [q for q in g.start if g.teams[q]["ally"] != g.teams[t]["ally"]]
        A = np.array(g.start[t][:2], float)
        B = np.mean([g.start[q][:2] for q in foe], 0) if foe else A + 1
        e, ax = g.econ[g.econ[:, 1] == t], (B - A) / ((B - A) ** 2).sum()
        for b in range(8):
            lo, hi = b * 9000, b * 9000 + 9000
            if e[-1, 0] < hi - 60:
                break
            x = e[(e[:, 0] > lo) & (e[:, 0] <= hi)]
            f = g.fin[(g.fin[:, 3] == t) & (g.fin[:, 0] > lo) & (g.fin[:, 0] <= hi), 2].astype(int)
            dd = g.dead[(g.dead[:, 3] == t) & (g.dead[:, 0] > lo) & (g.dead[:, 0] <= hi), 2].astype(int)
            s = g.snapshot(hi)
            s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
            w = s[k[s[:, 2].astype(int)] == 5]
            o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] > lo) & (g.orders[:, 0] <= hi)]
            pr = np.unique(o[:, [0, 4]], axis=0)
            pa = np.unique(o[k[o[:, 3].astype(int)] == 5][:, [0, 4]], axis=0)
            out.append((b, bool(g.teams[t].get("won")), x[:, 5].mean() * 300, 100 * (x[:, 2] > .95 * x[:, 3]).mean(), m[f[k[f] == 5]].sum(), m[f[k[f] == 6]].sum(), m[f[np.isin(k[f], (1, 2))]].sum(),
                        m[f[np.isin(k[f], (0, 3, 4))]].sum(), m[w[:, 2].astype(int)].sum(), m[dd[k[dd] == 5]].sum(),
                        float(np.average((w[:, 4:6] - A) @ ax, weights=m[w[:, 2].astype(int)] + 1)) if len(w) else np.nan, len(pr), len(pa)))
    return out


def show(n, q):
    print(n, "\n  min   sides", *["%11s" % c for c in COLS])
    for b in range(8):
        r = q[q[:, 0] == b]
        if len(r):
            v = np.nanmedian(r[:, 2:], 0)
            print("  %2d-%2d %5d" % (b * 5, b * 5 + 5, len(r)), *["%11.2f" % x if i == 8 else "%11.0f" % x for i, x in enumerate(v)], flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "--players":
        P = sorted(glob.glob("G:/bar-ai-archive/views-full/2*.npz"))
        random.Random(5).shuffle(P)
        with ProcessPoolExecutor(3) as pool:
            q = np.array([x for y in pool.map(one, [(p, None) for p in P[:int(a[a.index("--games") + 1]) if "--games" in a else 300]], chunksize=6) for x in y], float)
        show("players who won (middle side)", q[q[:, 1] == 1])
        show("players who lost", q[q[:, 1] == 0])
    else:
        for t in a[1].split(","):
            show("seat " + t, np.array(one((a[0], [int(t)])), float))
