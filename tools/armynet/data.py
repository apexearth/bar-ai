"""Training examples for the army model from replay_dataset.py's .npz files.

One example = one human team at one second (a frame on the 1 s sample grid): the side's view as a map grid
plus a token per own army/air/radar/jammer unit, and per token the label: keep its order, or the new order
it was given in the next second (kind, cell on the grid, offset inside the cell).
"""
import glob
import os
import sys
import math
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.append(str(Path(__file__).resolve().parent.parent))   # tools/: replay_dataset's outcome measures
import balance
import front
from movement import group_class_of, moves_as_kbot
from tasks import BLOCK, QUIET, blocks_at, forces_at, groups_at
from unitstats import STAT_F, UnitStats

G = 64
CLASSES = ("static", "builder", "com", "army", "air", "radar", "jammer", "other")
FOCUS = (3, 4, 5, 6)
CMD_SLOTS = {-1: 0, 10: 1, 16: 2, 20: 3, 15: 4}
N_CMD = 6
N_KIND = 6
# BARAI_DEFCOV=1 (contact5m, the Fable session 11-28): plane 31, where a known enemy defence reaches, and enemy token
# extra 18, the building stands inside another known defence's range. Off: the inputs are exactly as before
DEFCOV = int(os.environ.get("BARAI_DEFCOV", "") == "1")
# BARAI_ECO=1 (the Fable session 11-29, his ask: the model reads the economy): ECO_S scalars (income, pull, stored,
# storage, energy, army spend, the remaining cost of our large builds in flight by kind, all over our metal income) and
# two map layers (a large build's remaining cost over income where it stands, and its share built). Replays give the
# resources from their eco.txt.gz (R lines, replay_orders.py eco mode), serve from the bridge's B line; builds and army
# spend come from our own unit samples on both. Off: the inputs are exactly as before
ECO = int(os.environ.get("BARAI_ECO", "") == "1")
# BARAI_E5=<table.json> (E5, the Fable session 11-29, todo/armynet-objectives.md): every example's w_rating becomes a
# side-level advantage weight from how the next 180 s went against our income (Game.e5_r, e5_table.py). Unset: 1
E5_PATH = os.environ.get("BARAI_E5", "")
E5_TABLE = None
E5_H = 5400
# BARAI_E2=1 (E2, the Fable session 11-29): label heads on the pooled state for what E0 found the economy explains --
# the side's orders per unit over the next 60 s, its army spend share over 60 s, what it starts next (120 s). Labels
# only, never inputs; off, the examples and the model are exactly as before
E2 = int(os.environ.get("BARAI_E2", "") == "1")
E2_NEXT = ("lab", "energy", "defence", "metal", "other")
ECO_S = 13
ECO_TOP = 6
ECO_GANTRY_X = 8.0
BASE_CHANNELS = 31 + DEFCOV
# BARAI_BAL (Workhorse balance.py, 12-03): three planes after the eco ones, the army balance around each cell (enemy known,
# own now, own arriving within 10 s; log1p metal within 1,000)
BAL = int(os.environ.get("BARAI_BAL", "") == "1")
BAL_C = BASE_CHANNELS + 2 * ECO
# BARAI_COMMIT (design (k), 12-05): one plane, our team's finished armed mobile metal at its order target (log1p): what
# of ours is already headed to each cell. Own team only: the bridge reports no order target for allies' units
COMMIT = int(os.environ.get("BARAI_COMMIT", "") == "1")
COMMIT_C = BAL_C + 3 * BAL
# BARAI_LOSSMEM (design (l)): two planes, our side's metal lost where it died over the last 60 s and 300 s (log1p)
LOSSMEM = int(os.environ.get("BARAI_LOSSMEM", "") == "1")
LOSS_C = COMMIT_C + COMMIT
LOSS_S = (60, 300)
CHANNELS = LOSS_C + 2 * LOSSMEM
REACH_S = 60.0  # risk / advantage fields: metal arriving within about a minute counts most (channels 29, 30)
REACH_ROWS = 1500  # _reach_rows cache, 32 KB a row
TOKEN_BASE = 48
# 48..: the unit's full stats from defs.json (unitstats.py; his 11-22: hp, range, damage, fire rate, speed, "all the
# factors"); zeros when a game has no names or no stats file, so old data reads as before
TOKEN_F = TOKEN_BASE + STAT_F
# enemy units the side sees now or remembers (his 11-22: the model must see enemy units): stats, class, where, how fast,
# how long ago, in sight / radar only / remembered, a building, health while in sight, metal
E_EXTRA = 18 + DEFCOV
E_TOKEN_F = STAT_F + E_EXTRA
MAX_ETOKENS = 160
_STATS = None


def unit_stats():
    """The stats table (runtime/armynet/defs.json), loaded once; empty when the file is missing."""
    global _STATS
    if _STATS is None:
        _STATS = UnitStats.load(os.environ.get("ARMYNET_DEFS") or None)
    return _STATS


MAX_TOKENS = 160
MEMORY_S = 300
STEP = 10  # frames per decision (replay_dataset.STEP; his 11-19: under 500 ms)
_SETUP_STATIC = ("height", "d_cls", "d_metal", "d_hp", "d_speed", "d_range", "d_g", "d_a", "d_sight", "d_radar", "d_eco",
                 "d_move", "d_income", "d_stat")
_SETUP_CACHE = {}
SHOT_DIR = 500.0
BASE_SCALARS = 10
ECO_END = BASE_SCALARS + ECO_S * ECO
# BARAI_HIST=1 (the Fable session 11-30, his direction: the model knows how the game has been going, over seconds and
# minutes; todo/armynet-objectives.md 'History inputs'): history.py's N_INPUTS scalars and a 'known' flag after the
# economy's. Replays read them from the history cache (history_cache.py), serve from history.Live (the bridge's K
# line). Off: the inputs are exactly as before
HIST = int(os.environ.get("BARAI_HIST", "") == "1")
if HIST:
    import history as _history
    HIST_S = _history.N_INPUTS + 1
else:
    HIST_S = 0
SCALARS = ECO_END + HIST_S
# BARAI_HIST_TOK=1 with BARAI_HIST (HT, the Fable session 12-01; the probe found history predicts attacks, contact and
# losses well beyond the snapshot, and H's one projection beside the scalars left it unused): the same history block,
# standardised, enters as tokens each unit attends to (model.py) -- one per window of the ladder, one per episode kind,
# one for the game so far, each with the 'known' flag. The attack-commitment head gains two labels from the same cache,
# the share of our army in contact and our metal lost over the next 120 s. Off: exactly as before
HIST_TOK = int(HIST and os.environ.get("BARAI_HIST_TOK", "") == "1")
N_ATT = 4 if HIST_TOK else 2
# BARAI_GROUPS (runtime/armynet/group-model-design.md): the forces are tasks.groups_at's groups, split by movement
# class and merged to its cap, instead of tasks.forces_at's. Off: exactly as before
GROUPS = os.environ.get("BARAI_GROUPS", "") == "1"
# BARAI_BLOCKS: the unit layers attend inside tasks.blocks_at blocks, linked by one layer over the blocks (model.py)
BLOCKS = os.environ.get("BARAI_BLOCKS", "") == "1"
# BARAI_BLOCK_MIN (training, Fable 12-04): each example's block limit drawn from [min, 160], so the weights learn the
# blocked regime on states whose whole-army answer is known; unset, the limit is 160 (play)
BLOCK_MIN = int(os.environ.get("BARAI_BLOCK_MIN", "0") or 0)
# BARAI_OUTCOME (design (g)2): per force, the outcome of the action it took over OUT_S seconds, for the outcome head
OUTCOME = os.environ.get("BARAI_OUTCOME", "") == "1"
# BARAI_GLAYER (design (i)): one layer over the side's forces and the enemy tokens before the force heads, with army
# strength along the front (front.py) as its input; starts as an exact copy of its init
GLAYER = os.environ.get("BARAI_GLAYER", "") == "1"
# BARAI_ATTN (design (j)): a player's "no click" on a force is weighted by the share of the seat's attention it could
# have had, min(1, ATTN_N0 / forces); clicks and AI seats keep weight 1. A loss weight only: no input or layer changes.
# ATTN_N0: the force count up to which the players' click rate per force does not fall (Workhorse 12-05, human seats
# at a fixed minute: 1-3 forces .124, 4-8 .046, 9-16 .022, 17+ .008)
ATTN = os.environ.get("BARAI_ATTN", "") == "1"
ATTN_N0 = float(os.environ.get("BARAI_ATTN_N0", "2") or 2)
# BARAI_ATTN_TABLE (design (j), the direct form when no N0 is flat): a json {"force_edges": [1, 4, 9, 17],
# "minute_edges": [0, 4, 8, 14, 20], "near_r": 1500, "w": [[[near, far] per minute band] per force bucket]}: the no-click
# weight per bucket, fitted so the weighted rate equals the 1-3 force rate of its minute band. A force is near when an
# enemy army token (mobile, armed, not a building; seen or remembered) stands within near_r of its centre
ATTN_TABLE = None
if os.environ.get("BARAI_ATTN_TABLE"):
    import json as _json
    with open(os.environ["BARAI_ATTN_TABLE"], encoding="utf-8") as _f:
        ATTN_TABLE = _json.load(_f)


def attn_weights(force, f_click, ai, minute=None, near=None):
    """(nf,) the act-label weight per force (design (j)): 1 for a click or on an AI seat; else min(1, ATTN_N0 / n)
    with n the seat's forces in this reading (the ones with members), or ATTN_TABLE's weight for the force's bucket
    (minute: of the reading; near: (nf,) bool per force)."""
    f_click = np.asarray(f_click)
    w = np.ones(len(f_click), np.float32)
    if ai:
        return w
    force = np.asarray(force)
    n = len(np.unique(force[force >= 0]))
    quiet = f_click <= 0
    if ATTN_TABLE is None:
        w[quiet] = min(1.0, ATTN_N0 / max(n, 1))
        return w
    fb = max(int(np.searchsorted(ATTN_TABLE["force_edges"], n, "right")) - 1, 0)
    mb = min(max(int(np.searchsorted(ATTN_TABLE["minute_edges"], minute, "right")) - 1, 0),
             len(ATTN_TABLE["minute_edges"]) - 1)
    cell = ATTN_TABLE["w"][fb][min(mb, len(ATTN_TABLE["w"][fb]) - 1)]
    w[quiet] = np.where(np.asarray(near)[quiet], cell[0], cell[1])
    return w


def force_near(force, nf, ux, uz, etok, mapx, mapz, r):
    """(nf,) bool: an enemy army token within r of the force's centre."""
    out = np.zeros(nf, bool)
    if etok is None or not len(etok):
        return out
    a = (etok[:, STAT_F + 3] > 0) & (etok[:, STAT_F + 13] > 0) & (etok[:, STAT_F + 15] <= 0)
    if not a.any():
        return out
    ex, ez = etok[a, STAT_F + 8] * mapx, etok[a, STAT_F + 9] * mapz
    force = np.asarray(force)
    for k in range(nf):
        m = force == k
        if m.any():
            out[k] = (np.hypot(ex - ux[m].mean(), ez - uz[m].mean()) <= r).any()
    return out


# the switches that shape a model's inputs or layers (review 12-04, item 13): saved beside every checkpoint
SWITCH_ENV = ("BARAI_ABSENT", "BARAI_BAL", "BARAI_BLOCKS", "BARAI_DEFCOV", "BARAI_E2", "BARAI_ECO", "BARAI_GLAYER",
              "BARAI_GROUPS", "BARAI_HIST", "BARAI_HIST_TOK", "BARAI_OUTCOME", "BARAI_OUTCOME_DETACH", "BARAI_COMMIT",
              "BARAI_LOSSMEM")


def switches():
    return {k: os.environ.get(k, "") for k in SWITCH_ENV}


REFUSED = {}   # games refused under BARAI_OUTCOME in this process: path -> why
NOT_OWN = {}   # all-AI games read outside an own-games folder in this process
EMPTY_OWN = {}    # own games that did not play (Game.empty_own): path -> (minutes, orders per seat-minute)
OWN_MIN_RATE, OWN_MIN_MIN = 20.0, 2.0
OUT_METAL = 1000.0   # the outcome loss weight: a force's metal over this, at most 1 (review 12-04, item 11)
# BARAI_OUTCOME_DETACH: the outcome head reads the trunk detached (the comparison arm; Fable 12-04: through the trunk)
OUTCOME_DETACH = os.environ.get("BARAI_OUTCOME_DETACH", "") == "1"
OUT_S = 60
_block_rng = np.random.default_rng()


def block_limit():
    return int(_block_rng.integers(BLOCK_MIN, BLOCK + 1)) if 0 < BLOCK_MIN < BLOCK else BLOCK


HIST_GROUPS = []   # HT: per token, its columns in the history block (the 'known' flag last in each)
if HIST_TOK:
    import re as _re
    _names = _history.input_names()
    for _w in _history.WINDOWS:
        HIST_GROUPS.append([i for i, n in enumerate(_names) if _re.fullmatch(r"[a-z_]+@%ds(:chg)?" % _w, n)])
    for _kind in ("attack", "retreat"):
        HIST_GROUPS.append([i for i, n in enumerate(_names) if n.startswith(_kind + "@") or n.startswith(_kind + ".")])
    HIST_GROUPS.append([i for i, n in enumerate(_names) if n.startswith("sofar.")])
    assert sum(len(g_) for g_ in HIST_GROUPS) == len(_names), "HT: the token groups must cover the history block"
    HIST_GROUPS = [g_ + [len(_names)] for g_ in HIST_GROUPS]
ECO_KINDS = None  # def name -> (factory, makes energy), from runtime/armynet/def_kinds.json (eco_replay.py kinds)


def eco_kinds():
    global ECO_KINDS
    if ECO_KINDS is None:
        import json
        p = Path(__file__).resolve().parents[2] / "runtime" / "armynet" / "def_kinds.json"
        ECO_KINDS = {k: tuple(v) for k, v in json.load(open(p)).items()} if p.exists() else {}
    return ECO_KINDS
# (horizon index, measure): own 5/15/60 s, area 3/10 min, side 10 min; map control near the target 3/10 min and the
# side's share 10 min (his 11-18: "one 'pro' can be measured in increasing the map control we have")
# and economy buildings destroyed, theirs minus ours, near the target 3/10 min and the side's 10 min (his 11-19:
# "they are hurting our economy but we are never hurting their economy")
# and the economy damage the order's units went on to do, traced back to every order before it (his 11-19: "trace
# that back ... all the steps that it took to get them there"; replay_dataset.py `eco_traced`, horizon-free)
# The units' own trade is counted as the change the order made (measure 8: after minus before over the same span)
# since 11-19: in absolute terms a retreat out of a losing fight still bled and was marked down ("we kept engaging
# when we probably should have stopped engaging").
# Side-wide 10-min totals (team trade, map-control share, eco_side) are left out since 11-19: they are the same for
# every order of a side at a time and measured who was ahead, not what the order did (the review: 85% of the score's
# variance was explained by side and 30-s window).
HORIZON_PICK = ((0, 8), (1, 8), (2, 8), (3, 1), (4, 1), (3, 4), (4, 4), (3, 5), (4, 5), (4, 7))
WINDOW_S = 30
VALUE_H = (10, 60, 180, 600)  # seconds: the value head's horizons
RATING_PARTS = {"span", "idle", "chain"}  # order rating: span-only credit near the target, idle cost, chain credit
CONTACT_W = float(os.environ.get("BARAI_CONTACT_W", "1"))  # 11-24 A/B: weight of in-contact clicks' place/member labels


def _stay_key(t, w, b):
    """One int64 per (team, window, band) for _stay_baseline's group means: team -2.., window under 2^24, band -3..12."""
    t, w, b = np.asarray(t, np.int64), np.asarray(w, np.int64), np.asarray(b, np.int64)
    assert (t >= -2).all() and (t < 1 << 20).all() and (w >= 0).all() and (w < 1 << 24).all() \
        and (b >= -3).all() and (b < 13).all()
    return ((t + 2) * (1 << 24) + w) * 16 + (b + 3)


def _group_means(keys, xs):
    """Sorted distinct keys and the mean of xs over each, every mean over its values in their original order (what
    np.mean of the list built row by row gives, to the bit)."""
    if not len(keys):
        return np.zeros(0, np.int64), np.zeros(0)
    o = np.argsort(keys, kind="stable")
    ks, xo = keys[o], xs[o]
    cuts = (np.flatnonzero(np.diff(ks)) + 1).tolist()
    starts = [0] + cuts
    return ks[starts], np.array([np.mean(xo[a:b]) for a, b in zip(starts, cuts + [len(ks)])])


def _disk(r):
    r = int(r)
    ys, xs = np.mgrid[-r:r + 1, -r:r + 1]
    m = xs * xs + ys * ys <= r * r + r
    return ys[m], xs[m]


DISKS = [_disk(r) for r in range(0, 9)]


class Game:
    def __init__(self, path, neg_share=0.1, rng=None):
        z = np.load(path)
        self.path = Path(path)
        self.decisions = z["decisions"]
        self.outcome = z["outcome"]
        self.outcome_span = z["outcome_span"] if "outcome_span" in z.files else None
        self.idle_m = z["idle_m"] if "idle_m" in z.files else None
        self.afk_m = z["afk_m"] if "afk_m" in z.files else None
        self.afk_w = z["afk_w"] if "afk_w" in z.files else None
        self.span_s = z["span_s"] if "span_s" in z.files else None
        self.result = z["result"]
        self.desync = int(z["desync_frame"])
        self.stays = z["stays"] if "stays" in z.files else None
        self.dec_odds = z["dec_odds"] if "dec_odds" in z.files else None
        self.dec_hit = z["dec_hit"] if "dec_hit" in z.files else None
        # the group model's outcome label inputs (replay_dataset.py since 12-04); None in older datasets
        self.trade_hits = z["trade_hits"] if "trade_hits" in z.files else None
        self.kills = z["kills"] if "kills" in z.files else None
        if self.kills is not None and self.kills.shape[1] == 5:   # the first 12-04 builds kept only enemy-caused deaths
            self.kills = np.concatenate([self.kills, np.ones((len(self.kills), 1))], 1)
        self.over_frame = int(z["over_frame"]) if "over_frame" in z.files else -1
        self.end_reason = str(z["end_reason"]) if "end_reason" in z.files else None
        self.ai_decisions = z["ai_decisions"] if "ai_decisions" in z.files else None
        self.ai_task_starts = z["ai_task_starts"] if "ai_task_starts" in z.files else None
        self._setup(z["units"], z["defs"], z["map"], z["allies"], z["teams"], z["spots"], z["heights"],
                    names=z["def_names"] if "def_names" in z.files else None)
        self._index_tasks(self.decisions, z["task_starts"] if "task_starts" in z.files else np.zeros((0, 5)))
        self._index_hits(z["hits"] if "hits" in z.files else np.zeros((0, 4)))
        self.rating_parts = RATING_PARTS
        self._index_decisions()
        self._index_sides(z["sides"] if "sides" in z.files else None)
        self.eco_b = None
        self._eco_load()
        self.neg_share = neg_share
        # under BARAI_OUTCOME a game the frozen builder did not make keeps its imitation and kd rows but gives no
        # outcome label (Fable's option (b), 12-04): no label is ever measured from raw hits
        self.no_outcome = None
        if OUTCOME:
            if self.trade_hits is None or self.kills is None or self.kills.shape[1] < 8:
                self.no_outcome = "not built by the frozen builder"
            elif self.end_reason is not None:
                # the builder's end (replay_dataset.end_reason, Fable 12-05): a cap end is labelled up to the
                # recording's end like a game over; a recording that stopped before its game did is not
                if self.end_reason not in ("gameover", "cap"):
                    self.no_outcome = "recording ended before its game (%s)" % self.end_reason
            elif self.over_frame < 0:
                self.no_outcome = "no game-over frame"
        self.examples = self._pick_examples(neg_share, rng or np.random.default_rng(0))

    @classmethod
    def live(cls, units, defs, mapxz, allies, teams, spots, heights, orders=None, task_starts=None, hits=None,
             names=None, absent=None, losses=None):
        """A game being played: no labels, just the view (tools/armynet/serve.py); `orders` are the model's own past
        orders in the decisions layout (task id in column 10) and `task_starts` their tasks, for the task inputs;
        `absent` the folded store's absence marks (absent_of)."""
        g = cls.__new__(cls)
        g.path, g.desync, g.is_live = None, -1, True
        g.no_outcome = "live"   # outcome labels need the game's future
        g.kills = None
        if losses is not None:   # (l): serve's own losses, (frame, ally, x, z, metal)
            lr_ = np.asarray(losses, np.float64).reshape(-1, 5)
            lr_ = np.concatenate([lr_, np.tile([-1.0, 1.0, 1.0, -1.0], (len(lr_), 1))], 1)   # serve filtered
            g._lossr = lr_[np.argsort(lr_[:, 0], kind="stable")]
        g._absent_prior = {key: np.array([v], np.int64) for key, v in (absent or {}).items()}
        g.decisions = np.zeros((0, 11))
        g.dec_by = {}
        g._setup(units, defs, mapxz, allies, teams, spots, heights, names=names)
        g._index_hits(hits if hits is not None else np.zeros((0, 4)))
        g._index_tasks(orders if orders is not None else np.zeros((0, 11)),
                       task_starts if task_starts is not None else np.zeros((0, 5)))
        g.examples = []
        g.eco_r, g.eco_army = {}, {}
        g.eco_b = None   # serve sets this each decision: the bridge's B line (economy_b)
        g.hist_live = None   # serve sets this each decision: history.Live.inputs() (BARAI_HIST)
        g.eco_fac = np.zeros(len(g.d_metal), bool)
        g.eco_en = np.zeros(len(g.d_metal), bool)
        g.eco_min_lab = 0.0
        if ECO:
            g._eco_def_kinds({})
        return g

    def _loss_rows(self):
        """(l) the loss-memory planes' rows, (frame, ally, x, z, metal, team, hit) by frame, in serve's form
        (serve.track_losses; Fable 12-05: training equals serve by construction, no kills rows needed): a finished unit
        of a side that leaves the samples is lost at its last position, at the next state (a building at the next 10-s
        state); one still listed at the recording's end is not. `hit`: hit in the 10 s before, which serve needs for
        its own team's units (the X lines), so a reclaim or a gift of ours is not a loss. A live game passes serve's
        own rows (Game.live losses=)."""
        if not hasattr(self, "_lossr"):
            fin = np.flatnonzero((self.units[:, 9] >= 1.0) & (self.ually >= 0))
            key = self.uid[fin] * 64 + self.ually[fin]
            _, last = np.unique(key[::-1], return_index=True)
            j = fin[len(fin) - 1 - last]
            f0, uf = self.frames[j], np.unique(self.frames)
            bld = self.ucls[j] == 0
            nxt = np.searchsorted(uf, f0, "right")
            lf = np.where(bld, (f0 // 300 + 1) * 300, uf[np.minimum(nxt, len(uf) - 1)])
            keep = np.where(bld, lf <= uf[-1], nxt < len(uf)) if len(uf) else np.zeros(0, bool)
            j, lf = j[keep], lf[keep]
            h = self.hits
            hk = np.sort(h[:, 2].astype(np.int64) * (1 << 32) + h[:, 0].astype(np.int64)) if len(h) else np.zeros(0, np.int64)
            base = self.uid[j] * (1 << 32)
            hit = np.searchsorted(hk, base + lf, "right") > np.searchsorted(hk, base + lf - 300, "right")
            # fell: its health at its last sample under the most it had in the 10 s before (an ally's test: a
            # reclaimed or self-destructed unit mostly leaves at the health it had)
            ok_ = np.lexsort((self.frames[fin], key))
            kf_ = key[ok_] * (1 << 32) + self.frames[fin][ok_]
            hp_ = self.units[fin[ok_], 8].astype(np.float64)   # as serve compares (a drop of exactly .01 ties in float32)
            kj = (self.uid[j] * 64 + self.ually[j]) * (1 << 32)
            lo_ = np.searchsorted(kf_, kj + self.frames[j] - 300, "left")
            hi_ = np.searchsorted(kf_, kj + self.frames[j], "right")
            fell = np.array([hp_[b - 1] < hp_[a:b].max() - 0.01 for a, b in zip(lo_, hi_)], bool)   # health as a share
            r = np.stack([lf, self.ually[j], self.units[j, 4], self.units[j, 5], self.d_metal[self.udef[j]],
                          self.uteam[j], hit, fell, self.uid[j]], 1).astype(np.float64) if len(j) else np.zeros((0, 9))
            self._lossr = r[np.argsort(r[:, 0], kind="stable")]
        return self._lossr

    def _index_hits(self, hits):
        """Hits in frame order (frame, attacker or -1, victim, damage), for the incoming-fire layers."""
        self.hits = hits[np.argsort(hits[:, 0], kind="stable")] if len(hits) else np.zeros((0, 4), np.float32)

    def _fire_layers(self, grid, f, ally):
        """Layers 25-26 (his 11-19: "they might not see enemy artillery that's hitting them or defensive emplacements
        that are hitting them, but they certainly see the shots"): over the last 10 s, the metal value of hits on
        our side's units where they landed (25), and where those shots came from, smeared over 300 elmos -- a shot's
        trail shows its direction, not the shooter's exact spot (26). Positions from the unit samples."""
        if not len(self.hits):
            return
        lo, hi = np.searchsorted(self.hits[:, 0], [f - 300, f], "right")
        h = self.hits[lo:hi]
        if not len(h):
            return
        vx, vz, vv, ax_, az_, av = [], [], [], [], [], []
        for fr, a, v, dmg in h:
            vi = self._pos(int(v), fr)
            if vi is None or self.ally_of.get(vi[2], -9) != ally:
                continue
            d = vi[3]
            val = min(dmg / max(self.d_hp[d], 1.0), 1.0) * self.d_metal[d]
            vx.append(vi[0]); vz.append(vi[1]); vv.append(val)
            if a >= 0:
                ai = self._pos(int(a), fr)
                if ai is not None and self.ally_of.get(ai[2], -9) != ally:
                    sx_, sz_ = ai[0], ai[1]
                    # a shooter this side cannot see (sight or radar) shows only as the direction its shots come
                    # from: placed SHOT_DIR elmos from the hit unit that way, not where it stands
                    if not (ai[4] >> (2 * self.allies.index(ally))) & 3:
                        dx, dz = sx_ - vi[0], sz_ - vi[1]
                        dn = max(float(np.hypot(dx, dz)), 1.0)
                        sx_, sz_ = vi[0] + dx / dn * min(dn, SHOT_DIR), vi[1] + dz / dn * min(dn, SHOT_DIR)
                    ax_.append(sx_); az_.append(sz_); av.append(val)
        if vv:
            self._splat(grid, 25, np.array(vx), np.array(vz), np.array(vv, np.float32))
        if av:
            self._splat_disk(grid, 26, np.array(ax_), np.array(az_), np.array(av, np.float32),
                             np.full(len(av), 300.0))
        grid[25] = np.log1p(grid[25])
        grid[26] = np.log1p(grid[26])

    def _pos(self, uid, frame):
        """(x, z, team, def) of a unit at its sample nearest at or before frame, within 10 s; None if not sampled."""
        if not hasattr(self, "_pos_idx"):
            order = np.lexsort((self.frames, self.uid))
            self._pos_idx = (self.uid[order], self.frames[order], order)
        uids, frs, order = self._pos_idx
        a, b = np.searchsorted(uids, [uid, uid + 1])
        if a == b:
            return None
        k = a + int(np.searchsorted(frs[a:b], frame, "right")) - 1
        if k < a or frame - frs[k] > 300:
            return None
        r = order[k]
        return self.units[r, 4], self.units[r, 5], int(self.uteam[r]), int(self.udef[r]), int(self.units[r, 10])

    def _index_tasks(self, decisions, starts):
        """Per unit, its orders' frames and tasks in time order; per task, where and when it started."""
        self.unit_orders = {}
        if len(decisions) and decisions.shape[1] > 10:
            order = np.argsort(decisions[:, 0], kind="stable")
            u = decisions[order, 3].astype(np.int64)
            rows = order[np.argsort(u, kind="stable")]
            us = decisions[rows, 3].astype(np.int64)
            fr, tk = decisions[rows, 0], decisions[rows, 10].astype(np.int64)
            cuts = (np.flatnonzero(np.diff(us)) + 1).tolist()
            for a, b in zip([0] + cuts, cuts + [len(us)]):
                self.unit_orders[int(us[a])] = (fr[a:b], tk[a:b])
        self.task_start = {int(r[0]): (r[2], r[3], r[4]) for r in starts}

    def _fight_features(self, tok, rows, idx, f, friend, vis, army, metal):
        """Columns 39-41 (his 11-19: "we kept engaging when we probably should have stopped"; players pulled units
        back where the model sent them on, retreat_recall 0.32): what a player sees of a fight turning. 39: this
        unit's health now minus 5 s ago; 40: log enemy army metal in sight within 800 minus log ours (allies too);
        41: log metal of ours (allies too) within 800 at f-10 s that no longer exists at f."""
        u = self.units
        ux, uz = u[rows, 4], u[rows, 5]
        prev = self.rows_near(f - 150) if f >= 150 else np.zeros(0, np.int64)
        hp_then = {int(self.uid[k]): u[k, 8] for k in prev}
        tok[:, 39] = [u[r, 8] - hp_then.get(int(self.uid[r]), u[r, 8]) for r in rows]
        fx, fz, fm = u[idx[vis & army], 4], u[idx[vis & army], 5], metal[vis & army]
        ox, oz, om = u[idx[friend & army], 4], u[idx[friend & army], 5], metal[friend & army]
        # 11-24: a unit with an enemy army unit in sight within 600 is in contact (the Mac's contact split: players
        # re-order such units 20-26 times a minute, the model 8.7); CONTACT_W weighs those clicks' labels
        self._contact = np.zeros(len(rows), bool)
        for j in range(len(rows)):
            d2 = (fx - ux[j]) ** 2 + (fz - uz[j]) ** 2
            self._contact[j] = bool((d2 <= 600 ** 2).any())
            e = fm[d2 <= 800 ** 2].sum()
            o = om[(ox - ux[j]) ** 2 + (oz - uz[j]) ** 2 <= 800 ** 2].sum()
            tok[j, 40] = np.log1p(e) - np.log1p(o)
        if f >= 300:
            then = self.rows_near(f - 300)
            ally = self.ually[idx[friend]][0] if friend.any() else None
            now_ids = set(self.uid[idx].tolist())
            gone = [k for k in then if self.ually[k] == ally and int(self.uid[k]) not in now_ids
                    and self.ucls[k] != 0]
            if gone:
                gx, gz = u[gone, 4], u[gone, 5]
                gm = self.d_metal[self.udef[gone]]
                for j in range(len(rows)):
                    tok[j, 41] = np.log1p(gm[(gx - ux[j]) ** 2 + (gz - uz[j]) ** 2 <= 800 ** 2].sum())

    def _task_features(self, tok, uids, ux, uz, f):
        """Columns 28-35 (his 11-19, tasks): in a task; its size (log); its age; how far it has travelled since it
        formed (x, z, over the map); its members' centre relative to this unit (x, z); time since this unit's last
        order. Only orders before frame f count: those at f are what is being predicted."""
        n = len(uids)
        task = np.full(n, -1, np.int64)
        since = np.full(n, 3.0, np.float32)
        for j, uid in enumerate(uids):
            fr = self.unit_orders.get(int(uid))
            if fr is None:
                continue
            k = int(np.searchsorted(fr[0], f, "left")) - 1
            if k >= 0 and f - fr[0][k] <= QUIET * 30:
                task[j] = fr[1][k]
                since[j] = min((f - fr[0][k]) / 30.0 / 60.0, 3.0)
        tok[:, 35] = since
        for t in set(task.tolist()) - {-1}:
            m = task == t
            cx, cz = float(ux[m].mean()), float(uz[m].mean())
            st = self.task_start.get(t)
            tok[m, 28] = 1
            tok[m, 29] = np.log1p(m.sum())
            if st is not None:
                tok[m, 30] = min((f - st[0]) / 30.0 / 120.0, 3.0)
                tok[m, 31] = (cx - st[1]) / max(self.mapx, 1)
                tok[m, 32] = (cz - st[2]) / max(self.mapz, 1)
            tok[m, 33] = (cx - ux[m]) / 2000
            tok[m, 34] = (cz - uz[m]) / 2000
        return task

    def worthless_groups(self):
        """Per decision: 1 when its order put its units somewhere worthless (his 11-20 watch game: 7 units sent to an
        empty expansion stood 2.6 min, guarding nothing, seeing nothing, while the enemy built there unseen):
        30-90 s after the order the group is alive, has moved under 150 (standing), had no new order, our side has no
        building within 1,000 of it, it sees no enemy within 1,500, and its own trade is 0 at 60 s and 3 min."""
        d = self.decisions
        out = np.zeros(len(d), np.int8)
        if not len(d):
            return out
        by_uid = {}
        for i in np.argsort(d[:, 0], kind="stable"):
            by_uid.setdefault(int(d[i, 3]), []).append(float(d[i, 0]))
        last = int(self.frames.max())
        groups = {}
        for i, r in enumerate(d):
            groups.setdefault(int(r[7]), []).append(i)
        static_idx = {}
        for gid, ii in groups.items():
            r = d[ii[0]]
            f0, team = float(r[0]), int(r[2])
            if r[4] not in (1, 2) or f0 + 90 * 30 > last or (self.desync >= 0 and f0 + 90 * 30 > self.desync):
                continue
            if np.isnan(self.outcome[ii, 2, 0]).any() or np.abs(self.outcome[ii, 2, 0]).max() >= 1 \
                    or np.isnan(self.outcome[ii, 3, 0]).any() or np.abs(self.outcome[ii, 3, 0]).max() >= 1:
                continue
            members = [int(d[i, 3]) for i in ii]
            if any(any(f0 < x <= f0 + 90 * 30 for x in by_uid.get(u, ())) for u in members):
                continue
            ally = self.ally_of.get(team)
            k = self.allies.index(ally)
            cs, ok = [], True
            for s in (30, 60, 90):
                ps = [self._pos(u, f0 + s * 30) for u in members]
                if any(p is None for p in ps):
                    ok = False
                    break
                cs.append((np.mean([p[0] for p in ps]), np.mean([p[1] for p in ps])))
            if not ok or np.hypot(cs[2][0] - cs[0][0], cs[2][1] - cs[0][1]) >= 150:
                continue
            cx, cz = cs[1]
            sf = int(f0 + 60 * 30) // 300 * 300
            if sf not in static_idx:
                a_, b_ = np.searchsorted(self.frames, [sf, sf + 1])
                ix = np.arange(a_, b_)
                static_idx[sf] = ix[self.ucls[ix] == 0]
            ix = static_idx[sf]
            own = ix[self.ually[ix] == ally]
            if len(own) and (np.hypot(self.units[own, 4] - cx, self.units[own, 5] - cz) < 1000).any():
                continue
            seen = False
            for s in (30, 60, 90):
                f = int(f0 + s * 30) // 10 * 10
                a_, b_ = np.searchsorted(self.frames, [f, f + 1])
                ix = np.arange(a_, b_)
                foe = ix[(self.ually[ix] != ally) & (self.ually[ix] >= 0)]
                vis = ((self.units[foe, 10].astype(np.int64) >> (2 * k)) & 3) > 0
                foe = foe[vis]
                if len(foe) and (np.hypot(self.units[foe, 4] - cs[s // 30 - 1][0],
                                          self.units[foe, 5] - cs[s // 30 - 1][1]) < 1500).any():
                    seen = True
                    break
            if not seen:
                out[ii] = 1
        return out

    def _last_pos(self, uid, frame):
        """(x, z, team, def, sight, sample frame) of a unit's last sample at or before frame, however old; None if
        never sampled by then."""
        if not hasattr(self, "_pos_idx"):
            order = np.lexsort((self.frames, self.uid))
            self._pos_idx = (self.uid[order], self.frames[order], order)
        uids, frs, order = self._pos_idx
        a, b = np.searchsorted(uids, [uid, uid + 1])
        if a == b:
            return None
        k = a + int(np.searchsorted(frs[a:b], frame, "right")) - 1
        if k < a:
            return None
        r = order[k]
        return (self.units[r, 4], self.units[r, 5], int(self.uteam[r]), int(self.udef[r]), int(self.units[r, 10]),
                int(frs[k]))

    def _last_rows(self, uq, fq):
        """_last_pos for many (uid, frame) at once: the unit row of each one's last sample at or before its frame, -1
        if none. One search over (uid, frame) keys finds the same sample _last_pos's two searches do."""
        if not hasattr(self, "_pos_idx"):
            order = np.lexsort((self.frames, self.uid))
            self._pos_idx = (self.uid[order], self.frames[order], order)
        uids, frs, order = self._pos_idx
        out = np.full(len(uq), -1, np.int64)
        if not len(uids) or not len(uq):
            return out
        if not hasattr(self, "_pos_key"):
            f0 = int(frs.min())
            span = int(frs.max()) - f0 + 3
            self._pos_key = ((uids - int(uids.min())) * span + (frs - f0 + 1), int(uids.min()), f0, span)
        key, u0, f0, span = self._pos_key
        q = (uq - u0) * span + np.clip(fq - f0 + 1, 0, span - 1)
        k = np.searchsorted(key, q, "right") - 1
        hit = (k >= 0) & (uids[np.maximum(k, 0)] == uq)
        out[hit] = order[k[hit]]
        return out

    def _cell_off(self, x, z):
        gx, gz = x / max(self.mapx, 1) * G, z / max(self.mapz, 1) * G
        cx, cz = int(np.clip(gx, 0, G - 1)), int(np.clip(gz, 0, G - 1))
        return cz * G + cx, (float(np.clip(gx - cx, 0, 1)), float(np.clip(gz - cz, 0, 1)))

    def _wake_idle(self, out, force, uids, f):
        """Our own games only (his 11-20, "we shouldn't see this as valued behavior"): a force not clicked this step
        whose units' latest order put them somewhere idle (its group carries idle cost) and is 30 s or more into that
        order's span is labelled as clicked -- standing there was the mistake -- for the click head alone (f_cell -1:
        no place, kind or shape is taught). Players are left as they played."""
        if getattr(self, "idle_m", None) is None or getattr(self, "span_s", None) is None or "own-games" not in \
                str(self.path).replace("\\", "/"):
            return
        if not hasattr(self, "_dec_uid"):
            d = self.decisions
            order = np.lexsort((d[:, 0], d[:, 3]))
            self._dec_uid = (d[order, 3].astype(np.int64), d[order, 0], order)
        du, df, di = self._dec_uid
        jobs = {}
        for fi in np.where((out["f_click"] == 0) & out["f_mask"])[0]:
            idle = []
            for j in np.where(force == fi)[0]:
                a, b = np.searchsorted(du, [int(uids[j]), int(uids[j]) + 1])
                k = a + int(np.searchsorted(df[a:b], f, "left")) - 1
                if k < a:
                    idle.append(False)
                    continue
                i = di[k]
                into = (f - df[k]) / 30.0
                # his 11-22: standing while a fight is on within 1,500 wakes from 10 s into that stand, inside it only
                # (replay_dataset afk_w: its first and last frame on the 10-s grid)
                aw = getattr(self, "afk_w", None)
                afk = aw is not None and aw[i, 0] >= 0 and aw[i, 0] + 300 <= f <= aw[i, 1]
                idle.append(bool((self.idle_m[i] > 0 and 30.0 <= into or afk) and into <= max(self.span_s[i], 0)))
            if idle and np.mean(idle) > 0.5:
                out["f_click"][fi] = 1
                out["f_w"][fi] = 1.0
                if os.environ.get("BARAI_WAKE_PLACE") == "jobs":
                    t = self._job_target(f, [int(uids[j]) for j in np.where(force == fi)[0]])
                    if t is not None:
                        jobs[fi] = t
                elif os.environ.get("BARAI_WAKE_PLACE") == "1":
                    mem = np.where(force == fi)[0]
                    ps = [self._pos(int(uids[j]), f) for j in mem]
                    ps = [p for p in ps if p is not None]
                    if ps:
                        t = self._needed_at(f, float(np.mean([p[0] for p in ps])), float(np.mean([p[1] for p in ps])),
                                            self.ally_of.get(ps[0][2], -9))
                        if t is not None:
                            out["f_kind"][fi] = 2
                            out["f_cell"][fi], out["f_off"][fi] = self._cell_off(t[0], t[1])
        for fi, t in jobs.items():
            if t["block"] is not None and (t["hit"] is None or t["b"] >= t["h"]):
                (x, z), job = t["block"], "block"
            elif t["hit"] is not None:
                (x, z), job = t["hit"], "hit"
            else:
                continue
            out["f_kind"][fi] = 2
            out["f_cell"][fi], out["f_off"][fi] = self._cell_off(x, z)
            self.job_log.append((f, job, t["b"], t["h"], t["g"], t["r"], float(np.hypot(x - t["base"][0], z - t["base"][1]))))

    def _job_target(self, f, members):
        """The place for a parked force (BARAI_WAKE_PLACE=jobs, own games; his 11-21: the army's two jobs are to block
        their army from our base and to hurt their base, economy first). Both are priced in metal and the bigger
        wins:
        - block: the enemy ground army this side sees or remembered in the last 20 s, moving toward our buildings'
          centre, worth min(its metal, ours). The place is the first point on its line to our base that we reach no
          later than it does, else the base itself.
        - hit: the enemy's economy as it truly stands, outside their static ground guns' reach, by 1,000-elmo square,
          worth its metal; the square with the most metal per second of our travel.
        A label (the economy's truth is used, never an input). Returns {block, hit: (x, z) or None, b: block metal,
        h: hit metal, g: the force's metal, r: the raid's metal} or None."""
        if not hasattr(self, "job_log"):
            self.job_log = []
        ally0 = None
        idx = self.rows_at(f)
        u = self.units
        uid = self.uid[idx]
        mine = np.isin(uid, members)
        if not mine.any():
            return None
        al, cls, d = self.ually[idx], self.ucls[idx], self.udef[idx]
        ally0 = int(al[mine][0])
        k = self.allies.index(ally0)
        ux, uz = u[idx, 4], u[idx, 5]
        gx, gz = float(ux[mine].mean()), float(uz[mine].mean())
        g_metal = float(self.d_metal[d[mine]].sum())
        g_speed = max(float(self.d_speed[d[mine]].min()), 1.0)
        built = u[idx, 9] >= 1.0
        ob = (al == ally0) & (cls == 0) & built
        if not ob.any():
            return None
        w = self.d_metal[d[ob]] + 1.0
        bx, bz = float((ux[ob] * w).sum() / w.sum()), float((uz[ob] * w).sum() / w.sum())

        block = None
        mx, mz, md, mage, mstatic, mvx, mvz = self._memory(k, f, ally0)
        inc = ~mstatic & (self.d_cls[md] == 3) & (mage <= 20) & ((mvx * (bx - mx) + mvz * (bz - mz)) > 0)
        b_metal = 0.0
        if inc.any():
            wm = self.d_metal[md[inc]]
            b_metal = min(float(wm.sum()), g_metal)
            cx, cz = float((mx[inc] * wm).sum() / wm.sum()), float((mz[inc] * wm).sum() / wm.sum())
            v = max(float((np.hypot(mvx[inc], mvz[inc]) * wm).sum() / wm.sum()), 1.0)
            span = float(np.hypot(bx - cx, bz - cz))
            block = (bx, bz)
            for s in np.linspace(0.1, 1.0, 10):
                px, pz = cx + s * (bx - cx), cz + s * (bz - cz)
                if np.hypot(px - gx, pz - gz) / g_speed <= s * span / v:
                    block = (px, pz)
                    break

        foe = (al != ally0) & (al >= 0) & built & (cls == 0)
        eco = foe & self.d_eco[d]
        h_metal, hit = 0.0, None
        if eco.any():
            ex, ez, em = ux[eco], uz[eco], self.d_metal[d[eco]]
            gun = foe & (self.d_g[d] > 0)
            if gun.any():
                dd = np.hypot(ex[:, None] - ux[gun][None, :], ez[:, None] - uz[gun][None, :])
                free = ~(dd <= self.d_range[d[gun]][None, :]).any(1)
                ex, ez, em = ex[free], ez[free], em[free]
            sq = {}
            for x_, z_, m_ in zip(ex, ez, em):
                s = sq.setdefault((int(x_ // 1000), int(z_ // 1000)), [0.0, 0.0, 0.0])
                s[0] += m_
                s[1] += m_ * x_
                s[2] += m_ * z_
            best = -1.0
            for s in sq.values():
                cx, cz = s[1] / s[0], s[2] / s[0]
                rate = s[0] / (np.hypot(cx - gx, cz - gz) / g_speed + STEP / 30.0)
                if rate > best:
                    best, hit, h_metal = rate, (cx, cz), s[0]
        if block is None and hit is None:
            return None
        r_metal = float(self.d_metal[md[inc]].sum()) if inc.any() else 0.0
        return {"block": block, "hit": hit, "b": b_metal, "h": h_metal, "g": g_metal, "r": r_metal, "base": (bx, bz)}

    def _needed_at(self, f, x, z, ally, horizon_s=60, reach=4000.0, least=200.0):
        """A place teacher for a parked force (BARAI_WAKE_PLACE=1, own games): where our side was in the fight over the
        next horizon -- the metal value of hits our units or buildings took plus hits they dealt, at the victim's spot,
        within reach of the force -- the heaviest 1,000-elmo square's weighted centre, or None under `least` metal.
        A label from the game's future (never an input), the way f_goal is."""
        h = self.hits
        if not len(h):
            return None
        a, b = np.searchsorted(h[:, 0], [f, f + horizon_s * 30])
        acc = {}
        for fr, att, vic, dmg in h[a:b]:
            pv = self._pos(int(vic), int(fr))
            if pv is None:
                continue
            va = self.ally_of.get(pv[2], -9)
            pa = self._pos(int(att), int(fr)) if att >= 0 else None
            aa = self.ally_of.get(pa[2], -9) if pa is not None else -9
            if va != ally and aa != ally:
                continue
            if np.hypot(pv[0] - x, pv[1] - z) > reach:
                continue
            k = (int(pv[0] // 1000), int(pv[1] // 1000))
            s = acc.setdefault(k, [0.0, 0.0, 0.0])
            s[0] += dmg
            s[1] += dmg * pv[0]
            s[2] += dmg * pv[1]
        if not acc:
            return None
        s = max(acc.values(), key=lambda v: v[0])
        if s[0] < least:
            return None
        return s[1] / s[0], s[2] / s[0]

    def _force_labels(self, task, ux, uz, uids, pos, decided, grid, f, defs=None):
        """Per force (tasks.forces_at; his 11-20: the order is the click, not the unit -- 90% of players' unit orders
        are clicks of 3+ units): clicked this step; the click's kind, place, rating weight; point or line, and the
        line's length (log1p / 7) and angle to the enemy direction there (cos 2a, sin 2a: a line has no head); and
        where the force's units were 60 s later (a hindsight goal, our own side's future only)."""
        if GROUPS:
            force, gj, _ = groups_at(task, ux, uz, self.group_classes()[defs], uids)
            joint = gj[force]
        else:
            force = forces_at(task, ux, uz)
            joint = force
        nf = int(force.max()) + 1 if len(force) else 0
        own_g = "own-games" in str(getattr(self, "path", "")).replace("\\", "/")
        own_k = float(os.environ.get("BARAI_OWN_RATE_K", "0")) if own_g else 0.0
        own_flat = own_g and os.environ.get("BARAI_OWN_WINNER") == "1"   # the winner's clicks, unweighted
        out = {"force": force, "f_click": np.zeros(nf, np.float32), "f_kind": np.full(nf, -1, np.int64),
               "f_cell": np.full(nf, -1, np.int64), "f_off": np.zeros((nf, 2), np.float32),
               "f_spread": np.zeros(nf, np.float32), "f_shape": np.zeros((nf, 3), np.float32),
               "f_w": np.zeros(nf, np.float32), "f_neg": np.zeros(nf, np.float32), "f_raw": np.zeros(nf, np.float32), "f_contact": np.zeros(nf, np.float32), "f_goal": np.full(nf, -1, np.int64), "f_mask": np.ones(nf, bool),
               "f_alive": np.full(nf, -1.0, np.float32),
               # per unit: in a clicked force, 1 if the click ordered it, 0 if the click left it; -1 no label
               "f_member": np.full(len(force), -1.0, np.float32)}
        clicks = {}
        for i in decided:
            j = pos.get(int(self.decisions[i, 3]))
            if j is not None:
                clicks.setdefault(int(self.decisions[i, 7]), []).append((i, j))
        ax = None
        best_n = np.zeros(nf, np.int64)
        click_xz = {}
        for cl in clicks.values():
            held = np.bincount(force[[j for _, j in cl]], minlength=nf)
            fi = int(held.argmax())
            # forces holding part of a click they did not win were clicked too: no label either way (11-20 review)
            for other in np.where(held > 0)[0]:
                if other != fi:
                    out["f_mask"][other] = False
            if len(cl) <= best_n[fi]:
                continue
            best_n[fi] = len(cl)
            took = {j for _, j in cl}
            for j in np.where(force == fi)[0]:
                out["f_member"][j] = 1.0 if int(j) in took else 0.0
            ii = np.array([i for i, _ in cl])
            T = self.decisions[ii][:, 5:7].astype(np.float64)
            c = T.mean(0)
            click_xz[fi] = (float(c[0]), float(c[1]))
            out["f_click"][fi] = 1
            out["f_kind"][fi] = int(np.bincount(self.decisions[ii, 4].astype(np.int64)).argmax())
            out["f_cell"][fi], out["f_off"][fi] = self._cell_off(c[0], c[1])
            if own_flat:
                out["f_w"][fi] = 1.0
                out["f_neg"][fi] = 0.0
            elif own_k > 0.0:
                # own games, BARAI_OWN_RATE_K (11-26, two self-play rounds tied): the raw rating weighs the copy both
                # ways, and an order clearly worse than the side's others (raw under -0.5) is also pushed down
                out["f_w"][fi] = float(np.mean(np.exp(own_k * np.clip(self.dec_raw[ii], -2, 2))))
                out["f_neg"][fi] = float(np.mean(self.dec_raw[ii] < -0.5))
            else:
                out["f_w"][fi] = float(np.mean(np.exp(0.5 * np.clip(self.dec_score[ii], -2, 2))))
                out["f_neg"][fi] = float(np.mean(self.dec_neg[ii]))
            out["f_raw"][fi] = float(np.mean(self.dec_raw[ii]))
            dv = T - c
            if len(ii) >= 2 and float(np.sqrt((dv ** 2).sum(1).max())) >= 24:
                _, v = np.linalg.eigh(dv.T @ dv)
                a = v[:, -1]
                proj = dv @ a
                if ax is None:
                    ax = base_axis(grid, self.mapx / G, self.mapz / G, self.mapx, self.mapz)
                h = 64.0
                ex_ = float(ax(c[0] + h, c[1])) - float(ax(c[0] - h, c[1]))
                ez_ = float(ax(c[0], c[1] + h)) - float(ax(c[0], c[1] - h))
                ang = math.atan2(a[1], a[0]) - math.atan2(ez_, ex_)
                out["f_spread"][fi] = 1
                out["f_shape"][fi] = (math.log1p(float(proj.max() - proj.min())) / 7, math.cos(2 * ang),
                                      math.sin(2 * ang))
        contact = getattr(self, "_contact", None)
        if contact is not None and len(contact) == len(force):
            for fi in range(nf):
                if contact[force == fi].any():
                    out["f_contact"][fi] = 1.0
                    if out["f_click"][fi] > 0:
                        out["f_w"][fi] *= CONTACT_W
        self._wake_idle(out, force, uids, f)
        for fi in range(0 if getattr(self, "is_live", False) else nf):
            # the dead count where they fell (11-20 review: survivors only taught "attacks end where the cowards
            # stood"); and the share of the force's metal still alive then
            xs, zs, alive, total = [], [], 0.0, 0.0
            for j in np.where(force == fi)[0]:
                q = self._last_pos(int(uids[j]), f + 1800)
                if q is None:
                    continue
                xs.append(q[0])
                zs.append(q[1])
                m = float(self.d_metal[q[3]])
                total += m
                alive += m if q[5] >= f + 1800 - 300 else 0.0
            if xs:
                out["f_goal"][fi] = self._cell_off(float(np.mean(xs)), float(np.mean(zs)))[0]
                out["f_alive"][fi] = alive / max(total, 1e-6)
        out["joint"] = np.asarray(joint, np.int64)
        if OUTCOME:
            out.update(self._outcome_labels(force, nf, out, click_xz, task, uids, defs, f, ux, uz))
        return out

    def _outcome_labels(self, force, nf, fl, click_xz, task, uids, defs, f, ux, uz):
        """The outcome head's labels (runtime/armynet/group-model-design.md (g)2, review 12-04), per force: the action
        it took (0 clicked to o_cell, 1 kept its standing order, 2 no order) and what followed over OUT_S: [trade,
        territory, extractors]. Trade is group_trade's dealt minus taken over the force's own metal. Territory and
        extractors are measured around the click's target for a clicked force (its largest click, the one o_cell
        holds), around the force's own centre for keep and none (the builder's 'near' and 'eco_near'; extractors over
        the force's metal). All three NaN where the trade is unknown. o_w: the force's metal over OUT_METAL, at most
        1 (the loss weight); o_contact: the force dealt or took fire in the window."""
        # a synthetic click (_wake_idle: own games, a parked force) has no target; what the force did was keep or nothing
        kind = np.array([0 if fl["f_click"][fi] > 0 and fi in click_xz else 2 for fi in range(nf)], np.int64)
        val = np.full((nf, 3), np.nan, np.float32)
        w = np.zeros(nf, np.float32)
        contact = np.zeros(nf, np.float32)
        metal = self.d_metal[defs] if defs is not None else np.ones(len(force), np.float32)
        ally = self.ally_of.get(int(self.uteam[self._last_rows(np.asarray(uids[:1], np.int64),
                                                               np.array([f], np.int64))[0]]), None) if len(uids) else None
        for fi in range(nf):
            m = force == fi
            gm = max(float(metal[m].sum()), 1.0)
            w[fi] = min(gm / OUT_METAL, 1.0)
            if kind[fi] == 2 and (np.asarray(task)[m] >= 0).any():
                kind[fi] = 1
            if self.no_outcome:
                continue
            r = self.group_trade(np.asarray(uids)[m], f, OUT_S)
            if r is None or ally is None:
                continue
            val[fi, 0] = np.clip((r[0] - r[1]) / gm, -3, 3)
            contact[fi] = float(r[0] + r[1] > 0)
            x, z = click_xz[fi] if kind[fi] == 0 else (float(ux[m].mean()), float(uz[m].mean()))
            terr, eco = self.place_outcome(ally, f, x, z, OUT_S)
            val[fi, 1] = terr
            val[fi, 2] = np.clip(eco / gm, -3, 3)
        return {"o_kind": kind, "o_cell": fl["f_cell"].copy(), "o_val": val, "o_w": w, "o_contact": contact}

    def place_outcome(self, ally, f, x, z, h_s):
        """Around (x, z) over (f, f + h_s]: the change in the side's territory near it (the builder's 'near': owned
        cells within NEAR, ours minus theirs, over the cells there) and the economy the enemy lost near it minus ours
        (the builder's 'eco_near': deaths caused by the enemy within AREA, at their kill value). Labels only."""
        import replay_dataset as rd
        if not hasattr(self, "_ctl"):
            self._ctl = self._control_series()
            k = self.kills[self.kills[:, 5] > 0] if self.kills is not None and len(self.kills) else np.zeros((0, 6))
            k = k[np.argsort(k[:, 0], kind="stable")]
            if k.shape[1] >= 8:   # the builder's death position (kills x, z; 12-04 evening)
                xz = k[:, 6:8]
            else:                 # earlier builds: the unit's last sample, and deaths never sampled are left out
                pos = [self._last_pos(int(u), int(fr)) for fr, u in zip(k[:, 0], k[:, 1])]
                ok = np.array([q is not None for q in pos], bool)
                k = k[ok]
                xz = np.array([(q[0], q[1]) for q in pos if q is not None]).reshape(-1, 2)
            eco = np.array([self.d_cls[int(d)] == 0 and bool(rd.ECO.search(self.d_names.get(int(d), "")))
                            for d in k[:, 2]], bool)
            self._dth = (k[:, 0], k[:, 4], np.array([self.ally_of.get(int(t), -9) for t in k[:, 3]]),
                         xz[:, 0], xz[:, 1], eco)
        end = f + h_s * 30
        cf, owned = self._ctl
        cx = (np.arange(rd.CONTROL_G) + 0.5) * (self.mapx / rd.CONTROL_G)
        cz = (np.arange(rd.CONTROL_G) + 0.5) * (self.mapz / rd.CONTROL_G)
        near = ((cx[None, :] - x) ** 2 + (cz[:, None] - z) ** 2) <= rd.NEAR * rd.NEAR
        n = max(int(near.sum()), 1)

        def ctl(fr):
            if not len(cf) or ally not in owned:
                return 0.0
            k = int(np.searchsorted(cf, fr, "right")) - 1
            if k < 0:
                return 0.0
            ours = owned[ally][k]
            theirs = np.zeros_like(ours)
            for b_, m_ in owned.items():
                if b_ != ally:
                    theirs |= m_[k]
            return float((ours & near).sum() - (theirs & near).sum()) / n
        df, dv, da, dx, dz, de = self._dth
        lo, hi = np.searchsorted(df, [f, end], "right")
        sl = slice(lo, hi)
        nm = (dx[sl] - x) ** 2 + (dz[sl] - z) ** 2 <= rd.AREA * rd.AREA
        mine = da[sl] == ally
        ec = de[sl]
        eco = float(dv[sl][nm & ec & ~mine].sum() - dv[sl][nm & ec & mine].sum())
        return ctl(end) - ctl(f), eco

    def _control_series(self):
        """replay_dataset.control_series from the game's own rows (rows_at per sample instead of a scan per sample)."""
        import replay_dataset as rd
        holds = np.zeros(len(self.d_cls), bool)
        for d, v in self.defs.items():
            c = rd.CLASSES[int(v[0])] if int(v[0]) < len(rd.CLASSES) else "other"
            holds[d] = c == "static" or (c in ("army", "com") and v[5] > 0)
        out_f, out = [], {a: [] for a in self.allies}
        fr_all = np.unique(self.frames[self.frames % rd.CONTROL_STEP == 0])
        for fr in fr_all:
            a_, b_ = np.searchsorted(self.frames, [fr, fr + 1])
            rows = self.units[a_:b_]
            d = np.clip(rows[:, 2].astype(np.int64), 0, len(holds) - 1)
            ok = holds[d] & (rows[:, 9] >= 1.0)
            rows, d = rows[ok], d[ok]
            cx = np.clip((rows[:, 4] / self.mapx * rd.CONTROL_G).astype(np.int64), 0, rd.CONTROL_G - 1)
            cz = np.clip((rows[:, 5] / self.mapz * rd.CONTROL_G).astype(np.int64), 0, rd.CONTROL_G - 1)
            al = np.array([self.ally_of.get(int(t), -9) for t in rows[:, 3]])
            w = {}
            for a in self.allies:
                g = np.zeros((rd.CONTROL_G, rd.CONTROL_G), np.float32)
                m = al == a
                np.add.at(g, (cz[m], cx[m]), self.d_metal[d[m]].astype(np.float32))
                w[a] = g
            for a in self.allies:
                others = np.max([w[b] for b in self.allies if b != a], axis=0) if len(self.allies) > 1 else 0
                out[a].append((w[a] > others) & (w[a] > 0))
            out_f.append(int(fr))
        return np.array(out_f), {a: np.array(v) for a, v in out.items()}

    def _setup(self, units, defs, mapxz, allies, teams, spots, heights, names=None):
        self.units = units
        self.defs = {int(r[0]): r[1:] for r in defs}
        # names: one per defs row, in the same order (replay_dataset.py def_names; serve.py from the D lines)
        self.d_names = {int(r[0]): str(names[i]) for i, r in enumerate(defs)} if names is not None and len(names) == len(defs) else {}
        self.mapx, self.mapz = [float(v) for v in mapxz]
        self.allies = [int(a) for a in allies]
        self.ally_of = {int(t[0]): int(t[1]) for t in teams}
        self.is_ai = {int(t[0]): bool(t[2]) for t in teams}
        self.skill = {int(t[0]): float(t[3]) for t in teams}
        self.spots = spots
        # the unit-type tables and the height grid depend only on the game's static data; a live game passes the same
        # objects every decision, so they are built once (read only after this)
        key = (id(defs), id(heights), id(names), tuple(float(v) for v in mapxz))
        hit = _SETUP_CACHE.get(key)
        if hit is not None and hit[0] is defs and hit[1] is heights and hit[2] is names:
            self.__dict__.update(hit[3])
            nd = len(self.d_cls)
        else:
            self.height = self._grid_heights(heights)
            nd = max(self.defs) + 1
            self.d_cls = np.zeros(nd, np.int64)
            self.d_metal, self.d_hp, self.d_speed, self.d_range, self.d_g, self.d_a, self.d_sight, self.d_radar = (
                np.zeros(nd, np.float32) for _ in range(8))
            self.d_eco = np.zeros(nd, bool)
            self.d_move = np.zeros((nd, 5), np.float32)
            self.d_income = np.zeros(nd, np.float32)
            for d, v in self.defs.items():
                self.d_cls[d] = int(v[0])
                self.d_metal[d], self.d_hp[d], self.d_speed[d], self.d_range[d] = v[1], v[2], v[3], v[4]
                self.d_g[d], self.d_a[d], self.d_sight[d], self.d_radar[d] = v[5], v[6], v[7], v[8]
                self.d_eco[d] = v[10] > 0 if len(v) > 10 else False
                if len(v) >= 16:
                    self.d_move[d] = v[11:16]
                if len(v) >= 17:
                    self.d_income[d] = v[16]
            st = unit_stats()
            self.d_stat = np.zeros((nd, STAT_F), np.float32)
            if st and self.d_names:
                for d, n in self.d_names.items():
                    if 0 <= d < nd:
                        self.d_stat[d] = st.vector(n)
            if len(_SETUP_CACHE) >= 32:   # one entry per seat a process serves (serve_multi.py), not one per process
                _SETUP_CACHE.clear()
            _SETUP_CACHE[key] = (defs, heights, names, {k: getattr(self, k) for k in _SETUP_STATIC})
        u = self._fill_steps(self.units)
        order = np.argsort(u[:, 0], kind="stable")
        self.units = u = u[order]
        self.frames = u[:, 0].astype(np.int64)
        self.uid = u[:, 1].astype(np.int64)
        self.udef = np.clip(u[:, 2].astype(np.int64), 0, nd - 1)
        self.uteam = u[:, 3].astype(np.int64)
        lut = np.full(max(max(self.ally_of, default=0), int(self.uteam.max()) if len(self.uteam) else 0) + 1, -9,
                      np.int64)
        for t_, a_ in self.ally_of.items():
            if t_ >= 0:
                lut[t_] = a_
        self.ually = np.where(self.uteam >= 0, lut[np.clip(self.uteam, 0, len(lut) - 1)], -9)
        self.ucls = self.d_cls[self.udef]

    def _fill_steps(self, u):
        """Recordings made before 11-19 sample mobile units once a second; decisions come every STEP frames. Fill the
        steps between with each mobile unit moved along its recorded velocity (the past only: no look at the next
        sample, which the order being predicted shaped). Recordings at STEP and live play pass through unchanged."""
        if not len(u):
            return u
        cls = self.d_cls[np.clip(u[:, 2].astype(np.int64), 0, len(self.d_cls) - 1)]
        mob = cls != 0
        if not mob.any() or np.any(u[mob, 0] % 30 != 0):
            return u
        extra = []
        for k in range(STEP, 30, STEP):
            r = u[mob].copy()
            r[:, 0] += k
            r[:, 4] += r[:, 6] * k / 30.0
            r[:, 5] += r[:, 7] * k / 30.0
            extra.append(r)
        return np.concatenate([u] + extra)

    def _grid_heights(self, h):
        """Mean height per cell (scaled per map), the share under water, and the steepest step inside the cell
        (from the 64-elmo samples), so a cliff or ramp narrower than a cell still shows."""
        if h.size == 0:
            return np.zeros((3, G, G), np.float32)
        h = h.astype(np.float32)
        gy = np.abs(np.diff(h, axis=0, append=h[-1:]))
        gx = np.abs(np.diff(h, axis=1, append=h[:, -1:]))
        steep = np.maximum(gx, gy) / 64.0
        ry = np.minimum((np.arange(h.shape[0]) * G) // h.shape[0], G - 1)
        rx = np.minimum((np.arange(h.shape[1]) * G) // h.shape[1], G - 1)
        cell = (ry[:, None] * G + rx[None, :]).ravel()
        cnt = np.maximum(np.bincount(cell, minlength=G * G), 1)
        mean = np.bincount(cell, h.ravel(), G * G) / cnt
        water = np.bincount(cell, (h < 0).ravel().astype(np.float32), G * G) / cnt
        mx = np.zeros(G * G, np.float32)
        np.maximum.at(mx, cell, steep.ravel())
        mean = mean.reshape(G, G)
        return np.stack([(mean - mean.mean()) / (mean.std() + 1.0), water.reshape(G, G),
                         np.minimum(mx.reshape(G, G), 3.0)]).astype(np.float32)

    def _index_decisions(self):
        """_index_decisions_fresh, read from a sidecar beside the npz when one matches the game, the rating settings
        and the defs' metal (BARAI_ABSENT_CACHE=0 skips it, like the absence sidecar)."""
        if (not len(self.decisions) or os.environ.get("BARAI_ABSENT_CACHE", "1") == "0"
                or getattr(self, "path", None) is None):
            return self._index_decisions_fresh()
        import zlib
        st = self.path.stat()
        cfg = repr((HORIZON_PICK, WINDOW_S, STEP, sorted(self.rating_parts))).encode()
        tag = np.array([st.st_size, st.st_mtime_ns, zlib.crc32(cfg), zlib.crc32(np.ascontiguousarray(self.d_metal).tobytes())],
                       np.int64)
        side = self.path.with_suffix(".dec1.cache")
        if side.exists():
            try:
                with np.load(side) as c:
                    if np.array_equal(c["tag"], tag):
                        self.dec_cols, self.dec_neg, self.dec_raw = c["cols"], c["neg"], c["raw"]
                        self.dec_score = c["score"]
                        o, starts, keys = c["o"].tolist(), c["starts"].tolist(), c["keys"]
                        ends = starts[1:] + [len(o)]
                        self.dec_by = {(int(k[0]), int(k[1])): o[a:b] for k, a, b in zip(keys, starts, ends)}
                        return
            except Exception:
                pass
        self._index_decisions_fresh()
        keys = np.array(list(self.dec_by.keys()), np.int64).reshape(-1, 2)
        groups = list(self.dec_by.values())
        starts = np.concatenate([[0], np.cumsum([len(g) for g in groups])[:-1]]).astype(np.int64) if groups else np.zeros(0, np.int64)
        o = np.array([i for g in groups for i in g], np.int64)
        tmp = side.with_name(side.name + ".%d.part" % os.getpid())
        try:
            with open(tmp, "wb") as fh:
                np.savez(fh, tag=tag, cols=self.dec_cols, neg=self.dec_neg, raw=self.dec_raw, score=self.dec_score, o=o,
                         starts=starts, keys=keys)
            os.replace(tmp, side)
        except OSError:
            try:
                tmp.unlink()
            except OSError:
                pass

    def _index_decisions_fresh(self):
        d = self.decisions
        self.dec_by = {}
        self.dec_neg = np.zeros(len(d), bool)
        self.dec_raw = np.zeros(len(d))
        if not len(d):
            return
        # His 11-18: a player's order is reasonable unless it was clearly bad. Each picked (horizon, measure) is taken
        # against the same side's orders in the same window and scaled by its spread in the game; better than them
        # adds, a little worse is neutral, the mean counts against an order only past one spread worse. No win bonus
        # (11-19: it taught "copy the side that was ahead").
        cols = []
        key = d[:, 2].astype(np.int64) * 100000 + (d[:, 1] // (WINDOW_S * 30)).astype(np.int64)
        base = self._stay_baseline() if self.stays is not None and self.dec_odds is not None else None
        for h, m in HORIZON_PICK:
            if m >= self.outcome.shape[2]:  # built before the map-control measures
                continue
            if m == 8 and base is not None:
                # the units' own trade per unit against what units that stayed got (same side, window, odds band): a
                # retreat out of a losing fight earns the loss it avoided (his 11-19: "EXITING a fight")
                v = self.outcome[:, h, 0].astype(np.float64) / self.group_n - base[h]
                ok = np.isfinite(v)  # a group of 0 units divides to inf
            else:
                # near the target: over the order's own span (until half its units have a newer order), so later
                # orders' work is theirs; chained back below
                src = self.outcome_span if (self.outcome_span is not None and m in (1, 4, 5) and "span" in self.rating_parts) else self.outcome
                v = src[:, h, m].astype(np.float64)
                ok = np.isfinite(v)
                # against the same side's other orders in the same WINDOW_S: what this order did better or worse than
                # theirs, not whether the side was ahead then (11-19 review)
                ii = np.flatnonzero(ok)
                ii = ii[np.argsort(key[ii], kind="stable")]
                for grp in (np.split(ii, np.flatnonzero(np.diff(key[ii])) + 1) if len(ii) else ()):
                    v[grp] -= v[grp].mean()
            z = np.zeros_like(v)
            if ok.sum() > 2:
                z[ok] = v[ok] / (np.sqrt(np.mean(v[ok] ** 2)) + 1e-6)
            cols.append(np.clip(z, -3, 3))
        self.dec_cols = np.array(cols)  # per picked measure, for the rating checks
        score = np.mean(cols, axis=0) if cols else np.zeros(len(d))  # built before every picked measure
        if self.idle_m is not None and "idle" in self.rating_parts:
            # his 11-20 "penalize such a position hard": a point per minute the group stood idle after the order
            # (replay_dataset idle_cost: standing, trading nothing, nothing of ours within 1,000, no enemy seen), at
            # most 3; before the chain, so the order that set it up shares it
            score = score - np.minimum(self.idle_m / self._group_metal(), 3.0)
        if self.outcome_span is not None and "chain" in self.rating_parts:
            score = self._chain(score)
        score = np.where(np.isfinite(score), score, 0.0)  # a NaN here reaches every loss through the unit weights
        self.dec_neg = score < -1
        self.dec_raw = score
        self.dec_score = np.where(score < -1, score + 1, np.maximum(score, 0.0))
        k1, k2 = d[:, 2].astype(np.int64), d[:, 1].astype(np.int64) // STEP
        o = np.lexsort((np.arange(len(d)), k2, k1))
        cuts = (np.flatnonzero((np.diff(k1[o]) != 0) | (np.diff(k2[o]) != 0)) + 1).tolist()
        ol = o.tolist()
        for a, b in zip([0] + cuts, cuts + [len(o)]):
            self.dec_by[(int(k1[o[a]]), int(k2[o[a]]))] = ol[a:b]

    def _group_metal(self):
        """Per decision: the metal of its order group's units (their defs at the order), at least 1."""
        d = self.decisions
        m = np.zeros(len(d))
        r = self._last_rows(d[:, 3].astype(np.int64), d[:, 0].astype(np.int64))
        ok = r >= 0
        m[ok] = self.d_metal[self.udef[r[ok]]]
        gid = d[:, 7].astype(np.int64)
        _, inv = np.unique(gid, return_inverse=True)
        tot = np.bincount(inv, weights=m)
        return np.maximum(tot[inv], 1.0)

    def _chain(self, score, tau_s=60.0):
        """Each order also earns what the orders after it in the same task earned (his 11-20, "webbing actions
        together"): its own score plus w x the discounted mean of the later orders' scores, w = exp(-gap to the next
        order / tau), each later order weighted by exp(-its delay / tau). A mean, not a sum: players re-order a task
        several times a second in fights. Per order group; every decision of a group gets its group's score."""
        d = self.decisions
        gid, tid = d[:, 7].astype(np.int64), d[:, 10].astype(np.int64)
        first = {}
        for i in range(len(d)):
            first.setdefault(int(gid[i]), i)
        by_task = {}
        for g_, i in first.items():
            if tid[i] >= 0:
                by_task.setdefault(int(tid[i]), []).append((d[i, 0], g_))
        own = {g_: float(score[i]) for g_, i in first.items()}
        chained = dict(own)
        for seq in by_task.values():
            seq.sort()
            num = den = 0.0  # discounted sums over the orders after position k, as seen from order k+1
            w_next = 0.0     # the decay from order k+1 to order k+2
            for k in range(len(seq) - 2, -1, -1):
                f, g_ = seq[k]
                f2, g2 = seq[k + 1]
                num, den = own[g2] + w_next * num, 1.0 + w_next * den
                w = float(np.exp(-(f2 - f) / 30.0 / tau_s))
                chained[g_] = own[g_] + w * num / den
                w_next = w
        return np.array([chained[int(g_)] for g_ in gid])

    def _stay_baseline(self):
        """Per decision and horizon 0-2: the mean own trade of units that stayed (no new order for 5 s) in the same
        odds band (ahead < 0.67 < even < 1.5 < behind, enemy over ours within 800), side and WINDOW_S window, else
        the same band and side over the game; 0 for decisions outside a fight (staying there trades nothing)."""
        d, st = self.decisions, self.stays
        _, inv, cnt = np.unique(d[:, 7], return_inverse=True, return_counts=True)
        self.group_n = np.maximum(cnt[inv], 1).astype(np.float64)
        band = lambda o: np.where(o < 0, -1, np.where(o < 0.67, 0, np.where(o < 1.5, 1, 2)))
        db, sb = band(self.dec_odds), band(st[:, 3]) if len(st) else np.zeros(0, np.int64)
        # and under fire or not (metal taken in the last 5 s): players pull back the units being hit
        if self.dec_hit is not None and st.shape[1] >= 8:
            db = np.where(db >= 0, db * 2 + (self.dec_hit > 0), db)
            sb = sb * 2 + (st[:, 7] > 0) if len(st) else sb
        dw = (d[:, 1] // (WINDOW_S * 30)).astype(np.int64)
        sw = (st[:, 0] // (WINDOW_S * 30)).astype(np.int64) if len(st) else np.zeros(0, np.int64)
        out = np.zeros((3, len(d)), np.float64)
        for h in range(3):
            v = st[:, 4 + h].astype(np.float64) if len(st) else np.zeros(0)
            okv = ~np.isnan(v)
            ts, ws, bs, xs = st[okv, 1].astype(np.int64), sw[okv], sb[okv], v[okv]
            dt_ = d[:, 2].astype(np.int64)
            fq, cq = _stay_key(dt_, dw, db), _stay_key(dt_, 0, db)
            fk, fm = _group_means(_stay_key(ts, ws, bs), xs)
            ck, cm = _group_means(_stay_key(ts, 0, bs), xs)
            got = np.zeros(len(d))
            j = np.minimum(np.searchsorted(ck, cq), max(len(ck) - 1, 0))
            hit = (ck[j] == cq) if len(ck) else np.zeros(len(d), bool)
            got[hit] = cm[j[hit]]
            j = np.minimum(np.searchsorted(fk, fq), max(len(fk) - 1, 0))
            hit = (fk[j] == fq) if len(fk) else np.zeros(len(d), bool)
            got[hit] = fm[j[hit]]
            sel = db >= 0
            out[h, sel] = got[sel]
        return out

    def empty_own(self):
        """An own game that did not play: under OWN_MIN_RATE orders per AI seat per game minute, or under OWN_MIN_MIN
        minutes (12-04: games whose AI script failed to compile ended at frame ~160 with no orders; every real own
        game had 57 or more). Counted in EMPTY_OWN, printed once."""
        seats = max(sum(1 for ai in self.is_ai.values() if ai), 1)
        minutes = float(self.frames.max()) / 1800.0 if len(self.frames) else 0.0
        n = len(self.decisions) + (len(self.ai_decisions) if self.ai_decisions is not None else 0)
        rate = n / seats / max(minutes, 1e-6)
        if minutes >= OWN_MIN_MIN and rate >= OWN_MIN_RATE:
            return False
        if str(self.path) not in EMPTY_OWN:
            EMPTY_OWN[str(self.path)] = (minutes, rate)
            print("own game left out, it did not play: %s (%.1f min, %.0f orders per seat-minute); %d in this process"
                  % (self.path.name, minutes, rate, len(EMPTY_OWN)), flush=True)
        return True

    def _pick_examples(self, neg_share, rng):
        out = []
        self.ai_seats = {}
        if self.no_outcome and str(self.path) not in REFUSED:
            REFUSED[str(self.path)] = self.no_outcome
            if len(REFUSED) <= 5 or len(REFUSED) % 200 == 0:
                print("outcome: no labels from %s (%s); %d such games in this process" % (
                    self.path.name, self.no_outcome, len(REFUSED)), flush=True)
        # our own games (a path under an "own-games" folder): every side learns, ours and the opponent alike, the
        # ratings (idle cost, f_unlike) pushing down what went wrong (his 11-20: our parked group, which players never do)
        own = "own-games" in str(self.path).replace("\\", "/")
        if own and self.empty_own():
            return out
        human = [t for t, ai in self.is_ai.items() if (own or not ai) and self.ally_of.get(t, -9) in self.allies]
        if not own and not human and self.is_ai and str(self.path) not in NOT_OWN:
            # Fable 12-05: an own game copied outside an "own-games" folder read as a game with no player seats and gave
            # no examples, silently
            NOT_OWN[str(self.path)] = True
            if len(NOT_OWN) <= 5 or len(NOT_OWN) % 200 == 0:
                print("examples: %s has only AI seats and its path has no 'own-games' folder, so no seat is learned as a player "
                      "(%d such games in this process)" % (self.path, len(NOT_OWN)), flush=True)
        if OUTCOME:
            # review 12-04: AI seats teach the outcome head only, never imitation or kd; their orders are
            # ai_decisions (the builder since 12-04), or decisions in an own game built with every team
            human = [t for t in human if not self.is_ai.get(t)]
            ai_rows = set(self.ai_decisions[:, 2].astype(np.int64).tolist()) if self.ai_decisions is not None \
                and len(self.ai_decisions) else set()
            main_rows = set(self.decisions[:, 2].astype(np.int64).tolist()) if len(self.decisions) else set()
            for t, ai in self.is_ai.items():
                if ai and self.ally_of.get(t, -9) in self.allies and not self.no_outcome:
                    if t in ai_rows:
                        self.ai_seats[t] = "ai"
                    elif own and t in main_rows:
                        self.ai_seats[t] = "main"
        if own and os.environ.get("BARAI_OWN_TEAM"):
            # 11-24 A/B: learn only our model's side of an own game (its own failures), not the stock opponent's
            human = [t for t in human if t == int(os.environ["BARAI_OWN_TEAM"])]
        if own and os.environ.get("BARAI_OWN_WINNER") == "1":
            # 11-26: the per-decision rating ran against winning (higher-rated side won 12 of 64 own games); learn
            # only the side that won the game
            won = []
            for t in human:
                m = self.decisions[:, 2] == t if len(self.decisions) else np.zeros(0, bool)
                if m.any() and int(self.result[m][0]) == 1:
                    won.append(t)
            human = won
        last = int(self.frames.max()) if len(self.frames) else 0
        if self.desync >= 0:
            last = min(last, self.desync)
        for t in human + list(self.ai_seats):
            by = self._ai_view()["dec_by"] if self.ai_seats.get(t) == "ai" else self.dec_by
            secs_with = {s for (tt, s) in by if tt == t}
            for s in range(1, last // STEP):
                if s in secs_with or rng.random() < neg_share:
                    out.append((t, s * STEP))
        return out

    def _ai_view(self):
        """The AI seats' orders in the attributes an example reads (decisions and their per-decision arrays, the
        per-second index, the units' orders and the tasks), swapped in for an AI seat's example."""
        if not hasattr(self, "_aiv"):
            d = self.ai_decisions
            keep = (self.unit_orders, self.task_start)
            self._index_tasks(d, self.ai_task_starts if self.ai_task_starts is not None else np.zeros((0, 5)))
            view = {"decisions": d, "unit_orders": self.unit_orders, "task_start": self.task_start,
                    "outcome": np.full((len(d),) + self.outcome.shape[1:], np.nan, np.float32),
                    "dec_raw": np.zeros(len(d)), "dec_score": np.zeros(len(d)), "dec_neg": np.zeros(len(d), bool),
                    "span_s": np.full(len(d), -1.0, np.float32), "idle_m": np.zeros(len(d), np.float32)}
            self.unit_orders, self.task_start = keep
            by = {}
            for i, (fr, t) in enumerate(zip(d[:, 1].astype(np.int64), d[:, 2].astype(np.int64))):
                by.setdefault((int(t), int(fr) // STEP), []).append(i)
            view["dec_by"] = by
            self._aiv = view
        return self._aiv

    # ---- one example ----
    def rows_near(self, f, tol=60):
        """rows_at the latest sampled frame at or before f, within tol frames: in play serve can skip seconds, so the
        exact frame may be missing (training has every second, where this is rows_at(f))"""
        k = int(np.searchsorted(self.frames, f, "right")) - 1
        if k < 0 or f - self.frames[k] > tol:
            return np.zeros(0, np.int64)
        return self.rows_at(int(self.frames[k]))

    def rows_at(self, f):
        a, b = np.searchsorted(self.frames, [f, f + 1])
        idx = np.arange(a, b)
        sf = f - f % 300
        if sf != f:   # own and allied buildings are listed on the 10-s states only, live as in training (Fable 12-06)
            a2, b2 = np.searchsorted(self.frames, [sf, sf + 1])
            if a2 == b2 and self.path is None:
                # live, a decision overran the 10-s state so it never entered history: the newest one before it
                k = np.flatnonzero(self.frames[:a2] % 300 == 0)
                if len(k) and self.frames[k[-1]] >= sf - 600:
                    sf = int(self.frames[k[-1]])
                    a2, b2 = np.searchsorted(self.frames, [sf, sf + 1])
            st = np.arange(a2, b2)
            st = st[self.ucls[st] == 0]
            idx = np.concatenate([idx, st])
        return idx

    def cell(self, x, z):
        cx = np.clip((x / max(self.mapx, 1) * G).astype(np.int64), 0, G - 1)
        cz = np.clip((z / max(self.mapz, 1) * G).astype(np.int64), 0, G - 1)
        return cx, cz

    def _reach(self, grid, ch, x, z, metal, speed):
        """log1p of sum(metal * exp(-t / REACH_S)) per cell, t the straight-line travel time at the unit's speed.
        Units sharing a cell and a speed are merged first (an 8v8 army is a few hundred cells, not thousands)."""
        if not len(x):
            return
        cx, cz = self.cell(x, z)
        sp = np.maximum(np.round(speed / 10.0) * 10.0, 10.0)
        key = (cz * G + cx) * 10000 + sp.astype(np.int64)
        uk, inv = np.unique(key, return_inverse=True)
        m = np.bincount(inv, weights=metal, minlength=len(uk))
        rows = self._reach_rows(uk)
        acc = m[0] * rows[0]
        for w, r in zip(m[1:], rows[1:]):   # L9: in row order, as the axis-0 sum adds them (bit-identical, 4x faster)
            acc = acc + w * r
        grid[ch] = np.log1p(acc.reshape(G, G)).astype(np.float32)

    def _reach_rows(self, uk):
        """exp(-t / REACH_S) over the grid for each (cell, speed) key; a game's examples ask the same rows again (half
        to four in five of them), so each row is kept with the game, up to REACH_ROWS of them."""
        cache = self.__dict__.setdefault("_reach_cache", {})
        keys = uk.tolist()
        miss = [k for k in keys if k not in cache]
        if len(cache) + len(miss) > REACH_ROWS:
            cache.clear()
            miss = keys
        if miss:
            mk = np.array(miss, np.int64)
            cell, spd = mk // 10000, (mk % 10000).astype(np.float64)
            sx, sz = self.mapx / G, self.mapz / G
            gx, gz = (cell % G + .5) * sx, (cell // G + .5) * sz
            zz, xx = np.mgrid[0:G, 0:G]
            px, pz = ((xx + .5) * sx).ravel(), ((zz + .5) * sz).ravel()
            t = np.hypot(px[None, :] - gx[:, None], pz[None, :] - gz[:, None]) / spd[:, None]
            for k, row in zip(miss, np.exp(-t / REACH_S)):
                cache[k] = row
        return [cache[k] for k in keys]

    def _splat(self, grid, ch, x, z, val):
        cx, cz = self.cell(x, z)
        np.add.at(grid[ch], (cz, cx), val)

    def _splat_disk(self, grid, ch, x, z, val, radius_elmo):
        if not len(x):
            return
        cx, cz = self.cell(x, z)
        cellsize = max(self.mapx, self.mapz) / G
        rc = np.clip(np.round(radius_elmo / cellsize).astype(np.int64), 0, len(DISKS) - 1)
        for r in np.unique(rc):
            m = rc == r
            dy, dx = DISKS[r]
            yy = (cz[m][:, None] + dy[None, :]).ravel()
            xx = (cx[m][:, None] + dx[None, :]).ravel()
            vv = np.repeat(val[m], len(dy))
            ok = (yy >= 0) & (yy < G) & (xx >= 0) & (xx < G)
            np.add.at(grid[ch], (yy[ok], xx[ok]), vv[ok])

    def _index_sides(self, sides):
        """replay_dataset.side_series per ally, and each ally's result (1 won, 0 lost, -1 unknown)."""
        self.sides = {}
        if sides is not None and len(sides):
            for a in np.unique(sides[:, 1]).astype(np.int64):
                r = sides[sides[:, 1] == a]
                self.sides[int(a)] = r[np.argsort(r[:, 0])]
        self.side_result = {}
        for t_, a_ in self.ally_of.items():
            m = self.decisions[:, 2] == t_ if len(self.decisions) else np.zeros(0, bool)
            if m.any():
                self.side_result[a_] = int(self.result[m][0])

    def value_labels(self, team, f):
        """How this side does from frame f (labels from the whole game, never inputs): per horizon in VALUE_H, the
        trade (their metal lost minus ours) over the standing metal of both sides at f, and the change in our share of
        owned map cells; then the result. NaN where unknown (past the recording's end or its desync)."""
        out = np.full(2 * len(VALUE_H) + 1, np.nan, np.float32)
        ally = self.ally_of.get(team)
        if ally not in getattr(self, "sides", {}) or len(self.sides) < 2:  # live games have no labels
            return out
        others = [a for a in self.sides if a != ally]
        last = min(float(s[-1, 0]) for s in self.sides.values())
        if self.desync >= 0:
            last = min(last, self.desync)

        def at(a, fr):
            s = self.sides[a]
            i = int(np.searchsorted(s[:, 0], fr, "right")) - 1
            return s[max(i, 0)]
        s0 = at(ally, f)
        o0 = [at(a, f) for a in others]
        scale = 0.5 * (s0[3] + sum(o[3] for o in o0)) + 1000.0
        for j, h in enumerate(VALUE_H):
            f1 = f + h * 30
            if f1 > last:
                continue
            s1 = at(ally, f1)
            o1 = [at(a, f1) for a in others]
            trade = sum(b[2] - a[2] for a, b in zip(o0, o1)) - (s1[2] - s0[2])
            out[j] = np.clip(trade / scale, -3, 3)
            out[len(VALUE_H) + j] = s1[5] - s0[5]
        r = self.side_result.get(ally, -1)
        if r >= 0:
            out[-1] = r
        return out

    def group_classes(self):
        """Per def, movement.group_class_of from the defs table's movement and the engine's kbot rule by name (the
        engine's default, kbot, for a name the unit files lack; a vehicle with no name). -1 for a building."""
        gc = self.__dict__.get("_gclass")
        if gc is None:
            gc = np.full(len(self.d_cls), -1, np.int64)
            for d in range(len(gc)):
                name = self.d_names.get(d, "")
                gc[d] = group_class_of(int(self.d_cls[d]) == 4, self.d_move[d], bool(name) and moves_as_kbot(name))
            self._gclass = gc
        return gc

    def group_trade(self, members, f, h_s):
        """The outcome label of the group reader (runtime/armynet/group-model-design.md (g)): over (f, f + h_s], the
        metal-equivalent damage these units dealt to enemy units minus what they took (damage x metal / health, capped
        at a unit's metal, as replay_dataset's 'own'), and the metal of the members whose last sample falls inside the
        window (lost; a unit sampled to the recording's end is alive). Labels only, never inputs. None past the
        recording's end, the game's end or its desync. With the builder's trade_hits and kills (12-04): hits on economy
        at their kill value, as 'own' has them, and losses at the exact frame the enemy killed the unit."""
        end = f + h_s * 30
        last = int(self.frames.max()) if len(self.frames) else 0
        if end > last or (self.desync >= 0 and end > self.desync) or (0 <= self.over_frame < end):
            return None
        if self.trade_hits is not None and self.kills is not None:
            return self._group_trade_scaled({int(u) for u in members}, f, end)
        if not hasattr(self, "_uid_def"):
            o = np.lexsort((self.frames, self.uid))
            ids, fr = self.uid[o], self.frames[o]
            lastix = np.flatnonzero(np.r_[ids[1:] != ids[:-1], True])
            self._uid_def = dict(zip(self.uid.tolist(), self.udef.tolist()))
            self._uid_team = dict(zip(self.uid.tolist(), self.uteam.tolist()))
            self._uid_last = dict(zip(ids[lastix].tolist(), fr[lastix].tolist()))
        mem = {int(u) for u in members}
        if not mem:
            return 0.0, 0.0, 0.0
        ally = self.ally_of.get(self._uid_team.get(next(iter(mem)), -1))
        h = self.hits
        lo, hi = np.searchsorted(h[:, 0], [f, end], "right") if len(h) else (0, 0)
        dealt = taken = 0.0
        for _, a, v, dmg in h[lo:hi]:
            a, v = int(a), int(v)
            if a in mem and v not in mem:
                vt = self._uid_team.get(v)
                if vt is not None and self.ally_of.get(vt) != ally:
                    d = self._uid_def[v]
                    dealt += min(dmg / max(self.d_hp[d], 1.0), 1.0) * self.d_metal[d]
            elif v in mem:
                d = self._uid_def[v]
                taken += min(dmg / max(self.d_hp[d], 1.0), 1.0) * self.d_metal[d]
        lost = sum(float(self.d_metal[self._uid_def[u]]) for u in mem
                   if f < self._uid_last.get(u, last) <= end and self._uid_last.get(u, last) < last - 300)
        return float(dealt), float(taken), lost

    def _group_trade_scaled(self, mem, f, end):
        if not hasattr(self, "_tix"):
            th, k = self.trade_hits, self.kills

            def index(col, rows, val):
                out = {}
                if not len(rows):
                    return out
                o = np.lexsort((rows[:, 0], rows[:, col]))
                ids, fr, v = rows[o, col].astype(np.int64), rows[o, 0], rows[o, val]
                cuts = np.flatnonzero(np.diff(ids)) + 1
                for lo, hi in zip(np.r_[0, cuts], np.r_[cuts, len(ids)]):
                    out[int(ids[lo])] = (fr[lo:hi], np.r_[0.0, np.cumsum(v[lo:hi])])
                return out
            th = th if th is not None and len(th) else np.zeros((0, 4))
            k = k if k is not None and len(k) else np.zeros((0, 6))
            self._tix = (index(1, th, 3), index(2, th, 3), index(1, k, 4))
        if not mem:
            return 0.0, 0.0, 0.0

        def window(ix, u):
            r = ix.get(u)
            if r is None:
                return 0.0
            fr, cs = r
            return float(cs[np.searchsorted(fr, end, "right")] - cs[np.searchsorted(fr, f, "right")])
        by_a, by_v, lost = self._tix
        return (sum(window(by_a, u) for u in mem), sum(window(by_v, u) for u in mem),
                sum(window(lost, u) for u in mem))

    def _e5_lost(self, team):
        """Our buildings the enemy killed: (frame gone, metal), sorted. Gone = last sample before the recording's end
        with an enemy hit on it in its last 20 s."""
        cache = self.__dict__.setdefault("_e5_lost_c", {})
        if team in cache:
            return cache[team]
        ally = self.ally_of.get(team)
        sel = np.flatnonzero((self.uteam == team) & (self.ucls == 0))
        end = int(self.frames.max()) if len(self.frames) else 0
        out = np.zeros((0, 2))
        if len(sel):
            ids, fr, dd = self.uid[sel], self.frames[sel], self.udef[sel]
            o = np.lexsort((fr, ids))
            ids, fr, dd = ids[o], fr[o], dd[o]
            lastix = np.flatnonzero(np.r_[ids[1:] != ids[:-1], True])
            gone = lastix[fr[lastix] < end - 300]
            h = self.hits
            rows = []
            for i in gone:
                u_, f_ = int(ids[i]), int(fr[i])
                lo, hi = np.searchsorted(h[:, 0], [f_ - 600, f_ + 300], "left") if len(h) else (0, 0)
                hh = h[lo:hi]
                hh = hh[hh[:, 2] == u_]
                hit = False
                for a in hh[:, 1]:
                    ai = self._pos(int(a), float(f_)) if a >= 0 else None
                    if ai is not None and self.ally_of.get(ai[2], -9) != ally:
                        hit = True
                        break
                if hit:
                    rows.append((f_, float(self.d_metal[dd[i]])))
            if rows:
                out = np.array(sorted(rows))
        cache[team] = out
        return out

    def _e5_threat(self, team, f):
        """Enemy armed mobile metal (ground truth, finished) within 1,500 of any building of ours at about frame f."""
        ally = self.ally_of.get(team)
        fr = self.frames
        i = int(np.searchsorted(fr, f, "right")) - 1
        if i < 0:
            return 0.0
        f0 = fr[i]
        lo, hi = np.searchsorted(fr, f0, "left"), np.searchsorted(fr, f0, "right")
        sfr = self.__dict__.get("_e5_sfr")
        if sfr is None:
            sfr = self._e5_sfr = np.unique(fr[self.ucls == 0])
        k = int(np.searchsorted(sfr, f, "right")) - 1
        if k < 0:
            return 0.0
        s0, s1 = np.searchsorted(fr, sfr[k], "left"), np.searchsorted(fr, sfr[k], "right")
        st = np.flatnonzero((self.uteam[s0:s1] == team) & (self.ucls[s0:s1] == 0)) + s0
        u = self.units
        al = self.ually[lo:hi]
        foe = np.flatnonzero((al != ally) & (al >= 0) & np.isin(self.ucls[lo:hi], (3, 4))
                             & ((self.d_g + self.d_a)[self.udef[lo:hi]] > 0) & (u[lo:hi, 9] >= 1.0)) + lo
        if not len(st) or not len(foe):
            return 0.0
        bx, bz = u[st, 4], u[st, 5]
        ex, ez = u[foe, 4], u[foe, 5]
        near = np.zeros(len(foe), bool)
        for j in range(0, len(st), 256):
            d2 = (ex[:, None] - bx[None, j:j + 256]) ** 2 + (ez[:, None] - bz[None, j:j + 256]) ** 2
            near |= (d2 <= 1500.0 ** 2).any(1)
        return float(self.d_metal[self.udef[foe[near]]].sum())

    def e5_r(self, team, f):
        """E5's return at frame f: (the 180-s trade minus our buildings killed by metal) over our income x 180 s,
        clipped to +-5, and its baseline key (3-min bin, log2 income band, a build of 60 s income or more in
        progress); None where the income or the next 180 s is unknown."""
        ally = self.ally_of.get(team)
        if ally not in getattr(self, "sides", {}) or len(self.sides) < 2:
            return None
        last = min(float(s[-1, 0]) for s in self.sides.values())
        if self.desync >= 0:
            last = min(last, self.desync)
        if f + E5_H > last:
            return None
        b = self.eco_b_at(team, f)
        if b is None:
            return None
        inc = max(float(b[0]), 1.0)

        def at(a, fr):
            s = self.sides[a]
            return s[max(int(np.searchsorted(s[:, 0], fr, "right")) - 1, 0)]
        others = [a for a in self.sides if a != ally]
        trade = sum(at(a, f + E5_H)[2] - at(a, f)[2] for a in others) - (at(ally, f + E5_H)[2] - at(ally, f)[2])
        lost = self._e5_lost(team)
        if len(lost):
            lo, hi = np.searchsorted(lost[:, 0], [f, f + E5_H], "right")
            trade -= float(lost[lo:hi, 1].sum())
        flag = 0
        n = self.eco_n.get(team)
        if n is not None and len(n):
            now = n[(n[:, 0] == f // 30 * 30) & (n[:, 4] < 1.0)]
            dd = now[:, 1].astype(np.int64)
            dd = dd[(dd >= 0) & (dd < len(self.d_metal))]
            flag = int(bool(len(dd)) and float(self.d_metal[dd].max()) >= 60.0 * inc)
        # threat held constant too (the Fable session 11-29: bigger threats draw more response and still kill, so A
        # must compare a side with others under the same threat): enemy armed metal near our buildings, 0 none, then
        # log2 bands of it over 300 metal
        th = self._e5_threat(team, f)
        tb = 0 if th <= 0 else 1 + int(np.clip(math.floor(math.log2(max(th, 1.0) / 300.0)), 0, 5))
        key = "%d,%d,%d,%d" % (int(f / 1800.0 // 3), int(math.floor(math.log2(inc))), flag, tb)
        return float(np.clip(trade / (inc * 180.0), -5, 5)), key

    def e2_labels(self, team, f, ntok):
        """E2's labels (as eco_ceiling.py's E0 targets): log1p of the side's orders per own unit token over the next
        60 s, its army spend share over 60 s (metal into armed mobile units / metal spent), and the class of the next
        build it starts within 120 s (E2_NEXT); NaN / -1 where unknown."""
        out = np.array([np.nan, np.nan, -1.0], np.float32)
        r = self.eco_r.get(team)
        if r is None or not len(r) or f + 3600 > r[-1, 0]:
            return out
        df = self.__dict__.setdefault("_e2_dec", {})
        if team not in df:
            d = self.decisions
            df[team] = np.sort(d[d[:, 2] == team, 1]) if len(d) else np.zeros(0)
        lo, hi = np.searchsorted(df[team], [f, f + 1800], "right")
        out[0] = math.log1p((hi - lo) / max(ntok, 1))
        army = self.eco_army.get(team)
        rr = r[(r[:, 0] > f) & (r[:, 0] <= f + 1800)]
        if army is not None and len(army[0]) and len(rr):
            def inv(t):
                i = np.searchsorted(army[0], t, "right") - 1
                return float(army[1][i]) if i >= 0 else 0.0
            tot = float(rr[:, 5].mean()) * 60.0
            if tot > 1.0:
                out[1] = min(max((inv(f + 1800) - inv(f)) / tot, 0.0), 2.0)
        n = self.eco_n.get(team)
        if n is not None and len(n):
            now = n[n[:, 0] == f // 30 * 30]
            have = {(int(a), int(b), int(c)) for a, b, c in now[:, 1:4]}
            fut = n[(n[:, 0] > f) & (n[:, 0] <= f + 3600) & (n[:, 4] < 0.1)]
            for row in fut[np.argsort(fut[:, 0], kind="stable")]:
                dd = int(row[1])
                if (dd, int(row[2]), int(row[3])) in have or not 0 <= dd < len(self.d_metal):
                    continue
                out[2] = (0 if self.eco_fac[dd] else 1 if self.eco_en[dd] else 2 if (self.d_g[dd] > 0 or self.d_a[dd] > 0)
                          else 3 if self.d_income[dd] > 0 else 4)
                break
        return out

    def e5_weight(self, team, f):
        global E5_TABLE
        if E5_TABLE is None:
            import json
            E5_TABLE = json.loads(Path(E5_PATH).read_text())
        r = self.e5_r(team, f)
        if r is None:
            return 1.0
        # a sparse cell falls back to the same cell over every threat band ("c:" + key without the band)
        cell = E5_TABLE.get(r[1])
        if cell is None or cell[2] < 20:
            cell = E5_TABLE.get("c:" + r[1].rsplit(",", 1)[0])
        if cell is None:
            return 1.0
        mean, sd, _ = cell
        return float(math.exp(0.5 * float(np.clip((r[0] - mean) / sd, -2, 2))))

    def _eco_load(self):
        """BARAI_ECO: the recording's eco.txt.gz beside the .npz (R: team resources each second; Q: def kinds), and
        per team the metal put into armed mobile units over time, from the unit samples (the bridge's army spend)."""
        self.eco_r, self.eco_army, self.eco_n = {}, {}, {}
        nd = len(self.d_metal)
        self.eco_fac = np.zeros(nd, bool)
        self.eco_en = np.zeros(nd, bool)
        if not ECO and not E5_PATH:  # E5 reads the sidecar for its weights, with or without the economy inputs
            return
        import gzip
        p = self.path.parent / "eco.txt.gz" if self.path is not None else None
        q = {}
        if p is not None and p.exists():
            rows, nrows = defaultdict(list), defaultdict(list)
            with gzip.open(p, "rt", encoding="utf-8", errors="replace") as fh:
                for ln in fh:
                    if ln[0] == "R":
                        v = ln.split()
                        rows[int(v[2])].append([float(v[1])] + [float(x) for x in v[3:13]])
                    elif ln[0] == "N":
                        v = ln.split()
                        nrows[int(v[4])].append((float(v[1]), float(v[3]), float(v[5]), float(v[6]), float(v[7])))
                    elif ln[0] == "Q":
                        v = ln.split()
                        q[int(v[1])] = (v[2] == "1", v[3] == "1")
            self.eco_r = {t: np.array(r, np.float64) for t, r in rows.items()}
            # buildings under construction each second (frame, def, x, z, progress): the U samples give buildings
            # every 10 s only, staler than the bridge's every-second units
            self.eco_n = {t: np.array(r, np.float64) for t, r in nrows.items()}
        self._eco_def_kinds(q)
        u = self.units
        armed = np.isin(self.ucls, (3, 4)) & ((self.d_g[self.udef] + self.d_a[self.udef]) > 0)
        sec = (self.frames % 30) == 0
        for t in np.unique(self.uteam[armed & sec]):
            sel = np.nonzero(armed & sec & (self.uteam == t))[0]
            fr, uid, bp = self.frames[sel], self.uid[sel], u[sel, 9]
            cost = self.d_metal[self.udef[sel]].astype(np.float64)
            secs = np.unique(fr)
            done = bp >= 1.0
            first = {}
            for f_, i_, c_ in zip(fr[done], uid[done], cost[done]):
                if i_ not in first or f_ < first[i_][0]:
                    first[i_] = (f_, c_)
            fin = np.zeros(len(secs))
            if first:
                ff = np.array([v[0] for v in first.values()])
                fc = np.array([v[1] for v in first.values()])
                o = np.argsort(ff)
                fin = np.concatenate([[0.0], np.cumsum(fc[o])])[np.searchsorted(ff[o], secs, "right")]
            prog = np.zeros(len(secs))
            b = ~done
            np.add.at(prog, np.searchsorted(secs, fr[b]), cost[b] * bp[b])
            self.eco_army[int(t)] = (secs, fin + prog)

    def _eco_def_kinds(self, q):
        """Per def: a factory, makes energy -- from the recording's Q lines, else by name (def_kinds.json)."""
        names = eco_kinds()
        for d in range(len(self.d_metal)):
            k = q.get(d)
            if k is None:
                k = names.get(self.d_names.get(d, ""), (False, False))
            self.eco_fac[d], self.eco_en[d] = bool(k[0]), bool(k[1])
        fac_cost = self.d_metal[self.eco_fac & (self.d_metal > 0)]
        self.eco_min_lab = float(fac_cost.min()) if len(fac_cost) else 0.0

    def eco_b_at(self, team, f):
        """The bridge's B fields at frame f (income, pull, stored, storage; energy income, pull, stored; army spend),
        or None: live from the B line serve hands over, in a replay from the R lines (10-s means) and the samples."""
        if getattr(self, "is_live", False):
            return self.eco_b
        r = self.eco_r.get(team)
        if r is None:
            return None
        w = r[(r[:, 0] > f - 300) & (r[:, 0] <= f)]
        if not len(w):
            return None
        m = w.mean(0)
        army = 0.0
        a = self.eco_army.get(team)
        if a is not None and len(a[0]):
            def inv(t):
                i = np.searchsorted(a[0], t, "right") - 1
                return float(a[1][i]) if i >= 0 else 0.0
            army = (inv(f) - inv(f - 300)) / 10.0
        return [m[4], m[3], m[1], m[2], m[9], m[8], m[6], army]

    def _eco_inputs(self, team, f, grid, mine, cls, d, x, z, bp):
        """ECO_S scalars and the two map layers; all zero (and 'known' 0) when the economy is not known."""
        s = np.zeros(ECO_S, np.float32)
        b = self.eco_b_at(team, f)
        if b is None:
            return s
        mi, mp, mst, msto, ei, ep, est, army = [float(v) for v in b]
        inc = max(mi, 1.0)
        s[0] = 1.0
        s[1] = math.log1p(max(mi, 0.0)) / 5
        s[2] = min(max(mp / inc, 0.0), 5.0) / 5
        s[3] = min(max(mst / max(msto, 1.0), 0.0), 1.0)
        s[4] = math.log1p(max(msto, 0.0)) / 10
        s[5] = min(max(ei / (60.0 * inc), 0.0), 5.0) / 5
        s[6] = min(max(ep / max(ei, 1.0), 0.0), 5.0) / 5
        s[7] = min(max(est / max(ei, 1.0) / 60.0, 0.0), 5.0) / 5
        s[8] = min(max(army / inc, 0.0), 3.0) / 3
        # our buildings under construction, as the bridge's L lines: every factory and the ECO_TOP costliest others.
        # Live from this second's unit rows; in a replay from its N lines (the U samples are 10 s stale for buildings)
        n = self.eco_n.get(team) if not getattr(self, "is_live", False) else None
        if n is not None:
            w = n[n[:, 0] == f // 30 * 30]
            dd, bx, bz, bb = w[:, 1].astype(np.int64), w[:, 2], w[:, 3], w[:, 4]
            ok = (dd >= 0) & (dd < len(self.d_metal))
            dd, bx, bz, bb = dd[ok], bx[ok], bz[ok], bb[ok]
        else:
            sel = np.nonzero(mine & (cls == 0) & (bp < 1.0))[0]
            dd, bx, bz, bb = d[sel], x[sel], z[sel], bp[sel]
        if len(dd):
            cost = self.d_metal[dd].astype(np.float64)
            fac = self.eco_fac[dd]
            keep = fac.copy()
            oth = np.nonzero(~fac)[0]
            keep[oth[np.argsort(-cost[oth], kind="stable")[:ECO_TOP]]] = True
            dd, bx, bz, bb, cost, fac = dd[keep], bx[keep], bz[keep], bb[keep], cost[keep], fac[keep]
            left = cost * (1.0 - bb) / (60.0 * inc)
            gantry = fac & (self.eco_min_lab > 0) & (cost >= ECO_GANTRY_X * self.eco_min_lab)
            kinds = (fac & ~gantry, gantry, ~fac & self.eco_en[dd], ~fac & ~self.eco_en[dd])
            for i, k in enumerate(kinds):
                s[9 + i] = min(float(left[k].sum()), 5.0) / 5
            c0 = BASE_CHANNELS
            self._splat(grid, c0, bx, bz, np.minimum(left, 5.0).astype(np.float32))
            self._splat(grid, c0 + 1, bx, bz, bb.astype(np.float32))
        return s

    def att_labels(self, team, f):
        """The attack-commitment head's labels (Fable 11-30; label only, never an input): an attack of weight 0.5 or
        more (a rise of 20% of our army, history.py) launched within 60 s and within 120 s after f; NaN where unknown
        (no cache, or the game ends first). From the cached episode block: an attack's in-progress clock (elapsed) runs
        from the second after its start, and its weight on its last in-progress second is its final weight.
        HT adds, from the cached series rows as history_probe.py takes them: the mean share of our army in contact over
        the next 120 s, and our metal lost (army and buildings) in the next 120 s over our army now (at least 100),
        capped at 3."""
        out = np.full(N_ATT, np.nan, np.float32)
        if not hasattr(self, "_att_starts"):
            self._att_starts = {}
        if team not in self._att_starts:
            self._hist_inputs(team, 0)
            z = self._hist
            starts, n = None, 0
            if z is not None and ("tail_%d" % team) in z.files:
                tl = z["tail_%d" % team]
                n = len(tl)
                i0 = len(_history.EP_TAUS) * len(_history.EP_FIELDS)
                on, el = tl[:, i0], tl[:, i0 + 1]
                starts = []
                k = 0
                while k < n:
                    if el[k] > 0:
                        # row k is second k + 1, the first with the clock running: the attack started at second k.
                        # The clock grows a second at a time and holds at its 600-s cap; a drop is a new attack
                        j = k
                        while j + 1 < n and el[j + 1] > 0 and (el[j + 1] > el[j] or el[j] >= 2.0 - 1e-6):
                            j += 1
                        if on[j] >= 0.5:
                            starts.append(k)
                        k = j + 1
                    else:
                        k += 1
                starts = np.array(starts, np.int64)
            self._att_starts[team] = (starts, n)
        starts, n = self._att_starts[team]
        if starts is None:
            return out
        s = f // 30
        for j, h in enumerate((60, 120)):
            if s + h <= n:
                out[j] = float(((starts > s) & (starts <= s + h)).any())
        if HIST_TOK and s >= 1:
            rows = self._hist["rows_%d" % team]
            if s + 120 <= len(rows):
                nt = len(_history.TOTALS)
                now, later = rows[s - 1], rows[s + 119]   # row k is second k + 1
                out[2] = float(rows[s:s + 120, nt + 6].mean())
                out[3] = float(min((later[0] + later[1] - now[0] - now[1]) / max(float(now[nt]), 100.0), 3.0))
        return out

    def _hist_inputs(self, team, f):
        """HIST_S scalars: the history inputs at f and 1, or zeros and 0 when unknown (no cache for this game or side,
        or serve has none yet)."""
        out = np.zeros(HIST_S, np.float32)
        if getattr(self, "is_live", False):
            v = self.hist_live
        else:
            if not hasattr(self, "_hist"):
                p = _history.cache_path(self.path)
                self._hist = np.load(p) if p.exists() else None
            z = self._hist
            v = None
            if z is not None and ("rows_%d" % team) in z.files:
                v = _history.inputs_at(z["rows_%d" % team], z["tail_%d" % team], f)
        if v is not None:
            out[:-1] = v
            out[-1] = 1.0
        return out

    def example(self, team, f):
        """_example, with an AI seat's orders swapped in for its own examples; under BARAI_OUTCOME each example says
        whether it is outcome-only ('oo': an AI seat's)."""
        src = getattr(self, "ai_seats", {}).get(team)
        if src == "ai":
            view = self._ai_view()
            saved = {k: getattr(self, k, None) for k in view}
            for k, v in view.items():
                setattr(self, k, v)
            try:
                ex = self._example(team, f)
            finally:
                for k, v in saved.items():
                    setattr(self, k, v)
        else:
            ex = self._example(team, f)
        if ex is not None and OUTCOME:
            ex["oo"] = np.array(src is not None)
        return ex

    def _example(self, team, f):
        ally = self.ally_of[team]
        k = self.allies.index(ally)
        u = self.units
        idx = self.rows_at(f)
        sight = u[idx, 10].astype(np.int64)
        bits = (sight >> (2 * k)) & 3
        mine = self.uteam[idx] == team
        friend = self.ually[idx] == ally
        foe = (self.ually[idx] != ally) & (self.ually[idx] >= 0)
        vis = foe & ((bits & 1) > 0)
        radar = foe & ((bits & 3) == 2)
        cls = self.ucls[idx]
        d = self.udef[idx]
        metal = self.d_metal[d]
        x, z = u[idx, 4], u[idx, 5]
        built = u[idx, 9] >= 1.0
        mobile_army = np.isin(cls, (3, 4))

        grid = np.zeros((CHANNELS, G, G), np.float32)
        grid[0] = self.height[0]
        if len(self.spots):
            self._splat(grid, 1, self.spots[:, 0], self.spots[:, 1], np.ones(len(self.spots), np.float32))
        sel = mine & mobile_army & built
        self._splat(grid, 2, x[sel], z[sel], metal[sel])
        sel = mine & (cls == 0)
        self._splat(grid, 3, x[sel], z[sel], metal[sel])
        sel = mine & np.isin(cls, (1, 2))
        self._splat(grid, 4, x[sel], z[sel], metal[sel])
        sel = friend & ~mine & (cls != 0)
        self._splat(grid, 5, x[sel], z[sel], metal[sel])
        sel = friend & ~mine & (cls == 0)
        self._splat(grid, 6, x[sel], z[sel], metal[sel])
        sel = vis & (cls != 0)
        self._splat(grid, 7, x[sel], z[sel], metal[sel])
        self._splat(grid, 9, x[radar], z[radar], np.ones(radar.sum(), np.float32))

        # memory: the enemy as this side last saw it (within MEMORY_S; buildings for the whole game)
        mx, mz, md, mage, mstatic, mvx, mvz = self._memory(k, f, ally)
        fade = np.exp(-mage / 60.0).astype(np.float32)
        mmetal = self.d_metal[md]
        s = mstatic
        self._splat(grid, 8, mx[s], mz[s], mmetal[s])
        nm = ~s & (mage > 0)
        self._splat(grid, 10, mx[nm], mz[nm], mmetal[nm] * fade[nm])
        w = np.where(s, 1.0, fade).astype(np.float32)
        self._splat_disk(grid, 11, mx, mz, self.d_g[md] * w, self.d_range[md])
        self._splat_disk(grid, 12, mx, mz, self.d_a[md] * w, np.maximum(self.d_range[md], 500))
        sel = friend & built & (self.d_g[d] > 0)
        self._splat_disk(grid, 13, x[sel], z[sel], self.d_g[d][sel], self.d_range[d][sel])
        sel = friend & built
        self._splat_disk(grid, 14, x[sel], z[sel], np.ones(sel.sum(), np.float32), self.d_sight[d][sel])
        sel = friend & built & (self.d_radar[d] > 0)
        self._splat_disk(grid, 15, x[sel], z[sel], np.ones(sel.sum(), np.float32), self.d_radar[d][sel])
        for c in (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13):
            grid[c] = np.log1p(grid[c])
        grid[14] = np.minimum(grid[14], 1)
        grid[15] = np.minimum(grid[15], 1)
        grid[16] = np.linspace(0, 1, G)[None, :]
        grid[17] = np.linspace(0, 1, G)[:, None]
        grid[18] = self.height[1]
        grid[19] = self.height[2]
        # which way the enemy was going: metal-weighted mean velocity per cell (in sight, on radar or remembered),
        # and where each remembered mover would be now had it kept going (up to 20 s on), fading with age
        mob = ~mstatic
        if mob.any():
            wm = (mmetal * fade)[mob]
            tmp = np.zeros((3, G, G), np.float32)
            self._splat(tmp, 0, mx[mob], mz[mob], wm)
            self._splat(tmp, 1, mx[mob], mz[mob], wm * mvx[mob])
            self._splat(tmp, 2, mx[mob], mz[mob], wm * mvz[mob])
            grid[20] = np.clip(tmp[1] / (tmp[0] + 1.0) / 100.0, -3, 3)
            grid[21] = np.clip(tmp[2] / (tmp[0] + 1.0) / 100.0, -3, 3)
            ahead = np.minimum(mage[mob], 20.0)
            px = np.clip(mx[mob] + mvx[mob] * ahead, 0, self.mapx - 1)
            pz = np.clip(mz[mob] + mvz[mob] * ahead, 0, self.mapz - 1)
            moving = mage[mob] > 0
            self._splat(grid, 22, px[moving], pz[moving], wm[moving])
            grid[22] = np.log1p(grid[22])
        # economy buildings by count (an extractor is cheap; by metal it vanished beside a plant): theirs as this
        # side last saw them, ours
        se = mstatic & self.d_eco[md]
        self._splat(grid, 23, mx[se], mz[se], np.ones(se.sum(), np.float32))
        sel = mine & (cls == 0) & self.d_eco[d]
        self._splat(grid, 24, x[sel], z[sel], np.ones(sel.sum(), np.float32))
        grid[23] = np.log1p(grid[23])
        grid[24] = np.log1p(grid[24])
        self._fire_layers(grid, f, ally)
        # (11-19 reviews: bombers among B's top killers in 4 of 7 games, air indistinguishable from ground) 27: enemy
        # air by metal, in sight now plus remembered while it fades; 28: where our anti-air reaches
        sel = vis & (cls == 4)
        self._splat(grid, 27, x[sel], z[sel], metal[sel])
        air_m = ~mstatic & (mage > 0) & (self.d_cls[md] == 4)
        self._splat(grid, 27, mx[air_m], mz[air_m], (mmetal * fade)[air_m])
        grid[27] = np.log1p(grid[27])
        sel = friend & built & (self.d_a[d] > 0)
        self._splat_disk(grid, 28, x[sel], z[sel], self.d_a[d][sel], np.maximum(self.d_range[d][sel], 500))
        grid[28] = np.log1p(grid[28])
        # risk and advantage (his 11-21: a group coming at our base can destroy so much of it, and the closer it
        # gets the bigger the risk; advantage is the same applied to them): armed mobile metal by how soon it can
        # be at each cell, exp(-travel time / REACH_S). 29: the enemy's as this side knows it (seen now or
        # remembered, fading), 30: our side's
        em = ~mstatic & (self.d_g[md] > 0)
        self._reach(grid, 29, mx[em], mz[em], (mmetal * fade)[em], self.d_speed[md][em])
        sel = friend & built & (cls != 0) & (self.d_g[d] > 0)
        self._reach(grid, 30, x[sel], z[sel], metal[sel], self.d_speed[d][sel])
        if DEFCOV:
            kd = mstatic & (self.d_g[md] > 0)
            self._splat_disk(grid, 31, mx[kd], mz[kd], np.ones(kd.sum(), np.float32), self.d_range[md][kd])
            grid[31] = np.minimum(grid[31], 1)

        # tokens: own focus units, the most valuable first
        ti = np.where(mine & np.isin(cls, FOCUS) & built)[0]
        ti = ti[np.argsort(-metal[ti], kind="stable")][:None if BLOCKS else MAX_TOKENS]
        rows = idx[ti]
        tok = np.zeros((len(ti), TOKEN_F), np.float32)
        for j, c in enumerate(FOCUS):
            tok[:, j] = cls[ti] == c
        dd = d[ti]
        tok[:, 4] = np.log1p(self.d_metal[dd])
        tok[:, 5] = np.log1p(self.d_hp[dd])
        tok[:, 6] = self.d_speed[dd] / 100
        tok[:, 7] = self.d_range[dd] / 1000
        tok[:, 8] = np.log1p(self.d_g[dd])
        tok[:, 9] = np.log1p(self.d_a[dd])
        tok[:, 10] = u[rows, 4] / max(self.mapx, 1)
        tok[:, 11] = u[rows, 5] / max(self.mapz, 1)
        tok[:, 12] = u[rows, 6] / 100
        tok[:, 13] = u[rows, 7] / 100
        tok[:, 14] = u[rows, 8]
        cmd = u[rows, 11].astype(np.int64)
        slot = np.array([CMD_SLOTS.get(int(c), 5) for c in cmd], dtype=np.int64)
        tok[np.arange(len(ti)), 15 + slot] = 1
        has_t = u[rows, 12] >= 0
        tok[:, 21] = has_t
        tok[:, 22] = np.where(has_t, (u[rows, 12] - u[rows, 4]) / 2000, 0)
        tok[:, 23] = np.where(has_t, (u[rows, 13] - u[rows, 5]) / 2000, 0)
        tok[:, 24] = self.d_sight[dd] / 1000
        tok[:, 25] = self.d_radar[dd] / 1000
        tok[:, 26] = (cls[ti] == 3) & (self.d_range[dd] > 700)
        tok[:, 27] = 1
        # 42-46 (his 11-19, navy): where it can go -- land, water surface, under water, steepest slope, wading depth
        tok[:, 42:47] = self.d_move[dd]
        tok[:, TOKEN_BASE:TOKEN_BASE + STAT_F] = self.d_stat[dd]
        etok = self._enemy_tokens(mx, mz, md, mage, mstatic, mvx, mvz)
        task = self._task_features(tok, self.uid[rows], u[rows, 4], u[rows, 5], f)
        self._fight_features(tok, rows, idx, f, friend, vis, mobile_army & built, metal)

        scal = np.array([f / 30 / 60 / 30, math.log1p(metal[mine & mobile_army].sum()) / 10,
                         math.log1p(metal[vis & (cls != 0)].sum()) / 10, self.mapx / 16000, self.mapz / 16000,
                         len(ti) / 100,
                         # income in metal/s (economy.py): ours from our finished economy buildings, theirs from their
                         # economy buildings as last seen (11-19 reviews: players read the resource bar)
                         math.log1p(self.d_income[d][mine & (cls == 0) & built].sum()) / 5,
                         math.log1p(self.d_income[md][mstatic].sum()) / 5,
                         # the player's skill (AlphaStar's MMR input; 11-25: the model stood its army like the bottom
                         # quartile, 17-23% in their half vs Q2-Q4's 27-36%): learned from every player, asked for a
                         # rating in play (serve --skill). Unknown (AIs, unrated) is its own case
                         float(self.skill.get(team, -1.0) >= 0.0), max(self.skill.get(team, -1.0), 0.0) / 50], np.float32)
        if BAL:
            grid[BAL_C:BAL_C + 3] = balance.planes_local(self, team, f, G)
        if COMMIT:
            sel = mine & mobile_army & built & ((self.d_g[d] + self.d_a[d]) > 0) & (u[idx, 12] >= 0)
            self._splat(grid, COMMIT_C, u[idx, 12][sel], u[idx, 13][sel], metal[sel])
            grid[COMMIT_C] = np.log1p(grid[COMMIT_C])
        if LOSSMEM:
            lr = self._loss_rows()
            lo, hi = np.searchsorted(lr[:, 0], [f - LOSS_S[1] * 30, f], "right")
            r = lr[lo:hi]
            r = r[(r[:, 1] == ally) & np.where(r[:, 5] == team, r[:, 6] > 0, r[:, 7] > 0)]
            for c_, s_ in enumerate(LOSS_S):
                q = r[r[:, 0] > f - s_ * 30]
                self._splat(grid, LOSS_C + c_, q[:, 2], q[:, 3], q[:, 4])
                grid[LOSS_C + c_] = np.log1p(grid[LOSS_C + c_])
        if ECO:
            scal = np.concatenate([scal, self._eco_inputs(team, f, grid, mine, cls, d, x, z, u[idx, 9])])
        if HIST:
            scal = np.concatenate([scal, self._hist_inputs(team, f)])

        # labels
        act = np.zeros(len(ti), np.float32)
        kind = np.full(len(ti), -1, np.int64)
        tcell = np.full(len(ti), -1, np.int64)
        toff = np.zeros((len(ti), 2), np.float32)
        wt = np.zeros(len(ti), np.float32)
        # no rating weight (his 11-21: "even good players play bad sometimes, and bad players good ... learn from the
        # best moments"): over 240 player-games the rating explained 1% of the spread in a game's 60-s trade (corr
        # -0.05), while the old weight clip((OS-15)/20, .25, 2) gave a best moment at OS 30-35 0.99 and at 45+ 2.38.
        # The order's own score (f_w, dec_score) weighs the moment
        w_r = self.e5_weight(team, f) if E5_PATH else 1.0
        uids = self.uid[rows]
        pos = {int(v): j for j, v in enumerate(uids)}
        decided = self.dec_by.get((team, f // STEP), [])
        for i in decided:
            row = self.decisions[i]
            j = pos.get(int(row[3]))
            if j is None:
                continue
            act[j] = 1
            kind[j] = int(row[4])
            tx, tz = float(row[5]), float(row[6])
            gx, gz = tx / max(self.mapx, 1) * G, tz / max(self.mapz, 1) * G
            cx, cz = int(np.clip(gx, 0, G - 1)), int(np.clip(gz, 0, G - 1))
            tcell[j] = cz * G + cx
            toff[j] = (np.clip(gx - cx, 0, 1), np.clip(gz - cz, 0, 1))
            wt[j] = math.exp(0.5 * float(np.clip(self.dec_score[i], -2, 2)))
        fl = self._force_labels(task, u[rows, 4], u[rows, 5], uids, pos, decided, grid, f, defs=dd)
        if BLOCKS:
            fl["block"] = blocks_at(fl["joint"], u[rows, 4], u[rows, 5], uids, limit=block_limit())
        if ATTN and "force" in fl:
            near = force_near(fl["force"], len(fl["f_click"]), u[rows, 4], u[rows, 5], etok, self.mapx, self.mapz,
                              ATTN_TABLE["near_r"]) if ATTN_TABLE else None
            fl["f_attn"] = attn_weights(fl["force"], fl["f_click"], bool(self.is_ai.get(team, False)), f / 1800.0, near)
            # the weight a no-click on each force would carry, click or not: the teacher's act target is shifted by it
            fl["f_attn_t"] = attn_weights(fl["force"], np.zeros_like(fl["f_click"]), bool(self.is_ai.get(team, False)),
                                          f / 1800.0, near)
        if GLAYER and "force" in fl:
            fl.update(front.example_inputs(self, team, f, u[rows, 4], u[rows, 5], fl["force"], len(fl["f_click"]),
                                              (mx, mz, md, mage, mstatic)))
        # (his 11-21: players assume where the enemy base is and that they hold the spots around it) where the enemy's
        # economy stands now, seen or not: a label from the replay's truth, never an input
        b_eco = np.zeros((1, G, G), np.float32)
        sel = foe & built & (cls == 0) & self.d_eco[d]
        self._splat(b_eco, 0, x[sel], z[sel], np.ones(sel.sum(), np.float32))
        return {"grid": grid, "tok": tok, "etok": etok, "scal": scal, "act": act, "kind": kind, "tcell": tcell, "toff": toff,
                "w_out": wt, "w_rating": w_r, "uid": uids, "revealed": np.zeros(len(ti), bool), **fl,
                "v_t": self.value_labels(team, f), "b_eco": np.minimum(b_eco[0], 1.0),
                **({"e2": self.e2_labels(team, f, len(ti))} if E2 else {}),
                **({"att": self.att_labels(team, f)} if HIST and not getattr(self, "is_live", False) else {}),
                # quiet steps are sampled at neg_share: each stands for 1 / neg_share of them in the act loss, so the
                # chance of a new order matches the players' per-step rate (11-19 review: 2.4x too high otherwise)
                "w_act": 1.0 if decided else 1.0 / max(getattr(self, "neg_share", 1.0), 1e-3)}


    def _enemy_tokens(self, mx, mz, md, mage, mstatic, mvx, mvz):
        """One token per enemy unit this side sees now or remembers (_memory's rows, the last _memory call): its stats,
        class, where it is (x, z as map shares), velocity, age (fading over a minute), in sight now, radar only now,
        a building, health while in sight (-1 otherwise), metal. In sight first, then by metal x freshness; at most
        MAX_ETOKENS. Hidden information stays out: what _memory holds is what the side saw (types only once seen)."""
        insight, hp, _ = getattr(self, "_mem_last", (np.zeros(0, bool), np.zeros(0), np.zeros(0, np.int64)))
        n = len(mx)
        if not n or len(insight) != n:
            return np.zeros((0, E_TOKEN_F), np.float32)
        metal = self.d_metal[md]
        now = mage < 0.5   # its latest sample is this step (samples come every STEP frames)
        vis_now = now & insight
        fade = np.where(mstatic, 1.0, np.exp(-mage / 60.0))
        order = np.lexsort((-(metal * fade), ~vis_now))
        order = order if BLOCKS else order[:MAX_ETOKENS]
        e = np.zeros((len(order), E_TOKEN_F), np.float32)
        e[:, :STAT_F] = self.d_stat[md[order]]
        b = STAT_F
        cls = self.d_cls[md[order]]
        for c in range(8):
            e[:, b + c] = cls == c
        e[:, b + 8] = mx[order] / max(self.mapx, 1)
        e[:, b + 9] = mz[order] / max(self.mapz, 1)
        e[:, b + 10] = mvx[order] / 100
        e[:, b + 11] = mvz[order] / 100
        e[:, b + 12] = fade[order]
        e[:, b + 13] = vis_now[order]
        e[:, b + 14] = now[order] & ~insight[order]
        e[:, b + 15] = mstatic[order]
        e[:, b + 16] = np.where(vis_now[order], hp[order], -1.0)
        e[:, b + 17] = np.log1p(metal[order]) / 10
        if DEFCOV:
            kd = np.nonzero(mstatic & (self.d_g[md] > 0))[0]
            if len(kd) and len(order):
                d2 = (mx[order][:, None] - mx[kd][None]) ** 2 + (mz[order][:, None] - mz[kd][None]) ** 2
                cov = (d2 <= self.d_range[md[kd]][None] ** 2) & (order[:, None] != kd[None])
                e[:, b + 18] = mstatic[order] & cov.any(1)
        return e

    def _memory(self, k, f, ally):
        if not hasattr(self, "_vis"):
            self._vis = {}
        if k not in self._vis:
            u = self.units
            bits = (u[:, 10].astype(np.int64) >> (2 * k)) & 3
            foe = (self.ually != ally) & (self.ually >= 0)
            # a radar contact's type is known only once it has been in sight (a blip shows nothing else; no hidden
            # information): radar-only samples count from the unit's first sighting on
            seen = foe & ((bits & 1) > 0)
            uq, at = np.unique(self.uid[seen], return_index=True)  # frames ascend: the first row is the first sighting
            ff = self.frames[seen][at]
            pos_ = np.clip(np.searchsorted(uq, self.uid), 0, max(len(uq) - 1, 0))
            known = (len(uq) > 0) & (uq[pos_] == self.uid) & (self.frames >= ff[pos_]) if len(uq) else                 np.zeros(len(self.uid), bool)
            m = foe & (((bits & 1) > 0) | ((bits > 0) & known))
            # in sight at that sample, and its health then (a player sees a health bar only in sight)
            self._vis[k] = (self.frames[m], self.uid[m], u[m, 4], u[m, 5], self.udef[m], self.ucls[m] == 0,
                            u[m, 6], u[m, 7], (bits[m] & 1) > 0, np.where((bits[m] & 1) > 0, u[m, 8], -1.0))
        fr, ui, x, z, d, st, vx, vz, insight, hp = self._vis[k]
        lo = np.searchsorted(fr, f - MEMORY_S * 30)
        hi = np.searchsorted(fr, f, "right")
        # buildings remembered for the whole game
        sl = np.concatenate([np.where(st[:lo])[0], np.arange(lo, hi)])
        if not len(sl):
            e = np.zeros(0)
            self._mem_last = (np.zeros(0, bool), e, np.zeros(0, np.int64))
            return e, e, np.zeros(0, np.int64), e, np.zeros(0, bool), e, e
        rev = sl[::-1]
        _, first = np.unique(ui[rev], return_index=True)
        keep = rev[first]
        keep = keep[~self._absent_now(k, f, ui[keep], fr[keep], st[keep], x[keep], z[keep])]
        age = (f - fr[keep]) / 30.0
        # for the enemy tokens (_enemy_tokens): in sight at its last sample, health then, its id
        self._mem_last = (insight[keep], hp[keep], ui[keep])
        return x[keep], z[keep], d[keep], age.astype(np.float32), st[keep], vx[keep], vz[keep]

    def _absent_cached(self):
        """absence_marks over the whole game, read from a sidecar beside the npz when one matches it (the marks depend
        on the game alone, and computing them was half of a data worker's time). BARAI_ABSENT_CACHE=0 skips it."""
        if getattr(self, "path", None) is None:   # a live game (serve): no file to keep it beside
            u = self.units
            return absence_marks(self.frames, self.uid, u[:, 4], u[:, 5], u[:, 10].astype(np.int64),
                                 self.ually, self.ucls == 0, self.d_sight[self.udef], list(self.allies))
        st = self.path.stat()
        tag = np.array([st.st_size, st.st_mtime_ns, int(ABSENT_SIGHT * 1e6)], np.int64)
        side = self.path.with_suffix(".absent1.cache")
        use = os.environ.get("BARAI_ABSENT_CACHE", "1") != "0"
        if use and side.exists():
            try:
                with np.load(side) as c:
                    if np.array_equal(c["tag"], tag):
                        keys, cuts, fr = c["keys"], c["cuts"], c["frames"]
                        return {tuple(int(v) for v in keys[i]): fr[cuts[i]:cuts[i + 1]] for i in range(len(keys))}
            except Exception:
                pass
        u = self.units
        out = absence_marks(self.frames, self.uid, u[:, 4], u[:, 5], u[:, 10].astype(np.int64),
                            self.ually, self.ucls == 0, self.d_sight[self.udef], list(self.allies))
        if use:
            keys = np.array(list(out.keys()), np.int64).reshape(-1, 4)
            vals = list(out.values())
            cuts = np.concatenate([[0], np.cumsum([len(v) for v in vals])]).astype(np.int64)
            fr = np.concatenate(vals).astype(np.int64) if vals else np.zeros(0, np.int64)
            tmp = side.with_name(side.name + ".%d.part" % os.getpid())
            try:
                with open(tmp, "wb") as fh:
                    np.savez(fh, tag=tag, keys=keys, cuts=cuts, frames=fr)
                os.replace(tmp, side)
            except OSError:
                try:
                    tmp.unlink()
                except OSError:
                    pass
        return out

    def _absent_now(self, k, f, uids, last, static, xs, zs):
        """Remembered buildings this side has since seen to be gone: a spot in our sight after the building's last
        sample with nothing there (absence_marks). A player sees a building die, or finds the spot empty."""
        drop = np.zeros(len(uids), bool)
        if not ABSENT_ON:
            return drop
        if not hasattr(self, "_absent"):
            self._absent = self._absent_cached()
            for key, v in getattr(self, "_absent_prior", {}).items():
                had = self._absent.get(key)
                self._absent[key] = np.unique(v) if had is None else np.union1d(had, v)
        if not self._absent:
            return drop
        for i in np.nonzero(static)[0]:
            a = self._absent.get((k, int(uids[i]), int(xs[i]), int(zs[i])))
            if a is not None:
                j = int(np.searchsorted(a, f, "right"))
                drop[i] = j > 0 and a[j - 1] > last[i]
        return drop



RECENT_S = 20  # live play keeps every sample this long; older ones only as memory reads them (fold_history)
ABSENT_SIGHT = 0.7  # share of a unit's sight radius trusted as clear ground (terrain hides some of the rest)
# forgetting buildings seen gone (todo/armynet-objectives.md B, 11-27): on with BARAI_ABSENT=1 in training and serve
# alike until it is measured; parity.py proves the two agree either way
ABSENT_ON = os.environ.get("BARAI_ABSENT", "") == "1"


def absence_marks(frames, uid, x, z, bits, row_ally, row_static, row_sight, allies, known=None):
    """{(side index k, building uid, x, z): sorted frames at which one of that side's units had the building's spot
    within ABSENT_SIGHT of its sight radius and the building was not seen there}. Game._memory forgets a remembered
    building once such a frame is newer than its last sighting: what a player sees when a building dies in view or a
    scout finds its spot empty. Keyed by position too: the engine reuses a dead unit's id. `known` ({k: {(uid, x, z)}})
    adds buildings remembered from earlier rows (serve's folded store). Training reads it over the whole game, serve
    and parity over each folded chunk (fold_history) and the rows it keeps; the rule (a mark counts only when newer
    than the last sighting) makes the two agree."""
    out = {}
    for k, ally in enumerate(allies):
        b = (bits >> (2 * k)) & 3
        seen = row_static & (row_ally != ally) & (row_ally >= 0) & (b > 0)
        su = uid[seen].astype(np.int64)
        sx, sz = x[seen].astype(np.int64), z[seen].astype(np.int64)
        sf = frames[seen]
        pos = set((known or {}).get(k, set()))
        pos.update(zip(su.tolist(), sx.tolist(), sz.tolist()))
        # whole seconds only: older recordings sample once a second and training fills the steps between
        # (_fill_steps), which live play never has
        own = (row_ally == ally) & (row_sight > 0) & (frames % 30 == 0)
        if not pos or not own.any():
            continue
        o = np.argsort(x[own], kind="stable")
        of, ox, oz, orr = frames[own][o], x[own][o], z[own][o], (row_sight[own] * ABSENT_SIGHT)[o]
        maxr = float(orr.max())
        # every building at once (L9: the loop over remembered buildings was 14 ms a decision late), the same test in
        # the same dtypes: pairs of (building, own sample in its x window), kept within sight, unique frames each
        pl = list(pos)
        px = np.array([p[1] for p in pl], np.int64)
        pz = np.array([p[2] for p in pl], np.int64)
        # own samples bucketed on a grid of maxr: a sample within sight of a building is in its cell or a neighbour
        cs = max(maxr, 1.0)
        W = int(max(float(ox.max()), float(px.max())) // cs) + 3
        ock = (np.floor(oz / cs).astype(np.int64) + 1) * W + np.floor(ox / cs).astype(np.int64) + 1
        oo = np.argsort(ock, kind="stable")
        ock = ock[oo]
        bcx = np.floor(px / cs).astype(np.int64) + 1
        bcz = np.floor(pz / cs).astype(np.int64) + 1
        los, cnts = [], []
        for dzc in (-1, 0, 1):
            base = (bcz + dzc) * W + bcx
            lo = np.searchsorted(ock, base - 1)
            hi = np.searchsorted(ock, base + 2)
            los.append(lo)
            cnts.append(np.maximum(hi - lo, 0))
        lo, cnt = np.concatenate(los), np.concatenate(cnts)
        if not cnt.sum():
            continue
        bi = np.tile(np.arange(len(pl)), 3)
        bi = np.repeat(bi, cnt)
        oi = oo[np.arange(int(cnt.sum())) - np.repeat(np.cumsum(cnt) - cnt, cnt) + np.repeat(lo, cnt)]
        dt = (ox[:0] - 1).dtype
        m = (ox[oi] - px.astype(dt)[bi]) ** 2 + (oz[oi] - pz.astype(dt)[bi]) ** 2 <= orr[oi] ** 2
        bi, fr = bi[m], of[oi[m]].astype(np.int64)
        # the building's own sightings at that spot remove those frames
        idx = {p: n for n, p in enumerate(pl)}
        hb = np.array([idx.get(t, -1) for t in zip(su.tolist(), sx.tolist(), sz.tolist())], np.int64)
        span = int(max(fr.max(initial=0), sf.max(initial=0))) + 1
        key = np.unique(bi * span + fr)
        if (hb >= 0).any():
            key = key[~np.isin(key, hb[hb >= 0] * span + sf[hb >= 0].astype(np.int64))]
        kb, kf = key // span, key % span
        cut = np.searchsorted(kb, np.arange(len(pl) + 1))
        for n in np.nonzero(cut[1:] > cut[:-1])[0]:
            B, bx, bz = pl[n]
            out[(k, int(B), int(bx), int(bz))] = kf[cut[n]:cut[n + 1]]
    return out


def absence_ctx(defs, teams, allies):
    """What fold_history needs to mark absences: the team -> alliance lookup, and per def whether it is a building and
    its sight (the defs and teams arrays as Game.live takes them)."""
    defs = np.asarray(defs)
    nd = int(defs[:, 0].max()) + 1 if len(defs) else 1
    static, sight = np.zeros(nd, bool), np.zeros(nd, np.float32)
    static[defs[:, 0].astype(np.int64)] = defs[:, 1] == 0
    sight[defs[:, 0].astype(np.int64)] = defs[:, 8]
    teams = np.asarray(teams)
    lut = np.full(int(teams[:, 0].max()) + 1 if len(teams) else 1, -9, np.int64)
    for t in teams:
        if t[0] >= 0:
            lut[int(t[0])] = int(t[1])
    return {"lut": lut, "static": static, "sight": sight, "allies": [int(a) for a in allies]}


def base_axis(grid, sx, sz, mapx, mapz):
    """How far forward a point is: 0 at our buildings' centre, 1 at theirs (the enemy buildings the side has seen; the
    mirror of ours through the map centre when it has seen none)."""
    def centre(ch):
        w = np.expm1(np.clip(ch, 0, 20))
        if w.sum() <= 0:
            return None
        zz, xx = np.mgrid[0:G, 0:G]
        return ((xx + .5) * w).sum() / w.sum() * sx, ((zz + .5) * w).sum() / w.sum() * sz
    own = centre(grid[3]) or (mapx / 2, mapz / 2)
    foe = centre(grid[8]) or (mapx - own[0], mapz - own[1])
    ax, az = foe[0] - own[0], foe[1] - own[1]
    n2 = max(ax * ax + az * az, 1.0)
    return lambda x, z: ((x - own[0]) * ax + (z - own[1]) * az) / n2


def face_dir(grid, x, z, sx, sz, axis, reach=2500.0, point=False):
    """What a line at (x, z) faces: the enemy near it, the first of seen units (7), remembered buildings (8),
    remembered ground guns (11) found within reach, 1/d weighted; else the axis. A unit vector; with `point`, also
    the weighted centre of what it faces (None on the axis fallback), which serve's range arcs stand around.
    (As the line-angle label's reference, face-1, 11-21: level with the axis in gate 3, 6/6 and 5/5, the angle
    not learned; dropped.)"""
    zz, xx = np.mgrid[0:G, 0:G]
    dx, dz = (xx + .5) * sx - x, (zz + .5) * sz - z
    d2 = dx * dx + dz * dz
    near = (d2 < reach * reach) & (d2 > 1)
    for ch in (7, 8, 11):
        m = near & (grid[ch] > 0)
        if m.any():
            w = grid[ch][m] / d2[m]
            vx, vz = float((w * dx[m]).sum()), float((w * dz[m]).sum())
            n = (vx * vx + vz * vz) ** 0.5
            if n > 0:
                if point:
                    return vx / n, vz / n, x + float((w * dx[m]).sum() / w.sum()), z + float((w * dz[m]).sum() / w.sum())
                return vx / n, vz / n
    h = 64.0
    vx, vz = float(axis(x + h, z)) - float(axis(x - h, z)), float(axis(x, z + h)) - float(axis(x, z - h))
    n = (vx * vx + vz * vz) ** 0.5
    v = (vx / n, vz / n) if n > 0 else (1.0, 0.0)
    return v + (None, None) if point else v


def fold_history(store, old, n_allies, ctx=None):
    """Live play keeps every sample for RECENT_S (health 5 s back, losses 10 s back, hits 10 s); past that only what
    Game._memory reads: per side index k, each unit's last row that side saw (sight or radar) -- enemy buildings all
    game, movers while within MEMORY_S (history_rows drops older) -- and each unit's first sighting by that side (a
    radar contact's type counts as known from then on). serve.py and parity.py both use this, so parity proves it.
    With `ctx` (absence_ctx), also the newest frame each side saw a remembered building's spot empty (absence_marks),
    kept as ("absent", k, uid, x, z) and handed to Game.live by absent_of."""
    bits = old[:, 10].astype(np.int64)
    if ctx is not None and len(old):
        d = np.clip(old[:, 2].astype(np.int64), 0, len(ctx["static"]) - 1)
        t = old[:, 3].astype(np.int64)
        row_ally = np.where(t >= 0, ctx["lut"][np.clip(t, 0, len(ctx["lut"]) - 1)], -9)
        known = {}
        for key, r in store.items():
            if len(key) == 2 and ctx["static"][min(int(r[2]), len(ctx["static"]) - 1)]:
                known.setdefault(key[0], set()).add((int(r[1]), int(r[4]), int(r[5])))
        marks = absence_marks(old[:, 0].astype(np.int64), old[:, 1].astype(np.int64), old[:, 4], old[:, 5], bits,
                              row_ally, ctx["static"][d], ctx["sight"][d], ctx["allies"], known)
        for mk, fs in marks.items():
            key = ("absent",) + mk
            store[key] = max(store.get(key, -1), int(fs[-1]))
    for k in range(n_allies):
        b = (bits >> (2 * k)) & 3
        for r in old[b > 0]:
            store[(k, int(r[1]))] = r
        for r in old[(b & 1) > 0]:
            store.setdefault(("seen", k, int(r[1])), r)
    return store


def absent_of(store):
    """fold_history's absence marks as Game.live takes them: {(k, uid, x, z): newest frame}."""
    return {key[1:]: v for key, v in store.items() if key[0] == "absent"}


def history_rows(store, recent, f, static_defs):
    """The folded store and the recent samples, as one units array: last sightings of movers only while within
    MEMORY_S (with one 30-frame sample of slack, whose filled steps can fall inside it), buildings and first sightings
    whatever their age (a radar contact's type stays known)."""
    rows = {k_: v for k_, v in store.items() if k_[0] != "absent"}
    if rows:
        first = np.array([k_[0] == "seen" for k_ in rows], bool)
        kept = np.array(list(rows.values()), np.float32)
        old_mover = (kept[:, 0] < f - MEMORY_S * 30 - 30) & ~np.isin(kept[:, 2].astype(np.int64), static_defs)
        kept = kept[first | ~old_mover]
    else:
        kept = np.zeros((0, recent.shape[1] if recent.ndim == 2 else 14), np.float32)
    return np.concatenate([kept, recent]) if len(recent) else kept


def reveal(ex, rng):
    """Rounds (his 11-19: "we chase their raiders with more than we need to"): a random share of the units the player
    ordered this second are shown as already decided -- columns 36-38: ordered, and where (x, z from the unit, /2000)
    -- and are left out of the loss; the model learns the others' orders given theirs (who already went for the
    raider, who was just sent deep). serve.py decides in rounds the same way. Training only.
    The shown units are a random share of ALL units, column 47 marking each as decided (11-20: drawn from the ordered
    ones only, "nobody shown" meant a quiet step and taught a 0.6% order rate against the players' 5.1%; live, the
    first round shows nobody, so the model barely ordered)."""
    share = rng.random()
    if "force" in ex and len(ex["force"]):
        # whole forces are shown (11-20 review: showing single units masked any force with one shown member, so a
        # 7-unit force kept its label 1 time in 8); serve decides forces in rounds the same way
        nf = int(ex["force"].max()) + 1
        picked = np.array([rng.random() < share for _ in range(nf)])
        shown = np.where(picked[ex["force"]])[0]
    else:
        shown = np.where([rng.random() < share for _ in range(len(ex["act"]))])[0]
    if not len(shown):
        return ex
    tok = ex["tok"].copy()
    tok[shown, 47] = 1
    G_ = G
    for j in shown[ex["act"][shown] > 0]:
        c = ex["tcell"][j]
        tx = (c % G_ + ex["toff"][j, 0]) / G_
        tz = (c // G_ + ex["toff"][j, 1]) / G_
        tok[j, 36] = 1
        tok[j, 37] = (tx - tok[j, 10]) * ex["scal"][3] * 16000 / 2000
        tok[j, 38] = (tz - tok[j, 11]) * ex["scal"][4] * 16000 / 2000
    rev = ex["revealed"].copy()
    rev[shown] = True
    out = dict(ex)
    out.update(tok=tok, revealed=rev)
    if "force" in ex:
        # a shown force has its click in the inputs: not a force label this time
        fm = ex["f_mask"].copy()
        fm[np.unique(ex["force"][shown])] = False
        out["f_mask"] = fm
    return out


def mirror(ex, fx, fz):
    """The example on the map mirrored left-right (fx) and/or top-bottom (fz): training only (11-19 overnight: the
    held-out place error rose 597 -> ~700 while the training loss fell -- ~300 duels memorized). Positions, headings,
    targets and the place labels follow the flip; the position layers are laid anew in the mirrored frame."""
    if not (fx or fz):
        return ex
    g = ex["grid"]
    tok = ex["tok"].copy()
    tcell, toff = ex["tcell"].copy(), ex["toff"].copy()
    has = tcell >= 0
    cx, cz = tcell % G, tcell // G
    if fx:
        g = g[:, :, ::-1]
        tok[:, 10] = 1 - tok[:, 10]
        tok[:, 12] = -tok[:, 12]
        tok[:, 22] = -tok[:, 22]
        tok[:, 31] = -tok[:, 31]
        tok[:, 37] = -tok[:, 37]
        tok[:, 33] = -tok[:, 33]
        cx = G - 1 - cx
        toff[:, 0] = np.where(has, 1 - toff[:, 0], toff[:, 0])
    if fz:
        g = g[:, ::-1, :]
        tok[:, 11] = 1 - tok[:, 11]
        tok[:, 13] = -tok[:, 13]
        tok[:, 23] = -tok[:, 23]
        tok[:, 32] = -tok[:, 32]
        tok[:, 38] = -tok[:, 38]
        tok[:, 34] = -tok[:, 34]
        cz = G - 1 - cz
        toff[:, 1] = np.where(has, 1 - toff[:, 1], toff[:, 1])
    g = np.ascontiguousarray(g)
    if fx:
        g[20] = -g[20]
    if fz:
        g[21] = -g[21]
    g[16] = np.linspace(0, 1, G)[None, :]
    g[17] = np.linspace(0, 1, G)[:, None]
    out = dict(ex)
    out.update(grid=g, tok=tok, tcell=np.where(has, cz * G + cx, -1), toff=toff)
    if "etok" in ex and len(ex["etok"]):
        e = ex["etok"].copy()
        b = STAT_F
        if fx:
            e[:, b + 8] = 1 - e[:, b + 8]
            e[:, b + 10] = -e[:, b + 10]
        if fz:
            e[:, b + 9] = 1 - e[:, b + 9]
            e[:, b + 11] = -e[:, b + 11]
        out["etok"] = e
    if "b_eco" in ex:
        be = ex["b_eco"]
        be = be[:, ::-1] if fx else be
        be = be[::-1, :] if fz else be
        out["b_eco"] = np.ascontiguousarray(be)
    if "force" in ex:
        fc, fo, fg, fs = ex["f_cell"].copy(), ex["f_off"].copy(), ex["f_goal"].copy(), ex["f_shape"].copy()
        hc, hg = fc >= 0, fg >= 0
        if fx:
            fc = np.where(hc, fc // G * G + (G - 1 - fc % G), fc)
            fg = np.where(hg, fg // G * G + (G - 1 - fg % G), fg)
            fo[:, 0] = np.where(hc, 1 - fo[:, 0], fo[:, 0])
            fs[:, 2] = -fs[:, 2]   # a reflection turns the line's angle to the enemy direction the other way
        if fz:
            fc = np.where(hc, (G - 1 - fc // G) * G + fc % G, fc)
            fg = np.where(hg, (G - 1 - fg // G) * G + fg % G, fg)
            fo[:, 1] = np.where(hc, 1 - fo[:, 1], fo[:, 1])
            fs[:, 2] = -fs[:, 2]
        out.update(f_cell=fc, f_off=fo, f_goal=fg, f_shape=fs)
    if "o_cell" in ex:
        oc = ex["o_cell"].copy()
        ho = oc >= 0
        if fx:
            oc = np.where(ho, oc // G * G + (G - 1 - oc % G), oc)
        if fz:
            oc = np.where(ho, (G - 1 - oc // G) * G + oc % G, oc)
        out["o_cell"] = oc
    if "front" in ex:
        out["front"], out["f_front"] = front.mirror(ex["front"], ex["f_front"], fx, fz)
    return out


def pack_blocks(block, width=MAX_TOKENS):
    """model.blocked_units's pack from per-unit blocks (B, n), -1 for padding: (P, width) indices into the flattened
    (B * n) units, each row one block's units in token order and -1 after them, and (P,) each block's batch row. The
    rows are `width` wide (the unblocked model's token width), so one block per state is its unblocked call exactly."""
    block = np.asarray(block)
    B, n = block.shape
    rows, pb = [], []
    for b in range(B):
        for k in np.unique(block[b][block[b] >= 0]):
            j = np.flatnonzero(block[b] == k)
            if len(j) > width:
                raise ValueError("a block of %d units is wider than %d" % (len(j), width))
            r = np.full(width, -1, np.int64)
            r[:len(j)] = b * n + j
            rows.append(r)
            pb.append(b)
    return (np.array(rows, np.int64).reshape(-1, width), np.array(pb, np.int64))


def collate(batch, numpy=False):
    """numpy=True: arrays, no torch (serve.py on ONNX Runtime)."""
    n =max(1, max(len(b["tok"]) for b in batch))
    B = len(batch)
    tok = np.zeros((B, n, TOKEN_F), np.float32)
    mask = np.zeros((B, n), bool)
    act = np.zeros((B, n), np.float32)
    kind = np.full((B, n), -1, np.int64)
    tcell = np.full((B, n), -1, np.int64)
    toff = np.zeros((B, n, 2), np.float32)
    w_out = np.zeros((B, n), np.float32)
    w_r = np.zeros((B,), np.float32)
    w_a = np.ones((B,), np.float32)
    lossmask = np.zeros((B, n), bool)
    ne = max([len(b["etok"]) for b in batch if "etok" in b] or [0])
    etok = np.zeros((B, max(ne, 1), E_TOKEN_F), np.float32)
    emask = np.zeros((B, max(ne, 1)), bool)
    for i, b in enumerate(batch):
        e = b.get("etok")
        if e is not None and len(e):
            etok[i, :len(e), :e.shape[1]], emask[i, :len(e)] = e, True
    for i, b in enumerate(batch):
        m = len(b["tok"])
        tok[i, :m, :b["tok"].shape[1]], mask[i, :m] = b["tok"], True
        act[i, :m], kind[i, :m], tcell[i, :m], toff[i, :m], w_out[i, :m] = b["act"], b["kind"], b["tcell"], b["toff"], b["w_out"]
        w_r[i] = b["w_rating"]
        w_a[i] = b.get("w_act", 1.0)
        lossmask[i, :m] = ~b.get("revealed", np.zeros(m, bool))
    T = (lambda x: x) if numpy else __import__("torch").from_numpy
    return {"grid": T(np.stack([b["grid"] for b in batch])), "scal": T(np.stack([b["scal"] for b in batch])),
            "tok": T(tok), "mask": T(mask), "etok": T(etok), "emask": T(emask),
            "act": T(act), "kind": T(kind), "tcell": T(tcell), "toff": T(toff),
            "w_out": T(w_out), "w_rating": T(w_r), "w_act": T(w_a), "lossmask": T(lossmask), **_collate_forces(batch, n, numpy),
            **({"ttgt": T(np.stack([np.pad(b["ttgt"], (0, n - len(b["ttgt"])), constant_values=-1)
                                    for b in batch]))} if all("ttgt" in b for b in batch) else {}),
            **({"v_t": T(np.stack([b["v_t"] for b in batch]))} if all("v_t" in b for b in batch) else {}),
            **({"b_eco": T(np.stack([b["b_eco"] for b in batch]))} if all("b_eco" in b for b in batch) else {}),
            **({"e2": T(np.stack([b["e2"] for b in batch]))} if all("e2" in b for b in batch) else {}),
            **({"att": T(np.stack([b["att"] for b in batch]))} if all("att" in b for b in batch) else {}),
            **({"oo": T(np.stack([b["oo"] for b in batch]))} if all("oo" in b for b in batch) else {}),
            **({"front": T(np.stack([b["front"] for b in batch]))} if all("front" in b for b in batch) else {}),
            **({"joint": T(np.stack([np.pad(b["joint"], (0, n - len(b["joint"])), constant_values=-1)
                                     for b in batch]))} if all("joint" in b for b in batch) else {}),
            **({"pack": tuple(T(v) for v in pack_blocks(np.stack([np.pad(b["block"], (0, n - len(b["block"])),
                                                                        constant_values=-1) for b in batch])))}
               if all("block" in b for b in batch) else {})}


def _collate_forces(batch, n, numpy=False):
    """Force labels padded to the most forces in the batch; force index -1 on padding and units of no force."""
    if not all("force" in b for b in batch):
        return {}
    B = len(batch)
    nf = max(1, max(len(b["f_click"]) for b in batch))
    force = np.full((B, n), -1, np.int64)
    out = {"f_click": np.zeros((B, nf), np.float32), "f_kind": np.full((B, nf), -1, np.int64),
           "f_cell": np.full((B, nf), -1, np.int64), "f_off": np.zeros((B, nf, 2), np.float32),
           "f_spread": np.zeros((B, nf), np.float32), "f_shape": np.zeros((B, nf, 3), np.float32),
           "f_w": np.zeros((B, nf), np.float32), "f_neg": np.zeros((B, nf), np.float32), "f_raw": np.zeros((B, nf), np.float32), "f_contact": np.zeros((B, nf), np.float32),
           "f_goal": np.full((B, nf), -1, np.int64),
           "f_mask": np.zeros((B, nf), bool), "f_alive": np.full((B, nf), -1.0, np.float32)}
    if all("o_kind" in b for b in batch):
        out.update({"o_kind": np.full((B, nf), -1, np.int64), "o_cell": np.full((B, nf), -1, np.int64),
                    "o_val": np.full((B, nf, 3), np.nan, np.float32), "o_w": np.zeros((B, nf), np.float32),
                    "o_contact": np.zeros((B, nf), np.float32)})
    if all("f_front" in b for b in batch):
        out["f_front"] = np.zeros((B, nf, front.NF_FORCE), np.float32)
    if all("f_attn" in b for b in batch):
        out["f_attn"] = np.zeros((B, nf), np.float32)
    if all("f_attn_t" in b for b in batch):
        out["f_attn_t"] = np.ones((B, nf), np.float32)
    member = np.full((B, n), -1.0, np.float32)
    for i, b in enumerate(batch):
        force[i, :len(b["force"])] = b["force"]
        if "f_member" in b:
            member[i, :len(b["f_member"])] = b["f_member"]
        k = len(b["f_click"])
        for key in out:
            out[key][i, :k] = b[key]
    T = (lambda x: x) if numpy else __import__("torch").from_numpy
    return {"force": T(force), "f_member": T(member), **{key: T(v) for key, v in out.items()}}


def _rows(path, key="decisions", missing=None):
    """Rows of one array in an npz, read from its header alone; `missing` when the npz has no such array."""
    import zipfile
    with zipfile.ZipFile(path) as z:
        if missing is not None and key + ".npy" not in z.namelist():
            return missing
        f = z.open(key + ".npy")
        v = np.lib.format.read_magic(f)
        hdr = np.lib.format.read_array_header_1_0 if v == (1, 0) else np.lib.format.read_array_header_2_0
        return hdr(f)[0][0]


def find_games(roots):
    """The games <root>/<game>/<game>.npz of each root. Refused (ValueError): a root whose games sit one level deeper
    (a folder of sets: name the sets), a root that mixes the two, and a root where most games have no orders; games
    with none are left out and named (12-05: --own on the own-games root read 18 loose games of 494 for weeks)."""
    out = []
    for r in roots:
        if not r:
            continue
        ok = lambda p: not p.endswith(".part.npz") and not Path(p).name.startswith("rec-")
        d1 = sorted(p for p in glob.glob(str(Path(r) / "*" / "*.npz")) if ok(p))
        d2 = [p for p in glob.glob(str(Path(r) / "*" / "*" / "*.npz")) if ok(p)]
        if d2 and d1:
            raise ValueError("%s mixes %d games in its own folders with %d inside set folders: name the sets" % (
                r, len(d1), len(d2)))
        if d2:
            raise ValueError("%s holds sets (%d games one level deeper): name the set folders, comma-separated" % (
                r, len(d2)))
        empty = []
        for p in d1:
            try:
                if _rows(p) == 0 and _rows(p, "ai_decisions", 0) == 0:
                    empty.append(p)
            except (KeyError, OSError, ValueError):
                pass
        if empty and len(empty) * 2 > len(d1):
            raise ValueError("%s: %d of %d games have no orders" % (r, len(empty), len(d1)))
        if empty:
            print("find_games: %d of %d games in %s have no orders, left out: %s" % (
                len(empty), len(d1), r, ", ".join(Path(p).stem for p in empty[:8])), flush=True)
        drop = set(empty)
        out += [p for p in d1 if p not in drop]
    return out
