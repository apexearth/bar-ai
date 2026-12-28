#!/usr/bin/env python3
"""How far apart are the builds lined up for one builder? (12-23: ours walk twice as much of the time as players')

    python tools/queue_steps.py players [n] | <label> <view.npz> ...

For each build order with shift to a commander / constructor: the distance from where its queue ended before (its last place, or where it stands
if empty), and how that compares with the nearest other place still in the queue. And for builds without shift: the distance from where it stands."""
import sys
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
SP = ((0, 3), (3, 6), (6, 10))


def one(v):
    g = ex.Game(v)
    raw = g.raw
    com, mex = raw[:, I("commander")] > 0, raw[:, I("metal_extract")] > 0
    bld = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0)
    out = []
    for t in g.players():
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < 18000) & (g.orders[:, 4] < 0) & (g.orders[:, 16] >= 3)]
        o = o[bld[o[:, 3].astype(int)]]
        last = {}
        for r in o:
            f, uid, d = int(r[0]), int(r[2]), int(r[3])
            u = g.units[(g.units[:, 1] == uid) & (g.units[:, 0] <= f) & (g.units[:, 0] > f - 330)]
            if not len(u):
                continue
            here = u[-1, 4:6]
            j = g.queue_at(uid, f)
            items = g.qitems[int(g.queues[j, 3]):int(g.queues[j, 3]) + int(g.queues[j, 4])] if j is not None else np.zeros((0, 4))
            pl = items[(items[:, 0] < 0) & (items[:, 1] != 0)][:, 1:3] if len(items) else np.zeros((0, 2))
            shift = int(r[5]) & 1
            if uid in last and last[uid][0] >= f - 45:          # the queue row may lag orders given a moment ago
                end = last[uid][1]
            else:
                end = pl[-1] if len(pl) else here
            p = np.array([r[8], r[10]])
            step = float(np.hypot(*(p - (end if shift else here))))
            out.append((f / 1800, bool(com[d]), "shift" if shift else "now", step, bool(mex[int(-r[4])]), len(pl)))
            last[uid] = (f, p)
    return len(g.players()), out


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        print(__doc__)
        raise SystemExit
    if sys.argv[1] == "players":
        names = [ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if ln.strip()]
        k = int(sys.argv[2]) if len(sys.argv) > 2 else 24
        V = [str(ex.VIEWS / x) for x in names[::max(1, len(names) // k)][:k]]
    else:
        V = sys.argv[2:]
    with ProcessPoolExecutor(4) as p:
        R = list(p.map(one, V))
    n = sum(r[0] for r in R)
    T = [y for r in R for y in r[1]]
    print("== %s, %d sides: distance of a build from the end of the queue (shift) or from the builder (now)" % (sys.argv[1], n))
    for a, b in SP:
        for c in (True, False):
            for how in ("shift", "now"):
                for m in (True, False):
                    q = np.array([y[3] for y in T if a <= y[0] < b and y[1] == c and y[2] == how and y[4] == m])
                    if len(q) >= 8:
                        print("%2d-%-2d %-3s %-5s %-9s %5.1f a side | half within %4.0f, 75%% %4.0f, 90%% %4.0f | over 1500: %2.0f%%" % (
                            a, b, "com" if c else "con", how, "extractor" if m else "other", len(q) / n, *np.percentile(q, (50, 75, 90)), 100 * (q > 1500).mean()))
