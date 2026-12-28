#!/usr/bin/env python3
"""Building orders to ground the builder cannot get to (12-23): python tools/out_of_reach.py <minutes> <name>=<views.txt or folder glob> ...

Per kind of builder: the share of its orders whose place has no ground within its build range that hangs together with where it
stands (tools/ground.py); for extractors apart; and of those out of reach, how many were ever begun by anyone."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import ground  # noqa: E402


def near(a, x, z, reach):
    """The areas with ground within reach of (x, z)."""
    k = int(np.ceil(reach / ground.SQ))
    i, j = int(z // ground.SQ), int(x // ground.SQ)
    i0, j0 = max(0, i - k), max(0, j - k)
    w = a[i0:i + k + 1, j0:j + k + 1]
    dz, dx = np.mgrid[i0:i0 + w.shape[0], j0:j0 + w.shape[1]]
    return set(np.unique(w[np.hypot((dz + .5) * ground.SQ - z, (dx + .5) * ground.SQ - x) <= reach]).tolist()) - {0}


def one(a):
    p, last = a[0], a[1] * 1800
    g, n = ex.Game(p), Counter()
    gr, names = ground.of(g.meta["map"] or Path(p).stem.split("_")[2]), g.meta["names"]
    if gr is None:
        return Counter({"no map": 1})
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    sides = set(g.players())
    n["sides"] += len(sides)
    for q in g.orders[(g.orders[:, 4] < 0) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] <= last)]:
        uid, f = int(q[2]), int(q[0])
        d, what = int(q[3]), int(-q[4])
        lim = ground.limits(names.get(str(d), ""))
        if int(q[1]) not in sides or lim is None or c("speed")[d] <= 0:
            continue
        s = g.snapshot(f)
        me = s[s[:, 1] == uid]
        if not len(me):
            continue
        kind = "commander" if c("commander")[d] else "bots" if lim[0] > 0.3 else "vehicles"
        ar = gr.areas(lim)
        here, there = near(ar, me[0, 4], me[0, 5], 40), near(ar, q[8], q[10], c("build_range")[d] + 16)
        mex = " extractors" if c("metal_extract")[what] > 0 else ""
        n[kind, "all"] += 1
        bad = not (here & there)
        n[kind, "bad"] += bad
        if mex:
            n[kind, "mex"] += 1
            n[kind, "mexbad"] += bad
    return n


if __name__ == "__main__":
    m = float(sys.argv[1])
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[2:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n = sum(pool.map(one, [(f, m) for f in files]), Counter())
            print("%-15s %3d sides" % (name, n["sides"]), " | ".join("%s: %.1f%% of %d orders out of reach, extractors %.1f%% of %d" % (
                k, 100 * n[k, "bad"] / max(n[k, "all"], 1), n[k, "all"], 100 * n[k, "mexbad"] / max(n[k, "mex"], 1), n[k, "mex"]) for k in ("vehicles", "bots", "commander") if n[k, "all"]), flush=True)
