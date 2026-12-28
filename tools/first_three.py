#!/usr/bin/env python3
"""Who is not building in the first three minutes? By 30 s, per side: metal spent; the commander's time building (in reach of
what he builds), walking to a build, on another order, with none; build power standing in labs, and the labs' time making a
unit. 12-23.

    python tools/first_three.py <list of view names>:<n> | <view.npz> ...        means over the sides
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
STEP, N = 900, 6
NAMES = ["metal spent", "com builds %", "com walks to build %", "com other order %", "com none %", "side has a lab %", "lab making %", "cons", "cons build %", "cons walk %"]


def one(p):
    g = ex.Game(p)
    raw, out = g.raw, []
    com, fac = raw[:, I("commander")] > 0, raw[:, I("factory")] > 0
    con = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0) & ~com
    foot = np.maximum(raw[:, I("foot_x")], raw[:, I("foot_z")]) * 4.0
    for t in g.players():
        e = g.econ[g.econ[:, 1] == t]
        U = g.units[(g.units[:, 3] == t) & (g.units[:, 0] < STEP * N)]
        d = U[:, 2].astype(int)
        cmd = U[:, 11]
        far = np.hypot(U[:, 12] - U[:, 4], U[:, 13] - U[:, 5])
        what = np.where(cmd < -1, -cmd, 0).astype(int)
        near = far <= raw[d, I("build_range")] + foot[np.minimum(what, len(raw) - 1)] + 24
        builds = (cmd < -1) & near | np.isin(cmd, (40, 25)) & (far < 400)
        rows = []
        for k in range(N):
            lo, hi = k * STEP, (k + 1) * STEP
            w = (U[:, 0] >= lo) & (U[:, 0] < hi) & (U[:, 9] >= 1)
            x = e[(e[:, 0] >= lo) & (e[:, 0] < hi)]
            c, n = w & com[d], w & con[d]
            half = (U[:, 0] >= lo) & (U[:, 0] < hi) & (U[:, 9] < 1) & (raw[d, I("speed")] > 0)
            lab = np.unique(U[w & fac[d], 1])
            r = [x[:, 6].mean() * STEP / ex.FPS if len(x) else np.nan]
            r += [100 * m[c].mean() if c.any() else np.nan for m in (builds, (cmd < -1) & ~near, (cmd >= 0) & ~builds, cmd == -1)]
            r += [100.0 * bool(len(lab)), 100 * len(np.unique(U[half, 0] // 30)) / (STEP / 30) if len(lab) else np.nan]
            r += [len(np.unique(U[n, 1])), *(100 * m[n].mean() if n.any() else np.nan for m in (builds, (cmd < -1) & ~near))]
            rows.append(r)
        out.append(rows)
    return out


if __name__ == "__main__":
    a = sys.argv[1:]
    paths = a
    if ".txt:" in a[0]:
        f, n = a[0].rsplit(":", 1)
        paths = [str(ex.VIEWS / x.strip()) for x in open(f) if x.strip()][:int(n)]
    with ProcessPoolExecutor(4) as p:
        R = np.array([s for x in p.map(one, paths) for s in x], float)
    print(len(R), "sides;  seconds " + "".join("%8d" % ((k + 1) * STEP // 30) for k in range(N)))
    for i, n in enumerate(NAMES):
        print("  %-22s" % n + "".join("%8.1f" % np.nanmean(R[:, k, i]) for k in range(N)))
