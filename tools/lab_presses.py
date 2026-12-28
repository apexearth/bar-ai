#!/usr/bin/env python3
"""How labs are ordered: units a press, repeat, and what is queued (12-23, after 232 of one unit on repeat in a game of ours).

    python tools/lab_presses.py <list of paths or view names>:<n> ...

Presses: lab build orders by their count (x1, shift x5, ctrl x20, both x100; alt = in front, right click = remove), to minute 14, and the most a side pressed. Repeat (order 115): labs that got it on.
Queue: length at every press and each minute, for labs with repeat on and off; share of the queue that is its commonest unit."""
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index


def one(p):
    g = ex.Game(p)
    fac = g.raw[:, I("factory")] > 0
    o = g.orders[(g.orders[:, 0] < 25200) & fac[g.orders[:, 3].astype(int)]]
    b, rep = o[(o[:, 4] < 0)], o[o[:, 4] == 115]
    on = {}
    for r in rep:
        on.setdefault(int(r[2]), []).append((r[0], r[8]))
    is_on = lambda u, f: next((v for a, v in on.get(u, [])[::-1] if a < f), 0) > 0       # noqa: E731
    press = Counter()
    big = []
    for r in b:
        m = int(r[5])
        n = (5 if m & 1 else 1) * (20 if m & 2 else 1)
        press["remove" if m & 16 else "front" if m & 4 else n, is_on(int(r[2]), r[0])] += 1
        if n >= 100 and not m & 20:
            big.append((round(r[0] / 1800, 1), int(r[1]), g.raw[int(-r[4]), 0]))
    q = []
    for f in range(3600, min(int(g.ufr.max()), 25200), 1800):
        s = g.snapshot(f)
        for r in s[fac[s[:, 2].astype(int)] & (s[:, 9] >= 1)]:
            i = g.queue_at(int(r[1]), f)
            if i is None or g.queues[i, 2] <= 0:
                continue
            it = g.qitems[int(g.queues[i, 3]):int(g.queues[i, 3] + g.queues[i, 4])]
            _, c = np.unique(it[:, 0], return_counts=True)
            q.append((is_on(int(r[1]), f), g.queues[i, 2], c.max() / max(len(it), 1)))
    labs = set(o[:, 2].astype(int))
    c = lambda n: g.raw[:, I(n)]      # noqa: E731
    army, mix = (c("speed") > 0) & (c("buildpower") <= 0) & ((c("ground_dps") > 0) | (c("aa_dps") > 0)), []
    if int(g.ufr.max()) >= 14400:       # army units finished by minute 8: how many types, the commonest one's share
        u = g.units[(g.units[:, 0] <= 14400) & (g.units[:, 9] >= 1) & army[g.units[:, 2].astype(int)]]
        _, k = np.unique(u[:, 1], return_index=True)
        for t in g.players():
            _, n = np.unique(u[k][u[k][:, 3] == t][:, 2], return_counts=True)
            if n.sum() >= 5:
                mix.append((n.sum(), len(n), n.max() / n.sum()))
    return press, big, q, len(labs), sum(any(v > 0 for _, v in on.get(u, [])) for u in labs), mix


if __name__ == "__main__":
    for a in sys.argv[1:]:
        f, k = a.rsplit(":", 1)
        L = [x.strip() for x in open(f) if x.strip()][:int(k)]
        with ProcessPoolExecutor(4) as p:
            R = list(p.map(one, [x if "/" in x or "\\" in x else str(ex.VIEWS / x) for x in L]))
        c = sum((x[0] for x in R), Counter())
        n, big = sum(c.values()), [b for x in R for b in x[1]]
        print("%s, %d games, %d lab presses; labs %d, put on repeat %d" % (Path(f).stem, len(L), n, sum(x[3] for x in R), sum(x[4] for x in R)))
        for rep in (False, True):
            t = sum(v for (_, r), v in c.items() if r == rep)
            print("  repeat %-3s %5d presses: %s" % ("on" if rep else "off", t, ", ".join("%s %.1f%%" % (w if isinstance(w, str) else "x%d" % w, 100 * c[w, rep] / max(t, 1)) for w in (1, 5, 20, 100, "front", "remove"))))
            q = np.array([r[1:] for x in R for r in x[2] if r[0] == rep])
            if len(q):
                print("      queue length, 50 / 90 / 99%%: %s, most %d; commonest unit's share of it %.0f%%" % (np.percentile(q[:, 0], (50, 90, 99)).round(), q[:, 0].max(), 100 * np.median(q[:, 1])))
        m = np.array([r for x in R for r in x[5]])
        if len(m):
            print("  army made by minute 8 (%d sides): units %d, types %d, the commonest one's share %.0f%% (medians); over 80%% one type in %.0f%% of sides" % (len(m), *np.median(m[:, :2], 0), 100 * np.median(m[:, 2]), 100 * (m[:, 2] > 0.8).mean()))
        print("  x100 presses:", len(big), "in", sum(bool(x[1]) for x in R), "games", big[:6])
