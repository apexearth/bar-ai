#!/usr/bin/env python3
"""Run the army model for a local game through game-patches/gadgets/dev_armynet.lua.

    python tools/armynet/serve.py --dir <the game's write dir> --model runtime/armynet/<run>/model.pt [--seed 1]

Reads armynet_static.txt once and armynet_state.txt each time its frame advances; answers in armynet_orders.txt
(written whole, then renamed). Our AI's units count as ours in the view, as a player's own units did in training;
orders go to the holder's units only. Each unit takes a new order with the probability the model gives (players
give one about every ten seconds per unit); the kind and place are the model's best.
"""
import math
import os
from collections import defaultdict
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import front  # noqa: E402
from data import ABSENT_ON, CLASSES, G, GLAYER, LOSSMEM, LOSS_S, MEMORY_S, RECENT_S, STAT_F, STEP, Game, absence_ctx, absent_of, base_axis, collate, face_dir, fold_history, history_rows, unit_stats  # noqa: E402
import data as _data  # noqa: E402
_data.BLOCK_MIN = 0   # BARAI_BLOCK_MIN is a training draw; play is one fixed limit (Fable 12-06)
import netrun  # noqa: E402
from netrun import sigmoid, softmax  # noqa: E402
from tasks import GROUP_R, QUIET, Tracker, cluster_targets  # noqa: E402
import standing  # noqa: E402

KIND_CMD = {0: 0, 1: 10, 2: 16, 3: 20, 4: 16, 5: 15}
# players' line drags: median 415 elmos for a median 7-unit click (group_orders.py, 40 games), ~64 between units
LINE_GAP = 64.0
SHAPES = {"point": 0, "line": 0, "arc": 0}  # force orders by shape, logged each minute
COMMIT = {"kept": 0, "changed": 0}  # --commit: decisions that kept the force's order or changed it, logged each minute
ROWS = {"forces": 0, "rows": 0}  # arc formations and their rows (his 11-22: not 7-8 deep)
ARC_ROWS = 3          # --arc-rows
RANGE_FRAC = 0.95     # --range-frac: how far back past the front a unit may stand, as a share of its range
STANDOFF = 0.0        # --standoff F: the front arc no further than F x the shortest armed range from what it faces (0 off)
KIND_MODE = "model"   # --kind-mode model|fight|fightnear
CLUSTER_FIGHT = False  # --cluster-fight: a move aimed within reach of a known enemy cluster or their presumed base goes as a fight order (todo/armynet-objectives.md E1)
FORCE_IDLE = False     # --force-idle: a force standing idle at its target is asked every decision, no click roll (E2)
ALWAYS = False         # --always: every force takes the model's order at every decision, no click roll (his 12-06 watch ask)
# Fable 12-06, which serve-side system put a unit somewhere other than the model's place: LFO is learned_force_order's
# record of its last call (place argmax/region/sample, commit hold, shape); SYS_SEC unit-seconds with the executed
# target over SYS_R from the force's best place, by the systems that set it; SYS_ALT consecutive orders on one unit
# within SYS_ALT_S set by different systems (A-B), SYS_ABA A-B-A; logged each minute as "systems"; a commit hold adds
# "commit" to units whose held point is over SYS_R from the best place; "other" = over SYS_R with none of them
LFO = {}
SYS_R, SYS_ALT_S = 300.0, 10.0
SYS_SEC = defaultdict(float)
SYS_ALT = defaultdict(int)
SYS_ABA = [0]
UNIT_SYS = {}    # uid -> (x, z, tags)
UNIT_HIST = {}   # uid -> [(frame, systems label)], last three
SYS_LAST = [-1]
NONFINITE = [0]
STATE_MT = [0.0]   # the state file's write time, for the answer latency (state written to orders written)
READ_MT = [None]   # the write time of the last state file read whole
LATENCY = []
SYS_DUMPF = None   # test games: sys_orders.txt in the seat folder, every order with the systems that set it
STAND = None           # --stand <dir>: the standing-order head (stand4.onnx, Fable 12-03): none / keep / adjust / new per force
STAND_LOG = defaultdict(int)
CLUSTER_FLOOR = 2000.0  # metal of known enemy buildings within CLUSTER_R that makes a cluster (objectives_army.FLOOR)
CLUSTER_R = 800.0
E_DETAIL = defaultdict(int)  # (force size, place, new/old, answer) -> E2 forced answers
SRC_LOG = False              # orders by source and aimed cell (issues/army-off-axis-corner.md); on in test games
SRC_COUNT = defaultdict(int)  # (source, turned-frame cell 0-8) -> orders
TURN = [None]                 # (flip x, flip z) so our buildings' centre is bottom-left
POINTER = False               # --pointer: an attack goes to the enemy the target head picks (model with t_query)
PTR_LOG = [0, 0]              # attacks sent by the pointer, attacks that fell back to the nearest rule
E_LOG = {"fight": 0, "moves": 0, "forced": 0, "same": 0, "deeper": 0, "sideways": 0, "back": 0, "released": 0}
FORCE_THREAT = False   # --force-threat: when an enemy armed unit is newly seen within reach of our buildings or builders, every force is asked that step
T_LOG = {"steps": 0, "answers": []}  # (answer, force metal / raid metal) per forced force
FORCE_FIRE = False     # --force-fire: a force with a member newly hurt (hp lost in the last 5 s) is asked that step
FORCE_SEEN = False     # --force-seen: a known enemy cluster that was not there at the last step: every force is asked
V_LOG = {"fire": {"events": 0, "answers": []}, "seen": {"events": 0, "answers": []}}


def answer_to(tx, tz, fx, fz, pt, axis):
    """Where a forced answer went: stay (within 300), toward / away from `pt` (300 closer / farther), else by the
    start-to-start axis forward / back / sideways."""
    if np.hypot(tx - fx, tz - fz) < 300.0:
        return "stay"
    if pt is not None:
        d0, d1 = np.hypot(fx - pt[0], fz - pt[1]), np.hypot(tx - pt[0], tz - pt[1])
        if d1 < d0 - 300.0:
            return "toward"
        if d1 > d0 + 300.0:
            return "away"
    dv = float(axis(tx, tz)) - float(axis(fx, fz))
    return "forward" if dv > 0.05 else ("back" if dv < -0.05 else "sideways")


def cluster_cells(grid, sx, sz):
    """Positions of remembered enemy buildings whose metal within CLUSTER_R reaches CLUSTER_FLOOR (grid channel 8)."""
    w = np.expm1(np.clip(grid[8], 0, 20))
    zz, xx = np.nonzero(w > 0)
    if not len(zz):
        return np.zeros((0, 2))
    px, pz, m = (xx + .5) * sx, (zz + .5) * sz, w[zz, xx]
    d2 = (px[:, None] - px[None]) ** 2 + (pz[:, None] - pz[None]) ** 2
    over = (d2 <= CLUSTER_R ** 2) @ m >= CLUSTER_FLOOR
    return np.stack([px[over], pz[over]], 1)
HYB_CLUSTER = False    # --hybrid-cluster: units at a live known enemy cluster go to the AI's own attack until no building is in view (E3)
PLACE_SRC = "cells"   # --place cells|goal
SPLIT_DEFS = 0        # --split-defs: ground forces split by unit def
AIR_COMMIT = 0.0      # --air-commit F: an all-air force keeps its order while its place rates F of the best (his 12-06)
GROUP_HEAD = None     # --group-head <pt>: ground forces from group_head.py's learned affinity (his 12-06), not position
GH_LOG = [0, 0, 0]    # decisions, forces made, units in them
GATHER = 0            # --gather: a ground force of 1-2 units joins a force with a unit of the same def within GROUP_R (11-24)
GATHER_LOG = [0, 0]   # forces gathered, decisions
UNIT_CONTACT = 0      # --unit-contact: units within 600 of a visible enemy army unit follow the unit heads (11-24)
UC_LOG = [0, 0, 0.0, 0.0]   # in-contact unit-steps, unit orders given, sum of one-step p, unit-steps x gap
HYBRID = 0           # --hybrid: units in contact go back to the AI's own fight logic (11-24)
HYB_HOLD = 90        # frames a released unit stays the AI's, renewed each step it is in contact
HYB_LOG = [0, 0]     # released unit-steps, release lines sent
JUDGE_K = 0          # --judge K: of the place head's top K cells the move judge picks one (11-25: the model proposes, the judge chooses)
JUDGE_LOG = [0, 0]   # force-steps judged, picks that differ from the place head's best
EXPLORE_T = 0.0      # --explore T: self-play only, never his games: a share of force-steps take a place sampled at temperature T
EXPLORE_P = 0.2      # --explore-p: that share
EXPLORE_K = 8        # among the place head's top K cells
EXPLORE_LOG = [0, 0]  # force-steps explored, of those a cell other than the head's best
ARC_INRANGE = 0       # --arc-inrange: the front within the shortest range, no row pushed past its units' range
ARC = {"slots": 0, "in_range": 0, "in_range_old": 0}  # armed units placed on range arcs, and those standing within their range of what the arc faces
RANGE_STOP = 0        # --range-stop (design (m)): range_place and range_stop
RS_MARGIN_S = 2.0   # Fable 12-06: a unit outranges a threat only by its real reach + the threat's speed x this + RS_PAD
RS_PAD, RS_MOBILE_S, RS_SEND_S, RS_TOL = 50.0, 60.0, 1.0, 16.0   # RS_SEND_S: the rule sends a unit at most one order a second, so a threat's reach counts that long of its walk
RS_HULL = 80.0     # elmos of hull radius per unit of the stats' size (sqrt(fx fz) / 10, footprint squares of 16)
RS_TURNS = (0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8)   # bearings tried, in 22.5-degree steps from straight away
RS_OWN = {}        # uid -> [frame the rule last sent it an order, that point x, z, holder]: the units the rule owns
RS_RESEND_S = 5.0  # the same point is sent again after this long if the unit is not there
# so far in the game: units checked, no threat on the path, stopped short, only reaches that outrange them, starting inside a
# reach, elmos cut, force orders checked, split (some members stopped short, others not), split with others walking into a
# reach that outranges them; unit-readings the rule owned, units it took, orders it sent, units it released, units left in
# a reach because the threat is as fast, placings with no clear bearing
RS = {"units": 0, "clear": 0, "short": 0, "outranged": 0, "inside": 0, "cut": 0.0, "orders": 0, "split": 0,
      "split_in": 0, "owned": 0, "took": 0, "sent": 0, "released": 0, "stay_slow": 0, "into": 0}


sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from livedefs import LiveDefs  # noqa: E402
LIVE = None   # the game's own unit stats, from the static file's C/E/W lines (his 12-02 ruling)


def force_orders(members, p, kind_probs, cell_probs, off, ux, uz, rng_of, cell_fwd, axis, sx, sz, rng, layer):
    """One order for a force, the way a player clicks a group (his 11-20): one draw on the members' mean chance, one
    kind and one place from their summed distributions (direction first, as for a unit), then a line across the enemy
    direction at the target. With `layer` (his 11-20, measured as its own arm: players do not do it) the shortest-range
    armed units stand on the line and each longer-range one is set back toward our side by its extra range, so every
    gun reaches the same front; units with no gun stand one row behind the last. Returns None, or (kind, [(member,
    x, z)])."""
    if rng.random() >= float(np.mean(p[members])):
        return None
    k = int(kind_probs[members].mean(0).argmax())
    cx, cz = float(ux[members].mean()), float(uz[members].mean())
    probs = cell_probs[members].mean(0)
    fu = float(axis(cx, cz))
    back, fwd = cell_fwd < fu - 0.1, cell_fwd > fu + 0.1
    regions = [back, fwd, ~(back | fwd)]
    mass = np.array([probs[r].sum() for r in regions])
    if mass.sum() <= 0:
        return None
    pick = int(min((rng.random() > np.cumsum(mass / mass.sum())).sum(), 2))
    c = int(np.where(regions[pick], probs, -1.0).argmax())
    j0 = members[int(np.argmax(p[members]))]
    tx, tz = (c % G + off[j0, 0]) * sx, (c // G + off[j0, 1]) * sz
    if k in (0, 3) or len(members) == 1:
        return k, [(j, tx, tz) for j in members]
    # toward the enemy at the target: the way the forward axis rises
    h = 64.0
    ex_, ez_ = float(axis(tx + h, tz)) - float(axis(tx - h, tz)), float(axis(tx, tz + h)) - float(axis(tx, tz - h))
    n = (ex_ * ex_ + ez_ * ez_) ** 0.5
    if n <= 0:
        dx, dz = tx - cx, tz - cz
        n = (dx * dx + dz * dz) ** 0.5
        if n < 1.0:
            return k, [(j, tx, tz) for j in members]
        ex_, ez_ = dx, dz
    ex_, ez_ = ex_ / n, ez_ / n
    lx, lz = -ez_, ex_
    rngs = np.array([rng_of.get(int(j), 0.0) for j in members])
    armed = rngs > 0
    if layer and armed.any():
        depth = np.where(armed, rngs - rngs[armed].min(), 0.0)
        depth[~armed] = depth[armed].max() + LINE_GAP
    else:
        depth = np.zeros(len(members))
    rows = {}
    for j, dpt in zip(members, depth):
        rows.setdefault(int(round(dpt / LINE_GAP)), []).append(int(j))
    out = []
    for r, js in rows.items():
        js = sorted(js, key=lambda j: (ux[j] - cx) * lx + (uz[j] - cz) * lz)
        for i, j in enumerate(js):
            s = (i - (len(js) - 1) / 2.0) * LINE_GAP
            out.append((j, tx - ex_ * r * LINE_GAP + lx * s, tz - ez_ * r * LINE_GAP + lz * s))
    return k, out


def arc_slots(members, tx, tz, pt, length, rngs, armed, ux, uz):
    """Range arcs (his 11-21: "you can draw curves", which units stand in front or behind): the force stands on arcs
    around what it faces (pt), the front arc through the model's chosen place, each unit stepped back by how much
    its range exceeds the shortest (unarmed ones a row behind all), spread along its arc by the learned length,
    never wider than a half circle. Players don't draw these (2% curved, no range layering), so this is a design."""
    px, pz = pt
    r0 = float(np.hypot(tx - px, tz - pz))
    if ((STANDOFF > 0.0) or ARC_INRANGE) and armed.any():
        r0 = min(r0, (STANDOFF if STANDOFF > 0.0 else RANGE_FRAC) * float(rngs[armed].min()))   # the front at fighting range
    th0 = float(np.arctan2(tz - pz, tx - px))
    if armed.any():
        depth = np.where(armed, rngs - rngs[armed].min(), 0.0)
        # his 11-22 watch: Centurions in front, Thugs and Rocket bots stepped so far back they only watched -- the steps
        # were added to the chosen place, which may already stand off. No unit stands back past its own range from what
        # it faces, and none in front of the front arc
        ARC["in_range_old"] += int(((r0 + depth[armed]) <= rngs[armed]).sum())
        depth = np.where(armed, np.maximum(np.minimum(r0 + depth, RANGE_FRAC * rngs) - r0, 0.0), depth)
        depth[~armed] = depth[armed].max() + LINE_GAP
        ARC["slots"] += int(armed.sum())
        ARC["in_range"] += int(((r0 + depth[armed]) <= rngs[armed]).sum())
    else:
        depth = np.zeros(len(members))
    # AT MOST ARC_ROWS ROWS (his 11-22: "formations 7 or 8 lines deep ... totally inefficient for keeping units within
    # fighting range to concentrate their fire"): a row per distinct range stacked one row per type; the units are now
    # cut by their wanted depth into at most ARC_ROWS rows of equal count, each row standing at the shallowest depth any
    # of its units wants -- so every unit stays inside its range -- and the rows widen instead of deepening
    order = sorted(range(len(members)), key=lambda q: depth[q])
    nrow = min(ARC_ROWS, len(set(np.round(depth / LINE_GAP).astype(int).tolist())))
    per = int(np.ceil(len(members) / max(nrow, 1)))
    rows = {}
    for q_i, q in enumerate(order):
        rows.setdefault(q_i // per, []).append((int(members[q]), float(depth[q])))
    ROWS["forces"] += 1
    ROWS["rows"] += len(rows)
    widest = max(len(v) for v in rows.values())
    gap = max(length / max(widest - 1, 1), 40.0)
    out = []
    for r, jd in rows.items():
        js = [j for j, _ in jd]
        rad = r0 + min(d for _, d in jd)
        if out:
            rad = max(rad, prev_rad + LINE_GAP)   # a row never stands on the one before it...
            if ARC_INRANGE:
                # ...unless that takes one of its armed units out of its range (his 11-22: arcs, but every unit that
                # has to fire within range): then it shares the arc before it, spread along it
                lim = min((RANGE_FRAC * rngs[members.tolist().index(j)] for j, _ in jd if armed[members.tolist().index(j)]),
                          default=rad)
                rad = min(rad, max(lim, r0))
        prev_rad = rad
        rel = {j: (float(np.arctan2(uz[j] - pz, ux[j] - px)) - th0 + np.pi) % (2 * np.pi) - np.pi for j in js}
        js = sorted(js, key=rel.get)
        dphi = min(gap / rad, np.pi / max(len(js) - 1, 1))
        for i, j in enumerate(js):
            phi = th0 + (i - (len(js) - 1) / 2.0) * dphi
            out.append((j, px + rad * float(np.cos(phi)), pz + rad * float(np.sin(phi))))
    return out


def range_stop(ux, uz, tx, tz, own_r, cx, cz, cr, hull=None, cv=None):
    """Design (m), range at execution. A threat's real reach on a unit: its range cr + the unit's hull + RS_SEND_S of
    the threat's walk cv. Per unit, the first known threat it outranges (own_r > real reach) whose real reach + RS_PAD
    the straight path from (ux, uz) to (tx, tz) enters; threats whose reach holds the start, and threats that outrange
    it, are passed over. The unit stops on the path at min(real reach + RS_PAD, own_r) from that threat (where it
    already stands, if it is that close), or at the reach's edge when the path never comes that close. Returns the new targets and a status per unit: 0 nothing on the path, 1 stopped
    short, 2 the path enters only reaches that outrange it, 3 its start inside the reach of one it outranges and
    nothing entered after."""
    n = len(ux)
    nx, nz, status = tx.astype(np.float64).copy(), tz.astype(np.float64).copy(), np.zeros(n, np.int64)
    if not n or not len(cx):
        return nx, nz, status
    dx, dz = (tx - ux)[:, None], (tz - uz)[:, None]
    ox, oz = (ux[:, None] - cx[None]), (uz[:, None] - cz[None])
    a = dx * dx + dz * dz
    b = 2.0 * (dx * ox + dz * oz)
    # a threat's real reach on the unit: its range + the unit's hull + RS_SEND_S of its walk (Fable 12-05)
    rr = cr[None] + (np.zeros(n) if hull is None else hull)[:, None] + (np.zeros(len(cx)) if cv is None else cv)[None] * RS_SEND_S
    reach = rr + RS_PAD
    c = ox * ox + oz * oz - reach * reach
    inside = c <= 0.0
    disc = b * b - 4.0 * a * c
    with np.errstate(invalid="ignore", divide="ignore"):
        t1 = (-b - np.sqrt(np.maximum(disc, 0.0))) / (2.0 * a)
    enters = ~inside & (a > 1.0) & (disc >= 0.0) & (t1 >= 0.0) & (t1 <= 1.0)
    # threats that outrange the unit are passed over (review 12-05: a remembered long gun deep in their base is the
    # first reach nearly every path enters, and would hide the turret line in front of it)
    outr = own_r[:, None] > rr + (np.zeros(len(cx)) if cv is None else cv)[None] * RS_MARGIN_S + RS_PAD
    t1 = np.where(enters & outr, t1, np.inf)
    first = t1.argmin(1)
    hit = np.isfinite(t1[np.arange(n), first])
    status[~hit & (enters & ~outr).any(1)] = 2
    status[~hit & (status == 0) & (inside & outr).any(1)] = 3
    for j in np.flatnonzero(hit):
        i = int(first[j])
        s = min(float(rr[j, i]) + RS_PAD, float(own_r[j]))
        aj, bj = float(a[j, 0]), float(b[j, i])
        cj = float(ox[j, i] ** 2 + oz[j, i] ** 2) - s * s
        dj = bj * bj - 4.0 * aj * cj
        if cj <= 0.0:
            t = 0.0
        elif dj >= 0.0:
            t = (-bj - math.sqrt(dj)) / (2.0 * aj)
        else:
            t = float(t1[j, i])
        t = min(max(t, 0.0), 1.0)
        if t >= 1.0:
            continue
        status[j] = 1
        nx[j], nz[j] = ux[j] + t * (tx[j] - ux[j]), uz[j] + t * (tz[j] - uz[j])
    return nx, nz, status


def track_losses(rows, frame, alive, loss_log, hit_log, ally_by_team, cls_by_def, metal_by_def, holders, uids=None):
    """(l), the serve form of the loss memory: the bridge lists every finished friendly unit each state (buildings
    on the 10-s states only), so one that leaves the list died where it was last seen. Our own team's count only if
    hit in their last 10 s (X lines), so a reclaim or a gift is not a loss; allies' have no X lines and count only if
    their health fell in the 10 s before they left (a reclaimed or self-destructed unit mostly leaves at the health it
    had). Appends (frame, ally, x, z, metal) to loss_log and keeps its last LOSS_S[-1] seconds."""
    own = holders[0][1]
    ally = ally_by_team.get(own, -9)
    cur = rows[rows[:, 0] == frame]
    fr_ = cur[(np.array([ally_by_team.get(int(t), -8) for t in cur[:, 3]]) == ally) & (cur[:, 9] >= 1.0)]
    bld_step = frame % 300 == 0
    now = set()
    for r in fr_:
        uid = int(r[1])
        now.add(uid)
        hps = [q for q in (alive[uid][5] if uid in alive else []) if q[0] >= frame - 300] + [(frame, float(r[8]))]
        alive[uid] = (frame, float(r[4]), float(r[5]), int(r[2]), int(r[3]), hps)
    hit = set()
    for h in hit_log:
        hit.update(h[h[:, 0] > frame - 300, 2].astype(np.int64).tolist())
    for uid in [u_ for u_ in alive if u_ not in now]:
        f0, x, z, d, t, hps = alive[uid]
        if cls_by_def.get(d, 7) == 0 and not bld_step:
            continue   # a standing building is listed on the 10-s states only
        del alive[uid]
        if t == own and uid not in hit:
            continue
        if t != own and not hps[-1][1] < max(q[1] for q in hps) - 0.01:   # health is a share of full
            continue
        loss_log.append((float(frame), float(ally), x, z, metal_by_def.get(d, 0.0)))
        if uids is not None:   # lossmem_parity.py: which units
            uids.append((uid, d, t))
    while loss_log and loss_log[0][0] <= frame - LOSS_S[-1] * 30:
        loss_log.pop(0)


def range_threats(g, holder, frame, speeds=False):
    """The threats (m) stops short of: enemy armed ground units and commanders this side sees or saw in the last
    RS_MOBILE_S, and every remembered enemy building with a ground weapon, with their ranges (data._memory); with
    speeds=True also their speeds (0 for a building)."""
    ally = g.ally_of[holder]
    mx, mz, md, mage, mst, _, _ = g._memory(g.allies.index(ally), frame, ally)
    if not len(md):
        return (np.zeros(0),) * (4 if speeds else 3)
    gun = g.d_g[md] > 0
    mob = ~mst & np.isin(g.d_cls[md], (2, 3)) & (mage <= RS_MOBILE_S)
    k = gun & (mob | mst) & (g.d_range[md] > 0)
    out = mx[k].astype(np.float64), mz[k].astype(np.float64), g.d_range[md[k]].astype(np.float64)
    if speeds:
        out += (np.where(mst[k], 0.0, g.d_speed[md[k]]).astype(np.float64),)
    return out


def range_place(ux, uz, own_r, own_v, hull, owned, tx, tz, cx, cz, cr, cv):
    """Design (m), the rule owns the units it places (Fable 12-05, after the every-reading games). A threat's real
    reach on this unit is its range + the unit's hull + RS_SEND_S of the threat's walk; the unit outranges it only if
    its own range clears that. A unit faster than such a threat (or the threat a building) that comes within its reach +
    RS_PAD is the rule's, and stays the rule's until no such threat is within reach + 2 RS_PAD, or it stands clear at
    its range and the model's order (tx, tz; nan for none) keeps it there. While it is the rule's it is placed at the
    stand of the deepest such threat, min(reach + RS_PAD, own range), at the bearing nearest straight away from it whose
    point is outside every other threat's real reach (+ RS_PAD for threats that outrange it). A model order that keeps
    an unowned unit clear (ends at the stand, its path never nearer than the stand or than the unit stands now) is left.
    (tx, tz) is the model's new order, or for a unit the rule does not own its standing order. While the rule owns a unit
    the model's order is dropped (Fable 12-06); it is released only when no such threat is near. A unit outranges a
    threat only if its range clears the real reach by the threat's speed x RS_MARGIN_S + RS_PAD.
    Returns (status, x, z, into): 0 nothing, 5 in reach of one it outranges that is as fast (left to the model), 7
    placed at (x, z), 8 released; into: no point was outside every other threat's reach, so the point is only outside
    the reaches that outrange it, or (none of those either) the rule lets the unit go."""
    nan = float("nan")
    if not len(cx):
        return (8 if owned else 0), nan, nan, False
    rr = cr + hull + cv * RS_SEND_S
    ox, oz = ux - cx, uz - cz
    d = np.hypot(ox, oz)
    qual = own_r > rr + cv * RS_MARGIN_S + RS_PAD
    fast = (own_v > cv) | (cv <= 0)
    q = qual & fast & (d <= rr + (2.0 * RS_PAD if owned else RS_PAD))
    if not q.any():
        return (8 if owned else (5 if (qual & ~fast & (d <= rr + RS_PAD)).any() else 0)), nan, nan, False
    i = int(np.argmin(np.where(q, d - rr, np.inf)))
    stand = min(float(rr[i]) + RS_PAD, float(own_r))
    di = float(d[i])
    if np.isfinite(tx) and not owned:
        sx_, sz_ = tx - ux, tz - uz
        a_ = sx_ * sx_ + sz_ * sz_
        t_ = min(max(-(float(ox[i]) * sx_ + float(oz[i]) * sz_) / a_, 0.0), 1.0) if a_ > 1.0 else 0.0
        clear = (float(np.hypot(float(ox[i]) + t_ * sx_, float(oz[i]) + t_ * sz_)) >= min(stand, di) - RS_TOL
                 and float(np.hypot(tx - float(cx[i]), tz - float(cz[i]))) >= stand - RS_TOL)
        if clear:
            return (8 if owned else 0), nan, nan, False
    base = float(np.arctan2(float(oz[i]), float(ox[i]))) if di > 1.0 else 0.0
    lim = rr + np.where(qual, 0.0, RS_PAD)
    for k in RS_TURNS:
        ang = base + k * (np.pi / 8.0)
        px, pz = float(cx[i]) + stand * float(np.cos(ang)), float(cz[i]) + stand * float(np.sin(ang))
        dm = np.hypot(px - cx, pz - cz)
        dm[i] = np.inf
        if (dm > lim).all():
            return 7, px, pz, False
    for k in RS_TURNS:
        ang = base + k * (np.pi / 8.0)
        px, pz = float(cx[i]) + stand * float(np.cos(ang)), float(cz[i]) + stand * float(np.sin(ang))
        dm = np.hypot(px - cx, pz - cz)
        if (qual | (dm > lim)).all():
            return 7, px, pz, True
    return (8 if owned else 0), nan, nan, True


_RING = {}


HELD_POINT_R = 16.0   # a standing order whose targets lie within this RMS of their mean was a point (a spread's gap >= 24)


def held_shape(tok, mem, mapx, mapz, S):
    """The standing order's shape (Fable 12-03: an adjust keeps it): spread or point, the targets' principal axis and
    their extent along it."""
    mem = np.asarray(mem)
    h = mem[tok[mem, 21] > 0.5]
    tx = (tok[h, 10] * mapx + tok[h, 22] * 2000).astype(np.float64) - S[0]
    tz = (tok[h, 11] * mapz + tok[h, 23] * 2000).astype(np.float64) - S[1]
    sxx, szz, sxz = float(np.mean(tx * tx)), float(np.mean(tz * tz)), float(np.mean(tx * tz))
    ang = 0.5 * float(np.arctan2(2.0 * sxz, sxx - szz))
    lx, lz = float(np.cos(ang)), float(np.sin(ang))
    pr = tx * lx + tz * lz
    return (len(h) >= 2 and math.sqrt(sxx + szz) > HELD_POINT_R, lx, lz, float(pr.max() - pr.min()))


def stand_ring(p, S, mapxz):
    """The adjust read-out (Workhorse's SPEC 12-03): the force's cells in the ring KEEP_R..ADJ_R around its standing
    target, renormalised; the disc when the ring holds no mass."""
    if mapxz not in _RING:
        _RING[mapxz] = standing.cell_centres(G, mapxz[0], mapxz[1])
    CX, CZ = _RING[mapxz]
    d2 = (CX - S[0]) ** 2 + (CZ - S[1]) ** 2
    q = np.where((d2 > standing.KEEP_R ** 2) & (d2 <= standing.ADJ_R ** 2), p, 0.0)
    return q / q.sum() if q.sum() > 0 else standing.renorm(p, S, CX, CZ)

def sys_order(uid, frame, x, z, tags):
    """A unit's new order and the serve systems that moved it off the model's place (empty: the model's place)."""
    UNIT_SYS[uid] = (x, z, tags)
    if SYS_DUMPF is not None:
        SYS_DUMPF.write("%d %d %.0f %.0f %s\n" % (frame, uid, x, z, "+".join(sorted(tags)) or "model"))
    prim = "+".join(sorted(tags)) if tags else "model"
    h = UNIT_HIST.setdefault(uid, [])
    if h and frame - h[-1][0] <= SYS_ALT_S * 30 and h[-1][1] != prim:
        SYS_ALT[tuple(sorted((h[-1][1], prim)))] += 1
        if len(h) >= 2 and frame - h[-2][0] <= SYS_ALT_S * 30 and h[-2][1] == prim:
            SYS_ABA[0] += 1
    h.append((frame, prim))
    del h[:-3]


def learned_force_order(members, pf, kind_p, cell_p, off_f, spread_p, shape, ux, uz, rng_of, cell_fwd, axis, sx, sz,
                        rng, layer, dirfirst=True, grid=None, arc=False, commit=0.0, cur=None, fight_near=False,
                        held=None):
    """One force's order from the force heads (11-20): the click chance, kind and place are the model's for the force;
    point or line and the line's length and angle to the enemy direction too (learned from players' drags), so the
    hand geometry above is only the switch's fallback. With `layer` the rows step back by range as in force_orders.
    `dirfirst` picks back / hold / forward first as for units; without it the place is drawn from the force's own
    distribution (11-20 review: the hold band is ~600-900 elmos, and players' median click of 650 falls inside it)."""
    LFO.clear()
    LFO["place"] = "argmax"
    if rng.random() >= pf:
        return None
    k = int(kind_p.argmax())
    # --kind-mode (his 11-22: "a fight order so that you will move as close as you need to to get into range"; some
    # units gain from dodging on a plain move): fight = every move a fight order; fightnear = a fight order while a
    # fight is on within 1,500 of the force, else the model's kind
    if (k == 1) and ((KIND_MODE == "fight") or ((KIND_MODE == "fightnear") and fight_near)):
        k = 2
    cx, cz = float(ux[members].mean()), float(uz[members].mean())
    if commit > 0.0:
        # his 11-22 ("this is what you're currently doing, would you change it?"): keep the order the force has while
        # the place head rates its destination at least `commit` of its best place (3x3 cells each); otherwise go to
        # the best place itself -- no region draw, which re-drawn every decision zigzagged back, hold and forward
        def around(c0):
            r0, c_ = divmod(int(c0), G)
            return float(cell_p.reshape(G, G)[max(r0 - 1, 0):r0 + 2, max(c_ - 1, 0):c_ + 2].sum())
        best = int(cell_p.argmax())
        if cur is not None:
            cc = int(np.clip(cur[1] / sz, 0, G - 1)) * G + int(np.clip(cur[0] / sx, 0, G - 1))
            if around(cc) >= commit * around(best):
                COMMIT["kept"] += 1
                LFO["commit"] = True
                return None
        COMMIT["changed"] += 1
        c = best
    elif dirfirst:
        fu = float(axis(cx, cz))
        back, fwd = cell_fwd < fu - 0.1, cell_fwd > fu + 0.1
        regions = [back, fwd, ~(back | fwd)]
        mass = np.array([cell_p[r].sum() for r in regions])
        if mass.sum() <= 0:
            return None
        pick = int(min((rng.random() > np.cumsum(mass / mass.sum())).sum(), 2))
        c = int(np.where(regions[pick], cell_p, -1.0).argmax())
        if c != int(cell_p.argmax()):
            LFO["place"] = "region"
    else:
        pp = cell_p / max(float(cell_p.sum()), 1e-12)
        c = int(min(np.searchsorted(np.cumsum(pp), rng.random()), len(pp) - 1))
        if c != int(cell_p.argmax()):
            LFO["place"] = "sample"
    tx, tz = (c % G + off_f[0]) * sx, (c // G + off_f[1]) * sz
    LFO["txz"] = (tx, tz)
    # held (--stand, Fable 12-03): an adjusted order keeps the standing order's shape, (spread, lx, lz, length); no coin
    if k in (0, 3) or len(members) == 1 or ((not held[0]) if held is not None else
                                            (spread_p < 0.5) if commit > 0.0 else (rng.random() >= spread_p)):
        SHAPES["point"] += 1
        LFO["shape"] = "point"
        return k, c, [(int(j), tx, tz) for j in members]
    h = 64.0
    ex_, ez_ = float(axis(tx + h, tz)) - float(axis(tx - h, tz)), float(axis(tx, tz + h)) - float(axis(tx, tz - h))
    n = (ex_ * ex_ + ez_ * ez_) ** 0.5
    if n <= 0:
        return k, c, [(int(j), tx, tz) for j in members]
    ex_, ez_ = ex_ / n, ez_ / n
    ang = 0.5 * float(np.arctan2(shape[2], shape[1]))
    ca, sa = float(np.cos(ang)), float(np.sin(ang))
    lx, lz = ex_ * ca - ez_ * sa, ex_ * sa + ez_ * ca    # the line's own direction
    length = float(np.expm1(np.clip(shape[0], 0, 1.2) * 7))
    if held is not None:
        lx, lz, length = held[1], held[2], held[3]
    rngs = np.array([rng_of.get(int(j), 0.0) for j in members])
    armed = rngs > 0
    pt = face_dir(grid, tx, tz, sx, sz, axis, point=True)[2:] if arc and grid is not None else (None, None)
    if pt[0] is not None and np.hypot(tx - pt[0], tz - pt[1]) > 100:
        SHAPES["arc"] += 1
        LFO["shape"] = "arc"
        return k, c, arc_slots(members, tx, tz, pt, length, rngs, armed, ux, uz)
    if layer and armed.any():
        depth = np.where(armed, rngs - rngs[armed].min(), 0.0)
        depth[~armed] = depth[armed].max() + LINE_GAP
    else:
        depth = np.zeros(len(members))
    rows = {}
    for j, dpt in zip(members, depth):
        rows.setdefault(int(round(dpt / LINE_GAP)), []).append(int(j))
    widest = max(len(v) for v in rows.values())
    gap = max(length / max(widest - 1, 1), 24.0)
    out = []
    for r, js in rows.items():
        js = sorted(js, key=lambda j: (ux[j] - cx) * lx + (uz[j] - cz) * lz)
        for i, j in enumerate(js):
            s = (i - (len(js) - 1) / 2.0) * gap
            out.append((j, tx - ex_ * r * LINE_GAP + lx * s, tz - ez_ * r * LINE_GAP + lz * s))
    SHAPES["line"] += 1
    LFO["shape"] = "line"
    return k, c, out


def cluster_near(grid, tx, tz, reach, sx, sz, axis):
    """The largest known enemy building cluster (metal within CLUSTER_R of a remembered building) among the buildings
    within `reach` of (tx, tz), from the model's own input (grid channel 8 = log1p of remembered building metal per
    cell); with nothing of theirs known anywhere, their presumed base (the far end of the axis) counts as a cluster."""
    w = np.expm1(np.clip(grid[8], 0, 20))
    if w.sum() <= 0:
        return CLUSTER_FLOOR if float(axis(tx, tz)) > 0.8 else 0.0
    zz, xx = np.nonzero(w > 0)
    px, pz = (xx + .5) * sx, (zz + .5) * sz
    inr = (px - tx) ** 2 + (pz - tz) ** 2 <= reach * reach
    if not inr.any():
        return 0.0
    best = 0.0
    for x_, z_ in zip(px[inr], pz[inr]):
        best = max(best, float(w[zz, xx][(px - x_) ** 2 + (pz - z_) ** 2 <= CLUSTER_R ** 2].sum()))
    return best


DEF_NAMES = []  # one per D line, in the defs order (the army model's full stats are looked up by name)


def seat_mode(d):
    """The bot's army setting from its static file's M line: external, model, or None (a bot older than 12-02)."""
    try:
        with open(d / "armynet_static.txt", encoding="utf-8", errors="replace") as f:
            for ln in f:
                if ln.startswith("M "):
                    return ln.split()[1]
                if ln.startswith("D "):
                    return None
    except OSError:
        pass
    return None


def read_static(d):
    global LIVE
    LIVE = LiveDefs.read(d / "armynet_static.txt")
    if LIVE is None:
        raise SystemExit("refusing to start, the seat plays the rules army: the static file has no unit stats "
                         "(E lines); the bot predates live definitions")
    import data as _data
    _data._STATS = LIVE.stats   # every by-name stats lookup (data.py, maps.py) reads the live game's numbers
    defs, teams, allies, spots, holders, heights, mapxz = [], [], [], [], [], None, (0, 0)
    for ln in open(d / "armynet_static.txt", encoding="utf-8", errors="replace"):
        p = ln.split()
        if not p:
            continue
        if p[0] == "D":
            DEF_NAMES.append(p[2])
            stats = [float(v) for v in p[4:13]] if len(p) >= 13 else [float(v) for v in LIVE.stats.d_line(p[2])]
            defs.append([float(p[1]), float(CLASSES.index(p[3]) if p[3] in CLASSES else 7)] + stats
                        + [float(LIVE.eco(p[2], p[3]))] + list(LIVE.movement(p[2]))
                        + [LIVE.income(p[2])])
        elif p[0] == "T":
            teams.append([int(p[1]), int(p[2]), p[3] == "true", -1.0])  # skill unknown (an AI), unless --skill
        elif p[0] == "A":
            allies = [int(v) for v in p[1:]]
        elif p[0] == "Q":
            holders.append((int(p[1]), int(p[2])))
        elif p[0] == "S":
            spots.append((float(p[2]), float(p[3])))
        elif p[0] == "V":
            mapxz = (int(p[2]), int(p[3]))
        elif p[0] == "H":
            step = int(p[1])
            h = np.array([float(v) for v in p[2:]], np.float32)
            nx = len(range(step // 2, mapxz[0] + 1, step))
            heights = h[: (len(h) // nx) * nx].reshape(-1, nx)
    return (np.array(defs, np.float32), teams, allies, np.array(spots, np.float32).reshape(-1, 2), holders,
            heights if heights is not None else np.zeros((0, 0), np.float32), mapxz)


CH = {"conn": None, "capture": False}   # --pipe: the bot's channel once it connects; --capture: also keep the file


def pipe_open(d):
    """Bridge phase 2: a channel for this seat named in armynet_pipe.txt, a pipe on Windows and a Unix socket elsewhere
    (multiprocessing's framing, which ArmyNetBridge.inc's CArmyNetPipe reads). Until the bot connects, files."""
    import atexit
    import tempfile
    import threading
    from multiprocessing.connection import Listener
    if os.name == "nt":
        name = r"\\.\pipe\barai-armynet-%d-%s" % (os.getpid(), d.name)
        lst = Listener(name, family="AF_PIPE")
    else:
        name = os.path.join(tempfile.gettempdir(), "barai-armynet-%d-%s.sock" % (os.getpid(), d.name))
        lst = Listener(name, family="AF_UNIX")

    def accept():
        while True:
            try:
                c = lst.accept()
            except OSError:
                return
            old, CH["conn"] = CH["conn"], c
            if old is not None:   # the bot reconnected: its old end is dead
                try:
                    old.close()
                except OSError:
                    pass
            print("channel: the bot connected on %s" % name, flush=True)

    threading.Thread(target=accept, daemon=True).start()
    CH["name"] = name
    pipe_publish(d)
    atexit.register(lambda: (d / "armynet_pipe.txt").unlink(missing_ok=True))
    print("channel: %s named in armynet_pipe.txt" % name, flush=True)


def pipe_publish(d):
    tmp = d / "armynet_pipe.tmp"
    tmp.write_text(CH["name"] + "\n", encoding="utf-8")
    os.replace(tmp, d / "armynet_pipe.txt")


def pipe_watch(d):
    """Once a second while unconnected: the name is put back if the bot's start deleted it (a serve started before the
    game began, on the last game's static file). Once a minute: which channel is live, so a run cannot be misread."""
    now = time.time()
    if CH["conn"] is None and now - CH.get("checked", 0) > 1:
        CH["checked"] = now
        if not (d / "armynet_pipe.txt").exists():
            try:
                pipe_publish(d)
                print("channel: the name was gone; published again", flush=True)
            except OSError as e:
                print("channel: name not published: %s" % e, flush=True)
    if now - CH.get("logged", 0) > 60:
        CH["logged"] = now
        print("channel: %s" % ("pipe" if CH["conn"] is not None else "files"), flush=True)


def pipe_text(d):
    """The newest state on the channel (older ones unread are dropped, as a rewritten file drops them), or None."""
    c, text = CH["conn"], None
    try:
        if c.poll(0.05):
            while True:
                text = c.recv_bytes().decode("utf-8", errors="replace")
                if not c.poll():
                    break
    except (EOFError, OSError):
        print("channel closed by the bot: reading the file again", flush=True)
        if CH["conn"] is c:   # not a connection the accept thread has put in since
            CH["conn"], CH["since"] = None, time.time()
        return None
    if text is not None:
        STATE_MT[0] = time.time()
        head = text.split("\n", 1)[0].split()
        if CH.get("dump") and len(head) == 2 and head[0] == "F" and head[1].isdigit():
            (CH["dump"] / ("state-%07d.txt" % int(head[1]))).write_text(text, encoding="utf-8")
        if CH["capture"]:
            tmp = d / "armynet_state.tmp"
            tmp.write_text(text, encoding="utf-8")
            os.replace(tmp, d / "armynet_state.txt")
    return text


def read_state(d, last):
    if "name" in CH:
        pipe_watch(d)
    if CH["conn"] is not None:
        text = pipe_text(d)
        return (None, None) if text is None else parse_state(text, last, None)
    try:
        sst = (d / "armynet_state.txt").stat()
        STATE_MT[0] = sst.st_mtime
        if last >= 0 and time.time() - STATE_MT[0] > 60 and time.time() - CH.get("since", 0) > 60:
            # his 11-24 game: the next game's bots were other teams, so this folder went still and serve waited on it
            print("state file still for 60 s: the game ended; exiting for a restart", flush=True)
            raise SystemExit(3)
        if last >= 0 and (sst.st_mtime_ns, sst.st_size) == READ_MT[0]:
            return None, None   # L9: a file already read whole is not read again (3.5 reads a decision)
        text = (d / "armynet_state.txt").read_text(encoding="utf-8", errors="replace")
    except OSError:
        return None, None
    return parse_state(text, last, (sst.st_mtime_ns, sst.st_size))


def parse_state(text, last, mark):
    lines = text.splitlines()
    if len(lines) < 2 or not lines[0].startswith("F ") or not lines[-1].startswith("E "):
        return None, None
    if mark is not None:
        READ_MT[0] = mark
    try:
        frame = int(lines[0].split()[1])
    except (IndexError, ValueError):   # a malformed head skips the state, not the game
        print("state skipped: head %r" % lines[0][:40], flush=True)
        return None, None
    if last >= 0 and frame + 900 < last:
        # the frame went back 30 s or more: a new game in the same folder (play_online.py starts a fresh serve)
        print("new game (frame %d after %d): exiting for a restart" % (frame, last), flush=True)
        raise SystemExit(3)
    if frame <= last:
        return None, None
    ul = [ln for ln in lines[1:-1] if ln.startswith("U ")]
    tok = " ".join(ul).split()
    if len(tok) == 15 * len(ul):   # every U line its 14 values: one parse, as float() then float32
        rows = np.array(tok, dtype=object).reshape(-1, 15)[:, 1:].astype(np.float64).astype(np.float32)
    else:
        rows = np.array([[float(v) for v in ln.split()[1:15]] for ln in ul], np.float32).reshape(-1, 14)
    hits = [[float(v) for v in ln.split()[1:5]] for ln in lines[1:-1] if ln.startswith("X ")]
    return frame, (rows, np.array(hits, np.float32).reshape(-1, 4))


def main(a):
    def opt(name, default):
        return a[a.index(name) + 1] if name in a else default
    d = Path(opt("--dir", "."))
    if "--log" in a:
        # started by the bot itself (ArmyNetLaunch), with no console to print to
        sys.stdout = sys.stderr = open(opt("--log", ""), "w", buffering=1, encoding="utf-8")
    if "--find" in a:
        # the AI-side bridge (ArmyNetBridge.inc) writes armynet-t<team>/ under the AI's own folder, and its team number
        # is not known before the game: wait for the first armynet-t*/armynet_static.txt written after this start
        root, t0 = Path(opt("--find", ".")), time.time()
        print("waiting for an armynet-t* folder under %s" % root, flush=True)
        while True:
            # the state file is rewritten every 10 frames, so a game already running is found too
            # a seat another server holds is skipped, so several serves each find a seat of their own
            # and so is a seat whose bot runs its own helper (M model); an older bot writes no M line
            fresh = [p for p in root.rglob("armynet-t*/armynet_state.txt")
                     if p.stat().st_mtime >= t0 - 5 and (p.parent / "armynet_static.txt").exists()
                     and not (p.parent / "serve.lock").exists() and seat_mode(p.parent) in ("external", None)]
            if fresh:
                d = max(fresh, key=lambda p: p.stat().st_mtime).parent
                break
            time.sleep(1)
        print("bridge folder %s" % d, flush=True)
    from seatlock import take_seat
    SEAT_LOCK = take_seat(d)  # noqa: F841 -- held for the life of the process
    # one server per bot (ArmyNetLaunch): a few threads each on CPU, so several bots share the cores instead of fighting
    net = netrun.load(opt("--model", ""), cpu="--cpu" in a, threads=int(opt("--threads", "2")))
    dev = net.name
    print("device %s" % dev, flush=True)
    # a checkpoint trained with the member head picks which members a click takes; an older one moves them all
    has_member = net.has_member
    print("member head: %s" % ("picks the click's members" if has_member else "absent, a click takes every member"), flush=True)
    rounds = "--rounds" in a
    forces = "--forces" in a
    layer = "--layer" in a
    learned = "--learned" in a  # the force heads decide (needs a model trained with them)
    dirfirst = "--sample-place" not in a
    # 11-20: replays have no factory rally (a factory's order, not a unit's), so the force head almost never clicks a
    # lone new unit at home (players 0.5% a step); live our factories have none, and 19% of the army stood at home.
    # --rally sends each never-ordered unit to the main force's last click, as a player's rally point would.
    rally_on = "--rally" in a
    arc = "--arc" in a  # range arcs around what the line faces (arc_slots); serve-side geometry, any model (11-21 gate 3: 7/5 up/down in both matchups vs plain lines, kept)
    # the force click chance runs low against players' on held-out games (size 4-8: 3.2% vs 5.7%); a logit bias of
    # 0.39 matches their overall rate (force_rate_diag, model-020000)
    fbias = float(opt("--fbias", "0"))
    # --wake P (his 11-22, "make the random draws situation smarter"): the click head learned a player's per-step chance,
    # which is a human's attention spread over every group; ours has none of that limit. A force standing with no order
    # for WAKE_IDLE_S while one of our units within 1,500 is fighting (hurt in the last 5 s, or ours lost near it: tok 39,
    # 41) clicks at least at P a step; where it goes is still the model's
    wake_p = float(opt("--wake", "0"))
    commit_a = float(opt("--commit", "0"))
    global ARC_ROWS, RANGE_FRAC, STANDOFF, ARC_INRANGE, RANGE_STOP
    ARC_INRANGE = int("--arc-inrange" in a)
    RANGE_STOP = int("--range-stop" in a)
    global KIND_MODE
    KIND_MODE = opt("--kind-mode", "model")
    global ABSENT_ON
    if "--absent" in a:
        # the memory fix (data.py absence_marks) as a flag, for launches that pass no environment (ArmyNetLaunch)
        import data as _data
        _data.ABSENT_ON = ABSENT_ON = True
    global CLUSTER_FIGHT, FORCE_IDLE
    CLUSTER_FIGHT, FORCE_IDLE = "--cluster-fight" in a, "--force-idle" in a
    global ALWAYS
    ALWAYS = "--always" in a
    global STAND
    if "--stand" in a:
        import onnxruntime as _ort
        STAND = _ort.InferenceSession(str(Path(a[a.index("--stand") + 1]) / "stand4.onnx"), providers=["CPUExecutionProvider"])
    global HYB_CLUSTER, FORCE_THREAT
    HYB_CLUSTER = "--hybrid-cluster" in a
    FORCE_THREAT = "--force-threat" in a
    global SRC_LOG, POINTER
    POINTER = "--pointer" in a
    # on in every test game (a bridge folder under this repo's matches/), off in his own installs; --src-log /
    # --no-src-log override
    SRC_LOG = ("--src-log" in a) or ("--no-src-log" not in a and "matches" in str(opt("--dir", opt("--find", ""))))
    global SYS_DUMPF
    if SRC_LOG:
        SYS_DUMPF = open(d / "sys_orders.txt", "a", encoding="utf-8", buffering=1)   # frame uid x z systems, one line per order
    global FORCE_FIRE, FORCE_SEEN
    FORCE_FIRE, FORCE_SEEN = "--force-fire" in a, "--force-seen" in a
    global PLACE_SRC
    PLACE_SRC = opt("--place", "cells")
    global SPLIT_DEFS
    SPLIT_DEFS = int("--split-defs" in a)
    global AIR_COMMIT
    AIR_COMMIT = float(opt("--air-commit", "0"))
    global GROUP_HEAD
    if "--group-head" in a:
        import torch as _torch
        GROUP_HEAD = {k_: v_.numpy().astype(np.float32) for k_, v_ in
                      _torch.load(opt("--group-head", ""), weights_only=True).items()}
        print("group head %s: ground forces by learned affinity" % opt("--group-head", ""), flush=True)
    global GATHER
    GATHER = int("--gather" in a)
    global UNIT_CONTACT, HYBRID, JUDGE_K
    JUDGE_K = int(opt("--judge", "0"))
    global EXPLORE_T, EXPLORE_P, EXPLORE_K
    EXPLORE_T = float(opt("--explore", "0"))
    EXPLORE_P = float(opt("--explore-p", str(EXPLORE_P)))
    EXPLORE_K = int(opt("--explore-k", str(EXPLORE_K)))
    HYBRID = int("--hybrid" in a)
    UNIT_CONTACT = int("--unit-contact" in a)
    ARC_ROWS = int(opt("--arc-rows", str(ARC_ROWS)))
    RANGE_FRAC = float(opt("--range-frac", str(RANGE_FRAC)))
    STANDOFF = float(opt("--standoff", str(STANDOFF)))
    print("usage fbias=%.2f commit=%.2f wake=%.2f arc-rows=%d range-frac=%.2f standoff=%.2f dirfirst=%d" % (
        float(opt("--fbias", "0")), commit_a, float(opt("--wake", "0")), ARC_ROWS, RANGE_FRAC, STANDOFF,
        int("--sample-place" not in a)), flush=True)
    WAKE_IDLE_S, WAKE_R = 5.0, 1500.0
    wake_log = []
    rng = np.random.default_rng(int(opt("--seed", "1")))
    while not (d / "armynet_static.txt").exists():
        time.sleep(1)
    time.sleep(1)
    defs, teams, allies, spots, holders, heights, mapxz = read_static(d)
    CH["capture"] = "--capture" in a
    if "--pipe-dump" in a:   # the byte check: every state the channel brings, kept whole
        CH["dump"] = Path(opt("--pipe-dump", ""))
        CH["dump"].mkdir(parents=True, exist_ok=True)
    if "--pipe" in a:
        pipe_open(d)
    st = unit_stats()
    known = sum(1 for n in DEF_NAMES if n in st.units)
    print("unit stats for %d of %d unit types from the live definitions; %s" % (known, len(DEF_NAMES),
                                                                                 LIVE.armor_note), flush=True)
    range_by_def = {int(r[0]): float(r[5]) for r in defs}
    cls_by_def = {int(r[0]): int(r[1]) for r in defs}
    metal_by_def = {int(r[0]): float(r[2]) for r in defs}
    armed_by_def = {int(r[0]): float(r[6]) + float(r[7]) > 0 for r in defs}
    ally_by_team = {int(t[0]): int(t[1]) for t in teams}
    alive, loss_log = {}, []   # (l): finished friendly units last seen, uid -> (frame, x, z, def, team); losses
    threat_prev = {}  # holder -> enemy uids within reach of our buildings or builders at the last step
    hurt_prev, seen_prev = {}, {}  # holder -> our uids hurt at the last step; known cluster positions at the last step
    if not holders:
        sys.exit("no holder seat in the game: add --extra-ai NullAI@<our ally> and --modoption dev_armynet=1")
    team_arr = np.array(teams, np.float32)
    actx = absence_ctx(defs, team_arr, allies) if ABSENT_ON else None
    if "--skill" in a:
        # the skill the model is asked to play at (the data's player rating; data.py scalars), for every side it commands
        for holder_, _src in holders:
            team_arr[team_arr[:, 0] == holder_, 3] = float(a[a.index("--skill") + 1])
    print("map %s, holders %s, device %s" % (mapxz, holders, dev), flush=True)
    history, last = [], -1
    # enemy buildings as each side last saw them, kept past MEMORY_S: training remembers them all game (data.py
    # _memory); without this, by minute 18 most of what it remembers was gone in play (11-19 review)
    seen_static = {}
    static_defs = np.array(sorted(int(r[0]) for r in defs if int(r[1]) == 0), np.int64)
    # unit types our AI keeps (watch.py --keep, the gadget's dev_armynet_keep): never ordered by the model
    keep_names = set(opt("--keep", "").split(","))
    keep_ids = np.array([int(ln.split()[1]) for ln in open(d / "armynet_static.txt", encoding="utf-8", errors="replace")
                         if ln.startswith("D ") and ln.split()[2] in keep_names], np.int64)
    print("mode forces=%d layer=%d learned=%d dirfirst=%d rounds=%d rally=%d fbias=%.2f keep=%d types absent=%d" % (forces, layer, learned, dirfirst, rounds, rally_on, fbias, len(keep_ids), ABSENT_ON),
          flush=True)
    # steps the model did not see: serve reads only the newest state, so a slow decision skips STEP-frame steps; the
    # act head is a per-step chance, so a decision after k steps acts with 1 - (1 - p)^k
    gaps, spent, logged = [], [], -1
    fwd_log, deep_mass_log, spread_log, nn_log = [], [], [], []
    ev_seen = 0
    tracker, order_log = Tracker(), []
    hit_log = []
    reach_cache = {}
    fp_log, fkind_log, last_order, rally, rallied, boxed_log = [], [], {}, None, set(), []
    member_log = []  # (force size, members the click took) per click with the member head
    # his 11-22 "maybe you just have bugs": every 5 s, each unit's force as the model sees it, to set against the screen
    dumpf = open(d / "forces_dump.txt", "w") if "--dumpforces" in a else None
    while True:
        frame, rows = read_state(d, last)
        if frame is None:
            if CH["conn"] is None:   # the channel's read waits on its own
                time.sleep(0.05)
            continue
        gap = 1.0 if last < 0 else min(max((frame - last) / float(STEP), 1.0), 90.0)
        last = frame
        t0 = time.time()
        rows, new_hits = rows
        # hits over the last 10 s, the window the incoming-fire layers read (data.py _fire_layers)
        if len(new_hits) and (not hit_log or hit_log[-1][0, 0] != new_hits[0, 0]):
            hit_log.append(new_hits)
        while hit_log and hit_log[0][0, 0] <= frame - 300:
            hit_log.pop(0)
        if LOSSMEM:
            track_losses(rows, frame, alive, loss_log, hit_log, ally_by_team, cls_by_def, metal_by_def, holders)
        history.append(rows)
        while len(history) > 1 and (not len(history[0]) or history[0][0, 0] < frame - RECENT_S * 30):
            fold_history(seen_static, history.pop(0), len(allies), actx)
        units = history_rows(seen_static, np.concatenate(history), frame, static_defs)
        out = ["O %d" % frame]
        for holder, source in holders:
            u = units.copy()
            u[u[:, 3] == source, 3] = holder
            # the model's own past orders and their tasks, built by the rules training's tasks were (tasks.py)
            past = np.array(order_log, np.float64).reshape(-1, 11)
            live_t_ = {int(r_[10]) for r_ in order_log}
            starts = np.array([[k, *v] for k, v in tracker.starts.items() if k in live_t_], np.float64).reshape(-1, 5)
            hits = np.concatenate(hit_log) if hit_log else np.zeros((0, 4), np.float32)
            g = Game.live(u, defs, mapxz, allies, team_arr, spots, heights, orders=past, task_starts=starts, hits=hits,
                          names=DEF_NAMES, absent=absent_of(seen_static), losses=loss_log if LOSSMEM else None)
            g._reach_cache = reach_cache   # a Game a decision emptied it: 139 of 140 rows a call were rebuilt late
            ex = g.example(holder, frame)
            issued = []  # (uid, kind index, x, z, unit x, unit z) of this second's orders
            if not len(ex["tok"]):
                continue
            draws = rng.random(len(ex["uid"]))
            def_of = dict(zip(u[u[:, 0] == frame, 1].astype(np.int64).tolist(), u[u[:, 0] == frame, 2].astype(np.int64).tolist()))
            kept = np.isin(np.array([def_of.get(int(v), -1) for v in ex["uid"]], np.int64), keep_ids)
            sx, sz = mapxz[0] / G, mapxz[1] / G
            n_tok = len(ex["uid"])
            p = np.zeros(n_tok)
            hyb = np.zeros(n_tok, bool)
            kind = np.zeros(n_tok, np.int64)
            cell = np.zeros(n_tok, np.int64)
            off = np.zeros((n_tok, 2))
            # rounds (his 11-19, over-chasing): a third of the units decide, their new orders are shown to the rest as
            # columns 36-38 (training's `reveal`), then the next third; one round when the model predates rounds
            n_rounds = 3 if (rounds and not forces) else 1
            part = rng.integers(0, n_rounds, n_tok)
            o = None
            axis = base_axis(ex["grid"], sx, sz, mapxz[0], mapxz[1])
            cz_, cx_ = np.mgrid[0:G, 0:G]
            cell_fwd = axis((cx_ + .5) * sx, (cz_ + .5) * sz).ravel()
            for rr in range(n_rounds):
                b = collate([ex], numpy=True)
                if True:
                    o_r = net.step(b)
                    # direction first (his 11-19, "kept engaging"): pick back / hold / forward by the probability the
                    # model puts on each, then its best cell there. When players retreated it put 31.5% behind the
                    # unit (10.7% when not) but its single best cell was nearly always forward. Paired, 4 seeds:
                    # 10-min trades 0.57 vs 0.29 for the single best cell, games 32.8 vs 24.6 min.
                    probs = softmax(o_r["cells"][0])
                    fu = np.asarray(axis(ex["tok"][:, 10] * mapxz[0], ex["tok"][:, 11] * mapxz[1]), np.float64)
                    back = cell_fwd[None, :] < fu[:, None] - 0.1
                    fwd = cell_fwd[None, :] > fu[:, None] + 0.1
                    regions = np.stack([back, fwd, ~(back | fwd)], 1)  # unit x (back, forward, hold) x cell
                    mass = (probs[:, None, :] * regions).sum(-1)
                    tot = mass.sum(1, keepdims=True)
                    cum = np.cumsum(mass / np.maximum(tot, 1e-12), 1)
                    pick = np.minimum((rng.random(n_tok)[:, None] > cum).sum(1), 2)
                    sel = regions[np.arange(n_tok), pick] | (tot <= 0)
                    c_np = np.where(sel, probs, -1.0).argmax(1)
                    c_r = c_np.astype(np.int64)
                    off_r = net.offset_at(o_r["h"], o_r["u64"], c_r[None])[0]
                    p_r = 1.0 - (1.0 - sigmoid(o_r["act"][0])) ** gap
                    p_r[kept] = 0.0
                    k_r = o_r["kind"][0].argmax(-1)
                    kp_r = softmax(o_r["kind"][0])
                o = o if o is not None else o_r
                sel = part == rr
                p[sel], kind[sel], cell[sel], off[sel] = p_r[sel], k_r[sel], c_r[sel], off_r[sel]
                if rr + 1 < n_rounds:
                    tok = ex["tok"].copy()
                    tok[sel, 47] = 1
                    for j in np.where(sel)[0]:
                        if draws[j] < p[j] and kind[j] != 0:
                            tx = (cell[j] % G + off[j, 0]) / G
                            tz = (cell[j] // G + off[j, 1]) / G
                            tok[j, 36] = 1
                            tok[j, 37] = (tx - tok[j, 10]) * mapxz[0] / 2000
                            tok[j, 38] = (tz - tok[j, 11]) * mapxz[1] / 2000
                    ex = dict(ex, tok=tok)
            ux_all, uz_all = ex["tok"][:, 10] * mapxz[0], ex["tok"][:, 11] * mapxz[1]
            act = draws < p
            src = np.full(n_tok, "roll", object)   # which part of serve gave each order (SRC_LOG)
            sys_pre, bp_xz = {}, None   # per token: (systems, x, z) before range stop; the forces' best places
            X = (cell % G + off[:, 0]) * sx
            Z = (cell // G + off[:, 1]) * sz
            order_grp = np.full(n_tok, -1, np.int64)   # the force order each unit's order came from (--range-stop's split count)
            if forces and learned:
                act[:] = False
                if UNIT_CONTACT and len(ex.get("etok", [])):
                    # 11-24 (Mac, gate 3 + gather): in contact, players order each fighting unit 20-26 times a minute
                    # (hurt pull-backs 14-16), the force clicks 9-11; a unit with a visible enemy army unit within 600
                    # follows the unit heads every step (keep-or-order, kind, back/hold/forward place), not its force
                    et = ex["etok"]
                    bE = STAT_F
                    army_e = (et[:, bE + 3] > 0) & (et[:, bE + 13] > 0) & (et[:, bE + 15] <= 0)
                    if army_e.any():
                        exx, ezz = et[army_e, bE + 8] * mapxz[0], et[army_e, bE + 9] * mapxz[1]
                        ux0, uz0 = ex["tok"][:, 10] * mapxz[0], ex["tok"][:, 11] * mapxz[1]
                        d2 = (ux0[:, None] - exx[None, :]) ** 2 + (uz0[:, None] - ezz[None, :]) ** 2
                        contact = (d2.min(1) <= 600.0 ** 2) & ~kept
                        act = contact & (draws < p) & (kind != 0)
                        src[act] = "unit"
                        # a contact unit that misses its draw stays its force's to click: barring that (vBARb, 11-24)
                        # cut hurt pull-backs 18.4 -> 6.1 a hurt unit-minute and contact damage 1.50 -> 1.31
                        UC_LOG[0] += int(contact.sum())
                        UC_LOG[1] += int(act.sum())
                        UC_LOG[2] += float((1.0 - (1.0 - p[contact]) ** (1.0 / gap)).sum())
                        UC_LOG[3] += float(contact.sum()) * gap
                if HYBRID and len(ex.get("etok", [])):
                    # his 11-24 (the AlphaStar lesson): the model decides where the army goes, the AI's own fight logic
                    # fights. A ground unit with a visible enemy army unit within 600 goes back to the AI for HYB_HOLD
                    # frames, renewed each step it stays in contact; out of contact it returns to the model
                    et = ex["etok"]
                    bE = STAT_F
                    army_e = (et[:, bE + 3] > 0) & (et[:, bE + 13] > 0) & (et[:, bE + 15] <= 0)
                    if army_e.any():
                        exx, ezz = et[army_e, bE + 8] * mapxz[0], et[army_e, bE + 9] * mapxz[1]
                        ux0, uz0 = ex["tok"][:, 10] * mapxz[0], ex["tok"][:, 11] * mapxz[1]
                        d2 = (ux0[:, None] - exx[None, :]) ** 2 + (uz0[:, None] - ezz[None, :]) ** 2
                        air_h = np.array([cls_by_def.get(def_of.get(int(v), -1), 7) == 4 for v in ex["uid"]], bool)
                        hyb = (d2.min(1) <= 600.0 ** 2) & ~kept & ~air_h
                        act &= ~hyb
                        HYB_LOG[0] += int(hyb.sum())
                if HYB_CLUSTER and len(ex.get("etok", [])):
                    # E3 (todo/armynet-objectives.md): a ground unit with a living enemy building in sight within its
                    # reach, at a known cluster, goes to the AI's own attack until none is in view; then back to the
                    # model (with --force-idle, which then must answer)
                    et = ex["etok"]
                    bE = STAT_F
                    bl = (et[:, bE + 13] > 0) & (et[:, bE + 15] > 0)
                    if bl.any():
                        bxx, bzz = et[bl, bE + 8] * mapxz[0], et[bl, bE + 9] * mapxz[1]
                        ux0, uz0 = ex["tok"][:, 10] * mapxz[0], ex["tok"][:, 11] * mapxz[1]
                        reach0 = np.array([range_by_def.get(def_of.get(int(v), -1), 0.0) for v in ex["uid"]]) + 200.0
                        d2 = (ux0[:, None] - bxx[None, :]) ** 2 + (uz0[:, None] - bzz[None, :]) ** 2
                        air_c = np.array([cls_by_def.get(def_of.get(int(v), -1), 7) == 4 for v in ex["uid"]], bool)
                        cand = np.where((d2 <= reach0[:, None] ** 2).any(1) & ~kept & ~air_c & ~hyb)[0]
                        hc = np.zeros(n_tok, bool)
                        for j in cand:
                            hc[j] = cluster_near(ex["grid"], ux0[j], uz0[j], reach0[j], sx, sz, axis) >= CLUSTER_FLOOR
                        hyb |= hc
                        act &= ~hc
                        HYB_LOG[0] += int(hc.sum())
                        E_LOG["released"] += int(hc.sum())
                fidx = np.asarray(ex["force"], np.int64).copy()
                if GROUP_HEAD is not None and len(fidx):
                    import group_head as _gh
                    dg_ = np.array([def_of.get(int(v), -1) for v in ex["uid"]], np.int64)
                    gr_ = np.flatnonzero((fidx >= 0) & np.array([cls_by_def.get(int(d_), 7) != 4 for d_ in dg_], bool))
                    if len(gr_):
                        hh_ = np.asarray(o["h"][0], np.float32)[gr_]
                        lab_ = _gh.cluster(_gh.head_logits(GROUP_HEAD, hh_, ux_all[gr_], uz_all[gr_]))
                        nc_ = int(lab_.max()) + 1
                        new_ = np.where(fidx >= 0, fidx + nc_, -1)
                        new_[gr_] = lab_
                        _, inv_ = np.unique(new_[new_ >= 0], return_inverse=True)
                        new_[new_ >= 0] = inv_
                        fidx = new_.astype(np.int64)
                        GH_LOG[0] += 1
                        GH_LOG[1] += nc_
                        GH_LOG[2] += len(gr_)
                # air and ground never share an order (his 11-22: "they move at very different speeds"): a force's
                # flyers become a force of their own, which the force heads then decide for alone
                # ...and flyers by their def (his 11-22: fighters, bombers, gunships and EMP bombers each apart --
                # "usually group by unit class/type/def is the best choice")
                if len(fidx):
                    dj = np.array([def_of.get(int(v), -1) for v in ex["uid"]], np.int64)
                    air_j = np.array([cls_by_def.get(int(d_), 7) == 4 for d_ in dj], bool)
                    nxt = int(fidx.max()) + 1
                    for fk0 in range(nxt):
                        m0 = fidx == fk0
                        air_defs = sorted(set(dj[m0 & air_j].tolist()))
                        first = not (m0 & ~air_j).any()   # an all-air force keeps its index for its first def
                        for d_ in air_defs:
                            if first:
                                first = False
                                continue
                            fidx[m0 & air_j & (dj == d_)] = nxt
                            nxt += 1
                        # --split-defs (his 11-22: "we keep ALL our army in one line ... each unit type a member of
                        # its own group or subgroup", placed by its own strengths): a force's ground members split
                        # by def too, each decided by the force heads alone
                        if SPLIT_DEFS:
                            g_defs = sorted(set(dj[m0 & ~air_j].tolist()))
                            for d_ in g_defs[1:]:
                                fidx[m0 & ~air_j & (dj == d_)] = nxt
                                nxt += 1
                    if GATHER:
                        # 11-24 (Mac, gate 3): half our army stood in 1-unit forces (players 11-16%), 4 in 5 with a force
                        # of ours within 600, and a click takes only its own force's units; players box-select their
                        # small groups together, by type (his 11-24: "grouped up more by like unit type")
                        GATHER_LOG[1] += 1
                        parent, merged = list(range(nxt)), 0

                        def root(q):
                            while parent[q] != q:
                                parent[q] = parent[parent[q]]
                                q = parent[q]
                            return q
                        size = np.bincount(fidx[fidx >= 0], minlength=nxt)
                        ground = (fidx >= 0) & ~air_j
                        for j in np.where(ground & (size[np.clip(fidx, 0, None)] <= 2))[0]:
                            near = np.where(ground & (dj == dj[j]) & (fidx != fidx[j])
                                            & (np.hypot(ux_all - ux_all[j], uz_all - uz_all[j]) < GROUP_R))[0]
                            for q in near:
                                a_, b_ = root(int(fidx[j])), root(int(fidx[q]))
                                if a_ != b_:
                                    parent[a_] = b_
                                    merged += 1
                        GATHER_LOG[0] += merged
                        if merged:
                            fidx = np.array([root(int(v)) if v >= 0 else v for v in fidx], np.int64)
                            _, fidx_c = np.unique(np.where(fidx >= 0, fidx, nxt + 1), return_inverse=True)
                            fidx = np.where(fidx >= 0, fidx_c, -1).astype(np.int64)
                if True:
                    gx = None
                    if GLAYER:
                        # the front inputs per force of the serve's own grouping (air split, gathers), as example() makes
                        fi = front.example_inputs(g, holder, frame, ex["tok"][:, 10] * mapxz[0], ex["tok"][:, 11] * mapxz[1],
                                                  fidx, max(int(fidx.max()) + 1, 1) if len(fidx) else 1)
                        gx = {"front": fi["front"][None], "f_front": fi["f_front"][None]}
                    fo = net.forces(o["h"], o["u64"], fidx[None], g=gx)
                    pf_all = 1.0 - (1.0 - sigmoid(fo["act"][0] + fbias)) ** gap
                    kp_all = softmax(fo["kind"][0])
                    # --place goal (his 11-22, "train a little differently ... as we discover new ways to use the model"):
                    # always-order asks the place every decision, but the place head learned only clicked steps; the
                    # 60-s goal head learned every force at every step (where it will be), so it can stand in
                    cp_all = softmax(fo["goal" if PLACE_SRC == "goal" else "cells"][0])
                    bc_ = cp_all.argmax(1)
                    bp_xz = ((bc_ % G + .5) * sx, (bc_ // G + .5) * sz)
                    if JUDGE_K > 1 and "judge" in fo:
                        jg = np.asarray(fo["judge"][0], np.float32)
                        for fk_ in range(cp_all.shape[0]):
                            top = np.argpartition(cp_all[fk_], -JUDGE_K)[-JUDGE_K:]
                            pick = int(top[int(np.argmax(jg[fk_, top]))])
                            JUDGE_LOG[0] += 1
                            JUDGE_LOG[1] += int(pick != int(cp_all[fk_].argmax()))
                            cp_all[fk_] = 0.0
                            cp_all[fk_, pick] = 1.0
                    if EXPLORE_T > 0.0:
                        for fk_ in range(cp_all.shape[0]):
                            if rng.random() >= EXPLORE_P:
                                continue
                            top = np.argpartition(cp_all[fk_], -EXPLORE_K)[-EXPLORE_K:]
                            w = np.power(np.maximum(cp_all[fk_, top], 1e-12), 1.0 / EXPLORE_T)
                            pick = int(top[rng.choice(len(top), p=w / w.sum())])
                            EXPLORE_LOG[0] += 1
                            EXPLORE_LOG[1] += int(pick != int(cp_all[fk_].argmax()))
                            cp_all[fk_] = 0.0
                            cp_all[fk_, pick] = 1.0
                    sp_all = sigmoid(fo["spread"][0])
                    pm_all = sigmoid(fo["member"][0]) if has_member else None
                    sh_all = np.asarray(fo["shape"][0], np.float32)
                    st_cls, st_S, st_con, st_held = None, None, None, None
                    if STAND is not None and cp_all.shape[0]:
                        nF = cp_all.shape[0]
                        con_ = getattr(g, "_contact", None)
                        if con_ is None or len(con_) != n_tok:
                            con_ = np.zeros(n_tok, bool)
                        exb = np.zeros((1, nF, standing.NEX), np.float32)
                        st_S, st_con, st_held = [None] * nF, np.zeros(nF, bool), [None] * nF
                        for fk_ in range(nF):
                            mem_ = np.where(fidx == fk_)[0]
                            if not len(mem_):
                                continue
                            lo_ = [last_order[int(ex["uid"][j])] for j in mem_ if int(ex["uid"][j]) in last_order]
                            st_con[fk_] = bool(con_[mem_].any())
                            exb[0, fk_], st_S[fk_] = standing.block(ex["tok"], mem_, mapxz[0], mapxz[1],
                                                                    (frame - max(lo_)) / 30.0 if lo_ else None, st_con[fk_])
                            if st_S[fk_] is not None:
                                st_held[fk_] = held_shape(ex["tok"], mem_, mapxz[0], mapxz[1], st_S[fk_])
                        lg_ = STAND.run(None, {"fh": np.asarray(fo["fh"], np.float32)[:1, :nF], "ex": exb})[0][0]
                        # the head's rates are per data.STEP; an order over this decision's gap steps as the act roll
                        st_cls = []
                        for k_ in range(nF):
                            q_ = softmax(lg_[k_]).astype(np.float64)
                            a_ = q_[2] + q_[3]
                            if rng.random() < 1.0 - (1.0 - a_) ** gap:
                                st_cls.append(2 if rng.random() * a_ < q_[2] else 3)
                            else:
                                st_cls.append(0 if rng.random() * (q_[0] + q_[1]) < q_[0] else 1)
                raid = None
                if FORCE_THREAT:
                    # a visible enemy armed mobile unit within its weapon range + 200 of one of our buildings or
                    # builders, not there at the last step: every force answers this step
                    cur = rows[rows[:, 0] == frame]
                    cd = cur[:, 2].astype(np.int64)
                    ccls = np.array([cls_by_def.get(int(v), 7) for v in cd], np.int64)
                    mine_ = cur[:, 3] == source
                    foe_ = np.array([int(t) >= 0 and ally_by_team.get(int(t), -1) != ally_by_team.get(int(source), -2)
                                     for t in cur[:, 3]], bool)
                    asset = mine_ & np.isin(ccls, (0, 1))
                    raider = foe_ & np.isin(ccls, (3, 4)) & np.array([armed_by_def.get(int(v), False) for v in cd], bool)
                    now_t = set()
                    if asset.any() and raider.any():
                        rr_ = np.array([range_by_def.get(int(v), 0.0) for v in cd[raider]]) + 200.0
                        d2 = ((cur[raider, 4][:, None] - cur[asset, 4][None]) ** 2
                              + (cur[raider, 5][:, None] - cur[asset, 5][None]) ** 2)
                        now_t = set(cur[raider, 1][(d2 <= rr_[:, None] ** 2).any(1)].astype(np.int64).tolist())
                        if now_t - threat_prev.get(holder, set()):
                            sel_ = np.isin(cur[:, 1].astype(np.int64), list(now_t))
                            raid = (float(cur[sel_, 4].mean()), float(cur[sel_, 5].mean()),
                                    sum(metal_by_def.get(int(v), 0.0) for v in cd[sel_]))
                            T_LOG["steps"] += 1
                    threat_prev[holder] = now_t
                new_hurt = np.zeros(n_tok, bool)
                if FORCE_FIRE:
                    hurt_now = ex["tok"][:, 39] < -0.01
                    was = hurt_prev.get(holder, set())
                    new_hurt = hurt_now & np.array([int(v) not in was for v in ex["uid"]], bool)
                    hurt_prev[holder] = set(ex["uid"][hurt_now].astype(np.int64).tolist())
                new_cl = None
                if FORCE_SEEN:
                    cl_now = cluster_cells(ex["grid"], sx, sz)
                    old = seen_prev.get(holder)
                    if old is not None and len(cl_now):
                        fresh_ = (np.ones(len(cl_now), bool) if not len(old) else
                                  ((cl_now[:, None, 0] - old[None, :, 0]) ** 2
                                   + (cl_now[:, None, 1] - old[None, :, 1]) ** 2 > CLUSTER_R ** 2).all(1))
                        if fresh_.any():
                            new_cl = (float(cl_now[fresh_, 0].mean()), float(cl_now[fresh_, 1].mean()))
                            V_LOG["seen"]["events"] += 1
                    seen_prev[holder] = cl_now
                # the enemy army a force answers when under fire: visible armed mobile units within 1,500 of it
                e_army = None
                if FORCE_FIRE and new_hurt.any() and len(ex.get("etok", [])):
                    et_ = ex["etok"]
                    ae_ = (et_[:, STAT_F + 3] > 0) & (et_[:, STAT_F + 13] > 0) & (et_[:, STAT_F + 15] <= 0)
                    e_army = (et_[ae_, STAT_F + 8] * mapxz[0], et_[ae_, STAT_F + 9] * mapxz[1],
                              np.expm1(et_[ae_, STAT_F + 17] * 10))
                rng_of = {j: range_by_def.get(def_of.get(int(ex["uid"][j]), -1), 0.0) for j in range(n_tok)}
                big = max(np.bincount(fidx[~kept & (fidx >= 0)]).max(initial=0) if len(fidx) else 0, 1)
                rallied_j = np.array([rally_on and int(u_) in rallied for u_ in ex["uid"]], bool)
                if dumpf is not None and frame % 150 == 0:
                    for j in range(n_tok):
                        fk_ = int(fidx[j])
                        dumpf.write("%d %d %d %d %d %.0f %.0f %.0f %d %.4f %d %.3f %.3f %.3f\n" % (
                            frame, int(ex["uid"][j]), def_of.get(int(ex["uid"][j]), -1), fk_,
                            int((fidx == fk_).sum()), ux_all[j], uz_all[j],
                            (frame - last_order.get(int(ex["uid"][j]), 0)) / 30.0,
                            int(tracker.task_of.get(int(ex["uid"][j]), -1)),
                            float(pf_all[fk_]) / gap if fk_ >= 0 else -1.0, int(kept[j]),
                            float(ex["tok"][j, 39]), float(ex["tok"][j, 41]), float(axis(ux_all[j], uz_all[j]))))
                    dumpf.flush()
                for fk in range(int(fidx.max()) + 1 if len(fidx) else 0):
                    members = np.where((fidx == fk) & ~kept & ~act & ~hyb)[0]
                    if not len(members):
                        continue
                    fp_log.append((float(pf_all[fk]) / gap, len(members),
                                   float(axis(ux_all[members].mean(), uz_all[members].mean())),
                                   int(np.mean([frame - last_order.get(int(ex["uid"][j]), 0) > 1800 for j in members]) > 0.5)))
                    if rallied_j.any() and len(members) >= 2:
                        # a unit that only walked to the rally is in the box when this force is clicked
                        mx_, mz_ = ux_all[members].mean(), uz_all[members].mean()
                        near = np.where(rallied_j & ~kept & ~act & ~hyb & (fidx != fk)
                                        & (np.hypot(ux_all - mx_, uz_all - mz_) < GROUP_R))[0]
                        members_x = np.concatenate([members, near])
                    else:
                        near, members_x = np.zeros(0, np.int64), members
                    if pm_all is not None and len(members) >= 2:
                        # the click takes the members the head picks, at least its likeliest one
                        take = rng.random(len(members)) < pm_all[members]
                        if not take.any():
                            take[int(np.argmax(pm_all[members]))] = True
                        members_x = np.concatenate([members[take], near])
                        took_n = (len(members), int(take.sum()))
                    pf_k = float(pf_all[fk])
                    if wake_p > 0.0:
                        tk = ex["tok"]
                        idle = np.mean([frame - last_order.get(int(ex["uid"][j]), 0) >= WAKE_IDLE_S * 30
                                        for j in members]) > 0.5
                        still = float(np.hypot(tk[members, 12], tk[members, 13]).mean()) * 100.0 < 5.0  # elmos a second
                        if idle and still:
                            cx_, cz_ = ux_all[members].mean(), uz_all[members].mean()
                            hurt = (tk[:, 39] < -0.01) | (tk[:, 41] > 0)
                            hurt[members] = False
                            near_fight = bool((hurt & (np.hypot(ux_all - cx_, uz_all - cz_) <= WAKE_R)).any())
                            if near_fight and pf_k < wake_p:
                                pf_k = wake_p
                                wake_log.append(len(members))
                    cp_k, st_c = cp_all[fk], -1
                    if st_cls is not None:
                        st_c = st_cls[fk]
                        if st_c == 2 and st_S[fk] is None:
                            STAND_LOG["nostand"] += 1
                            st_c = 3
                        STAND_LOG[("contact " if st_con[fk] else "free ") + standing.CLASSES4[st_c]] += 1
                        pf_k = 1.0 if st_c >= 2 else 0.0
                        if st_c == 2:
                            cp_k = stand_ring(cp_k, st_S[fk], mapxz)
                    forced = False
                    if FORCE_IDLE:
                        # E2: a force standing still with no order, or at the place it was sent, must answer now
                        tk3 = ex["tok"]
                        ranges = np.array([rng_of.get(int(j), 0.0) for j in members])
                        to_t = np.hypot(tk3[members, 22], tk3[members, 23]) * 2000.0
                        at_t = (tk3[members, 21] <= 0) | (to_t < 0.5 * np.maximum(ranges, 200.0))
                        still3 = float(np.hypot(tk3[members, 12], tk3[members, 13]).mean()) * 100.0 < 5.0
                        if still3 and at_t.mean() > 0.5:
                            forced, pf_k = True, 1.0
                    if ALWAYS:
                        pf_k = 1.0
                    fire_ev = FORCE_FIRE and bool(new_hurt[members].any())
                    if raid is not None or fire_ev or new_cl is not None:
                        pf_k = 1.0
                    fight_near = False
                    if KIND_MODE == "fightnear":
                        tk2 = ex["tok"]
                        hurt2 = (tk2[:, 39] < -0.01) | (tk2[:, 41] > 0)
                        fight_near = bool((hurt2 & (np.hypot(ux_all - ux_all[members].mean(), uz_all - uz_all[members].mean()) <= WAKE_R)).any())
                    ca_ = commit_a
                    if AIR_COMMIT > 0.0 and all(cls_by_def.get(def_of.get(int(ex["uid"][j]), -1), 7) == 4 for j in members):
                        ca_ = AIR_COMMIT   # a bomber run needs one target held (his 12-06), argmax not a draw
                    cur_t = None   # no order standing: where it stands is what it is doing
                    if ca_ > 0.0:
                        cur_t = (float(ux_all[members].mean()), float(uz_all[members].mean()))
                    if ca_ > 0.0:
                        tk_ = ex["tok"]
                        ht = members[tk_[members, 21] > 0]
                        if len(ht):
                            cur_t = (float((ux_all[ht] + tk_[ht, 22] * 2000.0).mean()), float((uz_all[ht] + tk_[ht, 23] * 2000.0).mean()))
                    if st_c in (0, 1) and pf_k >= 1.0:
                        # a forcing rule over none / keep is read out as an adjust around S (Fable 12-03)
                        STAND_LOG["forced"] += 1
                        if st_S[fk] is not None:
                            STAND_LOG["forced adjust"] += 1
                            st_c, cp_k = 2, stand_ring(cp_k, st_S[fk], mapxz)
                    res = learned_force_order(members_x, pf_k, kp_all[fk], cp_k, (0.5, 0.5),
                                              float(sp_all[fk]), sh_all[fk], ux_all, uz_all, rng_of, cell_fwd, axis,
                                              sx, sz, rng, layer, dirfirst, ex["grid"], arc, ca_, cur_t, fight_near,
                                              held=st_held[fk] if st_c == 2 else None)
                    if res is None:
                        if LFO.get("commit") and cur_t is not None and \
                                np.hypot(cur_t[0] - bp_xz[0][fk], cur_t[1] - bp_xz[1][fk]) > SYS_R:
                            for j in members:
                                e_ = UNIT_SYS.get(int(ex["uid"][j]))
                                if e_ is not None and "commit" not in e_[2]:
                                    UNIT_SYS[int(ex["uid"][j])] = (e_[0], e_[1], e_[2] | {"commit"})
                        continue
                    if pm_all is not None and len(members) >= 2:
                        member_log.append(took_n)
                    k_f, c_f, slots = res
                    tx_ = float(np.mean([s_[1] for s_ in slots]))
                    tz_ = float(np.mean([s_[2] for s_ in slots]))
                    k_model = k_f
                    if CLUSTER_FIGHT and k_f == 1:
                        E_LOG["moves"] += 1
                        reach_ = max(rng_of.get(int(j), 0.0) for j in members) + 200.0
                        if cluster_near(ex["grid"], tx_, tz_, reach_, sx, sz, axis) >= CLUSTER_FLOOR:
                            k_f = 2
                            E_LOG["fight"] += 1
                    if forced:
                        E_LOG["forced"] += 1
                        fx_, fz_ = float(ux_all[members].mean()), float(uz_all[members].mean())
                        dv = float(axis(tx_, tz_)) - float(axis(fx_, fz_))
                        ans_ = ("same" if np.hypot(tx_ - fx_, tz_ - fz_) < 300.0 else
                                ("deeper" if dv > 0.05 else ("back" if dv < -0.05 else "sideways")))
                        E_LOG[ans_] += 1
                        # by force size, where it stands (thirds of the axis) and whether its members are new to the
                        # model (most never ordered by it): is E2 asking small new forces at home and sending them on?
                        n_ = len(members)
                        ax_f = float(axis(fx_, fz_))
                        E_DETAIL[("1-2" if n_ <= 2 else "3-5" if n_ <= 5 else "6-10" if n_ <= 10 else "11+",
                                  "home" if ax_f < 1 / 3 else ("middle" if ax_f < 2 / 3 else "forward"),
                                  "new" if np.mean([int(ex["uid"][j]) not in last_order for j in members]) > 0.5 else "old",
                                  ans_)] += 1
                    if raid is not None:
                        fx_, fz_ = float(ux_all[members].mean()), float(uz_all[members].mean())
                        dv = float(axis(tx_, tz_)) - float(axis(fx_, fz_))
                        if np.hypot(tx_ - fx_, tz_ - fz_) < 300.0:
                            ans = "stay"
                        elif np.hypot(tx_ - raid[0], tz_ - raid[1]) < np.hypot(fx_ - raid[0], fz_ - raid[1]) - 300.0:
                            ans = "toward"
                        else:
                            ans = "forward" if dv > 0.05 else ("back" if dv < -0.05 else "sideways")
                        fm_ = sum(metal_by_def.get(def_of.get(int(ex["uid"][j]), -1), 0.0) for j in members)
                        T_LOG["answers"].append((ans, fm_ / max(raid[2], 1.0)))
                    if fire_ev or new_cl is not None:
                        fx_, fz_ = float(ux_all[members].mean()), float(uz_all[members].mean())
                        fm_ = sum(metal_by_def.get(def_of.get(int(ex["uid"][j]), -1), 0.0) for j in members)
                    if fire_ev:
                        V_LOG["fire"]["events"] += 1
                        pt_, ratio_ = None, -1.0
                        if e_army is not None and len(e_army[0]):
                            nr_ = np.hypot(e_army[0] - fx_, e_army[1] - fz_) <= 1500.0
                            if nr_.any():
                                pt_ = (float(e_army[0][nr_].mean()), float(e_army[1][nr_].mean()))
                                ratio_ = fm_ / max(float(e_army[2][nr_].sum()), 1.0)
                        V_LOG["fire"]["answers"].append((answer_to(tx_, tz_, fx_, fz_, pt_, axis), ratio_))
                    if new_cl is not None:
                        V_LOG["seen"]["answers"].append((answer_to(tx_, tz_, fx_, fz_, new_cl, axis), -1.0))
                    fkind_log.append(k_f)
                    of = net.offset_at(fo["fh"][:, fk:fk + 1], o["u64"], np.array([[c_f]], np.int64))[0, 0]
                    src_ = ("threat" if raid is not None else "fire" if fire_ev else "seen" if new_cl is not None
                            else "idle" if forced else "force")
                    for j, x_, z_ in slots:
                        act[j], kind[j] = True, k_f
                        X[j], Z[j] = x_ + (of[0] - 0.5) * sx, z_ + (of[1] - 0.5) * sz
                        src[j] = src_
                        order_grp[j] = fidx[j]
                        t_ = set()
                        if LFO.get("place", "argmax") != "argmax":
                            t_.add(LFO["place"])
                        if LFO.get("shape") in ("arc", "line") and np.hypot(x_ - LFO["txz"][0], z_ - LFO["txz"][1]) > SYS_R:
                            t_.add(LFO["shape"])
                        if k_f != k_model:
                            t_.add("cluster")
                        sys_pre[j] = (t_, float(X[j]), float(Z[j]))
                    for j in near:
                        rallied.discard(int(ex["uid"][j]))
                    boxed_log.append(len(near))
                    if len(members) >= max(2, 0.5 * big):
                        rally = (float(np.mean([s_[1] for s_ in slots])), float(np.mean([s_[2] for s_ in slots])))
                if rally_on and rally is not None:
                    for j in np.where(~kept & ~act & ~hyb)[0]:
                        if int(ex["uid"][j]) not in last_order:
                            act[j], kind[j] = True, 1
                            src[j] = "rally"
                            X[j] = rally[0] + rng.normal(0, LINE_GAP)
                            Z[j] = rally[1] + rng.normal(0, LINE_GAP)
                            rallied.add(int(ex["uid"][j]))
                            sys_pre[j] = ({"rally"}, float(X[j]), float(Z[j]))
            elif forces:
                # forces (his 11-20): the units of one live task are one force; units in none are grouped by where
                # they stand, as a player box-selects, by the radius that groups clicks (tasks.GROUP_R)
                act[:] = False
                free = [j for j in range(n_tok) if not kept[j] and int(ex["uid"][j]) not in tracker.task_of]
                groups = {}
                for j in range(n_tok):
                    if not kept[j] and int(ex["uid"][j]) in tracker.task_of:
                        groups.setdefault(("t", tracker.task_of[int(ex["uid"][j])]), []).append(j)
                for gi, grp in enumerate(cluster_targets([[j, ux_all[j], uz_all[j]] for j in free], 1, 2)):
                    groups[("f", gi)] = [int(r[0]) for r in grp]
                rng_of = {j: range_by_def.get(def_of.get(int(ex["uid"][j]), -1), 0.0) for j in range(n_tok)}
                for members in groups.values():
                    # air and ground move apart: a gunship wing does not take a tank force's pace or place
                    is_air = np.array([cls_by_def.get(def_of.get(int(ex["uid"][j]), -1), 7) == 4 for j in members])
                    for part_ in (np.array(members)[is_air], np.array(members)[~is_air]):
                        if not len(part_):
                            continue
                        res = force_orders(part_.astype(np.int64), p, kp_r, probs, off, ux_all, uz_all, rng_of,
                                           cell_fwd, axis, sx, sz, rng, layer)
                        if res is None:
                            continue
                        k_f, slots = res
                        for j, x_, z_ in slots:
                            act[j], kind[j], X[j], Z[j] = True, k_f, x_, z_
                            src[j] = "force"
            if frame % 300 == 0:
                # the whole army's spacing, free of how tasks happen to be cut: mean distance to the nearest own unit
                own = np.where(~kept)[0]
                if len(own) >= 2:
                    dd_ = np.hypot(ux_all[own, None] - ux_all[None, own], uz_all[own, None] - uz_all[None, own])
                    np.fill_diagonal(dd_, np.inf)
                    nn_log.append(float(dd_.min(1).mean()))
                # how tight the live tasks of 3+ units are (both modes): their members' mean distance to the centre
                tj = {}
                for j in range(n_tok):
                    t_ = tracker.task_of.get(int(ex["uid"][j]))
                    if t_ is not None:
                        tj.setdefault(t_, []).append(j)
                for js in tj.values():
                    if len(js) >= 3:
                        spread_log.append(float(np.mean(np.hypot(ux_all[js] - ux_all[js].mean(),
                                                                 uz_all[js] - uz_all[js].mean()))))
            if RANGE_STOP:
                # design (m): move and fight orders of armed ground units stop short of the first known threat on the
                # path that they outrange; where the army goes stays the model's
                dj_ = np.array([def_of.get(int(v), -1) for v in ex["uid"]], np.int64)
                own_r = np.array([range_by_def.get(int(v), 0.0) for v in dj_])
                gun_ = np.array([0 <= v < len(g.d_g) and g.d_g[v] > 0 for v in dj_], bool)
                air_ = np.array([cls_by_def.get(int(v), 7) == 4 for v in dj_], bool)
                com_ = np.array([cls_by_def.get(int(v), 7) == 2 for v in dj_], bool)   # the commander: its own logic
                hull_ = np.array([float(g.d_stat[v, 12]) * RS_HULL if 0 <= v < len(g.d_stat) else 0.0 for v in dj_])
                arm_ = np.flatnonzero(gun_ & ~air_ & (own_r > 0) & ~kept & ~hyb & ~com_)
                cx_r, cz_r, cr_r, cv_r = range_threats(g, holder, frame, speeds=True)
                placed_ = np.zeros(len(act), bool)
                seen_ = {int(ex["uid"][j]) for j in arm_}
                for u_ in [u_ for u_, o_ in RS_OWN.items() if o_[3] == holder and u_ not in seen_]:
                    del RS_OWN[u_]   # released by hybrid, kept, gone: the rule's last point is no longer its
                tk_r = ex["tok"]
                for j in arm_:
                    # every armed ground unit, whatever its order and whether the model ordered it now
                    uid_ = int(ex["uid"][j])
                    v_ = int(dj_[j])
                    owned_ = uid_ in RS_OWN
                    ord_ = bool(act[j]) and int(kind[j]) in (1, 2, 3, 4)   # an attack is an order to its target point
                    if ord_:
                        tx_, tz_ = float(X[j]), float(Z[j])
                    elif not owned_ and tk_r[j, 21] > 0.5:   # what it is doing now: an earlier clear order stays clear
                        tx_ = float(np.float32(ux_all[j]) + np.float32(tk_r[j, 22]) * np.float32(2000.0))
                        tz_ = float(np.float32(uz_all[j]) + np.float32(tk_r[j, 23]) * np.float32(2000.0))
                    else:
                        tx_ = tz_ = float("nan")
                    st_, px_, pz_, in_ = range_place(float(ux_all[j]), float(uz_all[j]), float(own_r[j]),
                                                     float(g.d_speed[v_]) if 0 <= v_ < len(g.d_speed) else 0.0,
                                                     float(hull_[j]), owned_, tx_, tz_, cx_r, cz_r, cr_r, cv_r)
                    RS["into"] += int(in_)
                    if st_ == 5:
                        RS["stay_slow"] += 1
                    elif st_ == 8:
                        RS_OWN.pop(uid_, None)
                        RS["released"] += 1
                    elif st_ == 7:
                        if not owned_:
                            RS_OWN[uid_] = [-1 << 40, float("nan"), float("nan"), holder]
                            RS["took"] += 1
                        RS["owned"] += 1
                        placed_[j] = True
                        act[j] = False   # the model's order for a unit the rule owns is not sent
                        o_ = RS_OWN[uid_]
                        same_ = np.isfinite(o_[1]) and np.hypot(px_ - o_[1], pz_ - o_[2]) <= RS_TOL
                        stuck_ = (frame - o_[0] >= RS_RESEND_S * 30
                                  and np.hypot(float(ux_all[j]) - px_, float(uz_all[j]) - pz_) > RS_TOL)
                        if frame - o_[0] >= RS_SEND_S * 30 and (not same_ or stuck_):
                            act[j], kind[j], X[j], Z[j] = True, 1, px_, pz_
                            src[j] = "place"
                            RS_OWN[uid_] = [frame, px_, pz_, holder]
                            RS["sent"] += 1
                cand = np.flatnonzero(act & np.isin(kind, (1, 2, 4)) & gun_ & ~air_ & (own_r > 0) & ~placed_ & ~com_)
                if len(cand):
                    nx_, nz_, st_ = range_stop(ux_all[cand].astype(np.float64), uz_all[cand].astype(np.float64),
                                               X[cand].astype(np.float64), Z[cand].astype(np.float64), own_r[cand],
                                               cx_r, cz_r, cr_r, hull_[cand], cv_r)
                    RS["units"] += len(cand)
                    for key_, v_ in (("clear", 0), ("short", 1), ("outranged", 2), ("inside", 3)):
                        RS[key_] += int((st_ == v_).sum())
                    RS["cut"] += float(np.hypot(X[cand] - nx_, Z[cand] - nz_).sum())
                    for fk_ in set(order_grp[cand][order_grp[cand] >= 0].tolist()):
                        in_ = order_grp[cand] == fk_
                        RS["orders"] += 1
                        RS["split"] += int((st_[in_] == 1).any() and (st_[in_] != 1).any())
                        RS["split_in"] += int((st_[in_] == 1).any() and (st_[in_] == 2).any())
                    X[cand], Z[cand] = nx_, nz_
                    kind[cand[st_ == 1]] = 2   # a stop point is a fight order: it engages from there
            if bp_xz is not None:
                dt_ = (frame - SYS_LAST[0]) / 30.0 if SYS_LAST[0] >= 0 else 0.0
                SYS_LAST[0] = frame
                for j in np.flatnonzero(~kept & ~hyb):
                    e_ = UNIT_SYS.get(int(ex["uid"][j]))
                    SYS_SEC["_all"] += dt_
                    if e_ is None:
                        SYS_SEC["never ordered"] += dt_
                    elif not e_[2]:
                        SYS_SEC["model"] += dt_
                    else:
                        for t_ in e_[2]:
                            SYS_SEC[t_] += dt_
                        if len(e_[2]) > 1:
                            SYS_SEC["2+ systems"] += dt_
                for j in np.flatnonzero(act):
                    fk_ = int(fidx[j])
                    if fk_ < 0 or fk_ >= len(bp_xz[0]):
                        continue
                    pre_ = sys_pre.get(j)
                    t_ = set(pre_[0]) if pre_ is not None else set()
                    if (pre_ is not None and np.hypot(X[j] - pre_[1], Z[j] - pre_[2]) > SYS_R) or src[j] == "place":
                        t_.add("range")
                    if np.hypot(X[j] - bp_xz[0][fk_], Z[j] - bp_xz[1][fk_]) <= SYS_R:
                        t_ &= {"cluster"}
                    elif not t_:
                        t_ = {"other"}
                    sys_order(int(ex["uid"][j]), frame, float(X[j]), float(Z[j]), frozenset(t_))
            here = units[units[:, 0] == frame]
            # the probability the model puts on places past 0.7 of the way to their base, per unit (its best place
            # may never be deep while deep places still carry real weight)
            cz_, cx_ = np.mgrid[0:G, 0:G]
            deep_cells = (axis((cx_ + .5) * sx, (cz_ + .5) * sz) > 0.7).ravel().astype(np.float32)
            deep_mass_log.extend((softmax(o["cells"][0]) * deep_cells).sum(-1).tolist())
            for j, uid in enumerate(ex["uid"]):
                if not act[j]:
                    continue
                k = int(kind[j])
                x, z = float(X[j]), float(Z[j])
                if not (np.isfinite(x) and np.isfinite(z)):
                    NONFINITE[0] += 1
                    if NONFINITE[0] in (1, 10, 100, 1000):
                        print("frame %d: %d orders with no finite target dropped" % (frame, NONFINITE[0]), flush=True)
                    continue
                x, z = min(max(x, 0.0), float(mapxz[0])), min(max(z, 0.0), float(mapxz[1]))
                cmd = KIND_CMD[k]
                if SRC_LOG:
                    if TURN[0] is None:
                        # the frame turned so our buildings' centre is bottom-left (as tools/armynet/army_where.py)
                        w_ = np.expm1(np.clip(ex["grid"][3], 0, 20))
                        if w_.sum() > 0:
                            zz_, xx_ = np.mgrid[0:G, 0:G]
                            TURN[0] = (float(((xx_ + .5) * w_).sum() / w_.sum() * sx) > mapxz[0] / 2,
                                       float(((zz_ + .5) * w_).sum() / w_.sum() * sz) < mapxz[1] / 2)
                    if TURN[0] is not None:
                        xn_, zn_ = x / mapxz[0], z / mapxz[1]
                        xn_, zn_ = (1 - xn_ if TURN[0][0] else xn_), (1 - zn_ if TURN[0][1] else zn_)
                        SRC_COUNT[(str(src[j]), min(max(int(zn_ * 3), 0), 2) * 3 + min(max(int(xn_ * 3), 0), 2))] += 1
                issued.append((int(uid), k, x, z, ex["tok"][j, 10] * mapxz[0], ex["tok"][j, 11] * mapxz[1]))
                last_order[int(uid)] = frame
                if cmd == 0:
                    out.append("%d,0" % uid)
                    continue
                if cmd == 20:
                    # only an enemy this side can see (no hidden information)
                    kk = g.allies.index(g.ally_of[holder])
                    seen = ((here[:, 10].astype(np.int64) >> (2 * kk)) & 1) > 0
                    foe = here[(np.array([g.ally_of.get(int(t), -9) for t in here[:, 3]]) != g.ally_of[holder]) & seen]
                    if len(foe) and POINTER and "tgt" in o and len(ex.get("etok", [])):
                        # the target pointer (roadmap item 3): the enemy token the model picks, the visible enemy there
                        tk_ = int(np.argmax(o["tgt"][0, j]))
                        if tk_ > 0 and tk_ - 1 < len(ex["etok"]):
                            px_ = float(ex["etok"][tk_ - 1, STAT_F + 8]) * mapxz[0]
                            pz_ = float(ex["etok"][tk_ - 1, STAT_F + 9]) * mapxz[1]
                            dp = (foe[:, 4] - px_) ** 2 + (foe[:, 5] - pz_) ** 2
                            ip = int(np.argmin(dp))
                            if dp[ip] < 150 ** 2:
                                PTR_LOG[0] += 1
                                out.append("%d,20,%d" % (uid, int(foe[ip, 1])))
                                continue
                        PTR_LOG[1] += 1
                    if len(foe):
                        dd = (foe[:, 4] - x) ** 2 + (foe[:, 5] - z) ** 2
                        i = int(np.argmin(dd))
                        if dd[i] < 400 ** 2:
                            out.append("%d,20,%d" % (uid, int(foe[i, 1])))
                            continue
                    cmd = 16
                out.append("%d,%d,%.0f,%.0f" % (uid, cmd, x, z))
                fwd_log.append(axis(x, z))
            for j in np.where(hyb)[0]:
                out.append("%d,-1,%d" % (ex["uid"][j], HYB_HOLD))
                HYB_LOG[1] += 1
            # this second's orders into groups (kind, then target area) and tasks, as replay_dataset.py groups clicks
            by_kind = {}
            for r in issued:
                by_kind.setdefault(r[1], []).append(r)
            for k, rows_k in sorted(by_kind.items()):
                for grp in cluster_targets(rows_k, 2, 3):
                    xy = (float(np.mean([r[4] for r in grp])), float(np.mean([r[5] for r in grp])))
                    tid = tracker.group(frame, holder, [r[0] for r in grp], xy)
                    for r in grp:
                        order_log.append([frame, frame, holder, r[0], k, r[2], r[3], -1, 1, 0, tid])
            # the task inputs read a unit's orders of the last QUIET seconds only (data._task_features)
            cut_ = 0
            while cut_ < len(order_log) and order_log[cut_][0] < frame - QUIET * 30 - 30:
                cut_ += 1
            if cut_:
                del order_log[:cut_]
            gaps.append(gap)
            spent.append(time.time() - t0)
            if frame // 300 != logged // 300:
                print("frame %d units %d new orders %d mean p %.2f tasks %d" % (
                    frame, len(ex["uid"]), len(out) - 1, p.mean(), len(tracker.tasks)), flush=True)
            if frame // 1800 != logged // 1800 and gaps:
                print("decisions %d, steps between them mean %.2f max %.0f, compute mean %.3f s, answer latency mean %.2f max %.2f s" % (
                    len(gaps), float(np.mean(gaps)), float(np.max(gaps)), float(np.mean(spent)),
                    float(np.mean(LATENCY)) if LATENCY else -1.0, float(np.max(LATENCY)) if LATENCY else -1.0), flush=True)
                LATENCY.clear()
                gaps.clear()
                spent.clear()
            if frame // 1800 != logged // 1800 and fp_log:
                fa = np.array(fp_log, float)
                idle = fa[:, 3] > 0
                print("minute %d forces: per-step click p mean %.3f (size>=4 %.3f, at home %.3f) | idle forces (most "
                      "members unordered 60 s) %.0f%% p %.3f size %.1f axis %.2f | kinds %s | rally units boxed in %d | shapes %s | commit %s | arc in range %s | arc rows %s" % (
                          frame // 1800, fa[:, 0].mean(), fa[fa[:, 1] >= 4, 0].mean() if (fa[:, 1] >= 4).any() else -1,
                          fa[fa[:, 2] < 0.08, 0].mean() if (fa[:, 2] < 0.08).any() else -1, 100 * idle.mean(),
                          fa[idle, 0].mean() if idle.any() else -1, fa[idle, 1].mean() if idle.any() else 0,
                          fa[idle, 2].mean() if idle.any() else -1, np.bincount(fkind_log, minlength=6).tolist(), sum(boxed_log), dict(SHAPES), dict(COMMIT), dict(ARC), dict(ROWS)),
                      flush=True)
                if GROUP_HEAD is not None and GH_LOG[0]:
                    print("minute %d group head: %d decisions, %.1f ground forces a decision, %.1f units a force" % (
                        frame // 1800, GH_LOG[0], GH_LOG[1] / GH_LOG[0], GH_LOG[2] / max(GH_LOG[1], 1)), flush=True)
                if SYS_SEC["_all"] > 0:
                    print("minute %d systems: unit-seconds %.0f, share by what set the executed target (over %.0f from "
                          "the force's best place): %s | orders on one unit within %.0f s set by different systems %s, "
                          "A-B-A %d" % (frame // 1800, SYS_SEC["_all"], SYS_R, ", ".join(
                              "%s %.1f%%" % (k_, 100 * v_ / SYS_SEC["_all"]) for k_, v_ in
                              sorted(SYS_SEC.items(), key=lambda kv: -kv[1]) if k_ != "_all"), SYS_ALT_S,
                              dict(sorted(SYS_ALT.items(), key=lambda kv: -kv[1])[:8]), SYS_ABA[0]), flush=True)
                sz_ = fa[:, 1]
                print("minute %d army shape: forces %.1f a decision, mean size %.1f, units in forces of 2 or fewer %.0f%% "
                      "| gather merges %d over %d decisions | unit-contact %d unit-steps, %d orders, one-step p %.3f, orders per 10 frames %.3f (players .143, their p .155)" % (frame // 1800, len(sz_) / max(GATHER_LOG[1], 1) if GATHER else -1,
                                                              sz_.mean(), 100 * sz_[sz_ <= 2].sum() / max(sz_.sum(), 1),
                                                              GATHER_LOG[0], GATHER_LOG[1], UC_LOG[0], UC_LOG[1], UC_LOG[2] / max(UC_LOG[0], 1), UC_LOG[1] / max(UC_LOG[3], 1)), flush=True)
                if RANGE_STOP:
                    print("minute %d range-stop: units %d clear %d short %d outranged %d inside %d cut %.0f orders %d "
                          "split %d split-in %d owned %d took %d sent %d released %d stay-slow %d into %d" % (
                              frame // 1800, RS["units"], RS["clear"], RS["short"], RS["outranged"], RS["inside"],
                              RS["cut"], RS["orders"], RS["split"], RS["split_in"], RS["owned"], RS["took"], RS["sent"],
                              RS["released"], RS["stay_slow"], RS["into"]),
                          flush=True)
                if JUDGE_K > 1:
                    print("minute %d judge: %d force-steps judged among the top %d places, %d picks differ from the place "
                          "head's best" % (frame // 1800, JUDGE_LOG[0], JUDGE_K, JUDGE_LOG[1]), flush=True)
                if EXPLORE_T > 0.0:
                    print("minute %d explore: %d force-steps sampled at T=%.2f among the top %d, %d off the head's best" % (
                        frame // 1800, EXPLORE_LOG[0], EXPLORE_T, EXPLORE_K, EXPLORE_LOG[1]), flush=True)
                if HYBRID:
                    print("minute %d hybrid: %d unit-steps released to the AI's fight logic, %d release lines" % (
                        frame // 1800, HYB_LOG[0], HYB_LOG[1]), flush=True)
                if FORCE_THREAT:
                    # running totals: steps a new threat reached our buildings or builders, and every force's answer
                    tl = T_LOG["answers"]
                    cnt = {k_: sum(1 for x in tl if x[0] == k_) for k_ in ("toward", "forward", "sideways", "stay", "back")}
                    tw = [x[1] for x in tl if x[0] == "toward"]
                    print("minute %d objectives-T: threat steps %d, answers %d: toward %d forward %d sideways %d stay %d back %d"
                          " | toward with force >= raid metal %d, median force/raid toward %.2f all %.2f" % (
                              frame // 1800, T_LOG["steps"], len(tl), cnt["toward"], cnt["forward"], cnt["sideways"],
                              cnt["stay"], cnt["back"], sum(1 for v in tw if v >= 1.0),
                              float(np.median(tw)) if tw else -1.0, float(np.median([x[1] for x in tl])) if tl else -1.0),
                          flush=True)
                if POINTER:
                    print("minute %d pointer: attacks sent to the enemy the target head picked %d, fell back to the "
                          "nearest %d" % (frame // 1800, PTR_LOG[0], PTR_LOG[1]), flush=True)
                if SRC_LOG and SRC_COUNT:
                    # running totals: orders by the part of serve that gave them, and the turned-frame cell they aim at
                    # (ours bottom-left; rows top / middle / bottom, columns left / middle / right)
                    print("minute %d objectives-S orders by source, aimed cell: %s" % (frame // 1800, " | ".join(
                        "%s %d: %s" % (s_, sum(SRC_COUNT.get((s_, c_), 0) for c_ in range(9)),
                                       " ".join(str(SRC_COUNT.get((s_, c_), 0)) for c_ in range(9)))
                        for s_ in sorted({k_[0] for k_ in SRC_COUNT}))), flush=True)
                for nm_, on_ in (("fire", FORCE_FIRE), ("seen", FORCE_SEEN)):
                    if not on_:
                        continue
                    # running totals: forced answers to the event, where they went, force metal / enemy army near it
                    vl = V_LOG[nm_]["answers"]
                    cnt = {k_: sum(1 for x in vl if x[0] == k_) for k_ in ("toward", "away", "forward", "sideways", "stay", "back")}
                    rs_ = [x[1] for x in vl if x[1] >= 0]
                    print("minute %d objectives-V %s: %s%d answers: toward %d away %d forward %d sideways %d stay %d back %d"
                          " | median force/enemy near %.2f" % (
                              frame // 1800, nm_, ("new clusters %d, " % V_LOG["seen"]["events"]) if nm_ == "seen" else "",
                              len(vl), cnt["toward"], cnt["away"], cnt["forward"], cnt["sideways"], cnt["stay"], cnt["back"],
                              float(np.median(rs_)) if rs_ else -1.0), flush=True)
                if STAND is not None:
                    print("minute %d stand: %s" % (frame // 1800, " ".join(
                        "%s=%d" % (k_, v_) for k_, v_ in sorted(STAND_LOG.items()))), flush=True)
                if CLUSTER_FIGHT or FORCE_IDLE or HYB_CLUSTER:
                    # running totals: moves turned to fight at a cluster (E1); forced answers and where they went (E2)
                    print("minute %d objectives-E: moves %d -> fight at a cluster %d | released at a cluster %d | forced %d: same %d deeper %d "
                          "sideways %d back %d" % (frame // 1800, E_LOG["moves"], E_LOG["fight"], E_LOG["released"],
                                                   E_LOG["forced"], E_LOG["same"], E_LOG["deeper"], E_LOG["sideways"], E_LOG["back"]),
                          flush=True)
                    if E_DETAIL:
                        # running totals by (size, place, new/old): answers same/deeper/sideways/back
                        keys_ = sorted({k_[:3] for k_ in E_DETAIL})
                        print("minute %d objectives-E2 by force: %s" % (frame // 1800, " | ".join(
                            "%s %s %s %d/%d/%d/%d" % (k_ + tuple(E_DETAIL.get(k_ + (a_,), 0) for a_ in
                                                             ("same", "deeper", "sideways", "back"))) for k_ in keys_)),
                              flush=True)
                fp_log.clear()
                fkind_log.clear()
                boxed_log.clear()
                if member_log:
                    ml = np.array(member_log, float)
                    big = ml[:, 0] >= 10
                    print("minute %d members: clicks %d, share of the force taken mean %.2f (forces of 10+: %d clicks, %.2f)"
                          % (frame // 1800, len(ml), (ml[:, 1] / ml[:, 0]).mean(), big.sum(),
                             (ml[big, 1] / ml[big, 0]).mean() if big.any() else -1), flush=True)
                    member_log.clear()
                if wake_p > 0.0:
                    print("minute %d wake: idle forces beside a fight raised to p %.2f: %d force-steps, size mean %.1f" % (
                        frame // 1800, wake_p, len(wake_log), float(np.mean(wake_log)) if wake_log else 0.0), flush=True)
                    wake_log.clear()
            if frame // 1800 != logged // 1800:
                ev = tracker.events[ev_seen:]
                ev_seen = len(tracker.events)
                sizes = [len(t["units"]) for t in tracker.tasks.values()]
                print("minute %d task spread mean %.0f median %.0f (n %d) | nearest own unit %.0f | tasks %d mean size "
                      "%.1f | new %d split %d merge %d" % (
                          frame // 1800, float(np.mean(spread_log)) if spread_log else -1,
                          float(np.median(spread_log)) if spread_log else -1, len(spread_log),
                          float(np.mean(nn_log)) if nn_log else -1, len(sizes), float(np.mean(sizes)) if sizes else 0,
                          sum(e[1] == "new" for e in ev), sum(e[1] == "split" for e in ev),
                          sum(e[1] == "merge" for e in ev)), flush=True)
                spread_log.clear()
                nn_log.clear()
            if frame // 1800 != logged // 1800 and fwd_log:
                # how far forward the orders of the last minute went (0 our buildings, 1 theirs); deep = past 0.7
                fw = np.array(fwd_log)
                dm = np.array(deep_mass_log) if deep_mass_log else np.zeros(1)
                print("minute %d orders %d forward median %.2f deep %.0f%% deep mass mean %.3f q90 %.3f" % (
                    frame // 1800, len(fw), float(np.median(fw)), 100 * float(np.mean(fw > 0.7)),
                    float(dm.mean()), float(np.percentile(dm, 90))), flush=True)
                fwd_log.clear()
                deep_mass_log.clear()
            logged = frame
        out.append("E")
        conn = CH["conn"]
        if conn is not None:
            try:
                conn.send_bytes(("\n".join(out) + "\n").encode("utf-8"))
                LATENCY.append(time.time() - STATE_MT[0])
                continue
            except OSError as e:   # the bot went back to files
                print("channel lost (%s): answering in the file" % e, flush=True)
                if CH["conn"] is conn:
                    CH["conn"], CH["since"] = None, time.time()
        tmp = d / "armynet_orders.tmp"
        tmp.write_text("\n".join(out) + "\n", encoding="utf-8")
        for _ in range(50):
            try:
                os.replace(tmp, d / "armynet_orders.txt")
                LATENCY.append(time.time() - STATE_MT[0])
                break
            except PermissionError:  # the game has the file open for a moment
                time.sleep(0.01)
            except OSError as e:  # the folder went away or another writer took the file: skip this step, not the game
                print("orders not written: %s" % e, flush=True)
                break


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
