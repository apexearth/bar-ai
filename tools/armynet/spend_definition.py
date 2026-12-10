#!/usr/bin/env python3
"""The army spend share by two denominators (the Fable session 11-30: is the E2 head's label the same quantity as the
bridge's?). Both numerators are the metal put into armed mobile units (finished at cost, building at cost x progress;
no commander, no builders). The head's label divides by metal expense over the next 60 s (the R lines' 'me'); the
bridge's B line divides by metal pull ('mp', what the side tries to spend). On replay sidecars, player seats, every
30 s from minute 3: both shares, by minute.

    BARAI_ECO=1 python tools/armynet/spend_definition.py [--games 60]
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO, Game, find_games  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

BANDS = ((3, 5), (5, 10), (10, 15), (15, 25), (25, 99))


def main(a):
    if not ECO:
        raise SystemExit("run with BARAI_ECO=1")
    import yield_guard
    yield_guard.start()
    n = int(a[a.index("--games") + 1]) if "--games" in a else 60
    rows = []
    for p in eco_games(find_games(ROOTS))[:n]:
        g = Game(p, rng=np.random.default_rng(0))
        for t, r in g.eco_r.items():
            army = g.eco_army.get(t)
            if t not in g.ally_of or g.is_ai.get(t, False) or army is None or not len(army[0]):
                continue

            def inv(x):
                i = np.searchsorted(army[0], x, "right") - 1
                return float(army[1][i]) if i >= 0 else 0.0
            for f in range(5400, int(r[-1, 0]) - 1800, 900):
                w = r[(r[:, 0] > f) & (r[:, 0] <= f + 1800)]
                if not len(w):
                    continue
                spent = inv(f + 1800) - inv(f)
                me, mp = float(w[:, 5].mean()) * 60.0, float(w[:, 3].mean()) * 60.0
                if me > 1.0 and mp > 1.0:
                    rows.append((f / 1800.0, min(spent / me, 2.0), min(spent / mp, 2.0), mp / me))
    print("army spend share, players' replays (%d states): over expense (the head's label) vs over pull (the bridge's)"
          % len(rows))
    for lo, hi in BANDS:
        v = [x for x in rows if lo <= x[0] < hi]
        if v:
            print("  min %2d-%-2d n %5d: over expense %.2f, over pull %.2f, pull / expense %.2f" % (
                lo, hi, len(v), np.mean([x[1] for x in v]), np.mean([x[2] for x in v]), np.median([x[3] for x in v])))


if __name__ == "__main__":
    main(sys.argv[1:])
