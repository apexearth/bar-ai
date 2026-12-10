#!/usr/bin/env python3
"""How mixed the units sent in one order are (his 12-06 watch: fast raiders and slow heavies moving as one blob): per
order batch of a seat's armed ground units (2+ units), the spread of speed and range per unit (max over min),
hull size likewise (d_stat column 12, a proxy for how big a unit is), and the share of batches whose fastest unit is over 1.5x the slowest. Seats as raid_answer.seat_kinds.

    python tools/armynet/group_mix.py --list <npz list> | <npz> ...
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import raid_answer  # noqa: E402
import trickle  # noqa: E402
from data import Game  # noqa: E402


def game(path, acc):
    g = Game(path, neg_share=0.0)
    z = np.load(path)
    dec = pred_batches.decisions(path, z["decisions"])
    u = g.units
    armed = (g.ucls == trickle.ARMY) & (g.d_g[g.udef] > 0) & (u[:, 9] >= 1.0)
    teams = sorted(t for t in set(g.uteam[g.ucls == 2].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, teams)
    hp = g.d_stat[:, 12] if g.d_stat.shape[1] > 12 else np.ones(len(g.d_metal))
    for t in teams:
        dt = dec[dec[:, 2] == t] if len(dec) else dec
        if not len(dt):
            continue
        for fr, gr in np.unique(dt[:, [0, 7]], axis=0):
            b = dt[(dt[:, 0] == fr) & (dt[:, 7] == gr)]
            sl = trickle.rows_at(g, int(fr))
            pos = {int(v): i for i, v in enumerate(g.uid[sl])}
            idx = [pos[int(v)] for v in b[:, 3] if int(v) in pos]
            idx = [i for i in idx if g.uteam[sl][i] == t and armed[sl][i]]
            if len(idx) < 2:
                continue
            d = g.udef[sl][idx]
            sp, rg, h = g.d_speed[d], g.d_range[d], hp[d]
            if sp.min() <= 0 or rg.min() <= 0 or h.min() <= 0:
                continue
            a = acc.setdefault(kinds.get(t, "?"), [])
            a.append((sp.max() / sp.min(), rg.max() / rg.min(), h.max() / h.min(), len(set(d.tolist())), len(idx)))
    print("%s done" % Path(path).stem[:40], file=sys.stderr, flush=True)


def main(a):
    paths = []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
        elif v.endswith(".npz") and (i == 0 or a[i - 1] != "--list"):
            paths.append(v)
    acc = {}
    for p in paths:
        game(p, acc)
    print("order batches of 2+ armed ground units: spread = fastest over slowest (range, hull size likewise), median and q90;"
          " >1.5x speed = share of batches whose fastest unit is over 1.5x the slowest")
    print("  %-10s %7s | %11s %11s %11s | %9s %6s %6s" % ("seat", "batches", "speed", "range", "hull size", ">1.5x spd",
                                                          "defs", "units"))
    for s, v in sorted(acc.items()):
        v = np.array(v)
        q = lambda c: "%5.2f %5.2f" % (np.median(v[:, c]), np.quantile(v[:, c], 0.9))  # noqa: E731
        print("  %-10s %7d | %11s %11s %11s | %8.1f%% %6.1f %6.1f" % (s, len(v), q(0), q(1), q(2),
                                                                     100 * (v[:, 0] > 1.5).mean(), v[:, 3].mean(),
                                                                     v[:, 4].mean()))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
