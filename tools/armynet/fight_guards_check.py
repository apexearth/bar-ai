#!/usr/bin/env python3
"""Checks for fight_guards.py (serve --fight-guards) on synthetic tokens, no engine:
    python tools/armynet/fight_guards_check.py"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fight_guards as fg  # noqa: E402
from data import E_TOKEN_F, STAT_F  # noqa: E402

MAP = (10000.0, 10000.0)


def foe(units):
    """units: (x, z, metal[, range, visible, static, fade]); armed vs ground."""
    e = np.zeros((len(units), E_TOKEN_F), np.float32)
    b = STAT_F
    for i, u in enumerate(units):
        x, z, m = u[:3]
        rng, vis, st, fade = (list(u[3:]) + [300.0, 1, 0, 1.0][len(u) - 3:])[:4]
        e[i, 13], e[i, 14] = 1, rng / 1000.0
        e[i, b + 3] = 0 if st else 1
        e[i, b + 8], e[i, b + 9], e[i, b + 12] = x / MAP[0], z / MAP[1], fade
        e[i, b + 13], e[i, b + 15], e[i, b + 17] = vis, st, np.log1p(m) / 10.0
    return fg.enemies(e, STAT_F, MAP)


def force(units):
    """(x, z, metal, speed) -> uids, ux, uz, um, sp"""
    a = np.array(units, np.float64).reshape(-1, 4)
    return np.arange(100, 100 + len(a)), a[:, 0], a[:, 1], a[:, 2], a[:, 3]


def arrive_checks():
    g = fg.FightGuards()
    none = foe([])
    u = force([(3000, 1000, 130, 50)] * 4)
    r, _ = g.arrive(0, *u, fg.FIGHT, 1000, 1000, none)
    assert r == "exempt", r
    print("A1 a target with no armed enemy near (buildings only): exempt")
    en = foe([(1000, 1000, 400)])
    r, _ = g.arrive(0, *u, fg.FIGHT, 1000, 1000, en)
    assert r == "go", r
    print("A2 520 metal arriving together against 400: goes")
    strung = force([(2000, 1000, 130, 50), (3200, 1000, 130, 50), (3300, 1000, 130, 50), (3400, 1000, 130, 50)])
    r, p = g.arrive(0, *strung, fg.FIGHT, 1000, 1000, en)
    assert r == "gather" and abs(p[0] - 2200) < 1 and abs(p[1] - 1000) < 1, (r, p)
    print("A3 the same 520 strung out (130 first, the rest 24 s later) against 400: gathers 1,200 short, at %.0f,%.0f"
          % p)
    r, p2 = g.arrive(30, *strung, fg.MOVE, 1100, 1050, en)
    assert r == "gather" and p2 == p and len(g.gathers) == 1, (r, p2)
    print("A4 the model sends it again at the same target: absorbed into the same gather")
    pos = {100: (2200, 1000, 130), 101: (2250, 1000, 130), 102: (2600, 1000, 130), 103: (3300, 1000, 130)}
    o = g.gather_step(60, pos, en)
    assert o == {} and len(g.gathers) == 1, o
    pos[102], pos[103] = (2300, 1050, 130), (2150, 950, 130)
    o = g.gather_step(90, pos, en)
    assert set(o) == {100, 101, 102, 103} and {v[2] for v in o.values()} == {fg.FIGHT} and not g.gathers, o
    print("A5 260 there of 400: waits; all four there (520): every member fights at the target, gather ended")
    g.arrive(100, *strung, fg.FIGHT, 1000, 1000, en)
    o = g.gather_step(100 + 61 * 30, {k: (2600 + 200 * (k - 100), 1000, 130) for k in range(100, 104)}, en)
    assert o == {} and not g.gathers and len(g.bars) == 1, (o, g.bars)
    r, b = g.arrive(100 + 62 * 30, *strung, fg.FIGHT, 1200, 1100, en)
    assert r == "next" and b == (1000, 1000), (r, b)
    r, _ = g.arrive(100 + 62 * 30, *strung, fg.FIGHT, 6000, 6000, en)
    assert r == "exempt", r
    print("A6 not gathered in 60 s: the target is barred; the model's same target again -> next target; another "
          "target is judged on its own")
    r, _ = g.arrive(100 + 62 * 30 + fg.BAR_S * 30 + 1, *strung, fg.FIGHT, 1000, 1000, en)
    assert r == "gather", r
    print("A7 the bar lapses after %.0f s" % fg.BAR_S)
    g2 = fg.FightGuards()
    ghost = foe([(1000, 1000, 4000, 300, 0, 0, 0.1)])
    r, _ = g2.arrive(0, *u, fg.FIGHT, 1000, 1000, ghost)
    assert r == "go", r
    print("A8 a remembered 4,000-metal army seen long ago (fade .1) counts 400: 520 together goes")
    scouts = force([(2000, 1000, 0, 100)] * 2)
    r, _ = g2.arrive(0, *scouts, fg.MOVE, 1000, 1000, en)
    assert r == "exempt", r
    print("A9 an unarmed force (scouts, radar): exempt")
    r, _ = g2.arrive(0, *u, 0, 1000, 1000, en)
    assert r == "pass", r
    print("A10 a stop order is not an approach: passes")
    g3 = fg.FightGuards()
    g3.arrive(0, *strung, fg.FIGHT, 1000, 1000, en)
    r, _ = g3.arrive(30, *strung, fg.FIGHT, 7000, 7000, foe([(7000, 7000, 100)]))
    assert r == "go" and not g3.gathers, (r, g3.gathers)
    print("A11 a gathering force the model sends at another target leaves its gather")


def commit_run(g, frame, units, en, orders, hits=(), foe_pos=None, buildings=((0, 0),)):
    """units: (x, z, metal, range, target x or None, target z)"""
    a = units
    uids = np.arange(100, 100 + len(a))
    ux = np.array([v[0] for v in a], float)
    uz = np.array([v[1] for v in a], float)
    um = np.array([v[2] for v in a], float)
    ur = np.array([v[3] for v in a], float)
    tgt = (np.array([v[4] is not None for v in a]), np.array([v[4] or 0 for v in a], float),
           np.array([v[5] or 0 for v in a], float))
    g.commit(frame, uids, ux, uz, um, ur, tgt, np.zeros(len(a), bool), en, set(hits), orders, foe_pos or {},
             list(buildings))
    return orders


def commit_checks():
    g = fg.FightGuards()
    en = foe([(2000, 2000, 300), (2050, 2000, 0.0001, 300, 1)])
    us = [(1750, 2000, 300, 300, 1750, 2000)]
    o = commit_run(g, 0, us, en, {100: [str(fg.MOVE), "500", "500"]})
    assert o[100][0] == str(fg.FIGHT), o
    print("C1 in range of an enemy at even metal, the model orders it away: replaced with a fight at the enemy (%s)"
          % ",".join(o[100]))
    o = commit_run(g, 30, us, en, {100: [str(fg.MOVE), "2300", "2100"]})
    assert o[100] == [str(fg.MOVE), "2300", "2100"], o
    print("C2 an order that stays inside the fight passes")
    o = commit_run(g, 60, us, en, {100: [str(fg.ATTACK), "7"]}, foe_pos={7: (2000, 2000), 8: (5000, 5000)})
    assert o[100] == [str(fg.ATTACK), "7"], o
    o = commit_run(g, 60, us, en, {100: [str(fg.ATTACK), "8"]}, foe_pos={7: (2000, 2000), 8: (5000, 5000)})
    assert o[100][0] == str(fg.FIGHT), o
    print("C3 an attack on an enemy in the fight passes; on one far away it is replaced")
    gb = fg.FightGuards()
    weak = [(1750, 2000, 100, 300, None, None), (4000, 4000, 200, 300, None, None)]
    o = commit_run(gb, 0, weak, en, {100: [str(fg.FIGHT), "2000", "2000"]}, buildings=[(500, 500)])
    assert o[100] == [str(fg.MOVE), "500", "500"] and 101 not in o, o
    print("C4 100 of ours against 300 (under 0.6): breaks off to our nearest group or building (%s)" % ",".join(o[100]))
    o = commit_run(gb, 30, [(1500, 1800, 100, 300, 500, 500)] + weak[1:], en, {100: [str(fg.FIGHT), "2000", "2000"]},
                   buildings=[(500, 500)])
    assert o[100] == [str(fg.MOVE), "500", "500"], o
    o = commit_run(gb, 60, [(520, 510, 100, 300, 500, 500)] + weak[1:], en, {100: [str(fg.FIGHT), "2000", "2000"]},
                   buildings=[(500, 500)])
    assert o[100] == [str(fg.FIGHT), "2000", "2000"] and not gb.breakoff, o
    print("C5 breaking off holds against a new order on the way; once there the unit is the model's again")
    gh = fg.FightGuards()
    out_of_range = [(1400, 2000, 300, 300, None, None)]     # 600 from the enemy: out of both ranges, inside FIGHT_R
    o = commit_run(gh, 0, out_of_range, en, {100: [str(fg.MOVE), "9000", "9000"]}, hits={100})
    assert o[100][0] == str(fg.FIGHT), o
    o = commit_run(gh, 290, out_of_range, en, {100: [str(fg.MOVE), "9000", "9000"]})
    assert o[100][0] == str(fg.FIGHT), o
    o = commit_run(gh, 301, out_of_range, en, {100: [str(fg.MOVE), "9000", "9000"]})
    assert o[100] == [str(fg.MOVE), "9000", "9000"], o
    print("C6 hit, the enemy in sight but out of range: held for %.0f s after the last contact, then free"
          % fg.CONTACT_S)
    gn = fg.FightGuards()
    o = commit_run(gn, 0, [(5000, 5000, 300, 300, None, None)], en, {100: [str(fg.MOVE), "9000", "9000"]}, hits={100})
    assert o[100] == [str(fg.MOVE), "9000", "9000"], o
    print("C6b hit by nothing we can see near (artillery out of sight): not held, the model decides")
    gw = fg.FightGuards()
    walker = [(1750, 2000, 300, 300, 6000, 6000)]
    o = commit_run(gw, 0, walker, en, {})
    assert o[100][0] == str(fg.FIGHT), o
    o = commit_run(gw, 30, walker, en, {})
    assert 100 not in o, o
    print("C7 a unit that walks into a fight on its way elsewhere gets one fight order; no repeats")
    ga = fg.FightGuards()
    arty = foe([(2000, 2000, 300, 900)])
    o = commit_run(ga, 0, [(1150, 2000, 300, 300, None, None)], arty, {100: [str(fg.MOVE), "9000", "9000"]})
    assert o[100][0] == str(fg.FIGHT), o
    print("C8 inside an enemy's longer range (900) at 850 counts as contact")
    gu = fg.FightGuards()
    o = commit_run(gu, 0, [(1750, 2000, 0, 0, None, None)], en, {100: [str(fg.MOVE), "9000", "9000"]})
    assert o[100] == [str(fg.MOVE), "9000", "9000"], o
    print("C9 an unarmed unit in contact is not held")
    gk = fg.FightGuards()
    tgt = (np.array([False]), np.zeros(1), np.zeros(1))
    o = {100: [str(fg.MOVE), "9000", "9000"]}
    gk.commit(0, np.array([100]), np.array([1750.0]), np.array([2000.0]), np.array([300.0]), np.array([300.0]), tgt,
              np.array([True]), en, set(), o, {}, [(0, 0)])
    assert o[100] == [str(fg.MOVE), "9000", "9000"], o
    print("C10 a unit our AI holds (kept) is not held")
    gr = fg.FightGuards()
    hidden = foe([(1800, 2000, 300, 300, 0)])
    o = commit_run(gr, 0, us, hidden, {100: [str(fg.MOVE), "500", "500"]})
    assert o[100] == [str(fg.MOVE), "500", "500"], o
    print("C11 an enemy only remembered (not in sight now) is no contact")
    print(gr.line())


def fix_checks():
    strung = force([(2000, 1000, 130, 50), (3200, 1000, 130, 50), (3300, 1000, 130, 50), (3400, 1000, 130, 50)])
    en = foe([(1000, 1000, 400)])
    bld = (np.array([2500.0]), np.array([3000.0]))
    g = fg.FightGuards(fix=True)
    r, p = g.arrive(0, *strung, fg.FIGHT, 1000, 1000, en, bld)
    assert r == "instead" and p == (2500.0, 3000.0) and not g.gathers, (r, p)
    print("F1 short for its target, an enemy building with nothing armed near: taken at once instead (%.0f,%.0f)" % p)
    weak = foe([(1000, 1000, 400), (2600, 2000, 100)])
    g = fg.FightGuards(fix=True)
    r, p = g.arrive(0, *strung, fg.FIGHT, 1000, 1000, weak, None)
    assert r == "instead" and abs(p[0] - 2600) < 1 and abs(p[1] - 2000) < 1, (r, p)
    print("F2 no building, a 100-metal group that 520 arriving together outweighs: taken instead (%.0f,%.0f)" % p)
    strong = foe([(1000, 1000, 400), (2600, 2000, 900)])
    g = fg.FightGuards(fix=True)
    r, p = g.arrive(0, *strung, fg.FIGHT, 1000, 1000, strong, None)
    assert r == "gather" and len(g.gathers) == 1, (r, p)
    print("F3 nothing it can beat now (the other group is 900): it gathers")
    two = force([(2000, 1000, 130, 50), (2050, 1000, 130, 50)])
    g = fg.FightGuards(fix=True)
    r, p = g.arrive(0, *two, fg.FIGHT, 1000, 1000, strong, None)
    assert r == "gather", r
    idle = [(200, 7, 4000.0, 4000.0, 150.0), (201, 7, 4050.0, 4000.0, 150.0), (300, 8, 9000.0, 9000.0, 400.0)]
    pos = {100: (2100.0, 1000.0, 130.0), 101: (2150.0, 1000.0, 130.0), 200: (4000.0, 4000.0, 150.0),
           201: (4050.0, 4000.0, 150.0), 300: (9000.0, 9000.0, 400.0)}
    o = g.gather_step(30, pos, strong, taken=(), idle=idle)
    assert set(o) == {200, 201} and {v[2] for v in o.values()} == {fg.MOVE} and g.gathers[0]["uids"] >= {200, 201}, o
    print("F4 a 260 gather needing 400 pulls the nearest idle force (300 metal, whole), not the far one")
    pos.update({u: (p[0] + 20 * k, p[1], m) for k, (u, m) in enumerate(((100, 130.0), (101, 130.0), (200, 150.0),
                                                                          (201, 150.0)))})
    o = g.gather_step(60, pos, strong, taken=(), idle=[])
    assert set(o) == {100, 101, 200, 201} and {v[2] for v in o.values()} == {fg.FIGHT} and not g.gathers, o
    print("F5 all there (560 against 400): the gather completes and every member fights at the target (lasted %.0f s)"
          % g.lifetimes[-1][0])
    g = fg.FightGuards(fix=True)
    g.arrive(0, *two, fg.FIGHT, 1000, 1000, strong, None)
    o = g.gather_step(30, pos, strong, taken={200, 201}, idle=idle[:2])
    assert not (set(o) & {200, 201}), o
    print("F6 an idle force in contact or in a breach answer (taken) is never pulled")
    g = fg.FightGuards(fix=False)
    r, _ = g.arrive(0, *strung, fg.FIGHT, 1000, 1000, en, bld)
    assert r == "gather", r
    print("F7 without the fix the same order gathers, as in steps 8-9")
    g = fg.FightGuards(fix=True)
    g.arrive(0, *two, fg.FIGHT, 1000, 1000, strong, None)
    r, p = g.arrive(30, *two, fg.FIGHT, 6000, 6000, foe([(1000, 1000, 400), (6000, 6000, 900)]), None)
    assert r == "gather" and g.n["kept_gathering"] == 1, (r, g.n)
    r, p = g.arrive(60, *two, fg.FIGHT, 6000, 6000, foe([(1000, 1000, 400), (6000, 6000, 100)]), None)
    assert r == "go" and not g.gathers, (r, g.gathers)
    print("F8 a gathering force the model sends at a 900-metal target elsewhere stays in its gather; at a 100-metal "
          "one it goes")
    print(fg.FightGuards(fix=True).summary(1))


def break_checks():
    en = foe([(2000, 2000, 300), (2050, 2000, 0.0001, 300, 1)])
    near_home = (1750, 2000, 100, 300, None, None)
    weak = [near_home, (4000, 4000, 200, 300, None, None)]
    g = fg.FightGuards(break_off="none")
    o = commit_run(g, 0, weak, en, {100: [str(fg.MOVE), "500", "500"]}, buildings=[(500, 500)])
    assert o[100][0] == str(fg.FIGHT) and not g.breakoff, o
    print("K1 break-off none: 100 of ours against 300 is not broken off; the order away becomes a fight (%s)"
          % ",".join(o[100]))
    two = [(1750, 2000, 50, 300, None, None), (2250, 2150, 50, 300, None, None)]
    g = fg.FightGuards(break_off="away")
    o = commit_run(g, 0, two, en, {100: [str(fg.MOVE), "500", "500"], 101: [str(fg.MOVE), "500", "500"]},
                   buildings=[(1000, 1500)])
    assert 101 in g.breakoff and 100 not in g.breakoff and o[100][0] == str(fg.FIGHT) and o[101][0] == str(fg.MOVE), (
        o, g.breakoff)
    print("K2 break-off away: of two losing, the one 900 from our building stays and fights, the one 1,400 out "
          "breaks off")
    g = fg.FightGuards()
    o = commit_run(g, 0, weak, en, {100: [str(fg.FIGHT), "2000", "2000"]}, buildings=[(500, 500)])
    assert o[100] == [str(fg.MOVE), "500", "500"], o
    print("K3 break-off all (the default): as in steps 8-9")
    try:
        fg.FightGuards(break_off="sometimes")
        raise AssertionError("bad mode accepted")
    except ValueError:
        print("K4 an unknown break-off mode is refused")


def main():
    arrive_checks()
    commit_checks()
    fix_checks()
    break_checks()
    print("PASS")


if __name__ == "__main__":
    main()
