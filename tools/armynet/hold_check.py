#!/usr/bin/env python3
"""Checks for hold.py (serve --maps) on a synthetic flat map, no engine:
    python tools/armynet/hold_check.py"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fight_guards as fg  # noqa: E402
import hold as H  # noqa: E402
import maps as M  # noqa: E402
from data import E_TOKEN_F, STAT_F  # noqa: E402

MAPXZ = (8000.0, 8000.0)
TANK, FOE, BLDG = 1, 2, 3


class FakeGame:
    """The unit tables maps.Maps reads: a tank of ours (1), theirs (2), a building (3)."""

    def __init__(self):
        self.mapx, self.mapz = MAPXZ
        nd = 4
        self.d_metal = np.array([0, 200, 200, 500], np.float32)
        self.d_g = np.array([0, 50, 50, 0], np.float32)
        self.d_a = np.zeros(nd, np.float32)
        self.d_speed = np.array([0, 50, 50, 0], np.float32)
        self.d_range = np.array([0, 300, 300, 0], np.float32)
        self.d_sight = np.array([0, 500, 500, 300], np.float32)
        self.d_radar = np.zeros(nd, np.float32)
        self.d_move = np.tile(np.array([1, 0, 0, 0.5, 0.1], np.float32), (nd, 1))
        self.d_stat = np.zeros((nd, 13), np.float32)
        self.d_names = {}


def world():
    g = FakeGame()
    mp = M.Maps(g, np.zeros((125, 125), np.float32))
    a_buildings = [(1000 + 100 * k, 1000) for k in range(4)]
    b_buildings = [(1000 + 100 * k, 7000) for k in range(4)]
    bx = np.array([p[0] for p in a_buildings + b_buildings], float)
    bz = np.array([p[1] for p in a_buildings + b_buildings], float)
    bm = np.full(len(bx), 500.0)
    return g, mp, (bx, bz, bm)


def army(n, x0, z0):
    uids = np.arange(100, 100 + n)
    ux = np.array([x0 + 60 * (k % 5) for k in range(n)], float)
    uz = np.array([z0 + 60 * (k // 5) for k in range(n)], float)
    return uids, ux, uz


def decide(h, mp, frame, buildings, uids, ux, uz, seen, fidx=None, target=None):
    n = len(uids)
    defs = np.full(n, TANK)
    sight = mp.sight(np.concatenate([defs, np.full(len(buildings[0]), BLDG)]),
                     np.concatenate([ux, buildings[0]]), np.concatenate([uz, buildings[1]]))
    h.update(frame, mp, (uids, defs, ux, uz), buildings, sight, (7000.0, 4000.0), seen,
             (np.zeros(0, np.int64), np.zeros(0), np.zeros(0)), defs)
    e = np.zeros((len(seen), E_TOKEN_F), np.float32)
    b = STAT_F
    for i, (_u, _d, x, z, _vx, _vz) in enumerate(seen):
        e[i, 13], e[i, 14] = 1, 0.3
        e[i, b + 8], e[i, b + 9], e[i, b + 12], e[i, b + 13], e[i, b + 17] = x / MAPXZ[0], z / MAPXZ[1], 1, 1, \
            np.log1p(200) / 10.0
    en = fg.enemies(e, STAT_F, MAPXZ)
    orders = {}
    h.step(frame, uids, ux, uz, np.full(n, 200.0), np.full(n, 50.0),
           np.zeros(n, np.int64) if fidx is None else fidx,
           [None] * n if target is None else target, np.zeros(n, bool), np.zeros(n, bool), en, orders,
           (np.zeros(n, bool), np.zeros(n), np.zeros(n)))
    return orders


def main():
    g, mp, bl = world()
    uids, ux, uz = army(10, 3500, 4000)       # our army in the middle, between the two flanks
    h = H.Hold()
    o = decide(h, mp, 0, bl, uids, ux, uz, [])
    assert h.site is not None and not h.held, (h.site, h.held)
    g0 = h.site["gap"]
    o = decide(h, mp, 3 * 1800, bl, uids, ux, uz, [])
    assert h.site is not None and h.site["gap"] > g0 and sum(h.held.values()) <= h.site["gap"], (h.site, h.held)
    print("P0 nothing of theirs seen: an army of our size presumed at their base makes no gap at the start (%.0f); "
          "after 3 minutes unseen it could be at either flank, half at each (%.0f metal at this one); %s"
          % (g0, h.site["gap"], h.line()))
    # their army: 30 units, 6,000 metal, last seen at 4,000-5,800 x 1,600, heading for flank A
    raid = [(900 + k, FOE, 4000 + 60 * k, 1600 + 60 * (k % 3), -40.0, -10.0) for k in range(30)]
    h = H.Hold()
    o = decide(h, mp, 300, bl, uids, ux, uz, raid)
    g_seen = h.site["gap"] if h.site else 0.0
    o = decide(h, mp, 300 + 70 * 30, bl, uids, ux, uz, [])
    s1 = dict(h.site)
    assert s1["z"] < 3000 and h.held and all(v[0] == str(H.FIGHT) for v in o.values()), (s1, h.held, o)
    m1 = sum(h.held.values())
    print("H1 their army seen heading for flank A (gap at our cluster %.0f while in sight), then unseen 70 s: the "
          "site is on its way in at %.0f,%.0f; %s" % (g_seen, s1["x"], s1["z"], h.line()))
    for t in range(1, 7):
        o = decide(h, mp, 300 + 70 * 30 + t * 900, bl, uids, ux, uz, [])
    m3 = sum(h.held.values())
    assert h.mem and h.site is not None and h.site["gap"] > 0 and 0 < m3 <= m1 and h.n["moved"] == 0, (m1, m3, h.site,
                                                                                                    h.n)
    print("H2 unseen 3 minutes more: the gap thins to %.0f, the hold with it but still standing (%.0f -> %.0f metal held); the site "
          "stays; %s" % (h.site["gap"], m1, m3, h.line()))
    h = H.Hold()
    decide(h, mp, 300, bl, uids, ux, uz, raid)
    decide(h, mp, 300 + 70 * 30, bl, uids, ux, uz, [])
    held_ids = list(h.held)
    assert held_ids, h.line()
    idx = np.array(sorted(int(u) - 100 for u in held_ids)[:4], np.int64)   # the model sends four held units
    fidx = np.full(len(uids), -1, np.int64)
    fidx[idx] = 0
    target = [None] * len(uids)
    for j in idx:
        target[j] = (4500.0, 4000.0)
    o = decide(h, mp, 300 + 70 * 30 + 30, bl, uids, ux, uz,
               [(950 + k, FOE, 4500 + 40 * k, 4000, 0.0, 0.0) for k in range(3)], fidx, target)
    gone = {int(uids[j]) for j in idx} - set(h.held)
    assert h.n["released_needed"] >= 3 and len(gone) >= 3, (held_ids, h.held, h.n)
    print("H3 the model sends four held units at a 600-metal enemy: the %d it needs for parity are released to it; %s"
          % (len(gone), h.line()))
    h = H.Hold()
    decide(h, mp, 0, bl, uids, ux, uz, raid)
    decide(h, mp, 70 * 30, bl, uids, ux, uz, [])
    moved0 = h.n["moved"]
    flank_b = [(900 + k, FOE, 4000 + 60 * k, 6400 - 60 * (k % 3), -40.0, 10.0) for k in range(30)]
    decide(h, mp, 71 * 30, bl, uids, ux, uz, flank_b)
    for t in range(1, 5):
        decide(h, mp, 71 * 30 + t * 300, bl, uids, ux, uz, [])
    assert h.site["z"] > 5000 and h.n["moved"] == moved0 + 1, (h.site, h.n)
    print("H4 their army reappears on flank B: the site moves once, to %.0f,%.0f; %s" % (h.site["x"], h.site["z"],
                                                                                         h.line()))
    print(h.summary(1))
    print("PASS")


if __name__ == "__main__":
    main()
