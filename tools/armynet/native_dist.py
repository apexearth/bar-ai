#!/usr/bin/env python3
"""Do two sets of runs on the same captured states (native helper vs serve, different seeds) play from the same
distribution? Each run is one sample, since a run's orders are not independent (a click moves a whole force, and every
decision feeds the next one's inputs). Per run: orders, attack/fight share, forward position of targets, target spread;
and the distance between the two sets' pooled 8x8 target maps, against the same distance with the run labels shuffled.

    python tools/armynet/native_dist.py <run dir> ... -- <run dir> ...
"""
import itertools
import sys
from pathlib import Path

import numpy as np


def run_stats(d, mapx, mapz):
    orders, special, xs, zs = 0, 0, [], []
    cells = np.zeros(64)
    for f in sorted(Path(d).glob("orders-*.txt")):
        for ln in f.read_text().splitlines():
            p = ln.split(",")
            if len(p) < 2 or ln[0] in "OE":
                continue
            orders += 1
            special += p[1] != "10"
            if len(p) == 4:
                x, z = float(p[2]) / mapx, float(p[3]) / mapz
                xs.append(x)
                zs.append(z)
                cells[min(max(int(z * 8), 0), 7) * 8 + min(max(int(x * 8), 0), 7)] += 1
    return {"orders": orders, "not move": special / max(orders, 1), "x mean": float(np.mean(xs)),
            "z mean": float(np.mean(zs)), "spread": float(np.std(xs) + np.std(zs))}, cells


def tv(c, idx_a, idx_b):
    a, b = c[idx_a].sum(0), c[idx_b].sum(0)
    return 0.5 * np.abs(a / a.sum() - b / b.sum()).sum()


def splits(n, na, cap=20000):
    """Every A-labelling of n runs when there are few, else cap random ones (Monte Carlo permutation)."""
    from math import comb
    if comb(n, na) <= cap:
        return [list(c) for c in itertools.combinations(range(n), na)]
    rng = np.random.default_rng(0)
    return [sorted(rng.permutation(n)[:na].tolist()) for _ in range(cap)]


def main(a):
    cut = a.index("--")
    A, B = a[:cut], a[cut + 1:]
    v = [ln.split() for ln in (Path(A[0]) / "work" / "armynet_static.txt").read_text().splitlines() if ln.startswith("V ")][0]
    mapx, mapz = int(v[2]), int(v[3])
    rs = [run_stats(d, mapx, mapz) for d in A + B]
    stats = [r[0] for r in rs]
    cells = np.array([r[1] for r in rs])
    na = len(A)
    labels = splits(len(A) + len(B), na)
    for k in stats[0]:
        va, vb = np.array([s[k] for s in stats[:na]]), np.array([s[k] for s in stats[na:]])
        obs = abs(va.mean() - vb.mean())
        allv = np.concatenate([va, vb])
        perms = [abs(allv[list(c)].mean() - np.delete(allv, list(c)).mean())
                 for c in labels]
        p = float(np.mean([x >= obs - 1e-12 for x in perms]))
        print("%-9s A %8.3f +- %6.3f  B %8.3f +- %6.3f  permutation p %.3f" % (
            k, va.mean(), va.std(ddof=1), vb.mean(), vb.std(ddof=1), p))
    idx = np.arange(len(stats))
    obs = tv(cells, idx[:na], idx[na:])
    perms = [tv(cells, np.array(c), np.setdiff1d(idx, c)) for c in labels]
    print("target map distance A vs B %.3f; label-shuffled median %.3f, permutation p %.3f" % (
        obs, float(np.median(perms)), float(np.mean([x >= obs - 1e-12 for x in perms]))))


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
