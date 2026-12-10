#!/usr/bin/env python3
"""Checks for home_fight.py (serve --home-fight) on synthetic tokens, no engine:
    python tools/armynet/home_fight_check.py"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import home_fight as hf  # noqa: E402
from fight_guards_check import foe  # noqa: E402


def run(units, en, orders, buildings=((1000, 1000),)):
    """units: (x, z, range, standing move point or None)"""
    uids = np.arange(100, 100 + len(units))
    ux = np.array([u[0] for u in units], float)
    uz = np.array([u[1] for u in units], float)
    ur = np.array([u[2] for u in units], float)
    st = (np.array([u[3] is not None for u in units]), np.array([(u[3] or (0, 0))[0] for u in units], float),
          np.array([(u[3] or (0, 0))[1] for u in units], float))
    h = hf.HomeFight()
    r = h.apply(uids, ux, uz, ur, st, en, list(buildings), orders)
    return h, r, orders


def main():
    raider = foe([(1200, 1000, 200, 250)])            # beside our building at 1000,1000
    far = foe([(6000, 6000, 200, 250)])               # nowhere near our buildings
    h, r, o = run([(3000, 3000, 300, None)], raider, {100: [str(hf.MOVE), "1250", "1050"]})
    assert o[100][0] == str(hf.FIGHT) and r[1] == 1, (r, o)
    print("H1 a move order onto a raider beside our building becomes a fight to the same point: %s" % h.line())
    h, r, o = run([(3000, 3000, 300, None)], raider, {100: [str(hf.MOVE), "2500", "2500"]})
    assert o[100][0] == str(hf.MOVE) and r[1] == 0, (r, o)
    print("H2 a move order elsewhere stays a move")
    h, r, o = run([(3000, 3000, 300, None)], far, {100: [str(hf.MOVE), "6000", "6000"]})
    assert o[100][0] == str(hf.MOVE) and r[0] == 0, (r, o)
    print("H3 an enemy far from our buildings is not a raider: a move onto it stays a move (attacks are the model's)")
    h, r, o = run([(1400, 1000, 300, (500, 500))], raider, {})
    assert o[100] == [str(hf.FIGHT), "500", "500"] and r[2] == 1, (r, o)
    print("H4 a unit moving past within its range of a raider gets a fight to where it was going: %s" % h.line())
    h, r, o = run([(1400, 1000, 300, None)], raider, {})
    assert 100 not in o, o
    print("H5 a unit not on a move (idle, already fighting) is left alone")
    h, r, o = run([(1400, 1000, 0, (500, 500))], raider, {100: [str(hf.MOVE), "1250", "1050"]})
    assert o[100][0] == str(hf.MOVE), o
    print("H6 an unarmed unit (range 0) keeps its move")
    hidden = foe([(1200, 1000, 200, 250, 0)])
    h, r, o = run([(3000, 3000, 300, None)], hidden, {100: [str(hf.MOVE), "1250", "1050"]})
    assert o[100][0] == str(hf.MOVE), o
    print("H7 a raider only remembered, not in sight, changes nothing")
    print(h.summary(1))
    print("PASS")


if __name__ == "__main__":
    main()
