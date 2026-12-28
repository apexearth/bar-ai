#!/usr/bin/env python3
"""Fire state orders to commanders and to other armed units: how many units a side are told to hold fire, and for how long (12-23: in a watch game a
commander on hold fire let itself be killed)

    python tools/fire_states.py games <list> [every nth] | <label> <view.npz> ..."""
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index


def one(v):
    z = np.load(v)
    z = {k: z[k] for k in z.files}
    g = ex.Game(v)
    st, o, over = g.raw, z["orders"], g.surrenders()
    drop = ex.generated(z) | np.array([r[0] >= over.get(int(r[1]), 1 << 30) for r in o[:, :2]], bool)
    com = st[:, I("commander")] > 0
    end = int(z["units"][:, 0].max())
    c = o[o[:, 4] == 45]
    kept = ~drop[o[:, 4] == 45]
    out = []
    for r, k in zip(c, kept):
        later = c[(c[:, 2] == r[2]) & (c[:, 0] > r[0])]
        if r[16] < 1:
            continue
        out.append((bool(com[int(r[3])]), int(r[8]), bool(k), r[0] / 1800, ((later[0, 0] if len(later) else end) - r[0]) / 30, not len(later)))
    return len(np.unique(o[:, 1])), end / 1800, out


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print(__doc__)
        raise SystemExit
    if sys.argv[1] == "games":
        V = [x.strip() for x in open(sys.argv[2]) if x.strip()][::int(sys.argv[3]) if len(sys.argv) > 3 else 1]
        V = [x if ":" in x else str(ex.VIEWS / x) for x in V]
    else:
        V = sys.argv[2:]
    with ProcessPoolExecutor(3) as p:
        R = [r for r in p.map(one, V, chunksize=2) if r]
    n = sum(r[0] for r in R)
    T = [y for r in R for y in r[2]]
    print("== %s: %d games, %d sides" % (sys.argv[1], len(R), n))
    for c in (True, False):
        for s, name in ((0, "hold fire"), (1, "return fire"), (2, "fire at will")):
            q = [y for y in T if y[0] == c and y[1] == s]
            k = [y for y in q if y[2]]
            if q:
                print("%-9s %-12s %6d orders (%.3f a side), as examples %6d (%.3f a side) | those: median minute %.1f, lasts %.0f s (median), never changed again %.0f%%" % (
                    "commander" if c else "other", name, len(q), len(q) / n, len(k), len(k) / n, np.median([y[3] for y in k] or [0]), np.median([y[4] for y in k] or [0]),
                    100 * np.mean([y[5] for y in k] or [0])))
