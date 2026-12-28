#!/usr/bin/env python3
"""The economy over a whole game, five minutes at a time: metal and energy income, constructors, extractors (advanced ones apart), converters, labs, energy wasted; extractors made and lost.

    python tools/eco_curve.py [--games <n>] [--view <npz> <seat>]      1v1 recordings that reach minute 20, winners and losers; and one of our games"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, seat = a
    z = np.load(p)
    end = z["econ"][-1, 0] if len(z["econ"]) else 0
    if seat is None and (len(np.unique(z["econ"][:, 1])) > 3 or end < 36000):
        return []
    g = ex.Game(p)
    T = [int(t) for t in g.players()]
    if seat is None and len(T) != 2:
        return []
    c, out = ex.STAT_NAMES.index, []
    R, k = g.raw, np.array([g.sort_of(d) for d in range(len(g.raw))])
    mex, conv = R[:, c("metal_extract")] > 0, (R[:, c("metal_make")] > 0) | (R[:, c("convert_e")] > 0)
    top = R[mex, c("metal_extract")].min() * 1.5 if mex.any() else 1e9
    for t in ([seat] if seat is not None else T):
        e = g.econ[g.econ[:, 1] == t]
        for b in range(9):
            lo, hi = b * 9000, b * 9000 + 9000
            if end < hi:
                break
            x = e[(e[:, 0] > lo) & (e[:, 0] <= hi)]
            s = g.snapshot(hi)
            s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
            d = s[:, 2].astype(int)
            fin, dead = g.fin[(g.fin[:, 3] == t) & (g.fin[:, 0] > lo) & (g.fin[:, 0] <= hi)], g.dead[(g.dead[:, 3] == t) & (g.dead[:, 0] > lo) & (g.dead[:, 0] <= hi)]
            out.append((b, bool(g.teams[t].get("won")), x[:, 5].mean(), x[:, 10].mean(), (k[d] == 3).sum(), mex[d].sum(), (mex[d] & (R[d, c("metal_extract")] > top)).sum(), (conv[d] & ~mex[d]).sum(),
                        (k[d] == 0).sum(), mex[fin[:, 2].astype(int)].sum(), mex[dead[:, 2].astype(int)].sum(), (x[:, 7] > .95 * x[:, 8]).mean(), (k[fin[:, 2].astype(int)] == 3).sum()))
    return out


def show(n, a):
    print(n)
    for b in range(9):
        q = a[a[:, 0] == b]
        if len(q):
            m = q.mean(0)
            print("  min %2d-%2d (%3d): metal %5.1f energy %5.0f | constructors %4.1f (made %.1f) | extractors %4.1f, advanced %.1f (made %.1f lost %.1f) | converters %4.1f | labs %.1f | energy full %.0f%%" % (
                b * 5, b * 5 + 5, len(q), m[2], m[3], m[4], m[12], m[5], m[6], m[9], m[10], m[7], m[8], 100 * m[11]), flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if "--view" in a:
        i = a.index("--view")
        show("ours", np.array(one((a[i + 1], int(a[i + 2]))), float))
    else:
        V = Path("G:/bar-ai-archive/views-full")
        L = [p for m in ("2*Isidis*.npz", "2*Comet Catcher*.npz") for p in sorted(V.glob(m))][:int(a[a.index("--games") + 1]) if "--games" in a else 1000]
        with ProcessPoolExecutor(3) as pool:
            r = [pool.map(one, [(str(p), None) for p in L], chunksize=4)]
            q = np.array([x for y in r[0] for x in y], float)
        show("players who won", q[q[:, 1] == 1])
        show("players who lost", q[q[:, 1] == 0])
