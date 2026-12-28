#!/usr/bin/env python3
"""Do buildings end up in grids? Of the energy, nano turret, converter and gun buildings placed by minute N: the share that
stands in a filled 2 x 2 (or larger) block of its own kind, in a straight row of three or more, or neither; and the drags
players gave, row or rectangle.

    python tools/grids.py <minutes> <name>=<views.txt or folder glob> ...
"""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

NEAR = 200      # elmos between two neighbours, middle to middle


def shape(p):
    """Per place [x, z] of one kind: 2 in a filled block, 1 in a row of three, 0 neither."""
    s = {(int(x), int(z)) for x, z in p}
    out = np.zeros(len(p), int)
    steps = range(16, NEAR + 1, 8)
    for i, (x, z) in enumerate(p.astype(int)):
        near = lambda dx, dz: next((k for k in steps if (x + k * dx, z + k * dz) in s), None)      # noqa: E731
        n = {d: near(*d) for d in ((1, 0), (-1, 0), (0, 1), (0, -1))}
        for a in (1, -1):
            for b in (1, -1):
                if n[a, 0] and n[0, b] and (x + a * n[a, 0], z + b * n[0, b]) in s:
                    out[i] = 2
        if not out[i]:
            for dx, dz in ((1, 0), (0, 1)):
                a, b = n[dx, dz], n[-dx, -dz]
                if (a and b) or (a and (x + 2 * a * dx, z + 2 * a * dz) in s) or (b and (x - 2 * b * dx, z - 2 * b * dz) in s):
                    out[i] = 1
    return out


def one(a):
    path, minutes = a
    g = ex.Game(path)
    u, v = g.units, lambda n: g.raw[:, ex.STAT_NAMES.index(n)]
    still = (v("speed") <= 0) & (v("metal_extract") <= 0) & (v("factory") <= 0)
    sort = np.select([still & (v("buildpower") > 0), still & (v("convert_e") > 0),
                      still & ((v("energy_make") > 0) | (v("wind") > 0) | (v("tidal") > 0) | (v("energy_upkeep") < 0)),
                      still & (v("ground_dps") > 0)], range(1, 5), 0)
    u = u[(u[:, 0] <= minutes * 1800) & (sort[u[:, 2].astype(int)] > 0)]
    n = Counter()
    sides = 0
    for t in g.players():
        r = u[u[:, 3] == t]
        r = r[np.unique(r[:, 1], return_index=True)[1]]
        sides += 1
        for d in np.unique(r[:, 2]):
            p = np.unique(np.round(r[r[:, 2] == d][:, 4:6]), axis=0)
            for k, c in Counter(shape(p).tolist()).items():
                n[int(sort[int(d)]), k] += c
    return sides, n


if __name__ == "__main__":
    minutes = float(sys.argv[1])
    with ProcessPoolExecutor(3) as pool:
        for a in sys.argv[2:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            tot, sides = Counter(), 0
            for s, n in pool.map(one, [(f, minutes) for f in files]):
                sides += s
                tot += n
            print("%s: %d games, %d sides" % (name, len(files), sides), flush=True)
            for k, w in enumerate(("nano turrets", "converters", "energy", "guns"), 1):
                m = sum(tot[k, j] for j in range(3))
                if m:
                    print("   %-13s %5.1f a side   in a grid %3.0f%%   in a row %3.0f%%   neither %3.0f%%" % (
                        w, m / sides, *(100 * tot[k, j] / m for j in (2, 1, 0))), flush=True)
