"""Training examples from tools/game_view.py's arrays: what one player could see just before an order, and the order.

A Game holds one view. Game.example(team, frame, group) gives:
    tok   [T, F]   one row per item the player knows of, kinds in KINDS; T <= sum of CAP
    glob  [G]      clock, economy, map, the player's skill
    opt   [O, S]   stats of what the selected builder can build (O <= MAX_OPT)
    y     targets: act (an order in the next 10 frames), sel (own tokens given the order), kind, mode, what
          (index in opt), cell (cell token), fine (8x8 inside the cell), finer (4x4 inside that), face, tgt (token)
          -1 where a target does not apply or is not in view.
Everything is computed from rows at or before the moment; enemy units only from rows where the player's ally team
had them in sight (type known) or on radar (a dot, no type).
"""
import heapq
import json
import math
import os
import re
from pathlib import Path

import numpy as np

import ground
import turns
import start_boxes  # noqa: E402

START_BOXES = start_boxes.load()


def boxes_of(path, size):
    """[ally team, left, top, right, bottom] in elmos: where each side may start, as everyone in the lobby sees it (tools/start_boxes.py)."""
    b = START_BOXES.get(Path(path).stem) or {}
    return np.array([[int(a), *((np.array(v) * np.tile(size, 2)) if len(v) == 4 else [*v, *v])] for a, v in b.items()], np.float32).reshape(-1, 5)


VIEWS = Path(os.environ.get("BAR_VIEWS", "G:/bar-ai-archive/views-full"))   # whole games, every order (12-21); views: openings, builders only
FPS = 30
CELL = 512                       # map cells for "where": 512 elmos, then 8x8 of 64, then 4x4 of 16
KINDS = ["own", "ally", "enemy", "enemy_mem", "feature", "spot", "cell", "history", "queue"]
# 12-21 evening: sized for big team games (one player 3,020 units, one game 5,846 in 150 sampled); past a cap the
# cheapest are left out (docs/next-model.md). Before: own 256, ally 192, enemy 192, enemy_mem 96, feature 96, spot 128.
CAP = {"own": 2000, "ally": 10000, "enemy": 10000, "enemy_mem": 5000, "feature": 4000, "spot": 1000, "cell": 1024,
       "history": 24, "queue": 2048}
MAX_OPT = 96
AREA = 1000000                   # an order on a circle, as a kind of its own: AREA + its command
SET_TARGET, RESURRECT, STOP_LAB, DGUN = 34923, 125, 13923, 105
AREA_KINDS = [AREA + c for c in (90, RESURRECT, 40, 20, SET_TARGET)]      # reclaim, resurrect, repair, attack, set target
# 145 fly/land (12-21 night); circles, set target, one wreck resurrected, a lab's stop, dgun at a place (12-22 night)
ORDER_KINDS = ["build", "lab", 10, 2, 40, 25, 1, 90, 50, 45, 0, 5, 15, 16, 20, 115, 145, *AREA_KINDS, SET_TARGET,
               RESURRECT, STOP_LAB, DGUN, "other"]
NRAD = 22                        # a circle's radius in steps of a third of a doubling, from 32 elmos to 4096
TGT_KINDS = (40, 25, 90, 20, SET_TARGET, RESURRECT)     # repair, guard, reclaim, attack, set target, resurrect: a unit or feature as the one param
# The token kinds players' targets fall in, per order (12-21, 20 whole games, scratchpad tgt_kinds.py): attack
# enemies 98.5% + remembered 1.5%; repair own 93% ally 7%; guard own 98% ally 2%; reclaim features 58% own 39% enemy
# 3% ally 0.2%. The model picks a target among these only (no attack on our own units: players never do).
TGT_TOKENS = {SET_TARGET: ("enemy", "enemy_mem"), RESURRECT: ("feature",), DGUN: ("enemy",),
              20: ("enemy", "enemy_mem"), 40: ("own", "ally"), 25: ("own", "ally"),
              90: ("feature", "own", "enemy", "ally")}
STATE_KINDS = (50, 45, 115, 145)     # move state, fire state, repeat, fly/land: a value 0..2 as the one param
QTOK = 1_000_000                 # a queue token's tuid: -(QTOK + builder uid * QSTEP + its place in the queue)
QSTEP = 64                       # more than a recorded queue's 40 items (12-22 night: 8 steps were shown, half of what players queue)
GONE_SIGHT = 0.6                 # a remembered building is gone when a unit had it within this share of its sight (12-22:
                                 # 0.8 / 0.6 / 0.4: 88 / 92 / 95% of gone calls were dead buildings, 8 / 5 / 4% seen again)
SEEN = (30, 330)                 # frames a unit's last row counts as seen now: mobile units come every 10, buildings 300
MODE_BITS = 1 | 2 | 4 | 8 | 16   # shift, ctrl, alt, meta, right-click (12-21: on a lab, right-click takes units out)
NMODE = MODE_BITS + 1
# a gesture's line (docs/gestures.md): spacing between its points, class 0 = one point; a formation's 1..80 = 4 to
# 4096 elmos at 8 steps per doubling (gap_of), a build line's 1..80 = 16 to 1280 elmos on its major axis (build_gap_of)
# direction in 128 steps round (a formation's folded to the first 64); a build line's count
NGAP, NDIR, NSN = 81, 128, 32
NROWS, NACROSS = 32, 80      # a grid (12-23): rows (class 0: one), and the step to the next row, 16 to 640 elmos to either side
SEG_RMS = 32        # points further than this (RMS, elmos) from an evenly spaced straight line are not a line


def gap_class(g):
    return 1 + int(np.clip(np.floor(np.log2(max(g, 4) / 4) * 8), 0, NGAP - 2))


def gap_of(k):
    """Spacing in elmos of gap class k >= 1 (the middle of its step)."""
    return 4 * 2 ** ((k - 1 + 0.5) / 8)


def dir_class(ang, fold):
    a = ang % (np.pi if fold else 2 * np.pi)
    return int(np.floor(a / (2 * np.pi) * NDIR)) % NDIR


def build_gap_of(k):
    """A build line's step in elmos along its major axis, from gap class k >= 1."""
    return 16 * k


def dir_of(k):
    return (k + 0.5) * 2 * np.pi / NDIR


def row_dir(k):
    """A build row's direction from its class. Along the map's axes it is the axis itself: most rows are exactly straight (221 of 389), the lower edge of their
    class, and at its middle the far end of a long row was a square off (review 12-24)."""
    return k * 2 * np.pi / NDIR if k % (NDIR // 4) == 0 else dir_of(k)


def grid_of(pts):
    """(gap class, direction class, buildings a row, rows, across class, first corner) of a rectangle of buildings as BAR lays
    one that is dragged (12-23: half of all buildings players order): row by row, every other row backwards. Places
    may be missing (taken ground: the game leaves them out), up to 40%. None: no such rectangle."""
    if len(pts) < 3:
        return None
    lat = []
    for v in (pts[:, 0], pts[:, 1]):
        u = np.unique(v)
        if len(u) < 2:
            return None
        step = int(np.diff(u).min())
        if step % 16 or step > 640 or ((u - u[0]) % step).any():
            return None
        lat.append((float(u[0]), step, np.round((v - u[0]) / step).astype(int), int(np.round((u[-1] - u[0]) / step)) + 1))
    for ax in (0, 1):       # the rows' axis: nearly always x
        x0, dx, i, m = lat[ax]
        z0, dz, j, k = lat[1 - ax]
        if len(pts) < 0.6 * m * k:
            return None
        for back in (False, True):              # which side of the first row it starts at
            for up in (False, True):            # and which row is the first
                row = k - 1 - j if up else j
                col = np.where((row % 2 == 1) != back, m - 1 - i, i)
                if (np.diff(row * m + col) > 0).all():
                    if m < 2 or dx // 16 > NGAP - 1:
                        return None
                    corner = [0.0, 0.0]
                    corner[ax], corner[1 - ax] = x0 + dx * (m - 1) * back, z0 + dz * (k - 1) * up
                    ang = (np.pi if back else 0.0) if ax == 0 else (-np.pi / 2 if back else np.pi / 2)
                    return dx // 16, dir_class(ang, False), m, k, (dz // 16 - 1) * 2 + (not up), tuple(corner)
    return None


def gesture_key(r):
    """Rows with the same key, given together in one frame, are one gesture: a formation (each unit its own point),
    a line of buildings, or one order to many units. Targets and inserts still differ by their params."""
    npar = int(r[16])
    form = 3 if npar >= 3 else npar
    if form >= 3 and int(r[4]) != 1:
        return (r[0], r[4], r[5], form)
    return (r[0], r[4], r[5], form, *r[8:16])


HISTORY_ROWS = 2048     # the history's gestures are found in the team's last this many order rows (C++ the same)


def history_gestures(rows):
    """The last CAP["history"] gestures in the order rows, one row each: the first row's 17 columns (units' x, z
    their mean), then x, z (the middle of its points' extent, or of its units), its row count and the extent's
    diagonal. Rows are grouped as gesture_key does, consecutive."""
    rows = rows[-HISTORY_ROWS:]
    if not len(rows):
        return np.zeros((0, 21), np.float32)
    npar = rows[:, 16]
    form = np.minimum(npar, 3)
    keyed = (form < 3) | (rows[:, 4] == 1)
    k = np.concatenate([rows[:, [0, 4, 5]], form[:, None], rows[:, 8:16] * keyed[:, None]], 1)
    start = np.concatenate([[0], np.nonzero(np.any(k[1:] != k[:-1], axis=1))[0] + 1])
    start = start[-CAP["history"]:]
    first = start[0]
    rows = rows[first:]
    s = start - first
    n = np.diff(np.append(s, len(rows)))
    pt = rows[:, 16] >= 3
    px = np.where(pt, rows[:, 8], rows[:, 6])
    pz = np.where(pt, rows[:, 10], rows[:, 7])
    x0, x1 = np.minimum.reduceat(px, s), np.maximum.reduceat(px, s)
    z0, z1 = np.minimum.reduceat(pz, s), np.maximum.reduceat(pz, s)
    out = np.zeros((len(s), 21), np.float32)
    out[:, :17] = rows[s]
    out[:, 6] = np.add.reduceat(rows[:, 6], s) / n
    out[:, 7] = np.add.reduceat(rows[:, 7], s) / n
    out[:, 17], out[:, 18] = (x0 + x1) / 2, (z0 + z1) / 2
    out[:, 19] = n
    out[:, 20] = np.hypot(x1 - x0, z1 - z0)
    return out


def line_of(pts, fold):
    """(spacing class, direction class, count) of points in order, or None when they are not an evenly spaced
    straight line. fold: a formation's line has no direction (its units take the nearest slots). Also the place the
    decode starts from: a formation's centre, a build line's first building."""
    n = len(pts)
    c0 = pts.mean(0)
    _, _, vt = np.linalg.svd(pts - c0, full_matrices=False)
    ax = vt[0]
    if not fold:
        d = pts[-1] - pts[0]
        ax = d / max(np.hypot(*d), 1e-6)
    t = (pts - c0) @ ax
    order = np.argsort(t) if fold else np.arange(n)
    even = np.linspace(t[order[0]], t[order[-1]], n)
    line = c0 + np.outer(even, ax) + ((pts - c0) - np.outer(t, ax)).mean(0)
    if np.sqrt(((pts[order] - line) ** 2).sum(1).mean()) > SEG_RMS:
        return None
    if fold:     # a formation: spacing on the log scale, centred on the middle of the fitted segment
        mid = c0 + ax * (t[order[0]] + t[order[-1]]) / 2 + ((pts - c0) - np.outer(t, ax)).mean(0)
        length = abs(t[order[-1]] - t[order[0]])
        return gap_class(length / (n - 1)), dir_class(np.arctan2(ax[1], ax[0]), True), n, (float(mid[0]), float(mid[1]))
    # a build line as BAR lays one: whole 16-elmo steps along its major axis (build_gap_of), from the first
    major = 0 if abs(d[0]) >= abs(d[1]) else 1
    k = int(np.clip(np.floor(abs(d[major]) / (n - 1) / 16 + 0.5), 1, NGAP - 1))
    dk = dir_class(np.arctan2(d[1], d[0]), False)
    # only what the decode gives back (gesture.build_line): snakes and blocks two wide are no line
    c, s = np.cos(row_dir(dk)), np.sin(row_dir(dk))
    mj = 0 if abs(c) >= abs(s) else 1
    sgn = np.sign(c if mj == 0 else s)
    slope = s / c if mj == 0 else c / s
    m = np.arange(n) * build_gap_of(k) * sgn
    dec = np.zeros((n, 2))
    dec[:, mj] = pts[0, mj] + m
    dec[:, 1 - mj] = pts[0, 1 - mj] + np.floor(m * slope / 16 + 0.5) * 16
    if np.hypot(*(dec - pts).T).max() > 16:
        return None
    return k, dk, n, (float(pts[0, 0]), float(pts[0, 1]))


CMD_BUCKET = {-1: 0, 10: 2, 40: 3, 25: 3, 90: 4, 20: 5, 15: 6, 16: 6}   # 0 none, 1 build, 7 other
RAW = 63                         # the D line's stats (v5, 12-21: 33 + 29; v6, 12-21 night: + 1; docs/unit-stats.md)
STAT_NAMES = ["metal", "energy", "buildtime", "health", "speed", "buildpower", "build_range", "range", "ground_dps",
              "aa_dps", "sight", "radar", "sonar", "jam", "metal_make", "metal_extract", "energy_make", "energy_upkeep",
              "wind", "tidal", "convert_e", "convert_eff", "metal_store", "energy_store", "foot_x", "foot_z", "factory",
              "fly", "min_water", "max_water", "max_slope", "cloak", "stealth",
              "aa_range", "sea_dps", "sub_dps", "water_range", "emp_dps", "manual_dps", "manual_range", "fire_energy",
              "aoe", "stock_time", "stock_metal", "stock_energy", "stock_damage", "stock_range", "intercept_range",
              "shield_radius", "shield_power", "armored", "death_damage", "death_aoe", "transport_cap",
              "transport_size", "need_geo", "resurrect", "cloak_cost", "cloak_cost_moving", "hover", "ship", "sub",
              "commander"]   # v6: the game's commander flag (a side that loses all of its commanders loses the game)
# Before slog: fractions the log would flatten (an extractor's 0.001 vs 0.004 of the spot a second, a converter's
# 0.0143 vs 0.0172 metal per energy) are brought to where their differences show. native/src/tokens.h STAT_SCALE.
assert len(STAT_NAMES) == RAW
STAT_SCALE = np.ones(RAW, np.float32)
STAT_SCALE[STAT_NAMES.index("metal_extract")] = 1000
STAT_SCALE[STAT_NAMES.index("convert_eff")] = 100
UNIT_STATS = Path("G:/bar-ai-archive/unit-stats")
_versions = None
_tables = {}


def version_stats(stem):
    """(names, stats) of the stats table of a view's game version (tools/unit_stats.py), or None."""
    global _versions
    if _versions is None:
        _versions = {}
        man = Path("G:/bar-ai-archive/public-replays/manifest.jsonl")
        if man.exists():
            for ln in open(man, encoding="utf-8"):
                try:
                    r = json.loads(ln)
                except ValueError:
                    continue
                if r.get("file") and r.get("game"):
                    _versions[r["file"][:-5]] = r["game"]
    v = _versions.get(stem)
    if v is None:
        return None
    if v not in _tables:
        p = UNIT_STATS / (re.sub(r"[^A-Za-z0-9._-]+", "_", v) + ".npz")
        if p.exists():
            z = np.load(p)
            if list(z["stat_names"])[:V5] == STAT_NAMES[:V5]:
                _tables[v] = ({str(n): i for i, n in enumerate(z["names"])}, z["stats"])
            else:
                _tables[v] = None
        else:
            _tables[v] = None
    return _tables[v]


MATCH = ("metal", "energy", "buildtime", "health", "speed", "buildpower", "sight")
V5 = 62                          # stats v5's count: the per-version tables (tools/unit_stats.py) hold these
COMMANDERS = UNIT_STATS / "commanders.json"     # tools/commander_types.py: commander types and decoys, by name
_coms = None


def commander_types():
    """{"commander": [names], "decoy_for": {decoy name: the name of what it looks like}} (tools/commander_types.py)."""
    global _coms
    if _coms is None:
        _coms = json.loads(COMMANDERS.read_text()) if COMMANDERS.exists() else {"commander": [], "decoy_for": {}}
    return _coms


def commander_flags(st, meta):
    """[types]: the commander stat of a view from before stats v6, by unit name (a lookup for data: the game's rule
    for the type, the same in every version)."""
    names, com = meta.get("names", {}), set(commander_types()["commander"])
    return np.array([float(names.get(str(d)) in com) if d else 0.0 for d in range(len(st))], np.float32)


def looks_like(meta, n):
    """[types]: the type each type shows as to an enemy: a decoy as what it imitates (where this game has that type),
    every other type as itself. By unit name, a lookup for data; the live AI reads the game's decoyfor."""
    names = meta.get("names", {})
    by_name = {v: int(k) for k, v in names.items()}
    out = np.arange(n)
    for d in range(1, n):
        t = commander_types()["decoy_for"].get(names.get(str(d)))
        if t in by_name and by_name[t] < n:
            out[d] = by_name[t]
    return out


def move_limits(meta, raw):
    """[types, 3]: steepest ground (1 - cos), least and most depth a type moves on, by the game's movement classes; -1 in the first
    for what flies or stands. A lookup for data by unit name; the live AI asks the engine."""
    n, speed, fly = len(raw), raw[:, STAT_NAMES.index("speed")], raw[:, STAT_NAMES.index("fly")]
    out = np.tile(np.array([-1, 0, 0], np.float32), (n, 1))
    for d, name in meta.get("names", {}).items():
        lim = ground.limits(name) if int(d) < n and speed[int(d)] > 0 and fly[int(d)] <= 0 else None
        if lim is not None:
            out[int(d)] = lim
    return out


def true_climb(raw, limits):
    """max_slope as the engine moves the unit (12-23: the unit file's own is only for building), in the same terms: the
    rise over 40 elmos."""
    m = (limits[:, 0] >= 0) & (limits[:, 0] < 1)
    raw = raw.copy()
    c = 1 - limits[m, 0].astype(np.float64)
    raw[m, STAT_NAMES.index("max_slope")] = 40 * np.sqrt(1 - c * c) / c
    return raw


def full_stats(st, names, meta):
    """A view's stats with all RAW columns. A view from before stats v5 (33 columns) takes the rest of the v5 stats,
    and the corrected weapon columns, from its version's table, unit by unit, where the unit's own stats agree with
    the table (a game with randomized or modded stats keeps its 33 and zeros). A view from before v6 takes the
    commander flags by name (commander_flags). Returns (stats, how many types have all v5 stats)."""
    if list(names) == STAT_NAMES:
        return st[:, :RAW], len(st)
    out = np.zeros((len(st), RAW), np.float32)
    k = len(names)
    out[:, :k] = st[:, :k]
    if "commander" not in names:
        out[:, STAT_NAMES.index("commander")] = commander_flags(st, meta)
    if k >= V5:
        return out, len(st)
    out[:, [STAT_NAMES.index(c) for c in ("range", "ground_dps", "aa_dps")]] = 0   # the old weapon stats meant something else
    tab = version_stats(meta.get("stem", ""))
    if tab is None:
        return out, 0
    index, tst = tab
    unit_names = meta.get("names", {})
    cols = [STAT_NAMES.index(n) for n in MATCH]
    filled = 0
    for d in range(1, len(st)):
        i = index.get(unit_names.get(str(d)))
        if i is None:
            continue
        a, b = st[d, cols], tst[i, cols]
        if np.all(np.abs(a - b) <= 1e-3 * np.maximum(1.0, np.abs(b))):
            out[d, :V5] = tst[i, :V5]
            filled += 1
    return out, filled
NSTAT = 3 * RAW                  # a unit type: its own stats, then the mean and the max over what it can build
POS_MAX = 1e5                    # a position at or past this is on no map: a resurrect order's target comes as 2^30 (12-21)
# 12-22 night, seven more at the end: an own mover's distance from where it was 10 and 30 s ago (a unit that pushes at a
# slope or a wall looks busy), the way a building faces (x, z), the climb on the easiest way there from the start (spots,
# cells), the way out of a factory (a mark ahead of it), how many builders have a planned building queued; then (the
# missing-inputs review) an own unit's queue length, where its queue ends (x, z from the start; itself if empty), and
# whether it was in the team's last order, so probably still selected
# 12-23, danger, five more: an own unit's enemy fire a second that reaches it now, and that could within SOON seconds; how
# near death that fire puts it, exp(-seconds left / 10); the share of its health its present trip costs (up to 4, / 4); and
# for a map cell the fire that covers its middle. Guns of enemies seen or remembered (Game.danger)
# 12-23 noon, four more: an own builder's or lab's repeat is on; different types it has queued; how far the way through its
# queue is; build orders it got in the last minute (hidden with the history)
# 12-23 afternoon, two more (apexearth's idea): an own building, standing or planned: nearness of the closest other one of
# its side (1 touching, 0 at CLOSE elmos or more between the walls), how many touch it (Game.close)
# 12-23 evening, what a player sees at a glance (apexearth's reports; Game.glance), GLANCE more: which of the side's REACH_N
# groups of movers an own unit is in (same limits of steepness and depth, same connected ground; tools/ground.py); per group the share of the
# ground around a thing, or of a cell, it can stand on; then for own units and cells own army and enemy army known within about
# NEAR elmos and own army lost there lately (metal), and for own units the enemies in sight within its d-gun's reach, within its
# weapons' reach, and how near the closest is
REACH_N, REACH_R, NEAR_SQ, NEAR_N, LOST_S = 8, 8, 128, 7, 180      # groups; squares of 16 each way; the army grid, its squares each way; seconds
# 12-23 night, SENSE more at the very end (Game.senses; apexearth: labs with hundreds queued, one of them on wait, and too few radars): an own
# unit is on wait; minutes its queue takes at its own build power; for own units and cells the share of the ground within COVER_N squares of
# NEAR_SQ that the side's radar, and its sight, reaches now (circles: hills are not counted)
# then (12-23, his commander at 5% health beside their start box, walking on): for own units and cells how near the enemy's start box is, how long ago the
# side last saw that ground (1 never), how many enemies it has in view or on radar near there, blips too (they counted for nothing: no type); for own
# units how near death the fire that could reach it within SOON seconds puts it, and its health in points (opening_net.Reach: how long it lives there)
# 12-24, two more: for own units and cells how near the closest finished lab of the player's own is (1 at it, 0 without one), and for own builders the same from
# where their queue ends (players put 92% of nano turrets within 400 of one, ours 14%: middle 1,841 away, in the lists of builders out on a round of extractors)
SENSE, COVER_N, LAB_NEAR = 11, 2, 512.0
GLANCE = 2 * REACH_N + 6 + SENSE
NEW = 26 + GLANCE                # the 18th to 20th (12-23): health lost in 1 and 5 s, nearness of death at that rate (Game.hurt)
#                         # the 17th (12-23): how far the unit a lab is making has got (works)
CLOSE = 512.0
YOUNG = 10 + GLANCE                        # the newest of them, not yet in the models trained before (opening_net.young_inputs)
SOON, GUN_AGE, TRIP = 5.0, 10.0, 8     # seconds; a moving gun out of view longer than this is not counted; points on a trip
MOVED = (300, 600 + 300)         # frames back
MOVED_MAX = 512.0
FACE_DIR = np.array([[0, 1], [1, 0], [0, -1], [-1, 0]], np.float32)      # the engine's facings: south, east, north, west
FACE_ROWS = 4096                 # a planned building's facing is found in the team's last this many order rows (C++ too)
LAB_COST = (1800, 5000)          # metal: a lab under the first is a first one, under the second an advanced one, above it a gantry
CON_COST = 300                   # metal: a constructor from here up is an advanced one
RECORD = 63                      # scene inputs of how the side has been doing, the last minute and the game so far (Game.record)
QUEUE_ITEMS, SPLICED = 40, 64     # items recorded of a queue; queues at most with orders not yet in them
PRESENT = (10, 15, 16, 20, 21, 25, 40, 90, 105, 125, 130)       # orders a unit is on, by their first params (Game.present)
STATE_CMDS = (45, 50, 115, 145)
STORY = (30, 120, 300, 600)      # seconds back: what the side finished, lost, earned since then and where its commander stood (Game.story; 12-24, apexearth's: memory)
STORY_N = 17 * len(STORY)
PLAN = (60, 120, 300)            # seconds on: what the scene predicts it will finish and lose (Game.plan, training only; apexearth's: a plan)
PLAN_N = 10 * len(PLAN)
AIM_K, AIM_SPAN, AIM_HOLD = 64, 240, 120       # an aim: which of AIM_K typical courses (tools/aims.py) a side takes in the next AIM_SPAN seconds; in play drawn by the
                                 # network every AIM_HOLD seconds and then shown to it (12-24, apexearth's: a plan)
AIM_N = AIM_K + 2                # as scene inputs: which one, how long it has been held, whether one is shown
AIR = 5                          # scene inputs of the enemy's aircraft and what the side has against them (Game.air; 12-25)
AHEAD = 4                        # what the scene predicts of itself a minute on (Game.ahead)
HITS = Path("G:/bar-ai-archive/hits")      # tools/hits.py: every hit of views made before 12-23
HIT_BACK = 330                   # frames of hits read for a unit: its row may be 10 s old
REC_CELL = 512                   # squares for "near": the same and those beside it
DOING = 15                       # scene inputs of what its builders and labs are on, and whether the enemy is AIs (Game.doing)
OWNED = 30                       # scene inputs of what the side owns, lacks and overflows (Game.owned)
WORKS_NEAR = 96                  # elmos from a lab's middle: an unfinished unit this near is the one it makes
OUT_AT = (32, 96)                # elmos ahead of a factory's front wall its way out is marked
F = len(KINDS) + NSTAT + 4 + 4 + 1 + 8 + 2 + 4 + 2 + 1 + 2 + NEW   # then: an own unit flies when idle (12-21 night);
# seconds since its last order and seconds it has been idle (12-22: our constructors stood idle 24-68% of the time, players' 11%)


def keep_dearest(order, cost, cap):
    """`order` (token order) cut to `cap`: past the cap the cheapest are left out (cost: per candidate, None = keep the
    first `cap`), ties by place in `order`; the kept stay in token order. native/src/tokens.cpp nearest() does the same."""
    if len(order) <= cap:
        return order
    if cost is None:
        return order[:cap]
    pos = np.empty(len(order), np.int64)
    pos[order] = np.arange(len(order))
    kept = np.lexsort((pos, -np.asarray(cost, np.float32)))[:cap]
    return kept[np.argsort(pos[kept], kind="stable")]


def order_kind(cmd, nparams):
    if cmd < 0:
        return 0 if nparams >= 3 else 1
    if nparams >= 4 and AREA + cmd in ORDER_KINDS:
        return ORDER_KINDS.index(AREA + cmd)
    if cmd == 20 and nparams == 3:       # at the ground: a circle of the least size (review 12-22: it was "attack" with no target)
        return ORDER_KINDS.index(AREA + 20)
    if cmd == DGUN and nparams < 3:      # at a unit (circles gives it the unit's place, where that is known)
        return len(ORDER_KINDS) - 1
    return ORDER_KINDS.index(cmd) if cmd in ORDER_KINDS else len(ORDER_KINDS) - 1


def rad_class(r):
    """A circle's radius as its class; rad_of: a class's radius."""
    return int(np.clip(np.round(3 * np.log2(max(float(r), 1.0) / 32)), 0, NRAD - 1))


def rad_of(k):
    return 32 * 2.0 ** (k / 3)


def slog(a):
    return np.sign(a) * np.log1p(np.abs(a))


def last_per_uid(rows, uid_col=1):
    """The last row of each uid (rows in frame order)."""
    if len(rows) == 0:
        return rows
    u = rows[::-1, uid_col]
    _, i = np.unique(u, return_index=True)
    return rows[::-1][i]


TIDY_FRAMES = 60    # a remove this close to its item's build finishing is a queue tidy-up, not a choice


def tidy_removes(z):
    """Order rows that tidy a builder's queue, not a player's choice (12-21): removes that took
    nothing, and removes of a build finished within 2 s of them (by that builder or a helper). They are 99% of the
    removes in the recordings (results/opening/2026-12-21-tidy-removes.md); the AI never sends them, and they are
    not in its history (the player's client sends them on its own; an AI runs no such widget). A recording without
    the recorder's remove lines (QR) cannot tell them apart: there every remove is dropped."""
    o = z["orders"]
    tidy = np.zeros(len(o), bool)
    rm = np.nonzero(o[:, 4] == 2)[0]
    if not len(rm):
        return tidy
    if "removed" not in z or "ritems" not in z:
        tidy[rm] = True
        return tidy
    removed, ritems = z["removed"], z["ritems"]
    fin = z["fin"] if "fin" in z else np.zeros((0, 6), np.float32)
    ridx = {(int(r[0]), int(r[1])): i for i, r in enumerate(removed)}
    for i in rm:
        f, team, uid = int(o[i, 0]), int(o[i, 1]), int(o[i, 2])
        r = ridx.get((f, uid))
        if r is None or removed[r, 3] == 0:
            tidy[i] = True
            continue
        it = ritems[removed[r, 2]]
        if it[0] < 0:
            tidy[i] = bool(((fin[:, 3] == team) & (fin[:, 2] == -it[0]) & (np.abs(fin[:, 4] - it[1]) <= 48)
                            & (np.abs(fin[:, 5] - it[2]) <= 48) & (np.abs(fin[:, 0] - f) <= TIDY_FRAMES)).any())
    return tidy


# A widget sets a new unit's states in the frame it appears, before or with its first row (rows come every second); a
# player's order to a unit still being built comes later, 2 to 15 s after. 12-22: every order to an unfinished unit was
# dropped, and with them the first constructor of 43 of 48 sides (queued in the lab while it goes up) and a quarter of
# the constructors' builds (their extractors, lined up before they leave the lab).
AS_IT_APPEARS = 15               # frames after its first row


def first_row(z, uids, frames):
    """Per (uid, frame): the frame of that unit's first row in this life, a large number when it has none yet."""
    u = z["units"]
    key = np.sort(u[:, 1].astype(np.int64) * (1 << 32) + u[:, 0].astype(np.int64))
    uid = uids.astype(np.int64)
    if not len(key):
        return np.full(len(uid), 1 << 31, np.int64)
    i = np.searchsorted(key, uid * (1 << 32) + last_death(z, uids, frames) + 1, side="left")
    i = np.minimum(i, len(key) - 1)
    return np.where(key[i] >> 32 == uid, key[i] & ((1 << 32) - 1), 1 << 31)


CLOAK = 37382                    # BAR's "want cloak" order
LAB_GUARD_FRAMES = 20            # an automatic guard comes this soon after the lab is done


def generated(z):
    """Order rows the player never chose (12-21 order audit, about 24% of whole-game rows): the factory's orders
    handed to a unit the frame it finishes (and widgets acting on that frame), what a unit still being built is set
    to as it appears (see AS_IT_APPEARS), a widget's fight with meta on an immobile builder, inserts the game or a widget
    makes (inner options with the engine's internal bit; inserted stops). Found by their signature until the
    recorder writes each order's sender. In a game the engine does the hand-downs itself and the AI never sends
    the rest, so neither its labels nor its history hold them."""
    z = {k: z[k] for k in ("orders", "units", "fin", "dead", "meta", "stats") if k in z}      # an npz unpacks at every read
    o = z["orders"]
    out = np.zeros(len(o), bool)
    if not len(o):
        return out
    fin = z["fin"] if "fin" in z else np.zeros((0, 6), np.float32)
    dead = z["dead"] if "dead" in z else np.zeros((0, 7), np.float32)
    fins, deaths = {}, {}
    for r in fin:
        fins.setdefault(int(r[1]), []).append(int(r[0]))
    for r in dead:
        deaths.setdefault(int(r[1]), []).append(int(r[0]))
    seen = first_row(z, o[:, 2], o[:, 0])
    for i, r in enumerate(o):
        f, uid = int(r[0]), int(r[2])
        ff = fins.get(uid, ())
        if any(0 <= f - x <= 1 for x in ff):
            out[i] = True               # handed down (or set by a widget) as it finished
            continue
        later = [x for x in ff if x > f]
        if later:
            before = [x for x in ff if x <= f]
            died = [x for x in deaths.get(uid, ()) if x <= f]
            if (not before or (died and max(died) >= max(before))) and f <= seen[i] + AS_IT_APPEARS:
                out[i] = True           # the unit is still being built, and has only just appeared
                continue
    meta = json.loads(str(z["meta"]))
    names = meta.get("stat_names", [])
    if "speed" in names and "buildpower" in names:
        st = z["stats"]
        immobile_builder = (st[:, names.index("speed")] <= 0) & (st[:, names.index("buildpower")] > 0)
        d = np.clip(o[:, 3].astype(int), 0, len(st) - 1)
        out |= (o[:, 4] == 16) & ((o[:, 5].astype(int) & 8) > 0) & immobile_builder[d]
    # BAR's unit_idle_guard: a builder done building a lab, with nothing else queued, guards it (shift, no right button).
    # The AI's client.h does this in a game (12-22)
    if "factory" in names and len(fin):
        st = z["stats"]
        lab = st[np.clip(fin[:, 2].astype(int), 0, len(st) - 1), names.index("factory")] > 0
        g = (o[:, 4] == 25) & (o[:, 16] == 1) & ((o[:, 5].astype(int) & 31) == 1)
        for r in fin[lab]:
            out |= g & (o[:, 8] == r[1]) & (o[:, 0] >= r[0] - 1) & (o[:, 0] <= r[0] + LAB_GUARD_FRAMES)
    # BAR's unit_auto_repair_idle_builders: an idle builder repairs what is near and walks back: a queued repair and a queued
    # move to where it stands, in one frame; its removes after that. cmd_nanoturrets_assist_priority: nano turrets put a
    # repair of a nano turret just started at the front (12-23: 18% of mobile builders' repairs, 22% of nano turrets'). client.h
    if "speed" in names and "buildpower" in names:
        mob = (st[:, names.index("speed")] > 0) & (st[:, names.index("buildpower")] > 0)
        mods, auto = o[:, 5].astype(int) & 31, {}
        for i in np.nonzero(mob[d] & (mods == 1) & (((o[:, 4] == 40) & (o[:, 16] == 1)) | ((o[:, 4] == 10) & (o[:, 16] >= 3)
                            & (np.hypot(o[:, 8] - o[:, 6], o[:, 10] - o[:, 7]) < 40))))[0]:
            auto.setdefault((int(o[i, 0]), int(o[i, 2])), []).append(i)
        started = {}
        for (f, uid), rows in auto.items():
            if {int(o[i, 4]) for i in rows} == {40, 10}:
                out[rows] = True
                started.setdefault(uid, []).append(f)
        for uid, frames in started.items():     # its removes until the player's next order (5 frames over)
            mine, frames, over = np.nonzero(o[:, 2] == uid)[0], sorted(frames), -1
            f0, k = -1, 0
            for i in mine:
                f = o[i, 0]
                while k < len(frames) and frames[k] <= f:
                    f0, over, k = frames[k], 1 << 31, k + 1
                if o[i, 4] == 2 and f0 >= 0 and f <= over + 5:
                    out[i] = True
                elif o[i, 4] != 2 and not out[i] and f > f0 >= 0:
                    over = min(over, f)
        nano = immobile_builder & (st[:, names.index("factory")] <= 0) if "factory" in names else immobile_builder
        near = np.nonzero(nano[d] & (((o[:, 4] == 40) & (o[:, 16] == 1) & (mods == 0)) | ((o[:, 4] == 1) & (o[:, 9] == 40) & (o[:, 10] == 0))))[0]
        if len(near):
            tgt = np.where(o[near, 4] == 40, o[near, 8], o[near, 11]).astype(np.int64)
            u = z["units"]
            is_nano = np.isin(tgt, np.unique(u[nano[np.clip(u[:, 2].astype(int), 0, len(st) - 1)], 1]))
            near, tgt = near[is_nano], tgt[is_nano]
            if len(near):
                out[near[np.abs(first_row(z, tgt, o[near, 0]) - o[near, 0]) <= 30]] = True
    # BAR's cloak widget: a unit told to cloak is set to hold fire, and back when it is told to stop. 12-23: 263 of 265 hold
    # fire orders to commanders came within a second after a cloak order; taught as choices, a commander of ours stood on
    # hold fire from second 47, never cloaked, until it was killed
    cloaks = {}
    for f, uid in o[(o[:, 4] == CLOAK)][:, [0, 2]].astype(np.int64).tolist():
        cloaks.setdefault(uid, []).append(f)
    if cloaks:
        for i in np.nonzero(o[:, 4] == 45)[0]:
            out[i] |= any(0 <= o[i, 0] - f <= FPS for f in cloaks.get(int(o[i, 2]), ()))
    ins = o[:, 4] == 1
    out |= ins & (o[:, 16] >= 3) & (((o[:, 10].astype(np.int64) & 8) > 0) | (o[:, 9] == 0))
    return out


UNIT_COLS = 23                   # a unit row: the view's 14 columns, then fire state, move state, health lost (12-21),
                                 # flies when idle (12-21 night), last order frame, idle since frame (12-22)
NEVER_ORDERED_S = 600            # an own unit never given an order: as if its last order were this many seconds ago
HURT_FRAMES = 150                # health lost over the last 5 seconds
HURT_SLACK = 60                  # the earlier row must be within this many frames more (rows come every 30): a reused id is not compared
FIRE_DEFAULT, MOVE_DEFAULT = 2, 1    # the engine's own: fire at will, maneuver


def last_death(z, uids, frames):
    """Per (uid, frame): the frame that id last died before `frame`, -1 if never (ids are reused after a death)."""
    dead = z["dead"] if "dead" in z else np.zeros((0, 7), np.float32)
    out = np.full(len(uids), -1, np.int64)
    if not len(dead) or not len(uids):
        return out
    dk = np.sort(dead[:, 1].astype(np.int64) * (1 << 32) + dead[:, 0].astype(np.int64))
    uid = uids.astype(np.int64)
    j = np.searchsorted(dk, uid * (1 << 32) + frames.astype(np.int64), side="left") - 1     # strictly before
    ok = (j >= 0) & ((dk[np.clip(j, 0, None)] >> 32) == uid)
    out[ok] = dk[j[ok]] & ((1 << 32) - 1)
    return out


def load_hits(z, path):
    """A view's hits [frame, attacker uid, victim uid, damage] in frame order: its own table, or tools/hits.py's file."""
    f = HITS / Path(path).name
    h = z["hits"] if "hits" in z else np.load(f)["hits"] if f.exists() else np.zeros((0, 4), np.float32)
    return h[np.argsort(h[:, 0], kind="stable")]


def unit_rows(z, chosen=None):
    """The view's unit rows with four columns more, each what that unit's owner could see:
    14 fire state and 15 move state (0..2): the last state order the unit got by its row's frame, every sender
    counted, since the engine itself sends one as a unit is made (the factory's state or the type's own,
    engine Unit.cpp); FIRE_DEFAULT/MOVE_DEFAULT before any. 16 health lost: its health fraction at its last row at
    least HURT_FRAMES earlier minus now, 0 if none or healed. 17 flies when idle: 1 if its last chosen fly/land
    order (chosen_orders, which leaves out the air plant's land) said fly. The live AI keeps the same per unit
    (native/ai/reader.cpp); native_live_check compares the two. chosen: chosen_orders(z), if made already."""
    u = z["units"]
    out = np.zeros((len(u), UNIT_COLS), np.float32)
    out[:, :u.shape[1]] = u
    out[:, 14], out[:, 15] = FIRE_DEFAULT, MOVE_DEFAULT
    if not len(u):
        return out
    o = z["orders"]
    if chosen is None:
        chosen = chosen_orders(z)
    born = last_death(z, u[:, 1], u[:, 0])         # the id's last death before each row: orders before it were another unit's
    for col, cmd, src in ((14, 45, o), (15, 50, o), (17, FLY, chosen)):
        s = src[(src[:, 4] == cmd) & (src[:, 16] >= 1)]
        if not len(s):
            continue
        s = s[np.lexsort((s[:, 0], s[:, 2]))]                         # by uid, then frame (stable: order kept)
        key_s = s[:, 2].astype(np.int64) * (1 << 32) + s[:, 0].astype(np.int64)
        key_u = u[:, 1].astype(np.int64) * (1 << 32) + u[:, 0].astype(np.int64)
        i = np.searchsorted(key_s, key_u, side="right") - 1            # last order at or before the row's frame
        ok = (i >= 0) & (s[np.clip(i, 0, None), 2] == u[:, 1])
        ok &= s[np.clip(i, 0, None), 0] > born          # an order to a unit that died before (its id now reused): not this one
        v = s[i[ok], 8]
        out[ok, col] = (v == 0) if cmd == FLY else np.clip(v, 0, 2)
    idx = np.lexsort((u[:, 0], u[:, 1]))                               # rows by uid, then frame
    uid, fr = u[idx, 1].astype(np.int64), u[idx, 0].astype(np.int64)
    hp = np.clip(u[idx, 8], 0, 1)                                       # a crashing plane goes below 0
    key = uid * (1 << 32) + fr
    j = np.searchsorted(key, uid * (1 << 32) + fr - HURT_FRAMES, side="right") - 1
    ok = (j >= 0) & (uid[np.clip(j, 0, None)] == uid) & (fr[np.clip(j, 0, None)] >= fr - HURT_FRAMES - HURT_SLACK)
    lost = np.zeros(len(idx), np.float32)
    lost[ok] = np.maximum(hp[j[ok]] - hp[ok], 0)
    out[idx, 16] = lost
    since_and_idle(z, u, out, chosen[~saved_fly(chosen)], born, idx)
    # 20, 21: elmos from where it was 10 and 30 s ago; -1 without a row then
    for col, back in zip((20, 21), MOVED):
        j = np.searchsorted(key, uid * (1 << 32) + fr - back, side="right") - 1
        jc = np.clip(j, 0, None)
        ok = (j >= 0) & (uid[jc] == uid) & (fr[jc] >= fr - back - HURT_SLACK)
        far = np.full(len(idx), -1, np.float32)
        a, b = idx[ok], idx[jc[ok]]
        far[ok] = np.sqrt((u[a, 4] - u[b, 4]) ** 2 + (u[a, 5] - u[b, 5]) ** 2)
        out[idx, col] = far
    out[:, 22] = facings(z, u)
    return out


def facings(z, u):
    """Per unit row: a building's facing 0..3 as its build order gave it, -1 for what moves and where none is found. The last
    order for that place given before the building was first seen (12-25, tools/data_audit.py: the last of the whole game was
    taken, so one built again turned round later on already faced the new way: a look into the future)."""
    o = z["orders"]
    names, st = json.loads(str(z["meta"]))["stat_names"], z["stats"]
    d = np.clip(u[:, 2].astype(np.int64), 0, len(st) - 1)
    still = np.nonzero((st[d, names.index("speed")] <= 0) & (u[:, 2] > 0))[0]
    out = np.full(len(u), -1, np.float32)
    b, k = o[(o[:, 4] < 0) & (o[:, 16] >= 4)], o[(o[:, 4] == 1) & (o[:, 9] < 0) & (o[:, 16] >= 7)]
    at = {}
    for r in sorted(b[:, [0, 1, 4, 8, 10, 11]].tolist() + k[:, [0, 1, 9, 11, 13, 14]].tolist(), key=lambda r: r[0]):
        at.setdefault((int(r[1]), int(-r[2]), int(r[3]) // 16, int(r[4]) // 16), []).append((r[0], int(r[5]) % 4))
    if not len(still) or not at:
        return out
    # one building: its id since that id's last death (ids are used again), its side, type and place
    w = u[still]
    key = np.column_stack([w[:, [3, 2, 4, 5, 1]].astype(np.int64), last_death(z, w[:, 1], w[:, 0]).astype(np.int64)])
    q, inv = np.unique(key, axis=0, return_inverse=True)
    inv = inv.ravel()
    since = np.full(len(q), np.inf)
    np.minimum.at(since, inv, w[:, 0].astype(np.float64))
    f = np.full(len(q), -1, np.float32)
    for i, (t, dd, x, y) in enumerate(q[:, :4].tolist()):
        for ex_, ez_ in ((0, 0), (-8, 0), (0, -8), (-8, -8), (8, 0), (0, 8), (8, 8), (8, -8), (-8, 8)):
            v = [a for h, a in at.get((t, dd, (x + ex_) // 16, (y + ez_) // 16), ()) if h <= since[i]]
            if v:
                f[i] = v[-1]
                break
    out[still] = f[inv]
    return out


def climbs(h, step, sx, sz):
    """Per square of the height map: the steepest step (rise over run) on the way there from (sx, sz) whose steepest step
    is the least: what a player reads off the map before sending something that cannot climb. C++ the same (tokens.cpp)."""
    nz, nx = h.shape
    best = np.full(nz * nx, np.inf)
    hl = h.ravel().astype(np.float64).tolist()
    a = min(nz - 1, max(0, int(sz // step))) * nx + min(nx - 1, max(0, int(sx // step)))
    b = best.tolist()
    b[a] = 0.0
    todo = [(0.0, a)]
    far = step * math.sqrt(2.0)
    while todo:
        c0, i = heapq.heappop(todo)
        if c0 > b[i]:
            continue
        z, x = divmod(i, nx)
        for dz in (-1, 0, 1):
            if not 0 <= z + dz < nz:
                continue
            for dx in (-1, 0, 1):
                if (dz or dx) and 0 <= x + dx < nx:
                    j = i + dz * nx + dx
                    c = max(c0, abs(hl[j] - hl[i]) / (far if dz and dx else step))
                    if c < b[j]:
                        b[j] = c
                        heapq.heappush(todo, (c, j))
    return np.minimum(np.array(b), 1.0).reshape(nz, nx)


def idle_cols(f, last_order, idle_since):
    """An own unit's two timing token columns at frame f (12-22), from unit_rows' 18 and 19: slog(seconds since its
    last order, NEVER_ORDERED_S if none) / 5 and slog(seconds it has been idle, 0 when busy) / 5. float64, as the
    C++ tokenizer (native/src/tokens.cpp idle_tok)."""
    since = np.where(last_order >= 0, (f - last_order.astype(np.float64)) / FPS, NEVER_ORDERED_S)
    idle = np.where(idle_since >= 0, (f - idle_since.astype(np.float64)) / FPS, 0.0)
    return np.stack([np.log1p(np.maximum(since, 0)) / 5, np.log1p(np.maximum(idle, 0)) / 5], 1)


def since_and_idle(z, u, out, chosen, born, idx):
    """unit_rows' columns 18 and 19 (12-22). 18: the frame of the unit's last chosen order at or before its row's
    frame, since it was made; -1 if none. 19: the frame since which it has been idle, -1 when busy: a unit that takes
    orders (speed or build power) with no current order (column 11 -1) and an empty build queue (its latest queue
    line strictly before the row, since it was made; none: empty), over its consecutive rows. The live AI keeps the
    same (native/ai/reader.cpp push_unit); native_live_check compares them for own units."""
    out[:, 18] = -1
    out[:, 19] = -1
    key_u = u[:, 1].astype(np.int64) * (1 << 32) + u[:, 0].astype(np.int64)
    if len(chosen):
        s = chosen[np.lexsort((chosen[:, 0], chosen[:, 2]))]
        key_s = s[:, 2].astype(np.int64) * (1 << 32) + s[:, 0].astype(np.int64)
        i = np.searchsorted(key_s, key_u, side="right") - 1
        ok = (i >= 0) & (s[np.clip(i, 0, None), 2] == u[:, 1]) & (s[np.clip(i, 0, None), 0] > born)
        out[ok, 18] = s[i[ok], 0]
    names = json.loads(str(z["meta"]))["stat_names"]
    st = z["stats"]
    takes = (st[:, names.index("speed")] > 0) | (st[:, names.index("buildpower")] > 0)
    d = np.clip(u[:, 2].astype(np.int64), 0, len(st) - 1)
    empty = np.ones(len(u), bool)
    q = z["queues"] if "queues" in z else np.zeros((0, 5))
    if len(q):
        q = q[np.lexsort((q[:, 0], q[:, 1]))]
        key_q = q[:, 1].astype(np.int64) * (1 << 32) + q[:, 0].astype(np.int64)
        j = np.searchsorted(key_q, key_u, side="left") - 1                    # strictly before the row
        jc = np.clip(j, 0, None)
        ok = (j >= 0) & (q[jc, 1] == u[:, 1]) & (q[jc, 0] > born)
        empty[ok] = q[jc[ok], 2] == 0
    idle = takes[d] & (u[:, 2] >= 0) & (u[:, 9] >= 1) & (u[:, 11] == -1) & empty     # finished (review 12-22)
    # runs of idle rows, per uid and life, in frame order (idx: rows by uid, then frame)
    iu, life, fr = u[idx, 1], born[idx], u[idx, 0]
    ii = idle[idx]
    prev = np.zeros(len(idx), bool)
    prev[1:] = ii[:-1] & (iu[1:] == iu[:-1]) & (life[1:] == life[:-1])
    start = np.where(ii & ~prev, np.arange(len(idx)), 0)
    start = np.maximum.accumulate(start)
    out[idx, 19] = np.where(ii, fr[start], -1)


def not_chosen(z):
    """Every order row that is not a player's choice: tidy removes and generated rows (fly/land: see chosen_orders)."""
    return tidy_removes(z) | generated(z)


FLY = 145                        # the fly/land order: 0 fly, 1 land when idle (engine AirCAI.cpp)


def fly_orders(z, gen):
    """Fly/land orders as the player chose them (12-21 night, results/opening/2026-12-21-planes-land.md): per order
    row, kept or not, and the frame it counts from. An air plant hands each plane it begins its own setting
    (the game's unit_air_plants.lua; a plant starts on land), and a player's saved default for the type follows a
    few frames later. The plant's hand-down on land (a life's first, given while the plane is unfinished) is the
    game's: dropped. On fly it is the player's (he set the plant's button), and so is a saved default: both kept.
    One given before the plane has a unit row counts from just after its first row (that life's, before it dies),
    when a player (and the AI) first sees it; two moved to the same row are one. Values other than 0 and 1 dropped.
    gen: generated(z) (kept for the caller's mask; review 12-21: it misses planes never finished)."""
    o = z["orders"]
    keep = np.zeros(len(o), bool)
    frame = o[:, 0].copy()
    m = np.nonzero((o[:, 4] == FLY) & (o[:, 16] >= 1) & ((o[:, 8] == 0) | (o[:, 8] == 1)))[0]
    if not len(m):
        return keep, frame
    u = z["units"]
    key_u = np.sort(u[:, 1].astype(np.int64) * (1 << 32) + u[:, 0].astype(np.int64))
    fin = z["fin"] if "fin" in z else np.zeros((0, 6), np.float32)
    dead = z["dead"] if "dead" in z else np.zeros((0, 7), np.float32)
    fins, deaths = {}, {}
    for r in fin:
        fins.setdefault(int(r[1]), []).append(int(r[0]))
    for r in dead:
        deaths.setdefault(int(r[1]), []).append(int(r[0]))
    born = last_death(z, o[m, 2], o[m, 0])
    lives, moved = set(), set()
    for i, b in zip(m, born):
        uid, f, b = int(o[i, 2]), int(o[i, 0]), int(b)
        first = (uid, b) not in lives
        lives.add((uid, b))
        done = any(b < x <= f for x in fins.get(uid, ()))
        if first and o[i, 8] == 1 and not done:
            continue                                   # the plant's land: the game's
        end = min([x for x in deaths.get(uid, ()) if x > b] or [1 << 31])      # this life's death
        j = np.searchsorted(key_u, uid * (1 << 32) + f, side="left") - 1      # its last row before f
        if j >= 0 and key_u[j] >> 32 == uid and (key_u[j] & 0xFFFFFFFF) > b:
            keep[i] = True                             # seen already: counts from its frame
            continue
        j += 1                                         # its first row at or after f
        if j < len(key_u) and key_u[j] >> 32 == uid and (key_u[j] & 0xFFFFFFFF) < end:
            at = int(key_u[j] & 0xFFFFFFFF) + 1
            if (uid, at, int(o[i, 8])) in moved:
                continue                               # the plant's fly and a saved default: one order
            moved.add((uid, at, int(o[i, 8])))
            keep[i] = True
            frame[i] = at
    return keep, frame


def saved_fly(o):
    """Rows of chosen orders o that only give a plane its type's setting again (12-25): a player's saved fly/land goes to every new plane, one order each, 6-10% of all decisions from
    minute 20 on, though chosen once. A decision only where the value differs from the last one that player's planes of the type were given (land before any: the plants' own).
    In play the AI's client gives the setting to each new plane (native/ai/client.h). The planes' own column 17 is made before these go."""
    out, last = np.zeros(len(o), bool), {}
    m = np.nonzero(o[:, 4] == FLY)[0]
    for i in m:
        k, v = (int(o[i, 1]), int(o[i, 3])), float(o[i, 8])
        p = last.get(k, (-1.0, 1.0, 1.0))        # frame, its value, the value before that frame: planes in one press stay together
        before = p[2] if p[0] == o[i, 0] else p[1]
        out[i] = v == before
        last[k] = (float(o[i, 0]), v, before)
    return out


FRONT = 8       # mods bit "space held": the order goes to the front of the queue


def front_orders(o):
    """Inserts (cmd 1: queue place, the order, its options, its params) as the order itself with space held, which is
    how a player gives one. 12-22: as a kind of their own a third of them (repair, move, reclaim) had no label, play
    made every one a building, and the history showed neither what was put in front nor where. Space on other orders
    changes nothing in their queue: the bit is cleared there."""
    o = o.copy()
    mods = o[:, 5].astype(np.int64) & ~FRONT
    ins = (o[:, 4] == 1) & (o[:, 16] >= 3)
    r, opt = o[ins], o[ins, 10].astype(np.int64)         # engine option bits: right 16, shift 32, ctrl 64, alt 128
    mods[ins] = FRONT | (opt & 16) | (opt >> 5 & 1) | (opt >> 6 & 1) << 1 | (opt >> 7 & 1) << 2
    r[:, 4] = r[:, 9]
    r[:, 8:13], r[:, 13:16] = r[:, 11:16].copy(), 0
    r[:, 16] -= 3
    o[ins] = r
    o[:, 5] = mods
    return o


SURRENDER = 15                   # seconds at the end of a lost game that are not learned (Game.surrenders)


def unseen_states(z, o):
    """State orders to a unit with no row yet (12-22): its owner's widgets set them as it appears. No unit could be
    labelled for them, and in play another one was picked."""
    u = z["units"]
    key = np.sort(u[:, 1].astype(np.int64) * (1 << 24) + u[:, 0].astype(np.int64))
    k = o[:, 2].astype(np.int64) * (1 << 24) + o[:, 0].astype(np.int64)
    i = np.searchsorted(key, k, side="right") - 1
    seen = (i >= 0) & (key[np.maximum(i, 0)] > k - 330) if len(key) else np.zeros(len(o), bool)
    return np.isin(o[:, 4], STATE_KINDS) & ~seen


SENDERS = Path("G:/bar-ai-archive/senders")      # who sent each order (tools/senders.py), one file per view
WIDGET = (14, 15)                # sent unit by unit, by a widget
JUST_FINISHED = 30               # frames after a unit is finished in which a widget sets the player's saved states
PATH_GAP = 15                    # frames between two places of one drawn path


def nobodys(z, snd):
    """Order rows no player chose, by who sent them (12-22, results/opening/2026-12-22-order-mechanisms.md): those that
    left no computer (the game's: a dying unit's stop, a solar closing, what stop-production makes of itself), and those
    a widget sends on its own: marked internal (idle builders' repairs), removes, stops, waits on builders and labs,
    saved states of a unit just finished, nano turrets' repairs without the right button, and a builder's whole queue
    given again (cmd_no_duplicate_orders: with shift that cancels it)."""
    o, src, opt = z["orders"], snd["src"], snd["opt"].astype(np.int64)
    c, w = o[:, 4].astype(np.int64), np.isin(src, WIDGET)
    names, st = json.loads(str(z["meta"]))["stat_names"], z["stats"]
    d = np.clip(o[:, 3].astype(int), 0, len(st) - 1)
    builds, still = st[d, names.index("buildpower")] > 0, st[d, names.index("speed")] <= 0
    out = (src == 0) | (w & (c != 1) & ((opt & 8) > 0)) | (w & np.isin(c, (0, 2))) | (w & (c == 5) & builds)
    out |= w & np.isin(c, (25, 40)) & builds & still & ((opt & 16) == 0)
    fins = {}
    for r in z["fin"]:
        fins.setdefault(int(r[1]), []).append(int(r[0]))
    for i in np.nonzero(w & np.isin(c, (45, 50)))[0]:
        out[i] |= any(0 <= o[i, 0] - x <= JUST_FINISHED for x in fins.get(int(o[i, 2]), ()))
    # a queue given again: every build of that frame is one the unit has queued already
    runs = {}
    for i in np.nonzero((src == 14) & (c < 0) & (o[:, 16] >= 3) & ((o[:, 5].astype(np.int64) & 1) > 0) & ~still)[0]:
        runs.setdefault((int(o[i, 0]), int(o[i, 2])), []).append(i)
    if runs:
        q, it, byu = z["queues"], z["qitems"], {}
        for j, r in enumerate(q):
            byu.setdefault(int(r[1]), []).append(j)
        for (f, uid), ix in runs.items():
            js = byu.get(uid, [])
            k = int(np.searchsorted(q[js, 0], f)) - 1 if js else -1
            if k < 0:
                continue
            a, n = int(q[js[k], 3]), int(q[js[k], 4])
            h = it[a:a + n]
            if all(((h[:, 0] == o[i, 4]) & (np.abs(h[:, 1] - o[i, 8]) <= 16) & (np.abs(h[:, 2] - o[i, 10]) <= 16)).any()
                   for i in ix):
                out[ix] = True
    return out


LIST_MIN = 4                     # targets a widget gives one unit in one frame: from this many on, a circle was drawn


def circles(z, snd, o, src):
    """The kept order rows o (their senders src) with the player's circles as he drew them (12-22 night): area attacks
    and set targets from the replay file (the recorder hears only what the game makes of them), and a widget's list of
    single reclaims, repairs or resurrects in one frame (its circle on one kind of wreck) as the circle round them."""
    drop, new = np.zeros(len(o), bool), []
    h = snd["hidden"]
    h = h[(h[:, 3] == 11) & (((h[:, 2] == 20) & (h[:, 5] == 4)) | (np.isin(h[:, 2], (34922, 34923)) & np.isin(h[:, 5], (1, 4))))]
    h = h[(h[:, 5] == 1) | (h[:, 9] >= 8)]
    u = z["units"]
    ukey = u[:, 1].astype(np.int64) * (1 << 24) + u[:, 0].astype(np.int64)
    by = np.argsort(ukey, kind="stable")
    ukey = ukey[by]
    o = o.copy()
    five = np.isin(o[:, 4], (90, 125, 40)) & (o[:, 16] == 5)      # the thing under the cursor, then the circle
    o[five, 8:12], o[five, 12], o[five, 16] = o[five, 9:13], 0, 4
    for i in np.nonzero((o[:, 4] == DGUN) & np.isin(o[:, 16], (1, 2)))[0]:      # a dgun at a unit: at its place
        k = int(o[i, 8]) * (1 << 24) + int(o[i, 0])
        j = int(np.searchsorted(ukey, k, side="right")) - 1
        if j >= 0 and k - 330 <= ukey[j]:
            o[i, 8:16] = 0
            o[i, 8], o[i, 10], o[i, 16] = np.round(u[by[j], 4]), np.round(u[by[j], 5]), 3
    area = set()
    for r in h:
        f, uid, c, op, n = int(r[0]), int(r[1]), int(r[2]), int(r[4]), int(r[5])
        j = int(np.searchsorted(ukey, uid * (1 << 24) + f, side="right")) - 1
        if j < 0 or ukey[j] < uid * (1 << 24) + f - 330 or ukey[j] >> 24 != uid:
            continue
        w = u[by[j]]
        mods = (op >> 5 & 1) | (op >> 6 & 1) << 1 | (op >> 7 & 1) << 2 | (op >> 2 & 1) << 3 | (op >> 4 & 1) << 4
        row = np.zeros(17, o.dtype)
        row[:8] = f, w[3], uid, w[2], 20 if c == 20 else SET_TARGET, mods, w[4], w[5]
        row[8:8 + n], row[16] = np.round(r[6:6 + n]), n
        new.append(row)
        if c == 20:
            area.add((f, uid))
    if area:
        drop |= (o[:, 4] == 20) & np.array([(int(r[0]), int(r[2])) in area for r in o], bool)
    m = np.nonzero(np.isin(src, WIDGET) & np.isin(o[:, 4], (90, 40, RESURRECT)) & (o[:, 16] == 1))[0]
    lists = {}
    for i in m:
        lists.setdefault((int(o[i, 0]), int(o[i, 2]), int(o[i, 4])), []).append(i)
    at = None
    for (f, uid, c), ix in lists.items():
        if len(ix) < LIST_MIN:
            continue
        if at is None:
            top = json.loads(str(z["meta"])).get("max_units", 32000)
            at = {int(r[0]) + top: (r[1], r[2]) for r in z["feats"]}
        p = []
        for i in ix:
            t = int(o[i, 8])
            if t in at:
                p.append(at[t])
            else:
                j = int(np.searchsorted(ukey, t * (1 << 24) + f, side="right")) - 1
                if j >= 0 and ukey[j] >> 24 == t:
                    p.append((u[by[j], 4], u[by[j], 5]))
        if len(p) < LIST_MIN:
            continue
        p = np.array(p, np.float64)
        mid = (p.min(0) + p.max(0)) / 2
        row = o[ix[0]].copy()
        row[8:16] = 0
        row[8], row[10], row[11], row[16] = round(mid[0]), round(mid[1]), round(np.hypot(*(p - mid).T).max() + 16), 4
        new.append(row)
        drop[ix] = True
    # one press that a widget made into a target for each unit (12-25: 170 presses with hundreds of fighters were learned as 22,700 attacks of one plane, 7% of all decisions
    # of 60 games, in three of them): the units it went to, attacking the circle round those targets
    m = np.nonzero((o[:, 4] == 20) & (o[:, 16] == 1) & np.isin(src, WIDGET) & ~drop)[0]
    swarms = {}
    for i in m:
        swarms.setdefault((int(o[i, 0]), int(o[i, 1])), []).append(i)
    for (f, _), ix in swarms.items():
        if len({int(o[i, 2]) for i in ix}) < LIST_MIN or len({int(o[i, 8]) for i in ix}) < 2:
            continue
        p = []
        for t in {int(o[i, 8]) for i in ix}:
            j = int(np.searchsorted(ukey, t * (1 << 24) + f, side="right")) - 1
            if j >= 0 and ukey[j] >> 24 == t:
                p.append((u[by[j], 4], u[by[j], 5]))
        if len(p) < 2:
            continue
        p = np.array(p, np.float64)
        mid, seen = (p.min(0) + p.max(0)) / 2, set()
        for i in ix:
            if int(o[i, 2]) not in seen:
                seen.add(int(o[i, 2]))
                row = o[i].copy()
                row[5], row[8:16] = o[ix[0], 5], 0
                row[8], row[10], row[11], row[16] = round(mid[0]), round(mid[1]), round(np.hypot(*(p - mid).T).max() + 16), 4
                new.append(row)
        drop[ix] = True
    return np.concatenate([o[~drop], np.array(new, o.dtype).reshape(-1, o.shape[1])])


def drawn_paths(o):
    """One unit's move drawn as a path (cmd_customformations2 sends a move, then moves with shift every 50 elmos or so)
    as one move to its end, at the time it began: 12-22, it was learned as one click per place, 10% of all decisions
    in the first five minutes."""
    o = o.copy()
    keep = np.ones(len(o), bool)
    at = {}                      # uid: row of its path's first move, frame of the latest
    for i in np.nonzero((o[:, 4] == 10) | (o[:, 4] < 0))[0]:
        uid, f = int(o[i, 2]), int(o[i, 0])
        p = at.get(uid)
        path = o[i, 4] == 10 and o[i, 16] in (4, 6)       # some game versions send four values (review 12-22)
        if path and int(o[i, 5]) & 1 and p and f - p[1] <= PATH_GAP:
            o[p[0], 8:14], o[p[0], 16] = o[i, 8:14], o[i, 16]
            keep[i], p[1] = False, f
        elif path:
            at[uid] = [i, f]
        else:
            at.pop(uid, None)
    return o[keep]


def chosen_orders(z, real=False, snd=None):
    """The order rows a player chose, by frame: not_chosen left out, fly/land orders as fly_orders keeps them, inserts
    as front_orders. real: also each row's frame in the recording (split_builds moves some later). snd: the
    recording's senders (tools/senders.py), when there are any."""
    o = z["orders"].copy()
    gen = generated(z)
    keep = ~(tidy_removes(z) | gen)
    if snd is not None:
        keep &= ~nobodys(z, snd)
    if "chosen" in z:        # our own games: only what the network chose (tools/own_lessons.py); every row still counts for the units' states
        keep &= z["chosen"].astype(bool)
    fk, fr = fly_orders(z, gen)
    fly = o[:, 4] == FLY
    keep[fly] = fk[fly]
    o[:, 0] = fr
    o = o[keep]
    if snd is not None:
        o = circles(z, snd, o, snd["src"][keep])
    o = front_orders(o[~unseen_states(z, o)])
    o = o[np.argsort(o[:, 0], kind="stable")]
    if snd is not None:
        o = drawn_paths(o)
    o = split_builds(np.concatenate([o, o[:, :1]], 1))
    return (o[:, :17], o[:, 17]) if real else o[:, :17]


PAIR_STEP = 128          # two buildings no further apart than this are a row of two; further, two singles


def build_runs(pts):
    """[(start, end)]: the points of one group of buildings, in the order given, cut into what one order of ours can
    say: rows as line_of reads them (2 to NSN + 1 buildings) and single buildings."""
    out, i, n = [], 0, len(pts)
    while i < n:
        j = i + 1
        if j < n:
            step = pts[j] - pts[i]
            j += 1
            while j < n and j - i <= NSN and np.abs(pts[j] - pts[j - 1] - step).max() <= 16:
                j += 1
            if (j - i == 2 and np.abs(step).max() > PAIR_STEP) or line_of(pts[i:j].astype(np.float64), False) is None:
                j = i + 1
        out.append((i, j))
        i = j
    return out


def split_builds(o):
    """The order rows with every group of buildings that is not one row cut into rows and singles (build_runs), each a
    frame after the one before, as our AI gives them; what the team ordered next is moved behind them. 12-22: a
    rectangle, a blueprint or three extractors at once was one order whose shape had no label, so only its first
    building was learned: 55% of what players place (results/opening/2026-12-22-one-game.md)."""
    o = o.copy()
    build = (o[:, 4] < 0) & (o[:, 16] >= 3)
    for team in np.unique(o[build, 1]):
        at = np.nonzero(o[:, 1] == team)[0]
        r = o[at]
        new = np.concatenate([[True], (r[1:, 0] != r[:-1, 0]) | (r[1:, 4] != r[:-1, 4]) | (r[1:, 5] != r[:-1, 5]) |
                              ((r[1:, 16] >= 3) != (r[:-1, 16] >= 3))])
        start = np.nonzero(new)[0]
        end = np.append(start[1:], len(r))
        floor = -1.0        # the frame the team's next order may have at the earliest
        for a, b in zip(start, end):
            f = max(r[a, 0], floor)
            r[a:b, 0] = f
            floor = f
            if b - a < 2 or r[a, 4] >= 0 or r[a, 16] < 3:
                continue
            _, first, inv = np.unique(r[a:b][:, [8, 10]], axis=0, return_index=True, return_inverse=True)
            if len(first) < 2:
                continue
            rank = np.argsort(np.argsort(first))        # each point's place in the order given
            pt = rank[inv.ravel()]
            pts = r[a:b][np.sort(first)][:, [8, 10]].astype(np.float64)
            if grid_of(pts) is not None and (len(pts) > NSN + 1 or line_of(pts, False) is None):
                continue               # a rectangle is one order (12-23)
            runs = build_runs(pts)
            if len(runs) < 2:
                continue
            run = np.zeros(len(first), int)
            for k, (i, j) in enumerate(runs):
                run[i:j] = k
            q = r[a:b][np.argsort(run[pt], kind="stable")]
            q[:, 0] = f + np.sort(run[pt])
            r[a:b] = q
            floor = f + len(runs)
        o[at] = r
    return o[np.argsort(o[:, 0], kind="stable")]


class Game:
    def __init__(self, path, turn=0):
        """turn (training): 0..7, the game mirrored or turned round (tools/turns.py)."""
        z = np.load(path)
        sf = SENDERS / Path(path).name
        self.senders = dict(np.load(sf)) if sf.exists() else None
        z, self.senders = turns.turned(z, turn, self.senders)
        self.meta = json.loads(str(z["meta"]))
        self.teams = {int(k): v for k, v in self.meta["teams"].items()}
        self.allies = self.meta["allies"]
        st = z["stats"]
        names = self.meta["stat_names"]
        self.raw, self.stats_filled = full_stats(st, names, self.meta)
        self.limits = move_limits(self.meta, self.raw)
        self.raw = true_climb(self.raw, self.limits)
        self.ground, self._share = turns.ground(ground.of(self.meta.get("map") or Path(path).stem.split("_")[2]), turn), {}
        own = slog(self.raw * STAT_SCALE).astype(np.float32) / 5.0
        self.stat = np.zeros((len(st), NSTAT), np.float32)
        self.stat[:, :RAW] = own
        self.is_builder = st[:, names.index("buildpower")] > 0
        self.takes_orders = self.is_builder | (st[:, names.index("speed")] > 0)   # own tokens keep these first
        self.seen_for = np.where(st[:, names.index("speed")] > 0, SEEN[0], SEEN[1])
        self.opts = {}
        for b, d in z["opts"]:
            self.opts.setdefault(int(b), []).append(int(d))
        for b, ds in self.opts.items():     # what a lab or constructor makes is part of what it is
            self.stat[b, RAW:2 * RAW] = own[ds].mean(0)
            self.stat[b, 2 * RAW:] = own[ds].max(0)
        self.looks = looks_like(self.meta, len(st))     # an enemy decoy shows as what it imitates
        self.orders, self.oreal = chosen_orders(z, real=True, snd=self.senders)
        self.units = unit_rows(z, self.orders)     # + fire state, move state, health lost (12-21), flies (night)
        again = saved_fly(self.orders)
        self.orders, self.oreal = self.orders[~again], self.oreal[~again]
        self.ufr = np.ascontiguousarray(self.units[:, 0], np.float64)   # a strided column made searchsorted 3,000x slower
        self.hits, self.dead = load_hits(z, path), z["dead"]
        self.gave_up = self.surrenders()
        cut = np.array([r[0] >= self.gave_up.get(int(r[1]), 1 << 30) for r in self.orders], bool)
        if cut.any():
            self.orders, self.oreal = self.orders[~cut], self.oreal[~cut]
        # a wait given to a lab or a builder is not taught (12-23: ours gave 51 in 48 sides, players 3 in 60; one shut a lab in for two minutes). Whether a
        # unit is on wait is still an input
        d = self.orders[:, 3].astype(int)
        cut = (self.orders[:, 4] == 5) & ((self.raw[d, STAT_NAMES.index("factory")] > 0) | (self.raw[d, STAT_NAMES.index("buildpower")] > 0))
        if cut.any():
            self.orders, self.oreal = self.orders[~cut], self.oreal[~cut]
        self.oreal_of = {int(t): self.oreal[self.orders[:, 1] == t] for t in np.unique(self.orders[:, 1])}
        self.econ, self.fin = z["econ"], z["fin"] if "fin" in z else np.zeros((0, 6), np.float32)
        o = z["orders"]      # every repeat order, a widget's too: it is how the lab stands (chosen_orders leaves those out)
        self.repeats = o[(o[:, 4] == 115) & (o[:, 16] >= 1)][:, [0, 2, 8]].astype(np.float64)

        self.feats = z["feats"]
        self.spots = z["spots"]
        self.queues, self.qitems = z["queues"], z["qitems"]
        self.dead = z["dead"]
        self._sorts = None
        self._aims = {}
        self._past = None                  # Game.past
        self._fights, self._money, self._dealt = None, {}, {}
        self.hits = load_hits(z, path)
        self.hfr = np.ascontiguousarray(self.hits[:, 0], np.float64)
        self.hit_by, self.hit_on = self.hit_teams()
        # deaths by (uid, frame): the game gives a dead unit's id to a later one, so a death ends only the rows before it
        self.dkey = np.sort(self.dead[:, 1].astype(np.int64) * (1 << 24) + self.dead[:, 0].astype(np.int64))
        fin = z["fin"] if "fin" in z else np.zeros((0, 6))
        self.fkey = np.sort(fin[:, 1].astype(np.int64) * (1 << 24) + fin[:, 0].astype(np.int64))
        self.removed = z["removed"] if "removed" in z else np.zeros((0, 4), np.int64)
        self.ritems = z["ritems"] if "ritems" in z else np.zeros((0, 4), np.float32)
        self.ridx = {(int(r[0]), int(r[1])): i for i, r in enumerate(self.removed)}

        self.size = self.meta["size"]
        self.max_units = self.meta.get("max_units", 32000)
        h = z["heights"]
        hs = int(z["hstep"]) or 64
        self.heights, self.hstep, self._climb = np.nan_to_num(h), hs, {}
        self.goes_out = np.array([any(self.raw[x, STAT_NAMES.index("fly")] <= 0 for x in self.opts.get(d, ()))
                                  and self.raw[d, STAT_NAMES.index("factory")] > 0 for d in range(len(st))], bool)
        k = CELL // hs
        nz, nx = -(-h.shape[0] // k), -(-h.shape[1] // k)
        pad = np.full((nz * k, nx * k), np.nan, np.float32)
        pad[:h.shape[0], :h.shape[1]] = h
        b = pad.reshape(nz, k, nx, k).transpose(0, 2, 1, 3).reshape(nz, nx, k * k)
        cz, cx = np.mgrid[0:nz, 0:nx]
        self.cells = np.stack([(cx.ravel() + .5) * CELL, (cz.ravel() + .5) * CELL, np.nanmean(b, 2).ravel(),
                               np.nanmin(b, 2).ravel(), np.nanmax(b, 2).ravel()], 1).astype(np.float32)
        self.ncx = nx
        f0 = self.units[self.ufr == 0]
        self.start = {int(r[3]): (r[4], r[5]) for r in f0}
        ally = np.array([self.teams.get(t, {}).get("ally", -1) for t in range(int(self.units[:, 3].max()) + 1)])
        self.ually = ally[self.units[:, 3].astype(int)]
        self.eview = {}      # per ally team: the rows of other ally teams' units it had in sight or on radar
        self.eframes = {}    # and their frames, contiguous (for searchsorted)
        self.estatic = {}    # and of those, the buildings (rows, frames), remembered past the five minutes
        sight = self.units[:, 10].astype(np.int64)
        for i, a in enumerate(self.allies):
            self.eview[a] = self.units[(self.ually != a) & (self.ually >= 0) & ((sight >> (2 * i)) & 3 > 0)]
            self.eframes[a] = np.ascontiguousarray(self.eview[a][:, 0], np.float64)
            st_ = self.eview[a][self.seen_for[self.eview[a][:, 2].astype(int)] == SEEN[1]]   # its buildings (12-22)
            self.estatic[a] = (st_, np.ascontiguousarray(st_[:, 0], np.float64))
        self._saw = {}       # per ally team: saw(), made when first asked
        self._air = {}       # per ally team: air()'s sums
        was = self.size[::-1] if turn & 4 else self.size
        self.boxes = turns.boxes(boxes_of(path, was), was, turn)
        if "boxes" in z and len(z["boxes"]):        # our own games carry theirs (tools/own_lessons.py)
            self.boxes = (z["boxes"] * np.array([1, *np.tile(self.size, 2)], np.float32)).astype(np.float32)
        self._gone = {}      # per ally team: gone_ticks, made when first asked
        self.bucket = np.full(200, 7, np.int64)
        for c, b in CMD_BUCKET.items():
            self.bucket[c + 1] = b
        self.qidx = {}
        for i, q in enumerate(self.queues):
            self.qidx.setdefault(int(q[1]), []).append(i)
        self.over = {}
        self.spare = len(self.queues), len(self.qitems)      # room for what splice() shows, written anew at each moment
        self.queues = np.concatenate([self.queues, np.full((SPLICED, 5), 1 << 40, self.queues.dtype)])
        self.qitems = np.concatenate([self.qitems, np.zeros((SPLICED * QUEUE_ITEMS, 4), self.qitems.dtype)])
        self.live = False        # native_parity: moments as the game asks them, nothing to splice

    # ---- what the player knows at frame f ----
    def ally_of(self, team):
        return self.teams[team]["ally"]

    def died_between(self, uid, lo, hi):
        """Per row: did unit `uid` die at a frame in [lo, hi]?"""
        k = uid.astype(np.int64) * (1 << 24)
        i = np.searchsorted(self.dkey, k + lo.astype(np.int64))
        nxt = self.dkey[np.minimum(i, len(self.dkey) - 1)] if len(self.dkey) else np.full(len(k), -1, np.int64)
        return (i < len(self.dkey)) & (nxt <= k + hi.astype(np.int64))

    def snapshot(self, f):
        """Every unit's latest row in the 10 s before f (buildings come every 10 s), not dead since that row."""
        lo, hi = np.searchsorted(self.ufr, [f - 300, f], side="right")
        rows = last_per_uid(self.units[lo:hi])
        rows = rows[(rows[:, 8] > 0) | (rows[:, 9] < 1)]      # finished with no health: dead, its death still playing (12-23)
        return rows[~self.died_between(rows[:, 1], rows[:, 0], np.full(len(rows), f))]

    def surrenders(self):
        """{team: frame} where a side stops playing (12-22). Resigning puts everything it owns on hold fire, 5 to 8 s
        before the recording ends: learned as choices, that was most of the hold fire orders there are, and the model
        put units on hold fire. A loser's last SURRENDER seconds, and all from a hold fire given to half of what it has.
        12-23: a loser whose commander was shot down did not stop: its last orders, most of them to that commander, are how a
        player tries to save it (12 of 30 Isidis games); kept up to its death."""
        out, end = {}, int(self.ufr.max()) if len(self.ufr) else 0
        for t in np.unique(self.orders[:, 1]).astype(int):
            if self.teams.get(t, {}).get("won") is False:
                out[t] = max(1, end - SURRENDER * FPS)
                for d in self.dead[(self.dead[:, 3] == t) & (self.dead[:, 0] >= out[t])]:
                    if self.shot_down(d):
                        out[t] = int(d[0])
                        break
            h = self.orders[(self.orders[:, 1] == t) & (self.orders[:, 4] == 45) & (self.orders[:, 16] >= 1) & (self.orders[:, 8] == 0)]
            for f in np.unique(h[:, 0]):
                n = len(set(h[h[:, 0] == f, 2]))
                i, j = np.searchsorted(self.ufr, [f - FPS, f])
                own = len(set(self.units[i:j][self.units[i:j, 3] == t, 1]))
                if n >= 5 and 2 * n >= own:
                    out[t] = min(out.get(t, 1 << 30), int(f))
                    break
        return out

    def shot_down(self, d):
        """Whether a dead row is a commander that lost 40% or more of its health to hits in its last 20 s."""
        h = self.raw[int(d[2])]
        if h[STAT_NAMES.index("commander")] <= 0:
            return False
        m = (self.hits[:, 2] == d[1]) & (self.hits[:, 0] > d[0] - 20 * FPS) & (self.hits[:, 0] <= d[0] + 10)
        return float(self.hits[m, 3].sum()) >= 0.4 * float(h[STAT_NAMES.index("health")])

    def climb_to(self, sx, sz):
        """(per metal spot, per map cell): climbs from a start place; a cell's is its easiest square's."""
        key = (float(sx), float(sz))
        if key not in self._climb:
            c = climbs(self.heights, self.hstep, sx, sz)
            nz, nx = c.shape
            iz = np.clip((self.spots[:, 1] // self.hstep).astype(int), 0, nz - 1)
            ix = np.clip((self.spots[:, 0] // self.hstep).astype(int), 0, nx - 1)
            k = CELL // self.hstep
            pad = np.full((-(-nz // k) * k, -(-nx // k) * k), 1.0)
            pad[:nz, :nx] = c
            cell = pad.reshape(pad.shape[0] // k, k, pad.shape[1] // k, k).min((1, 3)).ravel()
            self._climb[key] = c[iz, ix].astype(np.float32), cell.astype(np.float32)
        return self._climb[key]

    def finished_between(self, uid, lo, hi):
        """Per row: was unit `uid` finished at a frame in [lo, hi]?"""
        k = uid.astype(np.int64) * (1 << 24)
        i = np.searchsorted(self.fkey, k + lo.astype(np.int64))
        nxt = np.append(self.fkey, 1 << 62)[i]
        return nxt <= k + hi.astype(np.int64)

    def owned(self, own, team, f):
        """What a player knows of his own side at a glance, for the scene (12-23: with every lab taken away the model's
        chance of a lab went from 2.2 to 3.0%: nothing told it what it has none of). OWNED numbers: finished first /
        advanced labs, gantries, constructors, advanced ones, nano turrets, extractors, energy buildings, converters,
        turrets, anti-air, army units; unfinished labs, constructors, extractors, energy buildings; 1 for no lab,
        constructor, extractor, energy building; army metal, build power; how full metal and energy are, what of each
        is overflowing a second; metal and energy income's change in the last minute, as an amount and as a ratio."""
        r, done = self.raw[own[:, 2].astype(int)].astype(np.float64), own[:, 9] >= 1
        c = STAT_NAMES.index
        still, bp, com = r[:, c("speed")] <= 0, r[:, c("buildpower")] > 0, r[:, c("commander")] > 0
        cost, fac, gun = r[:, c("metal")], r[:, c("factory")] > 0, r[:, c("ground_dps")] > 0
        con = ~still & bp & ~com & (r[:, c("resurrect")] <= 0)
        mex = r[:, c("metal_extract")] > 0
        en = still & ~mex & ((r[:, c("energy_make")] > 0) | (r[:, c("wind")] > 0) | (r[:, c("tidal")] > 0) | (r[:, c("energy_upkeep")] < 0))
        army = ~still & gun & ~bp
        n = lambda m: float(m.sum())      # noqa: E731
        have = [n(done & m) for m in (fac & (cost < LAB_COST[0]), fac & (cost >= LAB_COST[0]) & (cost < LAB_COST[1]), fac & (cost >= LAB_COST[1]),
                                      con & (cost < CON_COST), con & (cost >= CON_COST), still & bp & ~fac, mex, en, still & (r[:, c("convert_e")] > 0),
                                      still & gun, still & (r[:, c("aa_dps")] > 0), army)]
        going = [n(~done & m) for m in (fac, con, mex, en)]
        none = [float(x == 0) for x in (have[0] + have[1] + have[2], have[3] + have[4], have[6], have[7])]
        sums = [float(cost[done & army].sum()), float(r[done, c("buildpower")].sum())]
        ec = self.econ[self.econ[:, 1] == team]
        k, k0 = int(np.searchsorted(ec[:, 0], f)), int(np.searchsorted(ec[:, 0], f - 60 * FPS))
        e = ec[k - 1, 2:12].astype(np.float64) if k else np.zeros(10)       # each: now, storage, pull, income, expense
        was = ec[k0 - 1, 2:12].astype(np.float64) if k0 else e
        full = [min(e[j] / e[j + 1], 1.0) if e[j + 1] > 0 else 0.0 for j in (0, 5)]
        over = [max(e[j + 3] - e[j + 4], 0.0) if full[j // 5] > 0.95 else 0.0 for j in (0, 5)]
        more = [e[j + 3] - was[j + 3] for j in (0, 5)]
        ratio = [min(max(float(np.log((max(e[j + 3], 0.0) + 1) / (max(was[j + 3], 0.0) + 1))), -2.0), 2.0) / 2 for j in (0, 5)]
        return np.concatenate([slog(np.array(have + going)) / 3, none, slog(np.array(sums)) / 5, full, slog(np.array(over)) / 5,
                               slog(np.array(more)) / 5, ratio]).astype(np.float32)

    def hit_teams(self):
        """Per hit the attacker's and the victim's team, by their last row before it; -1 for none."""
        if not len(self.hits):
            return np.zeros(0, int), np.zeros(0, int)
        u = self.units[np.isin(self.units[:, 1], np.unique(self.hits[:, 1:3]))]
        key = u[:, 1].astype(np.int64) * (1 << 24) + u[:, 0].astype(np.int64)
        o = np.argsort(key, kind="stable")
        key, uid, team = key[o], u[o, 1].astype(np.int64), u[o, 3].astype(int)
        out = []
        for c in (1, 2):
            q = self.hits[:, c].astype(np.int64)
            j = np.searchsorted(key, q * (1 << 24) + self.hits[:, 0].astype(np.int64)) - 1
            jc = np.clip(j, 0, None)
            out.append(np.where((q >= 0) & (j >= 0) & (uid[jc] == q), team[jc], -1) if len(uid) else np.full(len(q), -1))
        return out

    def hurt(self, r, f, by=None, seen=None):
        """Per unit row: share of its full health lost in the last second and in the last 5, and how near death is at the
        last second's rate, or the 5 seconds' without one, exp(-seconds left / 10) (12-23: a constructor walked on into fire it was dying to; buildings
        never showed a hit at all, their rows come every 10 s). Its health is its row's less what hit it since. by: only
        that team's hits (what we do to an enemy); seen: rows that count."""
        out = np.zeros((len(r), 3), np.float32)
        lo, hi = np.searchsorted(self.hfr, [f - HIT_BACK, f], side="right")
        h = self.hits[lo:hi]
        if by is not None:
            h = h[self.hit_by[lo:hi] == by]
        if not len(h) or not len(r):
            return out
        for i in np.nonzero(np.isin(r[:, 1], h[:, 2]) & (True if seen is None else seen))[0]:
            w = h[h[:, 2] == r[i, 1]].astype(np.float64)
            d = int(r[i, 2]) if by is None else int(self.looks[int(r[i, 2])])
            full = max(float(self.raw[d, STAT_NAMES.index("health")]), 1.0)
            one, five = w[w[:, 0] > f - 30, 3].sum() / full, w[w[:, 0] > f - 150, 3].sum() / full
            rate = one if one > 0 else five / 5      # who died in 16 player games: the last second told best
            left = max(min(float(r[i, 8]), 1.0) - w[w[:, 0] > r[i, 0], 3].sum() / full, 0.0)
            out[i] = min(one, 1.0), min(five, 1.0), np.exp(-left / rate / 10) if rate > 0 else 0.0
        return out

    def dealt(self, team):
        """(frames, running sums from 0) of the damage a team's units took and dealt to other sides."""
        if team not in self._dealt:
            a = self.ally_of(team)
            foe = {t for t in self.teams if self.ally_of(t) != a and self.ally_of(t) in self.allies}
            took, gave = self.hit_on == team, (self.hit_by == team) & np.isin(self.hit_on, list(foe))
            m = took | gave
            v = np.stack([took[m], gave[m]], 1) * self.hits[m, 3:4].astype(np.float64)
            self._dealt[team] = self.hfr[m], np.concatenate([np.zeros((1, 2)), np.cumsum(v, 0)])
        return self._dealt[team]

    def fights(self):
        """{team: (lost, killed)}, rows [frame, value, is a building, a constructor, a lab, an extractor, sort_of]. Lost: a finished unit of its own that
        is gone, whoever did it (the live game does not name an attacker it cannot see). Killed: by its units, in the
        side's sight on its last row, as a player sees it."""
        if self._fights is not None:
            return self._fights
        c = STAT_NAMES.index
        out = {int(t): ([], []) for t in self.teams}
        u = self.units[np.isin(self.units[:, 1], np.unique(self.dead[:, 1]))]
        key = u[:, 1].astype(np.int64) * (1 << 24) + u[:, 0].astype(np.int64)
        o = np.argsort(key, kind="stable")
        key, u = key[o], u[o]
        for d in self.dead:
            uid, fr, team, by = int(d[1]), int(d[0]), int(d[3]), int(d[6])
            j = int(np.searchsorted(key, uid * (1 << 24) + fr)) - 1
            if uid < 0 or j < 0 or int(u[j, 1]) != uid or int(u[j, 3]) != team:
                continue
            r = u[j]
            s = self.raw[int(r[2])]
            still = s[c("speed")] <= 0
            ev = (fr, float(s[c("metal")]), float(still), float(not still and s[c("buildpower")] > 0 and s[c("commander")] <= 0),
                  float(s[c("factory")] > 0), float(s[c("metal_extract")] > 0), float(self.sort_of(int(r[2]))))
            if r[9] >= 1 and team in out:
                out[team][0].append(ev)
            a = self.ally_of(by) if by in out else -1
            if a >= 0 and a in self.allies and a != self.ally_of(team) and fr - int(r[0]) <= SEEN[1] \
                    and (int(r[10]) >> (2 * self.allies.index(a))) & 1:
                out[by][1].append(ev)
        self._fights = {t: tuple(np.array(x, np.float64).reshape(-1, 7) for x in v) for t, v in out.items()}
        return self._fights

    def money(self, team):
        """Its economy rows' frames and running sums from the start: metal then energy: income, expense, what overflowed
        (storage 95% full), what was asked for and not paid, asked for."""
        if team not in self._money:
            e = self.econ[self.econ[:, 1] == team].astype(np.float64)
            cols = []
            for j in (2, 7):
                cur, store, pull, inc, exp = (e[:, j + k] for k in range(5))
                full = (store > 0) & (cur > 0.95 * store)
                cols += [inc, exp, np.where(full, np.maximum(inc - exp, 0), 0), np.maximum(pull - exp, 0), pull]
            self._money[team] = e[:, 0], np.concatenate([np.zeros((1, 10)), np.cumsum(np.stack(cols, 1), 0)])
        return self._money[team]

    def record(self, own, friends, seen, team, f):
        """How the side has been doing (12-23), as BAR's own statistics screen counts it: each over the last minute and as the
        game's average so far, so that a change shows. RECORD numbers: per resource and span income, expense, overflow (a
        second), share asked for and not paid; per span value killed, lost, buildings' value lost, constructors lost (a
        minute), balance; value standing in air, turrets, economy, labs, builders, army's share; shares without work of
        build power, constructors, labs, nano turrets, army; of the enemy, what was seen: army, turrets, extractors,
        costliest lab, how long since a building of his was seen, army and extractors against his; near own buildings his
        army and what stands against it; extractors nothing armed is near, count and share; shares of the map's metal
        spots (own, allies', his); how far out army and extractors are; allies' army, what they lost in the last
        minute, the side's army against his. Same in native/src/tokens.cpp."""
        c = STAT_NAMES.index
        lg = lambda x, y, k: float(np.log((x + k) / (y + k))) / 3      # noqa: E731

        def facts(r, defs):
            s = self.raw[defs].astype(np.float64)
            still, bp, com = s[:, c("speed")] <= 0, s[:, c("buildpower")] > 0, s[:, c("commander")] > 0
            gun, fac, mex = (s[:, c("ground_dps")] > 0) | (s[:, c("aa_dps")] > 0), s[:, c("factory")] > 0, s[:, c("metal_extract")] > 0
            return s, still, bp, com, gun, fac, mex, ~still & gun & ~bp & ~com
        out = []
        fr, cum = self.money(team)
        k = int(np.searchsorted(fr, f))
        for j in (0, 5):
            for since in (f - 60 * FPS, None):
                k0 = 0 if since is None else int(np.searchsorted(fr, since))
                d = (cum[k] - cum[k0])[j:j + 5]
                n = max(k - k0, 1)
                out += [*(slog(d[:3] / n) / 5), d[3] / d[4] if d[4] > 0 else 0.0]
        lost, killed = self.fights().get(team, (np.zeros((0, 7)),) * 2)
        for since, mins in ((f - 60 * FPS, 1.0), (-1, max(f / (60 * FPS), 1.0))):
            lo = lost[(lost[:, 0] < f) & (lost[:, 0] >= since)]
            ki = killed[(killed[:, 0] < f) & (killed[:, 0] >= since)]
            kv, lv = float(ki[:, 1].sum()) / mins, float(lo[:, 1].sum()) / mins
            out += [slog(kv) / 5, slog(lv) / 5, slog(float((lo[:, 1] * lo[:, 2]).sum()) / mins) / 5, slog(float(lo[:, 3].sum()) / mins) / 3, lg(kv, lv, 100)]
        r = own[own[:, 9] >= 1]
        s, still, bp, com, gun, fac, mex, army = facts(r, r[:, 2].astype(int))
        cost, power = s[:, 0], s[:, c("buildpower")]
        eco = still & ~bp & ~fac & (mex | (s[:, c("energy_make")] > 0) | (s[:, c("wind")] > 0) | (s[:, c("tidal")] > 0)
                                    | (s[:, c("convert_e")] > 0) | (s[:, c("energy_upkeep")] < 0))
        val = lambda m: float(cost[m].sum())      # noqa: E731
        army_v, all_v = val(army), val(~com)
        out += [slog(val(army & (s[:, c("fly")] > 0))) / 5, slog(val(still & gun)) / 5, slog(val(eco)) / 5, slog(val(fac)) / 5,
                slog(val(bp & ~fac & ~com)) / 5, army_v / all_v if all_v > 0 else 0.0]
        no = r[:, 11] == -1
        for i in np.nonzero(still & bp)[0]:      # labs and nano turrets: their rows never carry an order, their queues do
            q = self.queue_at(int(r[i, 1]), f)
            no[i] = q is None or self.queues[q, 2] == 0
        part = lambda m: float((no & m).sum() / m.sum()) if m.any() else 0.0      # noqa: E731
        out += [float((power * no).sum() / power.sum()) if power.sum() > 0 else 0.0, part(bp & ~still), part(fac), part(still & bp & ~fac), part(army)]
        e, known, age, _ = seen
        kn = known.astype(bool)
        e, age = e[kn], age[kn]
        es, est, _, _, egun, efac, emex, earmy = facts(e, self.looks[e[:, 2].astype(int)])
        ev = lambda m: float(es[m, 0].sum())      # noqa: E731
        his, his_mex, my_mex = ev(earmy), float(emex.sum()), float(mex.sum())
        out += [slog(his) / 5, slog(ev(est & egun)) / 5, slog(his_mex) / 3, slog(float(es[efac, 0].max()) if efac.any() else 0.0) / 5,
                min(float(age[est].min()) / 300, 1.0) if est.any() else 1.0, lg(army_v, his, 100), lg(my_mex, his_mex, 1)]
        nx, nz = int(self.size[0]) // REC_CELL + 3, int(self.size[1]) // REC_CELL + 3
        cell = lambda q: (np.clip(np.floor(q[:, 4] / REC_CELL).astype(int) + 1, 0, nx - 1), np.clip(np.floor(q[:, 5] / REC_CELL).astype(int) + 1, 0, nz - 1))      # noqa: E731

        def around(q):
            g = np.zeros((nx + 2, nz + 2), bool)
            x, z = cell(q)
            for i in (0, 1, 2):
                for j in (0, 1, 2):
                    g[x + i, z + j] = True
            return g[1:-1, 1:-1]
        near = earmy & (age <= 30) & around(own[self.raw[own[:, 2].astype(int), c("speed")] <= 0])[cell(e)]
        there = around(e[near])[cell(r)] & gun & ~com
        fr_ = friends[friends[:, 9] >= 1]
        fs, fst, _, fcom, fgun, _, fmex, farmy = facts(fr_, fr_[:, 2].astype(int))
        bare = mex & ~around(fr_[fgun & ~fcom])[cell(r)]
        out += [slog(ev(near)) / 5, slog(val(there)) / 5, slog(float(bare.sum())) / 3, float(bare.sum()) / my_mex if my_mex else 0.0]
        spots = max(len(self.spots), 1)
        ally = fr_[:, 3] != team
        sx, sz = self.start.get(team, (self.size[0] / 2, self.size[1] / 2))
        out_at = lambda m: float(np.hypot(r[m, 4].astype(np.float64) - sx, r[m, 5].astype(np.float64) - sz).mean()) / 8192 if m.any() else 0.0      # noqa: E731
        out += [my_mex / spots, float((fmex & ally).sum()) / spots, his_mex / spots, out_at(army), out_at(mex)]
        theirs = float(fs[farmy & ally, 0].sum())
        gone = 0.0
        for t in self.teams:
            if t != team and self.ally_of(t) == self.ally_of(team):
                x = self.fights()[t][0]
                gone += float(x[(x[:, 0] < f) & (x[:, 0] >= f - 60 * FPS), 1].sum())
        out += [slog(theirs) / 5, slog(gone) / 5, lg(army_v + theirs, his, 100)]
        fr, cum = self.dealt(team)          # damage taken and dealt a minute, the last one and the game's average
        k, k0 = int(np.searchsorted(fr, f)), int(np.searchsorted(fr, f - 60 * FPS))
        for d in (cum[k] - cum[k0], cum[k] / max(f / (60 * FPS), 1.0)):
            out += list(slog(d) / 5)
        for m, col in ((fac, 4), (bp & ~still & ~com, 3), (mex, 5)):      # how long it has been without a lab, constructor, extractor
            was = lost[(lost[:, 0] < f) & (lost[:, col] > 0), 0]
            out.append(0.0 if m.any() else min((f - (float(was.max()) if len(was) else 0.0)) / (300 * FPS), 1.0))
        return np.array(out, np.float32)

    def works(self, own_rows):
        """{lab uid: 0.1 + 0.9 x how far the unit it is making is built}, for labs with one in the works. 12-23: only the
        unfinished unit's own token told it, and the model never tied it to the lab: it put another unit at the front of
        the queue, which throws the one at work away, as often at 95% built as at 5%. A player sees it on the lab."""
        d = own_rows[:, 2].astype(int)
        speed, fac = self.raw[d, STAT_NAMES.index("speed")], self.raw[d, STAT_NAMES.index("factory")] > 0
        labs, out = own_rows[fac & (own_rows[:, 9] >= 1)], {}
        if len(labs):
            for r in own_rows[(own_rows[:, 9] < 1) & (speed > 0)]:
                away = np.maximum(np.abs(labs[:, 4] - r[4]), np.abs(labs[:, 5] - r[5]))
                i = int(np.argmin(away))
                if away[i] <= WORKS_NEAR:
                    u = int(labs[i, 1])
                    out[u] = max(out.get(u, 0.0), 0.1 + 0.9 * float(r[9]))
        return out

    def past(self, team):
        """(finished, lost, commanders) of a side. Finished, lost: frames, and running sums of metal per sort (sort_of) with a row of 0 first.
        A unit is finished at its first row that is built and has health in its life (ids are used again after a death), so a building shows up to 10 s
        late, live as here. Commanders: frame, x, z of every row of one."""
        if self._past is None:
            u = self.units
            u = u[(u[:, 9] >= 1) & (u[:, 8] > 0) & (u[:, 1] >= 0)]
            key = u[:, 1].astype(np.int64) * (1 << 24) + u[:, 0].astype(np.int64)
            life = np.searchsorted(self.dkey, key, side="right") if len(self.dkey) else np.zeros(len(u), np.int64)
            o = np.lexsort((u[:, 0], life, u[:, 1]))
            first = np.ones(len(o), bool)
            first[1:] = (u[o[1:], 1] != u[o[:-1], 1]) | (life[o[1:]] != life[o[:-1]])
            b = u[np.sort(o[first])]
            b = b[np.argsort(b[:, 0], kind="stable")]
            self.sort_of(0)

            def sums(frames, sorts, value):
                v = np.zeros((len(frames) + 1, 7))
                ok = sorts >= 0
                v[1:][np.nonzero(ok)[0], sorts[ok]] = value[ok]
                return frames, np.cumsum(v, 0)
            com, metal = self.raw[:, STAT_NAMES.index("commander")] > 0, self.raw[:, STAT_NAMES.index("metal")].astype(np.float64)
            self._past = {}
            for t in self.teams:
                x, lo = b[b[:, 3] == t], self.fights()[int(t)][0]
                d, c = x[:, 2].astype(int), u[(u[:, 3] == t) & com[u[:, 2].astype(int)]]
                self._past[int(t)] = (sums(x[:, 0].astype(np.float64), self._sorts[d], metal[d]), sums(lo[:, 0], lo[:, 6].astype(int), lo[:, 1]), c[:, [0, 4, 5]].astype(np.float64))
        return self._past[int(team)]

    def story(self, team, f):
        """What the side has done lately (12-24), STORY_N numbers: for each span of STORY the metal it finished per sort, the metal it lost per sort, metal and
        energy income over the span, how far from its start its commanders stood then. Same in native/src/tokens.cpp."""
        out = []
        if int(team) not in {int(t) for t in self.teams}:
            return np.zeros(STORY_N, np.float32)
        *both, com = self.past(team)
        fr, cum = self.money(team)
        k = int(np.searchsorted(fr, f))
        sx, sz = self.start.get(team, (self.size[0] / 2, self.size[1] / 2))
        for s in STORY:
            since = f - s * FPS
            for at, v in both:
                out += list(slog(v[np.searchsorted(at, f)] - v[np.searchsorted(at, since)]) / 5)
            k0 = int(np.searchsorted(fr, since))
            out += list(slog((cum[k] - cum[k0])[[0, 5]] / max(k - k0, 1)) / 5)
            j = int(np.searchsorted(com[:, 0], since, side="right"))
            c = com[com[:, 0] == com[j - 1, 0]] if j else com[:0]
            out.append(float(np.hypot(c[:, 1] - sx, c[:, 2] - sz).mean()) / 8192 if len(c) else 0.0)
        return np.array(out, np.float32)

    def air(self, own, seen, team, f):
        """The enemy's aircraft (12-25), AIR numbers: value of all its side ever had in sight, value of those known now, how long since one was in sight, whether
        one ever was; and the value of its own finished units and turrets that hit aircraft only. Without them a lab was told to make anti-air 2 to 3% of the
        time where no aircraft had come, as after; players 0.1%, and on repeat it made nothing else for twelve minutes. Same in tokens.cpp."""
        a, c = self.ally_of(team), STAT_NAMES.index
        if a not in self.allies:
            return np.zeros(AIR, np.float32)
        if a not in self._air:
            e = self.eview[a]
            d = self.looks[e[:, 2].astype(int)]
            m = ((e[:, 10].astype(np.int64) >> (2 * self.allies.index(a))) & 1 > 0) & (self.raw[d, c("fly")] > 0)
            _, at = np.unique(e[m, 1], return_index=True)
            at = np.sort(at)
            self._air[a] = e[m, 0].astype(np.float64), e[m, 0][at].astype(np.float64), np.concatenate([[0.0], np.cumsum(self.raw[d[m][at], 0].astype(np.float64))])
        when, first, value = self._air[a]
        k = int(np.searchsorted(when, f))
        e, known, _, _ = seen
        d = self.looks[e[known.astype(bool), 2].astype(int)]
        now = float(self.raw[d[self.raw[d, c("fly")] > 0], 0].astype(np.float64).sum())
        s = self.raw[own[own[:, 9] >= 1, 2].astype(int)].astype(np.float64)
        ours = float(s[(s[:, c("aa_dps")] > 0) & (s[:, c("ground_dps")] <= 0), 0].sum())
        return np.array([slog(value[np.searchsorted(first, f)]) / 5, slog(now) / 5, min((f - when[k - 1]) / (300 * FPS), 1.0) if k else 1.0, float(k > 0), slog(ours) / 5], np.float32)

    def plan(self, team, f, end):
        """What the side goes on to do, for training only: for each span of PLAN the metal it finishes per sort, the metal of army it loses, the change of metal
        and energy income (logs); nan where the game ends first."""
        out = np.full((len(PLAN), 10), np.nan, np.float32)
        (at, v), (la, lv), _ = self.past(team)
        fr, cum = self.money(team)

        def inc(g):
            a, b = np.searchsorted(fr, [g - 10 * FPS, g])
            d = (cum[b] - cum[a])[[0, 5]] / max(b - a, 1)
            return np.log1p([d[0], d[1] / 10])
        for i, s in enumerate(PLAN):
            g = f + s * FPS
            if g <= end:
                out[i, :7] = slog(v[np.searchsorted(at, g)] - v[np.searchsorted(at, f)]) / 5
                out[i, 7] = slog(lv[np.searchsorted(la, g), 5] - lv[np.searchsorted(la, f), 5]) / 5
                out[i, 8:] = np.clip(inc(g) - inc(f), -2, 2)
        return out.reshape(-1)

    def sort_of(self, d):
        """What a type is for, by its stats: 0 lab, 1 metal, 2 energy, 3 constructor, 4 nano turret, 5 army, 6 defence, -1 else."""
        if self._sorts is None:
            v = lambda n: self.raw[:, STAT_NAMES.index(n)]      # noqa: E731
            still, bp, mex = v("speed") <= 0, v("buildpower") > 0, v("metal_extract") > 0
            gun = (v("ground_dps") > 0) | (v("aa_dps") > 0)
            is_ = [v("factory") > 0, mex | (still & ((v("metal_make") > 0) | (v("convert_e") > 0))),
                   still & ((v("energy_make") > 0) | (v("wind") > 0) | (v("tidal") > 0) | (v("energy_upkeep") < 0)),
                   ~still & bp & (v("commander") <= 0), still & bp, ~still & gun & ~bp, still & gun]
            self._sorts = np.select(is_, range(7), -1)
        return self._sorts[d]

    def doing(self, own, team, f):
        """What the side is working on (12-23, the user's: am I building energy?), DOING numbers: per sort (sort_of) the
        share of its build power whose queue starts with one; per sort how many are queued; the share of enemy players that are
        AIs, as the player list shows. Same in native/src/tokens.cpp."""
        power, on, n = 0.0, np.zeros(7), np.zeros(7)
        for r in own[(own[:, 9] >= 1) & self.is_builder[own[:, 2].astype(int)]]:
            bp = float(self.raw[int(r[2]), STAT_NAMES.index("buildpower")])
            power += bp
            q = self.queue_at(int(r[1]), f)
            if q is None:
                continue
            c = self.qitems[int(self.queues[q, 3]):int(self.queues[q, 3] + self.queues[q, 4]), 0]
            for j, x in enumerate(c):
                k = self.sort_of(int(-x)) if x < 0 else -1
                if k >= 0:
                    n[k] += 1
                    on[k] += bp * (j == 0)
        foes = [t.get("ai", False) for t in self.teams.values() if t["ally"] != self.ally_of(team) and t["ally"] in self.allies]
        return np.concatenate([on / power if power > 0 else on, slog(n) / 5, [np.mean(foes) if foes else 0.0]]).astype(np.float32)

    def queue_facts(self, r, f, sx, sz, last_order, hist):
        """Per own unit row, the token columns 7-10 of NEW: queue length, where the queue ends, in the last order;
        and 20-23: repeat on, types queued, the way through the queue, build orders in the last minute."""
        n, end = np.zeros(len(r)), r[:, 4:6].astype(np.float64)
        rep, kinds, way, told = np.zeros((4, len(r)))
        late = hist[(hist[:, 0] > f - 60 * FPS) & (hist[:, 4] < 0), 2]
        on = {int(x[1]): x for x in self.repeats[:int(np.searchsorted(self.repeats[:, 0], f))]}
        for i in np.nonzero(self.is_builder[r[:, 2].astype(int)])[0]:
            u = int(r[i, 1])
            told[i] = (late == u).sum()
            if u in on and on[u][2] > 0:
                k = u * (1 << 24)
                j = int(np.searchsorted(self.dkey, k + f)) - 1       # an earlier unit with this id: not its repeat
                rep[i] = not (j >= 0 and self.dkey[j] >= k + on[u][0])
            qi = self.queue_at(u, f)
            if qi is None:
                continue
            n[i] = self.queues[qi, 2]
            s, cnt = int(self.queues[qi, 3]), int(self.queues[qi, 4])
            its = self.qitems[s:s + cnt].astype(np.float64)
            kinds[i] = len(np.unique(its[its[:, 0] < 0, 0]))
            at = its[(its[:, 1] != 0) & (its[:, 2] != 0) & (np.abs(its[:, 1:3]) < POS_MAX).all(1), 1:3]
            if len(at):
                way[i] = np.hypot(*np.diff(np.concatenate([end[i:i + 1], at]), axis=0).T).sum()
            for it in self.qitems[s:s + cnt][::-1]:
                if it[1] != 0 and it[2] != 0 and abs(it[1]) < POS_MAX and abs(it[2]) < POS_MAX:
                    end[i] = it[1:3]
                    break
        return {7: slog(n) / 5, 8: (end[:, 0] - sx) / 4096, 9: (end[:, 1] - sz) / 4096, 10: np.isin(r[:, 1], last_order),
                20: rep, 21: np.minimum(kinds, 8) / 8, 22: np.minimum(way / 8192, 2.0), 23: slog(told) / 5}

    def splice(self, team, f, nprev):
        """{uid: queue index}: the queues of builders with orders given but in no recorded queue yet at frame f (they are recorded every 10 frames), nprev
        orders in, as rows in the spare places at the end of queues and qitems. 12-24: players queue their opening in one instant; cut into orders
        (split_builds) each was shown with nothing queued. And after any order (review 12-24): the look after a builder's order did not show it. The game side
        shows its own the same way (reader.cpp, on_the_way_)."""
        r, real = self.orders[self.orders[:, 1] == team][:nprev], self.oreal_of.get(int(team), np.zeros(0))[:nprev]
        s = int(np.searchsorted(real, (int(f) - 1) // 10 * 10, side="left"))
        b = r[s:]
        b = b[((b[:, 4] < 0) & (b[:, 16] >= 3)) | (np.isin(b[:, 4], (10, 16, 20, 25, 40, 90)) & ((b[:, 16] >= 3) | (b[:, 16] == 1)))]
        b = b[(self.raw[b[:, 3].astype(int), STAT_NAMES.index("buildpower")] > 0) & (self.raw[b[:, 3].astype(int), STAT_NAMES.index("factory")] <= 0)]
        now, qr, it = {}, self.spare[0], self.spare[1]
        for uid in np.unique(b[:, 2]):
            o = b[b[:, 2] == uid]
            if (o[:, 5].astype(int) & 12).any() or qr >= len(self.queues):        # put in at the front or in the middle: left as it was
                continue
            qi = self.queue_at(int(uid), f)
            its = []
            if qi is not None:
                a, c = int(self.queues[qi, 3]), int(self.queues[qi, 4])
                its = [tuple(x) for x in self.qitems[a:a + c]]
            whole = int(self.queues[qi, 2]) - len(its) if qi is not None else 0     # items beyond the ones recorded
            way = [(x[4], x[8], x[10], -1.0) if x[16] >= 3 else (x[4], 0.0, 0.0, x[8]) for x in o]
            shown = [k for k, w in enumerate(way) if any(q[0] == w[0] and abs(q[1] - w[1]) <= 8 and abs(q[2] - w[2]) <= 8 and q[3] == w[3] for q in its)]
            k0 = shown[-1] + 1 if shown else 0          # those before one the queue has arrived too
            if k0 == len(way):
                continue
            for x, w in zip(o[k0:], way[k0:]):
                if not int(x[5]) & 1:       # without shift it replaces what was queued
                    its, whole = [], 0
                its.append(w)
            n = min(len(its), QUEUE_ITEMS)
            self.queues[qr] = (f, uid, whole + len(its), it, n)
            self.qitems[it:it + n] = its[:n]
            now[int(uid)] = qr
            qr, it = qr + 1, it + n
        return now

    def present(self, snap, team, f, nprev):
        """Writes into the side's moving units' rows (one a second) what they were ordered since: the order, where to, when. 12-24 (review): a unit sent somewhere
        still showed its old order, or none, for up to a second. An order at a unit: no place. Same in native/src/tokens.cpp."""
        r, real = self.orders[self.orders[:, 1] == team][:nprev], self.oreal_of.get(int(team))
        real = r[:, 0] if real is None else real[:nprev]
        s = int(np.searchsorted(real, f - 301, side="left"))
        if s >= len(r):
            return
        at = {int(u): i for i, u in enumerate(snap[:, 1]) if snap[i, 3] == team and self.raw[int(snap[i, 2]), STAT_NAMES.index("speed")] > 0}
        for o, t in zip(r[s:], real[s:]):
            i = at.get(int(o[2]))
            if i is None or t < snap[i, 0] or t > f:
                continue
            snap[i, 18] = t
            cmd, np_ = int(o[4]), int(o[16])
            if int(o[5]) & 12 or not (cmd == 0 or cmd < 0 and np_ >= 3 or cmd in PRESENT and np_ >= 1) or int(o[5]) & 1 and snap[i, 11] != -1:
                continue
            snap[i, 11] = -1 if cmd == 0 else cmd
            snap[i, 12:14] = (o[8], o[10]) if np_ >= 3 else (-1, -1)
            if cmd != 0:
                snap[i, 19] = -1

    def queue_at(self, uid, f):
        """Index of unit uid's queue as it was just before f (its latest Q row before f), or None. Rows from before
        the uid's last death belong to an earlier unit with the same id."""
        if uid in self.over:
            return self.over[uid]
        k = uid * (1 << 24)
        j = int(np.searchsorted(self.dkey, k + f)) - 1
        born = int(self.dkey[j] - k) if j >= 0 and self.dkey[j] >= k else -1
        best = None
        for i in self.qidx.get(uid, []):
            if self.queues[i, 0] >= f:
                break
            if self.queues[i, 0] > born:
                best = i
        return best

    def queue_runs(self, qi):
        """[(item row, how many)]: queue qi's steps. The same unit several times in a row in a lab is one step
        with its number, as on a player's build menu (12-22: item by item, 57% of lab queues went on past the 8 shown,
        and 8% held a type that was not). Items with a place or a target stay one each."""
        s, cnt = int(self.queues[qi, 3]), int(self.queues[qi, 4])
        out = []
        for j in range(s, s + cnt):
            it = self.qitems[j]
            if out and it[0] < 0 and it[1] == 0 and it[2] == 0 and (it == self.qitems[j - 1]).all():
                out[-1][1] += 1
                continue
            out.append([j, 1])
        return out

    def enemies(self, team, f):
        """(rows in view now or remembered, seen now, type known, seconds since last seen, now). Seen now: its last
        row in sight or on radar is its latest sample (mobile units every 10 frames, buildings every 300). A unit that
        died while seen is gone; one that died out of sight stays remembered, as the player would remember it.
        Mobile units are remembered five minutes. A building (12-22) until it is seen to die, or until a tick when the
        ally team's sight covered its place and it was not seen there (gone_ticks): the game's own ghosts."""
        a = self.ally_of(team)
        bit = self.allies.index(a) * 2
        rows = self.eview[a]
        hi = np.searchsorted(self.eframes[a], f, side="right")
        lo = np.searchsorted(self.eframes[a], f - 300 * FPS)      # five minutes of memory
        r = rows[lo:hi]
        st_rows, st_fr = self.estatic[a]
        old = st_rows[:np.searchsorted(st_fr, f - 300 * FPS)]   # buildings seen only before the window
        if len(r) == 0 and len(old) == 0:
            return r, np.zeros(0, bool), np.zeros(0, bool), np.zeros(0), np.zeros(0, bool)
        seen = (r[:, 10].astype(np.int64) >> bit) & 1 > 0
        oseen = (old[:, 10].astype(np.int64) >> bit) & 1 > 0
        last = last_per_uid(r)
        lold = last_per_uid(old)
        if len(lold):
            lold = lold[~np.isin(lold[:, 1], r[:, 1])]
            last = np.concatenate([last, lold]) if len(last) else lold
            last = last[np.argsort(last[:, 1], kind="stable")]
        per = self.seen_for[last[:, 2].astype(int)]
        gone = self.died_between(last[:, 1], last[:, 0], np.minimum(last[:, 0] + per, f))
        last, per = last[~gone], per[~gone]
        now = last[:, 0] >= f - per
        uncovered = self.uncovered(a, last[:, 1], last[:, 0], f) | (per != SEEN[1]) | now
        last, per, now = last[uncovered], per[uncovered], now[uncovered]
        insight = now & (((last[:, 10].astype(np.int64) >> bit) & 1) > 0)
        age = np.where(now, 0.0, (f - last[:, 0]) / FPS)
        known = np.isin(last[:, 1], r[seen, 1]) | np.isin(last[:, 1], old[oseen, 1])
        return last, insight, known, age, now

    def uncovered(self, a, uid, since, f):
        """Per (uid, last row frame): no gone tick of ally team a for it in (since, f]."""
        gu, gt = self.gone_ticks(a)
        key = uid.astype(np.int64) * (1 << 32)
        i = np.searchsorted(gu * (1 << 32) + gt, key + since.astype(np.int64), side="right")
        ok = i < len(gu)
        ic = np.minimum(i, max(len(gu) - 1, 0))
        hit = ok & (gu[ic] == uid.astype(np.int64)) & (gt[ic] <= f) if len(gu) else np.zeros(len(uid), bool)
        return ~hit

    def gone_ticks(self, a):
        """(uids, ticks) sorted: at tick t (every 300 frames) a building of another ally team whose last row for ally
        team a came before t, not already gone since, with a finished unit of ally team a at t within GONE_SIGHT of
        its sight of the building's place: the team looked and it was not there. Same in native/src/tokens.cpp."""
        if a in self._gone:
            return self._gone[a]
        st_rows, st_fr = self.estatic[a]
        fr_u = self.ufr
        mine = (self.ually == a) & (self.units[:, 9] >= 1)
        sight = self.raw[:, STAT_NAMES.index("sight")].astype(np.float64) * GONE_SIGHT
        n = int(self.units[:, 1].max()) + 1 if len(self.units) else 1
        last_fr = np.full(n, -1, np.int64)
        lx, lz = np.zeros(n), np.zeros(n)
        done = np.zeros(n, bool)
        out_u, out_t = [], []
        p = 0
        end = int(fr_u[-1]) if len(fr_u) else 0
        for t in range(300, end + 1, 300):
            q = int(np.searchsorted(st_fr, t, side="right"))
            if q > p:
                new = st_rows[p:q]
                u = new[:, 1].astype(np.int64)
                last_fr[u] = new[:, 0].astype(np.int64)        # rows in frame order: the last write is the latest
                lx[u], lz[u] = new[:, 4], new[:, 5]
                done[u] = False
                p = q
            cand = np.nonzero((last_fr >= 0) & (last_fr < t) & ~done)[0]
            if not len(cand):
                continue
            lo, hi = np.searchsorted(fr_u, [t, t + 1])
            fm = mine[lo:hi]
            if not fm.any():
                continue
            fr = self.units[lo:hi][fm]
            rr = sight[fr[:, 2].astype(np.int64)]
            for c0 in range(0, len(cand), 512):
                c = cand[c0:c0 + 512]
                d2 = (lx[c, None] - fr[None, :, 4].astype(np.float64)) ** 2 + (lz[c, None] - fr[None, :, 5].astype(np.float64)) ** 2
                hit = (d2 < rr[None, :] ** 2).any(1)
                if hit.any():
                    out_u.append(c[hit])
                    out_t.append(np.full(int(hit.sum()), t, np.int64))
                    done[c[hit]] = True
        gu = np.concatenate(out_u) if out_u else np.zeros(0, np.int64)
        gt = np.concatenate(out_t) if out_t else np.zeros(0, np.int64)
        o = np.lexsort((gt, gu))
        self._gone[a] = (gu[o], gt[o])
        return self._gone[a]

    def aim(self, team, f):
        """The course the side takes in the AIM_SPAN seconds from f, for training only; -1 where the game ends first."""
        import aims
        team = int(team)
        if team not in self._aims:
            self._aims[team] = aims.begun(self, team)
        end = min(int(self.ufr[-1]) if len(self.ufr) else 0, self.gave_up.get(team, 1 << 30))
        if f + AIM_SPAN * FPS > end:
            return -1
        fr, c = self._aims[team]
        i, j = np.searchsorted(fr, (f, f + AIM_SPAN * FPS))
        return aims.course(c[j] - c[i])

    def example(self, team, f, group=None, nprev=0, thin=None, aim=None):
        """aim: None, or how many frames ago the aim shown was taken: the course the player did take from then on."""
        real = self.oreal_of.get(int(team), ())
        self.over = {}
        if not self.live:
            self.over = self.splice(team, max(1, min(f, int(real[nprev]))) if nprev < len(real) else f, nprev)
        try:
            return self.example_at(team, f, group, nprev, thin, aim)
        finally:
            self.over = {}

    def example_at(self, team, f, group=None, nprev=0, thin=None, aim=None):
        """group: the order rows given together (same frame, command and params); nprev: the team's order rows
        before it (its history); thin (training): (seed, chance) each earlier order frame is kept with; chance 0: none of
        its history and no mark of who was last ordered (opening_net.Stream.HIDE)."""
        sx, sz = self.start.get(team, (self.size[0] / 2, self.size[1] / 2))
        a = self.ally_of(team)
        # the state is never later than the next order's real frame (12-22): split_builds moves the rest of a block
        # later, and the queue then showed buildings still to be ordered (23% of them), which play never does
        asked, real = f, self.oreal_of.get(team, ())
        if nprev < len(real):
            f = max(1, min(f, int(real[nprev])))
        snap = self.snapshot(f - 1)
        if group is not None and int(group[0, 4]) in STATE_CMDS and not np.isin(group[:, 2], snap[:, 1]).any():      # a new unit's saved state: shown once it is there (review 12-24)
            f = max(f, int(group[0, 0]))
            snap = self.snapshot(f - 1)
        self.present(snap, team, f, nprev)
        ateam = np.array([self.teams.get(int(t), {}).get("ally", -1) for t in snap[:, 3]])
        parts, uids = [], []
        # a building finished since its row (they come every 10 s) is finished and whole
        fin = (snap[:, 9] < 1) & (ateam == a) & (self.raw[snap[:, 2].astype(int), STAT_NAMES.index("speed")] <= 0)
        if fin.any():
            w = np.nonzero(fin)[0]
            w = w[self.finished_between(snap[w, 1], snap[w, 0], np.full(len(w), f - 1))]
            snap[w, 8:10] = 1
        hist = self.orders[(self.orders[:, 1] == team)][:nprev]
        if thin is not None and thin[1] <= 0:
            hist = hist[:0]
        elif thin is not None and len(hist):
            hist = hist[-int(HISTORY_ROWS / thin[1]) - 1:]       # enough rows to leave about HISTORY_ROWS
            fr = np.unique(hist[:, 0])
            kept = fr[np.random.default_rng(thin[0]).random(len(fr)) < thin[1]]
            hist = hist[np.isin(hist[:, 0], kept)]   # thinned, then cut (review 12-22: the AI keeps its last 2048)
        last_order = hist[(hist[:, 0] == hist[-1, 0]) & (hist[:, 4] == hist[-1, 4]), 2] if len(hist) else np.zeros(0)

        def add(kind, rows, x, z, stats=None, hp=None, vx=None, tx=None, age=None, cmd=None, extra=None, ins=None,
                uid=None, first=None, cost=None, fly=None, idle=None, new=None):
            n = len(x)
            if n == 0:
                return
            dist = np.hypot(x - sx, z - sz)   # nearest the start; first (if given): those before the rest (12-21)
            order = np.argsort(dist, kind="stable") if first is None else np.lexsort((dist, ~first))
            order = keep_dearest(order, cost, CAP[kind])
            t = np.zeros((len(order), F), np.float32)
            t[:, KINDS.index(kind)] = 1
            o = len(KINDS)
            if stats is not None:
                t[:, o:o + NSTAT] = stats[order]
            o += NSTAT
            t[:, o:o + 4] = np.stack([x / 8192, z / 8192, (x - sx) / 4096, (z - sz) / 4096], 1)[order]
            o += 4
            if hp is not None:
                t[:, o:o + 4] = hp[order]
            o += 4
            if age is not None:
                t[:, o] = age[order] / 60
            o += 1
            if cmd is not None:
                t[np.arange(len(order)), o + cmd[order]] = 1
            o += 8
            if tx is not None:
                t[:, o:o + 2] = tx[order]
            o += 2
            if extra is not None:
                t[:, o:o + extra.shape[1]] = extra[order]
            o += 4
            if ins is not None:
                t[:, o:o + 2] = ins[order]
            o += 2
            if fly is not None:
                t[:, o] = fly[order]
            o += 1
            if idle is not None:
                t[:, o:o + 2] = idle[order]
            o += 2
            for col, v in (new or {}).items():      # the columns of 12-22 night, by place
                t[:, o + col] = v[order]
            parts.append(t)
            uids.append(uid[order] if uid is not None else np.full(len(order), -1, np.int64))

        def unit_cols(r):
            hp = np.stack([r[:, 8], r[:, 9], r[:, 6] / 5, r[:, 7] / 5], 1)
            cm = self.cmd_bucket(r[:, 11])
            ok = (r[:, 12:14] >= 0) & (r[:, 12:14] < POS_MAX)      # off every map (a resurrect's 2^30): none
            tx = np.where(ok, (r[:, 12:14] - [sx, sz]) / 4096, 0)
            return hp, cm, tx

        works = self.works(snap[snap[:, 3] == team])
        for kind, m in (("own", snap[:, 3] == team), ("ally", (ateam == a) & (snap[:, 3] != team))):
            r = snap[m]
            hp, cm, tx = unit_cols(r)
            if kind == "ally":       # the live AI is not told an ally's orders, so training does not show them either
                cm, tx = self.cmd_bucket(np.full(len(r), -1.0)), np.zeros_like(tx)
            mine = float(kind == "own")      # a player sees his own units' fire and move state, not his allies'
            ext = np.stack([r[:, 14] / 2 * mine, r[:, 15] / 2 * mine, r[:, 16], np.full(len(r), mine)], 1)
            idle = idle_cols(f, r[:, 18], r[:, 19]) * mine     # seconds since its last order, and idle (12-22)
            goes = (self.raw[r[:, 2].astype(int), STAT_NAMES.index("speed")] > 0) * mine
            ht = self.hurt(r, f - 1) if mine else None
            mv = [np.where(r[:, c] < 0, 1.0, np.minimum(r[:, c], MOVED_MAX) / MOVED_MAX) * goes for c in (20, 21)]
            fd = FACE_DIR[r[:, 22].astype(int) % 4] * (r[:, 22] >= 0)[:, None]
            add(kind, r, r[:, 4], r[:, 5], self.stat[r[:, 2].astype(int)], hp, tx=tx, cmd=cm, extra=ext,
                new={0: mv[0], 1: mv[1], 2: fd[:, 0], 3: fd[:, 1], **({**self.queue_facts(r, f, sx, sz, last_order, hist),
                        16: np.array([works.get(int(x), 0.0) for x in r[:, 1]]), 17: ht[:, 0], 18: ht[:, 1], 19: ht[:, 2]} if mine else {})},
                uid=r[:, 1].astype(np.int64), first=self.takes_orders[r[:, 2].astype(int)], fly=r[:, 17] * mine,
                cost=self.raw[r[:, 2].astype(int), 0], idle=idle)
        own_rows = snap[snap[:, 3] == team]
        friends = snap[ateam == a]
        e, insight, known, age, now = self.enemies(team, f - 1)
        e_all = (e, known, age, a)
        if len(e):
            hp, cm, tx = unit_cols(e)
            ed = self.looks[e[:, 2].astype(int)]          # a decoy shows as what it imitates
            st = self.stat[ed] * known[:, None]       # a radar dot has no type
            cost = self.raw[ed, 0] * known
            hp[~insight, :2] = 0       # health and build progress: only in sight now
            last_in_sight = ((e[:, 10].astype(np.int64) >> (2 * self.allies.index(a))) & 1) > 0
            hp[~last_in_sight, 2:] = 0     # how it moved when last seen: kept while remembered (12-22)
            cm[:] = 0           # an enemy's orders are not seen, only where it goes
            tx[:] = 0
            ins = np.stack([insight, ~insight], 1).astype(np.float32)
            ht = self.hurt(e, f - 1, team, insight)      # what our own fire does to it
            for kind, m in (("enemy", now), ("enemy_mem", ~now)):    # in view now / remembered
                add(kind, e[m], e[m, 4], e[m, 5], st[m], hp[m], age=age[m], cmd=cm[m], ins=ins[m], cost=cost[m],
                    new={17: ht[m, 0], 18: ht[m, 1], 19: ht[m, 2]},
                    uid=e[m, 1].astype(np.int64))
        fe = self.feats
        vent = (fe[:, 3] + fe[:, 4] <= 0) & (fe[:, 5] == 0)      # worth nothing and there from the start: a geothermal vent
        alive = (fe[:, 5] <= f) & (fe[:, 6] > f) & ((fe[:, 3] + fe[:, 4] > 0) | vent)
        if len(friends):
            near = np.zeros(len(fe), bool)
            later = alive & (fe[:, 5] > 0)
            if later.any():
                d = np.hypot(fe[later, 1, None] - friends[None, :, 4], fe[later, 2, None] - friends[None, :, 5])
                near[later] = d.min(1) < 500
            alive &= (fe[:, 5] == 0) | near
        fr = fe[alive]
        add("feature", fr, fr[:, 1], fr[:, 2], extra=np.column_stack([slog(fr[:, 3:5]) / 5, vent[alive]]),
            uid=(fr[:, 0] + self.max_units).astype(np.int64), first=fr[:, 5] > 0,   # wrecks before map features
            cost=fr[:, 3] + fr[:, 4])
        sp = self.spots
        to_spot, to_cell = self.climb_to(sx, sz)
        add("spot", sp, sp[:, 0], sp[:, 1], new={4: to_spot})
        c = self.cells
        cell_ids = np.arange(len(c))
        add("cell", c, c[:, 0], c[:, 1], extra=np.nan_to_num(np.stack([c[:, 2], c[:, 3], c[:, 4],
                                                                       (c[:, 3] < 0)], 1) / [500, 500, 500, 1]),
            uid=-10 - cell_ids, new={4: to_cell})
        mine = history_gestures(hist)
        if len(mine):
            bst = np.where((mine[:, 4] < 0)[:, None], self.stat[np.clip(-mine[:, 4], 0, None).astype(int)], 0)
            cm = self.cmd_bucket(mine[:, 4])
            # its age as log1p(10 s) / 5 (12-22: as s / 60 "just now" and a third of a second ago looked the same)
            add("history", mine, mine[:, 17], mine[:, 18], bst, age=np.log1p(10 * (asked - mine[:, 0].astype(np.float64)) / FPS) * 12,
                cmd=cm,
                tx=(mine[:, 6:8] - [sx, sz]) / 4096, extra=np.stack([mine[:, 5] % 2, mine[:, 5] // 2 % 2,
                                                                     mine[:, 5] // 4 % 2,
                                                                     mine[:, 5] // 16 % 2 + 2 * (mine[:, 5] // FRONT % 2)], 1),
                ins=np.stack([slog(mine[:, 19]) / 5, mine[:, 20] / 4096], 1))
        # planned buildings and other queue items: every step of every builder's queue, a building several builders have
        # queued once, with how many have it (12-22 night); its facing from the order that placed it; and the way out of
        # each factory that makes something that walks, standing or planned, as marks ahead of it
        face_of = {}
        placed = self.orders[self.orders[:, 1] == team][:nprev][-FACE_ROWS:]
        placed = placed[(placed[:, 4] < 0) & (placed[:, 16] >= 4)]
        for r in placed[:, [4, 8, 10, 11]].tolist():
            face_of[int(r[0]), int(r[1]), int(r[2])] = int(r[3]) % 4
        q, qu, at = [], [], {}
        for r in own_rows:
            if not self.is_builder[int(r[2])]:
                continue
            qi = self.queue_at(int(r[1]), f)
            if qi is None:
                continue
            n = self.queues[qi, 2]
            for j, (w, many) in enumerate(self.queue_runs(qi)):
                it = self.qitems[w]
                ok = [v != 0 and abs(v) < POS_MAX for v in it[1:3]]     # none, or off every map: the builder's spot
                key = (int(it[0]), int(it[1]), int(it[2])) if it[0] < 0 and ok[0] and ok[1] else None
                if key in at and key is not None:
                    e = q[at[key]]
                    e[3], e[9] = min(e[3], j), e[9] + 1
                    continue
                if key is not None:
                    at[key] = len(q)
                q.append([it[0], it[1] if ok[0] else r[4], it[2] if ok[1] else r[5], j, r[4], r[5], n, many,
                          face_of.get(key, -1), 1, 0, works.get(int(r[1]), 0.0) if j == 0 else 0])
                qu.append(-(QTOK + int(r[1]) * QSTEP + j))
        labs = [(int(r[2]), r[4], r[5], int(r[22])) for r in own_rows if self.goes_out[int(r[2])] and r[22] >= 0]
        labs += [(int(-e[0]), e[1], e[2], e[8]) for e in q if e[0] < 0 and e[8] >= 0 and self.goes_out[int(-e[0])]]
        for d, x, z, face in labs:
            for ahead in OUT_AT:
                far = float(self.raw[d, STAT_NAMES.index("foot_z")]) * 4 + ahead
                q.append([-d, x + FACE_DIR[face][0] * far, z + FACE_DIR[face][1] * far, 0, x, z, 0, 0, face, 0, 1, 0])
                qu.append(-1)
        if q:
            q = np.array(q, np.float32)
            bst = np.where((q[:, 0] < 0)[:, None], self.stat[np.clip(-q[:, 0], 0, None).astype(int)], 0)
            cm = np.where(q[:, 10] > 0, 0, self.cmd_bucket(q[:, 0]))
            fd = FACE_DIR[q[:, 8].astype(int) % 4] * (q[:, 8] >= 0)[:, None]
            add("queue", q, q[:, 1], q[:, 2], bst, cmd=cm, tx=(q[:, 4:6] - [sx, sz]) / 4096,
                extra=np.stack([q[:, 3] / 8, slog(q[:, 6]) / 5, slog(q[:, 7]) / 5], 1),   # +queue length (12-21), how many (12-22)
                uid=np.array(qu, np.int64), new={2: fd[:, 0], 3: fd[:, 1], 5: q[:, 10], 6: slog(q[:, 9]) / 5, 16: q[:, 11]})
        tok = np.concatenate(parts)
        tuid = np.concatenate(uids)
        self.danger(tok, tuid, own_rows, e_all, sx, sz)
        self.senses(tok, tuid, own_rows, friends, e_all, a, f, sx, sz)       # after danger: it reads what that filled
        self.close(tok, tuid, friends, team, [(u, *e[:3], e[8]) for u, e in zip(qu, q) if u != -1 and (int(e[0]), int(e[1]), int(e[2])) in at])
        self.glance(tok, tuid, own_rows, friends, e_all, a, f)
        com = self.raw[snap[:, 2].astype(int), STAT_NAMES.index("commander")] > 0       # commanders alive: own, side
        coms = (int((com & (snap[:, 3] == team)).sum()), int((com & (ateam == a)).sum()),
                int((com & (ateam != a) & np.isin(ateam, self.allies)).sum()))
        y, opt = self.targets(team, asked, group, tok, tuid, own_rows, nprev, f)
        shown = np.zeros(AIM_N, np.float32)
        if aim is not None and f - aim >= 0:
            k = self.aim(team, f - aim)
            if k >= 0:
                shown[k], shown[AIM_K], shown[AIM_K + 1] = 1, aim / FPS / AIM_HOLD, 1
        return tok, tuid, np.concatenate([self.glob(team, f, coms), self.owned(own_rows, team, f), self.record(own_rows, friends, e_all, team, f), self.doing(own_rows, team, f), self.story(team, f), shown, self.air(own_rows, e_all, team, f)]), ({**y, "aim": -1 if shown[-1] else self.aim(team, f)}, opt)

    def close(self, tok, tuid, friends, team, planned):
        """Fills the two columns before GLANCE for own buildings and planned ones [tuid, -type, x, z, facing]. What overlaps it (its
        own start on the ground, an upgrade's old building) is not a neighbour. Same in tokens.cpp."""
        c = STAT_NAMES.index
        b = friends[self.raw[friends[:, 2].astype(int), c("speed")] <= 0]
        p = np.array(planned, np.float64).reshape(-1, 5)
        d = np.concatenate([b[:, 2], -p[:, 1]]).astype(int)
        if len(d) < 2:
            return
        at = np.concatenate([b[:, 4:6], p[:, 2:4]]).astype(np.float64)
        half = self.raw[d][:, [c("foot_x"), c("foot_z")]].astype(np.float64) * 4
        turned = np.isin(np.concatenate([b[:, 22], p[:, 4]]), (1, 3))
        half[turned] = half[turned][:, ::-1]
        ids = np.concatenate([np.where(b[:, 3] == team, b[:, 1], -1), p[:, 0]]).astype(np.int64)
        where = {int(u): i for i, u in enumerate(ids) if u != -1}
        for t in np.nonzero((tok[:, KINDS.index("own")] > 0) | (tok[:, KINDS.index("queue")] > 0))[0]:
            i = where.get(int(tuid[t]))
            if i is None:
                continue
            gap = (np.abs(at - at[i]) - half - half[i]).max(1)
            gap[i] = -1e9
            gap = gap[gap >= -8]
            if len(gap):
                tok[t, F - GLANCE - 2] = max(0.0, 1 - max(gap.min(), 0.0) / CLOSE)
                tok[t, F - GLANCE - 1] = min((gap < 8).sum(), 8) / 8

    def share(self, lim, first, cells):
        """How much of the ground around each 16-elmo square (REACH_R squares each way), or of each map cell, belongs to the area
        whose first square is `first`, for these limits: whole numbers summed, the same in tokens.cpp."""
        key = lim, first, cells
        if key not in self._share:
            a = self.ground.areas(lim)
            m = np.pad((a == a.ravel()[first]).astype(np.int64), ((1, 0), (1, 0))).cumsum(0).cumsum(1)
            nz, nx = a.shape
            if cells:
                k = CELL // ground.SQ
                z0, x0 = np.arange(0, nz, k), np.arange(0, nx, k)
                z1, x1 = np.minimum(z0 + k, nz), np.minimum(x0 + k, nx)
            else:
                z, x = np.arange(nz), np.arange(nx)
                z0, z1 = np.maximum(z - REACH_R, 0), np.minimum(z + REACH_R + 1, nz)
                x0, x1 = np.maximum(x - REACH_R, 0), np.minimum(x + REACH_R + 1, nx)
            n = m[z1][:, x1] - m[z0][:, x1] - m[z1][:, x0] + m[z0][:, x0]
            self._share[key] = (n / ((z1 - z0)[:, None] * (x1 - x0)[None])).astype(np.float32)
        return self._share[key]

    def stands(self, a, x, z):
        """The area of `a` a unit at (x, z) stands on, the nearest within two squares; -1 for none."""
        nz, nx = a.shape
        j, i = min(max(int(x // ground.SQ), 0), nx - 1), min(max(int(z // ground.SQ), 0), nz - 1)
        best = None
        for dz in range(-2, 3):
            for dx in range(-2, 3):
                if 0 <= i + dz < nz and 0 <= j + dx < nx and a[i + dz, j + dx] and (best is None or dz * dz + dx * dx < best[0]):
                    best = dz * dz + dx * dx, a[i + dz, j + dx]
        return -1 if best is None else int(best[1])

    def glance(self, tok, tuid, own, friends, enemies, ally, f):
        """Fills the last GLANCE columns (see NEW). Same in tokens.cpp."""
        c, b0, o = STAT_NAMES.index, F - GLANCE, len(KINDS) + NSTAT
        at = tok[:, o:o + 2].astype(np.float64) * 8192
        mine, cell = tok[:, KINDS.index("own")] > 0, tok[:, KINDS.index("cell")] > 0
        row = {int(u): i for i, u in enumerate(own[:, 1])}
        rows = [(t, row[int(tuid[t])]) for t in np.nonzero(mine)[0] if int(tuid[t]) in row]
        own_d = own[:, 2].astype(int)
        if self.ground is not None and len(own):
            grp, n = {}, {}
            for i, d in enumerate(own_d):
                lim = tuple(self.limits[d].tolist())
                if lim[0] < 0 or self.raw[d, c("speed")] <= 0:
                    continue
                area = self.stands(self.ground.areas(lim), own[i, 4], own[i, 5])
                if area < 0:
                    continue
                grp[i] = k = (lim, self.ground.first(lim, area))
                q = n.setdefault(k, [0, 0])
                q[0] += bool(self.is_builder[d])
                q[1] += 1
            top = sorted(n, key=lambda k: (-n[k][0], -n[k][1], *k[0], k[1]))[:REACH_N]
            nz, nx = self.ground.slope.shape
            j = np.clip((at[:, 0] // ground.SQ).astype(int), 0, nx - 1)
            i = np.clip((at[:, 1] // ground.SQ).astype(int), 0, nz - 1)
            ids = -10 - tuid[cell].astype(np.int64)
            for g, k in enumerate(top):
                tok[:, b0 + REACH_N + g] = self.share(*k, False)[i, j]
                tok[cell, b0 + REACH_N + g] = self.share(*k, True).ravel()[ids]
            for t, i_ in rows:
                if i_ in grp and grp[i_] in top:
                    tok[t, b0 + top.index(grp[i_])] = 1
        # armies: metal on squares of NEAR_SQ, summed over NEAR_N each way
        army = (self.raw[:, c("speed")] > 0) & (self.raw[:, c("fly")] <= 0) & (self.raw[:, c("ground_dps")] > 0) & \
            (self.raw[:, c("commander")] <= 0) & (self.raw[:, c("buildpower")] <= 0)
        metal = self.raw[:, c("metal")].astype(np.float64)
        e, known, age, _ = enemies
        ed = self.looks[e[:, 2].astype(int)]
        us = friends[army[friends[:, 2].astype(int)] & (friends[:, 9] >= 1)]
        ek = army[ed] & (known > 0)
        d = self.dead[np.searchsorted(self.dead[:, 0], f - LOST_S * FPS, side="right"):np.searchsorted(self.dead[:, 0], f, side="right")]
        d = d[army[d[:, 2].astype(int)] & np.array([self.ally_of(int(t)) == ally for t in d[:, 3]], bool)]
        gx, gz = int(self.size[0] // NEAR_SQ) + 1, int(self.size[1] // NEAR_SQ) + 1
        sq = lambda p, n: np.clip((p.astype(np.float64) // NEAR_SQ).astype(int), 0, n - 1)      # noqa: E731
        want = mine | cell
        X, Z = sq(at[want, 0], gx), sq(at[want, 1], gz)
        for k, (px, pz, w) in enumerate(((us[:, 4], us[:, 5], metal[us[:, 2].astype(int)]), (e[ek, 4], e[ek, 5], metal[ed[ek]]),
                                         (d[:, 4], d[:, 5], metal[d[:, 2].astype(int)]))):
            if not len(w):
                continue
            m = np.zeros((gz + 1, gx + 1))
            np.add.at(m, (sq(pz, gz) + 1, sq(px, gx) + 1), np.round(w))
            m = m.cumsum(0).cumsum(1)
            z0, z1, x0, x1 = np.maximum(Z - NEAR_N, 0), np.minimum(Z + NEAR_N + 1, gz), np.maximum(X - NEAR_N, 0), np.minimum(X + NEAR_N + 1, gx)
            tok[want, b0 + 2 * REACH_N + k] = np.log1p(m[z1, x1] - m[z0, x1] - m[z1, x0] + m[z0, x0]) / 5
        # enemies in sight or on radar now, against each own unit
        now = (known > 0) & (age <= 0) & (self.raw[ed, c("fly")] <= 0)
        ex_, ez, em = e[now, 4].astype(np.float64), e[now, 5].astype(np.float64), np.round(metal[ed[now]])
        if len(em):
            for t, i in rows:
                r = np.sqrt((ex_ - own[i, 4]) ** 2 + (ez - own[i, 5]) ** 2)
                k = b0 + 2 * REACH_N + 3
                tok[t, k] = np.log1p(em[r <= self.raw[own_d[i], c("manual_range")]].sum()) / 5 if self.raw[own_d[i], c("manual_range")] > 0 else 0
                tok[t, k + 1] = np.log1p(em[r <= self.raw[own_d[i], c("range")]].sum()) / 5 if self.raw[own_d[i], c("range")] > 0 else 0
                tok[t, k + 2] = max(0.0, 1 - r.min() / 1024)

    def cover(self, x, z, r):
        """The squares of NEAR_SQ within r of any (x, z), as counts along x (row, edges)."""
        gx, gz = int(self.size[0] // NEAR_SQ) + 1, int(self.size[1] // NEAR_SQ) + 1
        sq = lambda p, n: np.clip((p.astype(np.float64) // NEAR_SQ).astype(int), 0, n - 1)      # noqa: E731
        r = (r.astype(np.float64) // NEAR_SQ).astype(int)
        S = np.unique(np.stack([sq(x, gx), sq(z, gz), r], 1)[r > 0], axis=0)
        m = np.zeros((gz, gx + 1))
        for dz in range(-int(S[:, 2].max()), int(S[:, 2].max()) + 1) if len(S) else ():
            s = S[(np.abs(dz) <= S[:, 2]) & (S[:, 1] + dz >= 0) & (S[:, 1] + dz < gz)]
            w = np.sqrt((s[:, 2] * s[:, 2] - dz * dz).astype(np.float64)).astype(int)
            np.add.at(m, (s[:, 1] + dz, np.maximum(s[:, 0] - w, 0)), 1)
            np.add.at(m, (s[:, 1] + dz, np.minimum(s[:, 0] + w + 1, gx)), -1)
        return m.cumsum(1)[:, :gx] > 0

    def saw(self, a, f):
        """Per square the tick (every 300 frames, up to f) at which ally team a last had it in sight; -1 never."""
        if a not in self._saw:
            sight, mine, at, all_ = self.raw[:, STAT_NAMES.index("sight")], (self.ually == a) & (self.units[:, 9] >= 1), None, []
            for t in range(300, int(self.ufr[-1]) + 1, 300):
                lo, hi = np.searchsorted(self.ufr, [t, t + 1])
                u = self.units[lo:hi][mine[lo:hi]]
                c = self.cover(u[:, 4], u[:, 5], sight[u[:, 2].astype(int)])
                at = np.where(c, t // 300, -1 if at is None else at).astype(np.int16)
                all_.append(at)
            self._saw[a] = all_
        k = min(f // 300, len(self._saw[a]))
        return self._saw[a][k - 1] if k > 0 else np.full((int(self.size[1] // NEAR_SQ) + 1, int(self.size[0] // NEAR_SQ) + 1), -1, np.int16)

    def senses(self, tok, tuid, own, friends, enemies, ally, f, sx, sz):
        """Fills the last SENSE columns (see NEW). Same in tokens.cpp."""
        c, b0, o = STAT_NAMES.index, F - SENSE, len(KINDS) + NSTAT
        mine, cell = tok[:, KINDS.index("own")] > 0, tok[:, KINDS.index("cell")] > 0
        row = {int(u): i for i, u in enumerate(own[:, 1])}
        for t in np.nonzero(mine)[0]:
            i = row.get(int(tuid[t]))
            if i is None:
                continue
            d, wait = int(own[i, 2]), own[i, 11] == 5
            qi = self.queue_at(int(own[i, 1]), f) if self.is_builder[d] else None
            if qi is not None:
                s, cnt = int(self.queues[qi, 3]), int(self.queues[qi, 4])
                its = self.qitems[s:s + cnt, 0].astype(np.int64)
                wait = cnt > 0 and its[0] == 5
                made = -its[its < 0]
                made = made[made < len(self.raw)]
                bp = float(self.raw[d, c("buildpower")])
                if cnt and bp > 0:       # the items listed stop at 40: the rest taken as like them
                    tok[t, b0 + 1] = np.log1p(self.raw[made, c("buildtime")].astype(np.float64).sum() * (int(self.queues[qi, 2]) / cnt) / bp / 60) / 3
            tok[t, b0] = float(wait)
        gx, gz = int(self.size[0] // NEAR_SQ) + 1, int(self.size[1] // NEAR_SQ) + 1
        sq = lambda p, n: np.clip((p.astype(np.float64) // NEAR_SQ).astype(int), 0, n - 1)      # noqa: E731
        want = mine | cell
        X, Z = sq(tok[want, o].astype(np.float64) * 8192, gx), sq(tok[want, o + 1].astype(np.float64) * 8192, gz)
        z0, z1, x0, x1 = np.maximum(Z - COVER_N, 0), np.minimum(Z + COVER_N + 1, gz), np.maximum(X - COVER_N, 0), np.minimum(X + COVER_N + 1, gx)
        up = friends[friends[:, 9] >= 1]
        def mean(m):
            n = np.zeros((gz + 1, gx + 1))
            n[1:, 1:] = m
            n = n.cumsum(0).cumsum(1)
            return n[z1, x1] - n[z0, x1] - n[z1, x0] + n[z0, x0]
        area = (z1 - z0) * (x1 - x0)
        for k, name in enumerate(("radar", "sight")):
            tok[want, b0 + 2 + k] = mean(self.cover(up[:, 4], up[:, 5], self.raw[up[:, 2].astype(int), c(name)])) / area
        foe = self.boxes[self.boxes[:, 0] != ally].astype(np.float64)
        if len(foe):
            px, pz = tok[want, o].astype(np.float64) * 8192, tok[want, o + 1].astype(np.float64) * 8192
            dx = np.maximum(np.maximum(foe[None, :, 1] - px[:, None], px[:, None] - foe[None, :, 3]), 0)
            dz = np.maximum(np.maximum(foe[None, :, 2] - pz[:, None], pz[:, None] - foe[None, :, 4]), 0)
            tok[want, b0 + 4] = np.exp(-np.sqrt(dx * dx + dz * dz).min(1) / 2048)
        labs = own[(own[:, 9] >= 1) & (self.raw[own[:, 2].astype(int), c("factory")] > 0), 4:6].astype(np.float64) if len(own) else own[:, 4:6]
        if len(labs):
            near = lambda x, z: np.exp(-np.sqrt((labs[None, :, 0] - x[:, None]) ** 2 + (labs[None, :, 1] - z[:, None]) ** 2).min(1) / LAB_NEAR)      # noqa: E731
            tok[want, b0 + 9] = near(tok[want, o].astype(np.float64) * 8192, tok[want, o + 1].astype(np.float64) * 8192)
            t = np.array([t for t in np.nonzero(mine)[0] if int(tuid[t]) in row and self.is_builder[int(own[row[int(tuid[t])], 2])]], int)
            if len(t):
                tok[t, b0 + 10] = near(tok[t, F - NEW + 8].astype(np.float64) * 4096 + sx, tok[t, F - NEW + 9].astype(np.float64) * 4096 + sz)
        at = self.saw(ally, f - 1).astype(np.int64)
        tok[want, b0 + 5] = mean(np.where(at < 0, 1000, np.minimum(f - 1 - at * 300, 27000) * 800 // 27000)) / area / 1000
        e, _, age, _ = enemies
        e = e[age <= 60]
        m = np.zeros((gz, gx))
        np.add.at(m, (sq(e[:, 5], gz), sq(e[:, 4], gx)), 1)
        z0, z1, x0, x1 = np.maximum(Z - NEAR_N, 0), np.minimum(Z + NEAR_N + 1, gz), np.maximum(X - NEAR_N, 0), np.minimum(X + NEAR_N + 1, gx)
        tok[want, b0 + 6] = np.log1p(mean(m)) / 3
        for t in np.nonzero(mine)[0]:
            if int(tuid[t]) in row:
                hp = max(float(self.raw[int(own[row[int(tuid[t])], 2]), c("health")]) * float(tok[t, o + 4]), 1.0)
                soon = np.expm1(5 * float(tok[t, F - NEW + 12]))
                tok[t, b0 + 7] = np.exp(-hp / soon / 10) if soon > 0 else 0
                tok[t, b0 + 8] = np.log1p(hp) / 10

    def danger(self, tok, tuid, own, enemies, sx, sz):
        """Fills the danger columns (see NEW) of the own-unit and cell tokens. A gun: an enemy of known type with a
        weapon, not one last seen unfinished; a building as long as it is remembered, a unit while seen or on radar and
        GUN_AGE after. Ground guns for what stands on the ground, anti-air for what flies. Same in tokens.cpp."""
        e, known, age, a = enemies
        if not len(e):
            return
        c = STAT_NAMES.index
        s = self.raw[self.looks[e[:, 2].astype(int)]].astype(np.float64)
        seen = ((e[:, 10].astype(np.int64) >> (2 * self.allies.index(a))) & 1) > 0
        ok = known & ((s[:, c("ground_dps")] > 0) | (s[:, c("aa_dps")] > 0)) & ((s[:, c("speed")] <= 0) | (age <= GUN_AGE)) & ~(seen & (e[:, 9] < 1))
        if not ok.any():
            return
        s, ex_, ez_ = s[ok], e[ok, 4].astype(np.float64), e[ok, 5].astype(np.float64)
        aa_reach = np.where(s[:, c("aa_range")] > 0, s[:, c("aa_range")], s[:, c("range")])

        def fire(x, z, air, soon=0.0):
            dps, reach = (s[:, c("aa_dps")], aa_reach) if air else (s[:, c("ground_dps")], s[:, c("range")])
            g = dps > 0
            r2 = (reach[g] + soon * np.maximum(s[g, c("speed")], 0)) ** 2
            out = np.zeros(len(x))
            for i in range(0, len(x), 2048):
                d2 = (x[i:i + 2048, None] - ex_[None, g]) ** 2 + (z[i:i + 2048, None] - ez_[None, g]) ** 2
                out[i:i + 2048] = (d2 <= r2[None]) @ dps[g]
            return out
        at = F - NEW + 11
        m = np.nonzero(tok[:, KINDS.index("own")] > 0)[0]
        r = own[np.searchsorted(own[:, 1], tuid[m])]          # own rows are in uid order
        d = r[:, 2].astype(int)
        x, z = r[:, 4].astype(np.float64), r[:, 5].astype(np.float64)
        hp = np.maximum(self.raw[d, c("health")].astype(np.float64) * r[:, 8], 1.0)
        v = self.raw[d, c("speed")].astype(np.float64)
        goes = (v > 0) & (r[:, 12] >= 0) & (r[:, 13] >= 0) & (r[:, 12] < POS_MAX) & (r[:, 13] < POS_MAX) & (r[:, 11] != -1)
        for air in (False, True):
            w = np.nonzero((self.raw[d, c("fly")] > 0) == air)[0]
            if not len(w):
                continue
            now, soon = fire(x[w], z[w], air), fire(x[w], z[w], air, SOON)
            tok[m[w], at] = slog(now) / 5
            tok[m[w], at + 1] = slog(soon) / 5
            tok[m[w], at + 2] = np.where(now > 0, np.exp(-hp[w] / np.maximum(now, 1e-9) / 10), 0)
            q = w[goes[w]]
            if not len(q):
                continue
            dx, dz = r[q, 12].astype(np.float64) - x[q], r[q, 13].astype(np.float64) - z[q]
            k = (np.arange(TRIP) + 1) / TRIP
            f_ = fire((x[q, None] + dx[:, None] * k).ravel(), (z[q, None] + dz[:, None] * k).ravel(), air).reshape(len(q), TRIP).mean(1)
            tok[m[q], at + 3] = np.minimum(f_ * np.hypot(dx, dz) / v[q] / hp[q], 4) / 4
        m = np.nonzero(tok[:, KINDS.index("cell")] > 0)[0]
        w = -10 - tuid[m]
        tok[m, at + 4] = slog(fire(self.cells[w, 0].astype(np.float64), self.cells[w, 1].astype(np.float64), False)) / 5

    def cmd_bucket(self, c):
        c = c.astype(np.int64)
        return np.where(c < -1, 1, np.where(c < 199, self.bucket[np.clip(c + 1, 0, 199)], 7))

    def glob(self, team, f, coms=(0, 0, 0)):
        """The scene: clock, economy, map, start, skill, team sizes, and coms = (own, side's) commanders alive (12-21
        night: how much a commander's life is worth depends on how many its side has left)."""
        ec = self.econ[(self.econ[:, 1] == team) & (self.econ[:, 0] < f)]
        e = ec[-1, 2:12] if len(ec) else np.zeros(10)
        n_ally = sum(1 for t in self.teams.values() if t["ally"] == self.ally_of(team))
        n_enemy = sum(1 for t in self.teams.values() if t["ally"] != self.ally_of(team) and t["ally"] in self.allies)
        sx, sz = self.start.get(team, (self.size[0] / 2, self.size[1] / 2))
        skill = self.teams[team].get("skill") or 0
        w = self.meta.get("wind", [0, 0])
        return np.concatenate([[f / FPS / 600], slog(e) / 5, [w[0] / 30, w[1] / 30, self.meta.get("tidal", 0) / 30,
                               self.size[0] / 16384, self.size[1] / 16384, sx / 8192, sz / 8192, skill / 50,
                               n_ally / 8, n_enemy / 8, coms[0] / 2, coms[1] / 8,
                               1 / coms[1] if coms[1] else 0, coms[2] / 8]]).astype(np.float32)     # last: enemy commanders left (BAR's top bar)

    def ahead(self, team, f, tok, tuid, own_rows):
        """What came next, for training only (12-23: it was only ever asked what the player ordered, never what became of
        it). Per token, -1 where it does not apply: dies, a finished own unit gone within 10 s; gets, an unfinished one
        finished within a minute. later: log changes of metal and energy income, army value and extractors in a minute, nan
        when the game ends first."""
        n, end = len(tok), min(int(self.ufr[-1]) if len(self.ufr) else 0, self.gave_up.get(team, 1 << 30))
        won, plan = self.teams.get(team, {}).get("won"), self.plan(team, f, end)
        plan = {"plan": plan, "plan_w": 2.0 if won else 1.0}       # the winners' count twice (12-24, apexearth's)
        dies, gets, later = np.full(n, -1, np.int8), np.full(n, -1, np.int8), np.full(AHEAD, np.nan, np.float32)
        m = np.nonzero(tok[:, KINDS.index("own")] > 0)[0]
        if not len(m) or f + 300 > end:
            return {"dies": dies, "gets": gets, "later": later, **plan}
        r = own_rows[np.searchsorted(own_rows[:, 1], tuid[m])]
        done, at = r[:, 9] >= 1, np.full(len(r), f)
        gone = self.died_between(r[:, 1], at, at + 300)
        dies[m[done]] = gone[done]
        if f + 60 * FPS <= end:
            up = self.finished_between(r[:, 1], at, at + 60 * FPS)
            gets[m[~done]] = up[~done]
            c = STAT_NAMES.index

            def state(s, at_f):
                d = s[s[:, 9] >= 1, 2].astype(int)
                q = self.raw[d]
                army = (q[:, c("speed")] > 0) & ((q[:, c("ground_dps")] > 0) | (q[:, c("aa_dps")] > 0)) & (q[:, c("buildpower")] <= 0) & (q[:, c("commander")] <= 0)
                fr, cum = self.money(team)
                k, k0 = np.searchsorted(fr, at_f), np.searchsorted(fr, at_f - 10 * FPS)       # income over 10 s
                inc = (cum[k] - cum[k0])[[0, 5]] / max(k - k0, 1)
                return np.log1p([inc[0], inc[1] / 10, q[army, 0].sum() / 100, (q[:, c("metal_extract")] > 0).sum()])
            s = self.snapshot(f + 60 * FPS - 1)
            later = np.clip(state(s[s[:, 3] == team], f + 60 * FPS) - state(own_rows, f), -2, 2).astype(np.float32)
        return {"dies": dies, "gets": gets, "later": later, **plan}

    def dgunned(self, r, tok):
        """The enemy a d-gun click is on: its token, or -1. 12-24: drawn as a place in three steps, ours killed something with 21% of
        its shots, players 89%, whose shots pass within 40 elmos of an enemy 89% of the time. The enemy nearest the click within 72; else
        the nearest one the shot runs into (it flies straight on, to about 300) within 40 of its line."""
        e = np.nonzero(tok[:, KINDS.index("enemy")] > 0)[0]
        if not len(e):
            return -1
        o = len(KINDS) + NSTAT
        xz, at, me = tok[e, o:o + 2].astype(np.float64) * 8192, np.array([r[8], r[10]], float), np.array([r[6], r[7]], float)
        d = np.hypot(*(xz - at).T)
        if d.min() <= 72:
            return int(e[d.argmin()])
        v = (at - me) / max(np.hypot(*(at - me)), 1)
        q = xz - me
        on, off = q @ v, np.abs(q[:, 0] * v[1] - q[:, 1] * v[0])
        on[(on <= 0) | (on > 330) | (off > 40)] = np.inf
        return int(e[on.argmin()]) if np.isfinite(on.min()) else -1

    def targets(self, team, f, group, tok, tuid, own_rows, nprev=0, state_f=None):
        y = {"act": -1, "sel": np.zeros(len(tok), np.float32), "kind": -1, "mode": -1, "state": -1, "what": -1,
             "cell": -1, "fine": -1, "finer": -1, "face": -1, "tgt": -1, "gap": -1, "dir": -1, "sn": -1, "rad": -1, "rows": -1, "across": -1,
             "has_sel": 0, "raw": None,
             **self.ahead(team, state_f or f, tok, tuid, own_rows),
             "won": {True: 1, False: 0}.get(self.teams.get(team, {}).get("won"), -1)}   # did this side win the game
        opt = np.zeros((0, NSTAT), np.float32)
        if group is None:
            # the order after the ones in the history, not any order at f: mid-burst, those before it share its
            # frame (12-22)
            nxt = self.orders[self.orders[:, 1] == team, 0][nprev:nprev + 1]
            y["act"] = int(len(nxt) > 0 and nxt[0] < f + 10)
            return y, opt
        g0 = group[0]
        cmd, npar = int(g0[4]), int(g0[16])
        y["kind"] = order_kind(cmd, npar)
        y["mode"] = int(g0[5]) & MODE_BITS
        own = tok[:, KINDS.index("own")] > 0
        sel = own & np.isin(tuid, group[:, 2].astype(np.int64))
        y["sel"] = sel.astype(np.float32)
        y["has_sel"] = int(sel.any())
        bdef = int(g0[3])
        options = self.opts.get(bdef, [])[:MAX_OPT]
        opt = self.stat[options] if options else opt
        built = -cmd if cmd < 0 else -int(g0[9]) if cmd == 1 and npar >= 7 and g0[9] < 0 else None
        if built in options:
            y["what"] = options.index(built)
        pos = None
        if cmd < 0 and npar >= 3:
            pos, face = (g0[8], g0[10]), int(g0[11]) if npar >= 4 else 0
            y["face"] = face % 4
            self.line_labels(y, group, fold=False)      # a line of buildings: from the first, in queue order
        elif cmd == 1 and npar >= 7 and g0[9] < 0:      # insert: a build at the queue's front (V 4 after 12-20)
            pos = (g0[11], g0[13])
        elif npar >= 3 and cmd in (10, 15, 16):         # move, fight, patrol: one point each, maybe a formation
            pos = self.line_labels(y, group, fold=True)  # a formation: its centre
        elif npar >= 3 and cmd == DGUN:
            y["tgt"] = self.dgunned(g0, tok)
        elif npar >= 3 and cmd not in (1, 2):           # other place orders (area, ground): the first point
            pos = (g0[8], g0[10])
            if npar >= 4 and AREA + cmd in ORDER_KINDS:
                y["rad"] = rad_class(g0[11])
            elif cmd == 20:
                y["rad"] = 0
        elif npar in (1, 2) and cmd in TGT_KINDS:
            hit = np.nonzero(tuid == int(g0[8]))[0]
            hit = [i for i in hit if KINDS[int(tok[i, :len(KINDS)].argmax())] in TGT_TOKENS.get(cmd, KINDS)]
            y["tgt"] = int(hit[0]) if len(hit) else -1     # a target outside TGT_TOKENS: no label
        elif npar >= 1 and cmd in STATE_KINDS:
            y["state"] = int(np.clip(g0[8], 0, 2))
        elif cmd == 2:      # remove: which queue token it took out (the recorder's QR line), if any
            real = self.oreal_of[team][nprev] if nprev < len(self.oreal_of.get(team, ())) else g0[0]
            y["tgt"] = self.removed_token(int(g0[2]), int(real), tuid, state_f)
        y["raw"] = [bdef, cmd, built or 0, g0[6], g0[7], *(pos or (-1, -1))]
        if pos is not None and 0 <= pos[0] < self.size[0] and 0 <= pos[1] < self.size[1]:
            cx, cz = int(pos[0] // CELL), int(pos[1] // CELL)
            hit = np.nonzero(tuid == -10 - (cz * self.ncx + cx))[0]
            if len(hit):
                y["cell"] = int(hit[0])
                y["fine"] = int((pos[1] % CELL) // 64) * 8 + int((pos[0] % CELL) // 64)
                y["finer"] = int((pos[1] % 64) // 16) * 4 + int((pos[0] % 64) // 16)
        return y, opt

    @staticmethod
    def line_labels(y, group, fold):
        """The gesture's line labels (gap, dir, sn) into y; returns its place: a formation's centre (the middle of
        its fitted segment), a build line's first building. Points not on a line: gap -1 (no loss), place the
        middle of their extent or the first."""
        p = group[:, [8, 10]]
        _, first = np.unique(p, axis=0, return_index=True)
        pts = p[np.sort(first)]                        # each point once, in the order given
        lo, hi = pts.min(0), pts.max(0)
        place = (float(pts[0, 0]), float(pts[0, 1])) if not fold else (float(lo[0] + hi[0]) / 2,
                                                                       float(lo[1] + hi[1]) / 2)
        if len(pts) == 1:
            y["gap"] = 0
            return place
        line = line_of(pts, fold) if fold or len(pts) <= NSN + 1 else None
        grid = grid_of(pts.astype(np.float64)) if line is None and not fold else None
        if grid is not None:
            y["gap"], y["dir"], m, k, y["across"], place = grid
            y["sn"], y["rows"] = min(m - 1, NSN) - 1, min(k, NROWS) - 1
            return place
        if line is None:
            return place
        y["gap"], y["dir"] = line[0], line[1]
        place = line[3]
        if not fold:
            y["sn"] = min(line[2] - 1, NSN) - 1
            y["rows"] = 0
        return place

    def removed_token(self, uid, f, tuid, state_f=None):
        """The queue token of the item a remove order at frame f took out of unit uid's queue, or -1."""
        r = self.ridx.get((f, uid))
        qi = self.queue_at(uid, state_f or f)    # the queue the inputs show
        if r is None or qi is None or self.removed[r, 3] == 0:
            return -1
        it = self.ritems[self.removed[r, 2]]
        for j, (at, _) in enumerate(self.queue_runs(qi)):
            if (self.qitems[at] == it).all():
                hit = np.nonzero(tuid == -(QTOK + uid * QSTEP + j))[0]
                return int(hit[0]) if len(hit) else -1
        return -1

    # ---- which moments ----
    def decisions(self, team, last_frame):
        """[(frame, rows of one gesture, rows before it)] for the team's orders up to last_frame."""
        mine = self.orders[(self.orders[:, 1] == team) & (self.orders[:, 0] <= last_frame)]
        out, i = [], 0
        key = gesture_key
        while i < len(mine):
            j = i + 1
            while j < len(mine) and key(mine[j]) == key(mine[i]):
                j += 1
            out.append((int(mine[i, 0]), mine[i:j], i))
            i = j
        return out

    def players(self):
        """Teams that gave orders (not spectators, not the world)."""
        return sorted(set(self.orders[:, 1].astype(int).tolist()) & set(self.start))
