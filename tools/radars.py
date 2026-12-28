#!/usr/bin/env python3
"""Radar towers (12-23): python tools/radars.py <name>=<views.txt or folder glob> ...

A radar: a finished building whose radar reaches further than its sight and 1,000 elmos. Per side at 5, 10, 15, 20 minutes: how many stand, how many it ordered
so far, what share of the map and of the middle third (between the two starts) they cover (hills ignored), minute of the first one;
and jammers or radar on mobile units left out. BARb's side left out."""
import glob
import sys
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, ours = a
    g, out = ex.Game(p), []
    c = lambda n: g.raw[:, ex.STAT_NAMES.index(n)]      # noqa: E731
    rad = (c("speed") <= 0) & (c("radar") > np.maximum(c("sight"), 1000)) & (c("factory") <= 0) & (c("ground_dps") <= 0)
    T = g.players()
    if len(T) != 2:
        return out
    gz, gx = np.mgrid[64:g.size[1]:128, 64:g.size[0]:128]
    for t in T:
        if ours and "BARb" in str(g.teams[t]):
            continue
        s, e = np.array(g.start[t], float), np.array(g.start[T[1 - T.index(t)]], float)
        way = ((gx - s[0]) * (e - s)[0] + (gz - s[1]) * (e - s)[1]) / ((e - s) ** 2).sum()
        mid = (way > 1 / 3) & (way < 2 / 3)
        u = g.units[(g.units[:, 3] == t) & rad[g.units[:, 2].astype(int)] & (g.units[:, 9] >= 1)]
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] < 0)]
        o = o[rad[np.clip(-o[:, 4], 0, None).astype(int)]]
        first = u[0, 0] / 1800 if len(u) else 99
        for m in (5, 10, 15, 20):
            if g.ufr.max() < m * 1800:
                break
            q = g.snapshot(m * 1800)
            q = q[(q[:, 3] == t) & rad[q[:, 2].astype(int)] & (q[:, 9] >= 1)]
            cov = np.zeros(gx.shape, bool)
            for r in q:
                cov |= np.hypot(gx - r[4], gz - r[5]) < c("radar")[int(r[2])]
            out.append((m, len(q), (o[:, 0] <= m * 1800).sum(), cov.mean(), cov[mid].mean(), first))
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
            for m in sorted(D):
                A = np.array(D[m], float)
                print("%-15s min %2d (%2d sides): %.1f standing, %.1f ordered, none in %2.0f%%; cover %2.0f%% of the map, %2.0f%% of the middle; first at minute %.1f (middle one)" % (
                    name, m, len(A), A[:, 1].mean(), A[:, 2].mean(), 100 * (A[:, 1] == 0).mean(), 100 * A[:, 3].mean(), 100 * A[:, 4].mean(), np.median(A[:, 5])), flush=True)
