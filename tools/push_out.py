#!/usr/bin/env python3
"""How much of the ground army goes past the middle, by how much army there is and how it compares with the enemy's. Ours against players, 1v1s, minutes 6-30, a look every 30 s. (12-25)

    python tools/push_out.py [--players 200] [--ours 300]

Also: of a unit's orders to a place, how often the next one within 20 s goes the other way (toward home after away, or the reverse, 200 or more each)."""
import glob
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402

I = ex.STAT_NAMES.index


def one(a):
    p, ours = a
    try:
        g = ex.Game(p)
    except (KeyError, ValueError, IndexError):
        return [], []
    T = [int(t) for t in g.start]
    if len(T) != 2:
        return [], []
    R, skip, looks, turns = g.raw, barb(p) if ours else set(), [], []
    m = R[:, 0]
    army = (R[:, I("speed")] > 0) & (R[:, I("ground_dps")] > 0) & (R[:, I("fly")] <= 0) & (R[:, I("buildpower")] <= 0) & (R[:, I("commander")] <= 0)
    stop = min([int(g.ufr.max())] + [int(x) for x in g.gave_up.values()])
    for t in T:
        if t in skip:
            continue
        foe = T[1 - T.index(t)]
        A, B = np.array(g.start[t][:2], float), np.array(g.start[foe][:2], float)
        L = np.hypot(*(B - A))
        ax = (B - A) / L
        for f in range(6 * 1800, min(stop, 30 * 1800), 900):
            s = g.snapshot(f)
            s = s[(s[:, 9] >= 1)]
            s = s[army[s[:, 2].astype(int)]]
            w = s[s[:, 3] == t]
            v = m[w[:, 2].astype(int)]
            his = m[s[s[:, 3] == foe, 2].astype(int)].sum()
            looks.append((f / 1800, v.sum(), his, v[(w[:, 4:6] - A) @ ax > .55 * L].sum()))
        o = g.orders[(g.orders[:, 1] == t) & np.isin(g.orders[:, 4], (10, 16)) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] > 6 * 1800) & (g.orders[:, 0] < 30 * 1800)]
        o = o[army[o[:, 3].astype(int)]]
        o = o[np.lexsort((o[:, 0], o[:, 2]))]
        way = (o[:, [8, 10]] - o[:, 6:8]) @ ax
        same = (o[1:, 2] == o[:-1, 2]) & (o[1:, 0] - o[:-1, 0] > 15) & (o[1:, 0] - o[:-1, 0] <= 600) & (np.abs(way[1:]) > 200) & (np.abs(way[:-1]) > 200)
        turns.append((same.sum(), (same & (np.sign(way[1:]) != np.sign(way[:-1]))).sum()))
    return looks, turns


if __name__ == "__main__":
    a = sys.argv
    opt = lambda n, d: int(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    P = sorted(glob.glob("G:/bar-ai-archive/views-full/*Isidis*.npz"))
    random.Random(3).shuffle(P)
    O = sorted(glob.glob("G:/bar-ai-archive/native-smoke/202612*/view*/*.npz"), reverse=True)[:opt("--ours", 300)]
    O = [p for p in O if barb(p)]
    for n, jobs in (("players", [(p, False) for p in P[:opt("--players", 200)]]), ("ours against BARb", [(p, True) for p in O])):
        with ProcessPoolExecutor(6) as e:
            res = list(e.map(one, jobs, chunksize=2))
        K = np.array([(i, *x) for i, r in enumerate(res) for x in r[0]], float)
        t = np.array([x for r in res for x in r[1]], float).sum(0)
        print("%s: %d games; of a unit's next order within 20 s, the other way %.0f%% (%d)" % (n, len(jobs), 100 * t[1] / t[0], t[0]))
        for lo, hi in ((0, 1500), (1500, 3000), (3000, 6000), (6000, 1e9)):
            for w, k in (("less than his", K[:, 2] < K[:, 3]), ("1-2 times his", (K[:, 2] >= K[:, 3]) & (K[:, 2] < 2 * K[:, 3])), ("over twice his", K[:, 2] >= 2 * K[:, 3])):
                q = K[k & (K[:, 2] >= lo) & (K[:, 2] < hi) & (K[:, 2] > 0)]
                if len(q) >= 10:
                    print("   army %5d-%-6s %-15s %5d looks of %3d games | past the middle %2.0f%% of it | 1,500 or more there %2.0f%% of the time" % (lo, "" if hi > 1e8 else int(hi), w, len(q), len(set(q[:, 0])), 100 * q[:, 4].sum() / q[:, 2].sum(), 100 * (q[:, 4] >= 1500).mean()))
