#!/usr/bin/env python3
"""Where each side's metal went by a minute: in = bank at the start + made; out = bank left, standing, half built, lost to
the enemy, and gone otherwise (scrapped half built, reclaimed, died with nobody's shot). 12-23.

    python tools/metal_ledger.py <minute> <list of view names>:<n> | <view.npz> ...        medians over the sides
"""
import sys
from concurrent.futures import ProcessPoolExecutor
from functools import partial
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

NAMES = ["in", "bank", "standing", "half built", "lost to enemy", "gone half built", "gone finished", "not explained",
         "bank full %", "bank empty %", "energy empty %"]


def one(minute, p):
    g = ex.Game(p)
    f, out = minute * 1800, []
    cost = g.raw[:, ex.STAT_NAMES.index("metal")].astype(np.float64)
    com = g.raw[:, ex.STAT_NAMES.index("commander")] > 0
    for t in g.players():
        e = g.econ[(g.econ[:, 1] == t) & (g.econ[:, 0] <= f)]
        if len(e) < 2 or g.ufr.max() < f:
            continue
        s = g.snapshot(f)
        s = s[(s[:, 3] == t) & ~com[s[:, 2].astype(int)]]
        v = cost[s[:, 2].astype(int)]
        done = s[:, 9] >= 1
        made = float(np.sum(np.diff(e[:, 0]) / ex.FPS * e[1:, 5]))
        gone = [0.0, 0.0, 0.0]
        for r in g.dead[(g.dead[:, 0] <= f) & (g.dead[:, 3] == t)]:
            d = int(r[2])
            if com[d]:
                continue
            h = g.units[(g.units[:, 1] == r[1]) & (g.units[:, 0] <= r[0])]
            b = float(h[-1, 9]) if len(h) else 0.0
            shot = r[6] >= 0 and g.ally_of(int(r[6])) != g.ally_of(t)
            gone[0 if shot else 2 if b >= 1 else 1] += cost[d] * min(b, 1.0)
        all_in = float(e[0, 2]) + made
        got = [float(e[-1, 2]), float(v[done].sum()), float((v * s[:, 9])[~done].sum()), *gone]
        out.append([all_in, *got, all_in - sum(got), 100 * (e[:, 2] >= .95 * e[:, 3]).mean(), 100 * (e[:, 2] < 5).mean(), 100 * (e[:, 7] < 5).mean()])
    return out


if __name__ == "__main__":
    a = sys.argv[1:]
    paths = a[1:]
    if ".txt:" in a[1]:
        f, n = a[1].rsplit(":", 1)
        paths = [str(ex.VIEWS / x.strip()) for x in open(f) if x.strip()][:int(n)]
    with ProcessPoolExecutor(4) as p:
        R = np.array([r for x in p.map(partial(one, int(a[0])), paths) for r in x])
    print("minute %s, %d sides:" % (a[0], len(R)), "  ".join("%s %.0f" % (n, m) for n, m in zip(NAMES, np.median(R, 0))))
    print("   means:", "  ".join("%s %.0f" % (n, m) for n, m in zip(NAMES, R.mean(0))))
