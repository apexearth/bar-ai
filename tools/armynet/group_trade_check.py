#!/usr/bin/env python3
"""data.Game.group_trade (the group reader's outcome label) against the dataset builder's own per-order trade
(replay_dataset 'own': damage dealt minus taken by the order's units, in metal) for the same units and window.

    python tools/armynet/group_trade_check.py <game .npz> [--n 300] [--h 60]
"""
import sys

import numpy as np

from data import Game

HORIZONS = (5, 15, 60, 180, 600)   # replay_dataset.HORIZONS


def main(a):
    path = a[0]
    n = int(a[a.index("--n") + 1]) if "--n" in a else 300
    h = int(a[a.index("--h") + 1]) if "--h" in a else 60
    g = Game(path, neg_share=0.0)
    dec, out = g.decisions, g.outcome
    j = HORIZONS.index(h)
    seen, rows = set(), []
    for i in range(len(dec)):
        key = (int(dec[i, 0]), int(dec[i, 7]))
        if key in seen or not np.isfinite(out[i, j, 0]):
            continue
        seen.add(key)
        mem = dec[(dec[:, 0] == dec[i, 0]) & (dec[:, 7] == dec[i, 7]), 3]
        r = g.group_trade(mem, int(dec[i, 0]), h)
        if r is None:
            continue
        rows.append((float(out[i, j, 0]), r[0] - r[1], len(mem), r[2]))
        if len(rows) >= n:
            break
    b = np.array([r[0] for r in rows])
    m = np.array([r[1] for r in rows])
    close = np.abs(b - m) <= np.maximum(1.0, 0.02 * np.abs(b))
    print("%s: %d order groups at %d s; builder own vs group_trade: corr %.3f, within 2%% or 1 metal %d (%.0f%%), "
          "median |diff| %.1f; members median %d; groups with a member lost %d" % (
              path.split("/")[-1][:60], len(rows), h, np.corrcoef(b, m)[0, 1] if len(rows) > 2 else float("nan"),
              close.sum(), 100 * close.mean(), float(np.median(np.abs(b - m))),
              int(np.median([r[2] for r in rows])), sum(r[3] > 0 for r in rows)))
    for r in [r for r, c in zip(rows, close) if not c][:5]:
        print("  differs: builder %.1f, group_trade %.1f, members %d" % r[:3])


if __name__ == "__main__":
    main(sys.argv[1:])
