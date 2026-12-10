#!/usr/bin/env python3
"""Checks for breach.py (serve --breach) on synthetic tokens, no engine:
    python tools/armynet/breach_check.py"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from breach import FIGHT, LOSS_COMMITS, MOVE, Breach  # noqa: E402
from data import E_TOKEN_F, STAT_F, TOKEN_F  # noqa: E402

MAP = (10000.0, 10000.0)
DEFS = {7: (100.0, 0.0, False), 9: (300.0, 600.0, True)}


def own(units):
    """units: (x, z, metal, speed), armed vs ground; token columns 4 log1p metal, 6 speed/100, 8 log1p ground dps,
    10-11 position share."""
    t = np.zeros((len(units), TOKEN_F), np.float32)
    for i, (x, z, m, s) in enumerate(units):
        t[i, 4], t[i, 6], t[i, 8], t[i, 10], t[i, 11] = np.log1p(m), s / 100.0, np.log1p(50), x / MAP[0], z / MAP[1]
    return t


def foe(units):
    """units: (x, z, metal); army class, not static."""
    e = np.zeros((len(units), E_TOKEN_F), np.float32)
    b = STAT_F
    for i, (x, z, m) in enumerate(units):
        e[i, b + 3], e[i, b + 8], e[i, b + 9], e[i, b + 17] = 1, x / MAP[0], z / MAP[1], np.log1p(m) / 10.0
    return e


def run(tok, fidx, contact, etok, buildings, br=None):
    br = br or Breach()
    n = len(tok)
    return br.answer(tok, np.arange(100, 100 + n), np.array(fidx), np.array(contact, bool), np.zeros(n, bool), etok,
                     STAT_F, MAP, buildings, lambda d: DEFS.get(d, (0.0, 0.0, False)), lambda x, z: x / MAP[0], 1.0)


def cmds(o):
    return {v[2] for v in o.values()}


def main():
    base = [(1000.0, 1100.0, 7)]
    raid = foe([(1000, 1000, 130), (1050, 1000, 130), (1000, 1050, 130)])   # 390 metal beside our building
    near = [(2300, 1000, 130, 50), (2330, 1000, 130, 50)]                  # 260 metal, outside 1,000 of the raid
    farf = [(4000, 4000, 130, 50)] * 4                                     # 520 metal, a minute further
    tok = own(near + farf)
    fidx = [0, 0, 1, 1, 1, 1]
    o, line = run(tok, fidx, [False] * 6, raid, base)
    assert set(o) == {100, 101, 102, 103} and cmds(o) == {MOVE} and "gathering" in line, (o, line)
    print("1 the first arrivals (260) do not meet 1.2x of 390: the nearest four gather first: %s" % line)
    scout = foe([(1000, 1000, 40)])
    force = [(2200 + 30 * k, 1000, 105, 50) for k in range(5)]              # one force of five, 525 metal, 1,200 away
    o0, l0 = run(own(force), [0] * 5, [False] * 5, scout, base)
    assert set(o0) == {100} and cmds(o0) == {FIGHT} and "committed (immediate)" in l0, (o0, l0)
    print("1b a 40-metal raider: the nearest unit (105 >= 48) fights it at once, the other four keep their post: %s"
          % l0)
    mixed = own([(2150, 1000, 40, 87), (2200, 1000, 140, 50), (2230, 1000, 140, 50), (2100, 1000, 100, 52)])
    mixed[3, 8] = 0                                                         # the nearest is a radar bot, no weapon
    o1, l1 = run(mixed, [0] * 4, [False] * 4, scout, base)
    assert set(o1) == {100, 101} and "each 40+140" in l1 and "gathering" in l1, (o1, l1)
    print("1c a 40 alone first (under 48), so it gathers with the next window's 140; the unarmed radar bot, nearest of "
          "all, is neither sent nor counted: %s" % l1)
    mixed2 = own([(1100, 1000, 300, 52)])
    mixed2[0, 8] = 0
    o3, l3 = run(mixed2, [0], [False], scout, base)
    assert o3 == {} and l3 is not None and "meeting it 0" in l3 and "sent 0 units" in l3, (o3, l3)
    print("1d an unarmed unit beside a breach does not meet it: %s" % l3)
    o5b, l5b = run(own([(2200, 1000, 500, 50), (2400, 1000, 140, 50)]), [0, 1], [False] * 2, scout, base)
    assert set(o5b) == {101} and "each 140" in l5b and cmds(o5b) == {FIGHT}, (o5b, l5b)
    print("1e a 500 nearest (24 s) and a 140 four seconds later: the 140 answers the 40-metal raider: %s" % l5b)
    o5c, l5c = run(own([(2200, 1000, 500, 50), (2300, 1000, 50, 50), (2350, 1000, 50, 50)]), [0, 1, 1], [False] * 3,
                   foe([(1000, 1000, 70)]), base)
    assert set(o5c) == {101, 102} and "each 50+50" in l5c and cmds(o5c) == {FIGHT}, (o5c, l5c)
    print("1f two 50s inside the window are cheaper than the nearest 500 for a 70-metal raid: %s" % l5c)
    o5d, l5d = run(own([(2200, 1000, 500, 50), (3000, 1000, 140, 50)]), [0, 1], [False] * 2, scout, base)
    assert set(o5d) == {100}, (o5d, l5d)
    print("1g a 140 sixteen seconds behind the nearest is outside the window: the 500 goes: %s" % l5d)
    o2, l2 = run(own([(2600, 1000, 130, 50), (2630, 1000, 130, 50), (2300, 1200, 600, 50)]), [0, 0, 1], [False] * 3,
                 raid, base)
    assert set(o2) == {102} and cmds(o2) == {FIGHT}, (o2, l2)
    print("2a the nearest unit first, and alone once it meets 1.2x: %s" % l2)
    o4, l4 = run(own([(2300, 1000, 600, 50), (4000, 4000, 600, 50)]), [0, 1], [False] * 2, raid, base)
    assert set(o4) == {100}, (o4, l4)
    print("2 a near unit at parity goes alone, the far one stays: %s" % l4)
    o5, l5 = run(own([(1200, 1000, 600, 50)]), [0], [False], raid, base)
    assert o5 == {} and l5 is None
    print("3 met (ours within 1,000 outweighs it): no orders")
    o6, l6 = run(tok, fidx, [False] * 6, foe([(3000, 3000, 390)]), base)
    assert o6 == {} and l6 is None
    print("4 not in our ground: no orders")
    o7, l7 = run(tok, fidx, [True, False, False, False, False, False], raid, base)
    assert 100 not in o7 and 101 not in o7 and set(o7) == {102, 103, 104, 105}, (o7, l7)
    print("5 a force with a member in contact gives nothing: force 0 stays whole, the far force's units go: %s"
          % l7)
    gun = base + [(1100, 1000, 9)]                                         # an armed building, 300 metal, range 600
    o8, l8 = run(own(near), [0, 0], [False] * 2, raid, gun)
    assert o8 and "meeting it 300" in l8, (o8, l8)
    o9, l9 = run(own([(1500, 1000, 100, 50)] + near), [0, 1, 1], [False] * 3, raid, gun)
    assert o9 == {} and l9 is None, (o9, l9)
    print("6 our gun that reaches it counts with its metal: 300 alone leaves it bare; 300 + 100 of army within 1,000 "
          "meets 390: no orders")
    push_cases()
    print("breach checks: PASS")


def push_cases():
    """A 7,290-metal push at (3000, 5000) beside our buildings; we hold 13 units of 700 (9,100, need 8,748) arriving
    in windows of 1, 3, 3, 1, 1 and 4 units, 12 s apart. The gather point is 1,200 back toward home: (1800, 5000)."""
    G = (3000.0, 5000.0)
    homes = [(2600.0, 5000.0, 7), (3000.0, 5400.0, 7), (1000.0, 5000.0, 7)]
    push = foe([(G[0], G[1], 7290)])
    sizes = [1, 3, 3, 1, 1, 4]
    units = []
    for k, n in enumerate(sizes):
        for i in range(n):
            units.append((G[0] + 40 * i, G[1] + 1500 + 600 * k, 700, 50))
    grp = [k for k, n in enumerate(sizes) for _ in range(n)]
    nu = len(units)
    br = Breach()
    o, line = run(own(units), list(range(nu)), [False] * nu, push, homes, br)
    assert set(o) == set(range(100, 100 + nu)) and cmds(o) == {MOVE}, (o, line)
    assert all(abs(v[0] - 1800) < 1 and abs(v[1] - 5000) < 1 for v in o.values()), o
    print("7 a 7,290 push: all 13 move to gather at 1800,5000; nobody fights: %s" % line)
    for k in range(len(sizes)):
        here = [(1800 + 20 * i, 5000, 700, 50) if grp[i] <= k else units[i] for i in range(nu)]
        o, line = run(own(here), list(range(nu)), [False] * nu, push, homes, br)
        if k < len(sizes) - 1:
            assert cmds(o) == {MOVE}, (k, o, line)
        else:
            assert cmds(o) == {FIGHT} and "committed (gathered)" in line, (k, o, line)
    print("7 groups gather 1, 3, 3, 1, 1, 4: no fight order until the last group makes 9,100 >= 8,748, then all "
          "13 fight: %s" % line)
    at_g = [(G[0] - 300 + 20 * i, G[1], 700, 50) for i in range(nu)]
    o, line = run(own(at_g), list(range(nu)), [False] * nu, push, homes, br)
    assert cmds(o) == {FIGHT} and line.startswith("breach: met"), (o, line)
    print("7b committed and now met by its own units: it holds, they stay in the fight: %s" % line)
    o, line = run(own(at_g), list(range(nu)), [False] * nu, foe([(9000, 9000, 7290)]), homes, br)
    assert o == {} and line is None and br.live is None
    print("7c the push gone from our ground: the answer ends, every unit back to the model's order")

    br = Breach()
    o, line = run(own(units), list(range(nu)), [False] * nu, push, homes, br)
    passing = [(G[0] + 20 * i, G[1] + 900, 700, 50) if i < 11 else units[i] for i in range(nu)]
    o, line = run(own(passing), list(range(nu)), [False] * nu, push, homes, br)
    assert cmds(o) == {MOVE} and "ours meeting it 0" in line, (o, line)
    print("7d eleven of the gathering units (7,700) passing within 1,000 of the push do not count as meeting it, so "
          "the gather is not ended: %s" % line)

    br = Breach()
    o, line = run(own(units), list(range(nu)), [False] * nu, push, homes, br)
    first =[(1800 + 20 * i, 5000, 700, 50) if grp[i] <= 1 else units[i] for i in range(nu)]
    o, line = run(own(first), list(range(nu)), [False] * nu, push, homes[:1] + homes[2:], br)
    at = {100 + i for i in range(nu) if grp[i] <= 1}
    more = [(1800 + 20 * i, 5000, 700, 50) if grp[i] <= 2 else units[i] for i in range(nu)]
    if not LOSS_COMMITS:
        assert cmds(o) == {MOVE} and "gathering" in line, (o, line)
        print("8 (LOSS_COMMITS off) the push kills a building before parity: nobody fights, all keep gathering: %s"
              % line)
        o, line = run(own(more), list(range(nu)), [False] * nu, push, homes[:1] + homes[2:], br)
        assert cmds(o) == {MOVE}, (o, line)
        print("8b and a second decision later still gathering (7 of 13 there): %s" % line)
    else:
        assert {u for u, v in o.items() if v[2] == FIGHT} == at and "committed (a building lost)" in line, (o, line)
        print("8 the push kills a building before parity: the 4 gathered (2,800) fight, the 9 still coming keep moving "
              "to the gather point: %s" % line)
        o, line = run(own(more), list(range(nu)), [False] * nu, push, homes[:1] + homes[2:], br)
        assert {u for u, v in o.items() if v[2] == FIGHT} == {100 + i for i in range(nu) if grp[i] <= 2}, (o, line)
        print("8b each later unit fights as it reaches the gather point; the first four stay in: %s" % line)

    br = Breach()
    near = list(units)
    near[0] = (G[0], G[1] + 300, 700, 50)
    tk = own(near)
    tk[0, 7] = 0.35                                                        # 350 range: the breach is in its reach
    o, line = run(tk, list(range(nu)), [False] * nu, push, homes, br)
    assert o[100][2] == FIGHT and cmds({u: v for u, v in o.items() if u != 100}) == {MOVE}, (o, line)
    print("9 a taken unit already in gun range of the push fights; the rest gather: %s" % line)


if __name__ == "__main__":
    main()
