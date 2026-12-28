#!/usr/bin/env python3
"""Do sides wall in their own factories? (12-23)   python tools/exits.py <minutes> <name>=<views.txt or folder glob> ...

A factory that makes what walks or drives, by minute N. Shut: an own building stands across the lane straight out of its front (as wide
as the lane's middle 48 elmos, from its edge to 96 on). Which came second, the building or the factory. Stuck: something it made is still within
its walls + 24 elmos a minute after it was finished."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, last = a[0], a[1] * 1800
    g, n = ex.Game(p), Counter()
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    still, fx, fz = c("speed") <= 0, c("foot_x") * 4, c("foot_z") * 4
    for t in g.players():
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 0] <= last)]
        first = u[np.unique(u[:, 1], return_index=True)[1]]
        b = first[still[first[:, 2].astype(int)]]
        mob = first[~still[first[:, 2].astype(int)]]
        n["sides"] += 1
        any_stuck = False
        for l in b[g.goes_out[b[:, 2].astype(int)]]:
            d, (dx, dz) = int(l[2]), ex.FACE_DIR[int(l[22]) % 4]
            deep = fz[d]          # its half depth along the way out
            o = b[b[:, 1] != l[1]]
            w, h = fx[o[:, 2].astype(int)].copy(), fz[o[:, 2].astype(int)].copy()
            turn = o[:, 22].astype(int) % 2 == 1
            w[turn], h[turn] = h[turn], w[turn]
            rx, rz = o[:, 4] - l[4], o[:, 5] - l[5]
            along, side = rx * dx + rz * dz, np.abs(rx * dz + rz * dx)
            la, ls = (w, h) if dx else (h, w)
            shut = (along + la > deep) & (along - la < deep + 96) & (side - ls < 24)
            n["labs"] += 1
            if shut.any():
                n["shut"] += 1
                n["building second"] += (o[shut, 0] > l[0]).any()
            stuck = False
            for m in mob[(np.abs(mob[:, 4] - l[4]) < 40) & (np.abs(mob[:, 5] - l[5]) < 40)]:
                r = u[u[:, 1] == m[1]]
                done = r[r[:, 9] >= 1]
                q = done[done[:, 0] >= done[0, 0] + 1800] if len(done) else done
                stuck |= bool(len(q)) and max(abs(q[0, 4] - l[4]), abs(q[0, 5] - l[5])) < deep + 24
            n["stuck"] += stuck
            n["shut and stuck"] += stuck and bool(shut.any())
            any_stuck |= stuck
        n["sides stuck"] += any_stuck
    return n


if __name__ == "__main__":
    minutes = float(sys.argv[1])
    with ProcessPoolExecutor(3) as pool:
        for a in sys.argv[2:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n = sum(pool.map(one, [(f, minutes) for f in files]), Counter())
            k = max(n["labs"], 1)
            print("%-15s %3d sides, %3d factories: front shut %.0f%% (the building came second in %.0f%% of them); something stuck in it %.0f%% (of the shut ones %.0f%%, of the open ones %.0f%%); sides with one stuck %.0f%%" % (
                name, n["sides"], n["labs"], 100 * n["shut"] / k, 100 * n["building second"] / max(n["shut"], 1), 100 * n["stuck"] / k,
                100 * n["shut and stuck"] / max(n["shut"], 1), 100 * (n["stuck"] - n["shut and stuck"]) / max(k - n["shut"], 1), 100 * n["sides stuck"] / n["sides"]), flush=True)
