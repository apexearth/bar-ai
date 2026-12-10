#!/usr/bin/env python3
"""How much of the game each episode kind is 'on' (Fable 11-30: the attack definition is on two thirds of the time late
in games, so it marks being forward, not attacking). On the history cache, the sides training learns from, by
game-minute band:
  attack  history.py's current kind, in progress (its clock running)
  push    proposed: our army's front (the 90th percentile of our army on the base axis, series level 'front') rises by
          PUSH_RISE of the axis within 60 s; it runs while the front still advances (up by 0.02 or more over 30 s)
Also the starts per 10 minutes of each.

    python tools/armynet/episode_share.py [--games 300] [--rise 0.15]
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import history  # noqa: E402
from data import find_games  # noqa: E402
from train import ROOTS  # noqa: E402

BANDS = ((0, 5), (5, 15), (15, 999))


def main(a):
    n = int(a[a.index("--games") + 1]) if "--games" in a else 300
    rise = float(a[a.index("--rise") + 1]) if "--rise" in a else 0.15
    ps = [p for p in find_games(ROOTS) if history.cache_path(p).exists()]
    rng = np.random.default_rng(0)
    ps = [ps[i] for i in rng.permutation(len(ps))[:n]]
    nt = len(history.TOTALS)
    j_front = nt + history.LEVELS.index("front")
    j_army = nt + history.LEVELS.index("army")
    i_el = len(history.EP_TAUS) * len(history.EP_FIELDS) + 1
    on = {k: {b: [0, 0] for b in BANDS} for k in ("attack", "push")}
    starts = {k: {b: 0 for b in BANDS} for k in ("attack", "push")}
    for p in ps:
        z = np.load(history.cache_path(p))
        for key in [k for k in z.files if k.startswith("rows_")]:
            t = key[5:]
            rows, tails = z["rows_" + t], z["tail_" + t]
            front, army = rows[:, j_front], rows[:, j_army]
            att = tails[:, i_el] > 0
            push = np.zeros(len(rows), bool)
            pstart = np.zeros(len(rows), bool)
            active = False
            for s in range(len(rows)):
                if army[s] <= 0:
                    active = False
                    continue
                lo = max(0, s - 60)
                if not active and front[s] - front[lo:s + 1].min() >= rise:
                    active, pstart[s] = True, True
                elif active and front[s] - front[max(0, s - 30)] < 0.02:
                    active = False
                push[s] = active
            astart = att & ~np.r_[False, att[:-1]]
            minute = (np.arange(len(rows)) + 1) / 60.0
            for b in BANDS:
                sel = (minute >= b[0]) & (minute < b[1])
                for k, v, st in (("attack", att, astart), ("push", push, pstart)):
                    on[k][b][0] += int(v[sel].sum())
                    on[k][b][1] += int(sel.sum())
                    starts[k][b] += int(st[sel].sum())
    print("episode share of time on, %d cached games (push: front up %.2f of the axis within 60 s)" % (len(ps), rise))
    for k in ("attack", "push"):
        cells = []
        for b in BANDS:
            o, tot = on[k][b]
            cells.append("min %s: on %.0f%%, starts per 10 min %.1f" % (
                "%d-%s" % (b[0], b[1] if b[1] < 999 else "+"), 100.0 * o / max(tot, 1), starts[k][b] * 600.0 / max(tot, 1)))
        print("  %-7s %s" % (k, " | ".join(cells)))


if __name__ == "__main__":
    main(sys.argv[1:])
