#!/usr/bin/env python3
"""How full labs' queues get and whether they are cleaned up (12-23): python tools/lab_queues.py <name>=<views.txt or folder glob> ...

Per lab, once a minute: units queued, kinds of them, minutes to make them all at its own build power (metal and energy allowing), repeat on. Per
side and minute: units added, units taken out (right click; stop production), and what share of a lab's looks with 20 or more queued has a
clean-up (5 or more taken out, or stop) in the next 2 minutes. BARb's side left out (its labs hold no queue of a player's kind)."""
import glob
import sys
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SPANS = ((2, 5), (5, 10), (10, 15), (15, 20))


def size(m):
    m = int(m)
    return (5 if m & 1 else 1) * (20 if m & 2 else 1)


def one(a):
    p, ours = a
    g, out = ex.Game(p), []
    c = lambda n: g.raw[:, ex.STAT_NAMES.index(n)]      # noqa: E731
    fac = c("factory") > 0
    for t in g.players():
        if ours and "BARb" in str(g.teams[t]):
            continue
        o = g.orders[(g.orders[:, 1] == t) & fac[g.orders[:, 3].astype(int)]]
        rep = g.repeats
        u = g.units[(g.units[:, 3] == t) & fac[g.units[:, 2].astype(int)] & (g.units[:, 9] >= 1)]
        for i, (lo, hi) in enumerate(SPANS):
            if g.ufr.max() < hi * 1800:
                break
            q = o[(o[:, 0] >= lo * 1800) & (o[:, 0] < hi * 1800) & (o[:, 4] < 0)]
            gone = (q[:, 5].astype(int) & 16) > 0
            added, taken = sum(map(size, q[~gone, 5])), sum(map(size, q[gone, 5]))
            stops = len(np.unique(o[(o[:, 0] >= lo * 1800) & (o[:, 0] < hi * 1800) & (o[:, 4] == ex.STOP_LAB), 0]))
            looks = []
            for m in range(lo, hi):
                f = m * 1800
                now = u[(u[:, 0] <= f) & (u[:, 0] > f - 330)]
                for uid in np.unique(now[:, 1]):
                    d = int(now[now[:, 1] == uid][0, 2])
                    k = g.queue_at(int(uid), f)
                    its = [(int(-g.qitems[w][0]), n) for w, n in g.queue_runs(k) if g.qitems[w][0] < 0] if k is not None else []
                    n = int(g.queues[k, 2]) if k is not None else 0      # its true length: the items listed stop at 40
                    long = sum(float(c("buildtime")[d2]) * k2 for d2, k2 in its) / max(float(c("buildpower")[d]), 1) / 60
                    r = o[(o[:, 2] == uid) & (o[:, 0] >= f) & (o[:, 0] < f + 3600)]
                    out_ = sum(map(size, r[(r[:, 4] < 0) & ((r[:, 5].astype(int) & 16) > 0), 5]))
                    more = sum(map(size, r[(r[:, 4] < 0) & ((r[:, 5].astype(int) & 16) == 0) & (r[:, 0] < f + 1800), 5]))
                    looks.append((n, len({x[0] for x in its}), long, out_ >= 5 or (r[:, 4] == ex.STOP_LAB).any(), more))
            out.append((i, added / (hi - lo), taken / (hi - lo), stops / (hi - lo), looks))
    return out


if __name__ == "__main__":
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[1:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            D = defaultdict(list)
            for r in pool.map(one, [(f, not src.endswith(".txt")) for f in files]):
                for x in r:
                    D[x[0]].append(x)
            print(name)
            for i in sorted(D):
                L = np.array([y for x in D[i] for y in x[4]] or [(0, 0, 0, 0, 0)], float)
                full = L[:, 0] >= 20
                print("  %2d-%2d min (%d sides): queued a lab %3.0f (middle), %3.0f (fullest tenth), %.1f kinds, %4.1f min to make | a minute: +%.1f, -%.1f, stopped %.2f | 20 or more queued in %.0f%%, cleaned up within 2 min in %.0f%% of those, added to in the next minute in %.0f%% (+%.0f each)" % (
                    *SPANS[i], len(D[i]), np.median(L[:, 0]), np.percentile(L[:, 0], 90), L[:, 1].mean(), np.median(L[:, 2]), *(np.mean([x[k] for x in D[i]]) for k in (1, 2, 3)),
                    100 * full.mean(), 100 * L[full, 3].mean() if full.any() else 0,
                    100 * (L[full, 4] > 0).mean() if full.any() else 0, L[full & (L[:, 4] > 0), 4].mean() if (full & (L[:, 4] > 0)).any() else 0), flush=True)
