#!/usr/bin/env python3
"""The opening model: reads what a player saw (tools/examples.py) and gives the order in parts.

    python tools/opening_net.py train [--init <model.pt>] [--hours 12] [--every 30] [--save 10] [--minutes 8] [--out <dir>] [--ctx]
                                      [--knock 0.3] [--no-pause]   (keep training while his game runs, when he has said so)
    python tools/opening_net.py eval <model.pt> [--split game|map]

Order of the parts (each one sees the ones before it, as the player's choice): act now? -> which own units ->
kind of order -> queue mode -> what to build (scored from each option's stats) -> map cell -> 64-elmo square in
it -> 16-elmo square in that -> facing; or the unit/feature it targets.
Games are split by a hash of their name (game split) or of their map (map split): 1 in 10 held out.
Training starts from --init when given, checks the held-out loss every --every minutes (a snapshot each), and stops
when it levels off (see train). Between checks it saves the weights every --save minutes (save-<step>.pt, no check;
tools/snap_deploy.py makes each a version to play by hand).
"""
import copy
from concurrent.futures import ProcessPoolExecutor
import functools
from collections import Counter
import hashlib
import json
import zipfile
import math
import os
import pickle
import random
import sys
import time
from pathlib import Path

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as Fn

sys.path.insert(0, str(Path(__file__).resolve().parent))
import concepts  # noqa: E402
import examples as ex  # noqa: E402
import machine  # noqa: E402

D = int(os.environ.get("BL_WIDTH", 256))           # 12-21 evening: 128 before (the v8 models and older load with their frozen code)
NK = len(ex.ORDER_KINDS)
NG = 25 + ex.OWNED + ex.RECORD + ex.DOING + ex.STORY_N + ex.AIM_N + ex.AIR           # examples.Game.glob, then Game.owned (12-23) (21 before 12-21 night: + commanders alive)
# the scene's numbers in groups that say one thing (glob, then Game.owned from 25, then Game.record from 55)
SCENE_GROUPS = ([0], [*range(1, 6), 47, 49, 51, 53, *range(55, 63)], [*range(6, 11), 48, 50, 52, 54, *range(63, 71)],     # clock, metal, energy
                list(range(25, 47)), list(range(71, 81)), list(range(81, 92)), [*range(92, 118), *range(267, 267 + ex.AIR)], list(range(118, 132)), list(range(133, 133 + ex.STORY_N)))     # what it owns, fights, value and idleness, the enemy and the map
HIDE_SCENE = 0.15
HEADS = ["act", "sel", "kind", "mode", "state", "what", "cell", "fine", "finer", "face", "tgt", "gap", "dir", "sn", "rad", "rows", "across"]
CTX = [ex.KINDS.index(k) for k in ("feature", "spot", "cell")]   # map context: read by the rest, not updated


def ctx_order(tok):
    """For a context model: the order its tokens go in, the units, history and queue first and the map context
    after (each part in its own order), and how many come first."""
    c = tok[:, CTX].sum(1) > 0
    return np.concatenate([np.nonzero(~c)[0], np.nonzero(c)[0]]), int((~c).sum())


# Our own games against BARb (12-25, apexearth's yes; tools/own_lessons.py makes them, views named own_<game>): a moment is shown by how its 2-minute stretch
# went, the change in the chance to win: over WENT_WELL twice, in between half the time, worse than -WENT_WELL or in the first three minutes never.
OWN_LESSONS, WENT_WELL, OWN_SHOWN = Path("G:/bar-ai-archive/own-lessons"), 0.05, (0.0, 0.5, 2.0)
DECIDED = 0.05


def own_times(stem, frames):
    """Per frame of one of our own games: how often to show it. None for a player's game."""
    if not stem.startswith("own_"):
        return None
    out = np.zeros(len(frames))
    f = np.asarray(frames, float)
    j = json.loads((OWN_LESSONS / (stem + ".json")).read_text())
    if not j.get("fit"):
        raise ValueError("%s has not passed tools/own_lessons.py check" % stem)
    end = max((b for _, b, _, _ in j["stretches"]), default=0)
    for a, b, p, d in j["stretches"]:
        # decided already (DECIDED) and nothing changed: the score cannot tell good play from bad there; how a won game was brought to its end is worth a look
        k = 2 if d > WENT_WELL else 1 if j["won"] and b > end - 4 * 60 * ex.FPS and d >= -WENT_WELL else 0 if d < -WENT_WELL or not DECIDED < p < 1 - DECIDED else 1
        out[(f >= a) & (f < b)] = OWN_SHOWN[k]
    for r in j["refused"]:       # it chose an order here that the game refused: not a moment without one
        out[(f >= r - 10) & (f <= r + 2)] = 0
    return out


# 12-25 (tools/leans.py: no better on games it trained on than on new ones, so not learnt by heart; what fails is getting out of trouble): the 2-minute stretches
# of players' 1v1s where a side that was losing (a chance under BEHIND) won back over CLAWED of it are shown COMEBACK times as often (tools/comebacks.py).
COMEBACK, COMEBACKS = 3, Path(__file__).with_name("comebacks.json")
BACKS = json.loads(COMEBACKS.read_text()) if COMEBACKS.exists() else {}


def back_times(stem, team, frames):
    """Per frame of a side: how often to show it for being a comeback."""
    out, f = np.ones(len(frames)), np.asarray(frames, float)
    for a, b in BACKS.get(stem, {}).get(str(int(team)), ()):
        out[(f >= a) & (f < b)] = COMEBACK
    return out


def held_out(game_path, split):
    key = game_path.stem
    if key.startswith("own_"):       # practice, never a check: the checks stay players' games
        return False
    if split == "map":
        key = key.split("_", 2)[-1].rsplit("_", 1)[0]     # the map (12-22: was the game version, a wrong split)
    return int(hashlib.md5(key.encode()).hexdigest(), 16) % 10 == 0


EMPHASIS = (5, 4, 4)  # moments under fire shown up to this many times: a commander hurt (its side's last), a costly fight,
                      # a building hurt or lost (12-22, tools/under_attack.py: raids below HOT_METAL never were, 17% of orders and 9% of training)
HOT_LOST = 0.05       # under fire: one of the team's commanders lost this share of health in 5 s,
CON_LOST = 0.2        # a constructor lost this share in 5 s (12-23)
HOT_METAL = 500       # or the team lost units worth this much metal
HOT_SECONDS = 10      # within this many seconds before


COMING = (1000, 800)  # an armed enemy unit the side sees this near a building of the team, none of the side's guns this near it


def coming(g, team, last):
    """[(frame, enemy uid, x, z)] every 5 s: armed enemy units in sight or on radar near a building of the team that
    nothing guards (COMING). Only picks moments: for training to show more often, and for tools/under_attack.py."""
    a = g.ally_of(team)
    armed = (g.raw[:, ex.STAT_NAMES.index("ground_dps")] > 0) & (g.raw[:, ex.STAT_NAMES.index("commander")] <= 0)
    still = g.raw[:, ex.STAT_NAMES.index("speed")] <= 0
    if not hasattr(g, "at5"):       # every player of a game asks: the rows of each 5 s, picked out once
        i = np.flatnonzero(g.ufr % 150 == 0)
        g.at5 = g.units[i], g.ually[i], {}
    U, ally, foes = g.at5
    d = U[:, 2].astype(int)
    if a not in foes:
        ev = g.eview[a][g.eframes[a] % 150 == 0]
        ed = ev[:, 2].astype(int)
        foes[a] = ev[armed[ed] & ~still[ed]], U[(ally == a) & armed[d] & (U[:, 9] >= 1)]
    E, G = foes[a]
    E = E[E[:, 0] <= last]
    B = U[(U[:, 3] == team) & still[d]]
    out = []
    for f in np.unique(E[:, 0]):
        e, b, o = (X[np.searchsorted(X[:, 0], f):np.searchsorted(X[:, 0], f, side="right")] for X in (E, B, G))
        near = lambda x, r: ((np.abs(e[:, None, 4] - x[None, :, 4]) < r) & (np.abs(e[:, None, 5] - x[None, :, 5]) < r)).any(1)  # noqa: E731
        for r in e[near(b, COMING[0]) & ~near(o, COMING[1])]:
            out.append((int(f), int(r[1]), float(r[4]), float(r[5])))
    return out


RICH = 3      # a builder's building ordered with metal over half full is shown this often (12-23: 3% of players' time, so what to do with it was hardly seen)
# 12-23 (apexearth): a hurt commander's or constructor's moments were shown up to 5 times whatever came of them, so what got them killed was practised
# most. Now, by whether it is still alive LIVES seconds after the hit: it lives: EMPHASIS as before; it dies: this share of once.
LIVES, DOOMED, WALKED = 60, 0.25, 30


# 12-23 (apexearth): more of what worked. A fight was "this side lost HOT_METAL in 10 s", so 62% of the fights shown 4 times were being lost 1 to 1.5 or worse,
# and a side that won one cheaply was not shown more at all. Now a fight is that much metal lost by either; by what the side kills and loses in it and the
# TRADE seconds after: a good trade shown EMPHASIS[1] times, and so are the GATHER seconds before it (how the army got there); an even one twice; a bad one half.
TRADE, GATHER, GOOD, EVEN_TIMES, BAD_TIMES = 60, 30, 1.5, 2, 0.5


# 12-25 (apexearth): killing economy is worth the income it stops, not only its metal: raiders may die for it. Measured in 6 games of people against AI: an extractor brings
# 1,981 metal/s per unit of extraction (T1: 2.0/s); a lost one is out for 143 s (median), 42% are never made again; out 165 s on average, counting no more than 300. Energy at 70 to 1 metal.
OUT, PER_EXTRACT, WIND = 165, 1981, 0.5


def worth(g):
    """Per kind of unit: what losing it costs its side: its metal and the income it would have made until made again."""
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]        # noqa: E731
    makes = c("metal_extract") * PER_EXTRACT + c("metal_make") + (c("energy_make") + WIND * c("wind")) / 70 + c("convert_e") * np.maximum(c("convert_eff") - 1 / 70, 0)
    return c("metal") + np.where((c("speed") <= 0) & (c("commander") <= 0), OUT * makes, 0)


def fights(g, team, d, lost, n):
    """Per second: 0 no fight, 1 a good trade, 2 an even one, 3 a bad one, 4 the way to a good one."""
    ours = [t for t in g.teams if g.ally_of(t) == g.ally_of(team)]
    k = g.dead[(g.dead[:, 6] == team) & ~np.isin(g.dead[:, 3], ours)]
    killed = np.bincount(np.clip(k[:, 0] // ex.FPS, 0, n - 1).astype(int), weights=g.raw[k[:, 2].astype(int), 0], minlength=n)
    w, sec = worth(g), lambda q: np.clip(q[:, 0] // ex.FPS, 0, n - 1).astype(int)        # noqa: E731
    us_w, them_w = (np.bincount(sec(q), weights=w[q[:, 2].astype(int)], minlength=n) for q in (d, k))
    back = lambda v: np.convolve(v, np.ones(HOT_SECONDS))[:n]        # noqa: E731
    hot = back(lost) + back(killed) >= HOT_METAL
    total = lambda v: np.concatenate([[0], v.cumsum()])       # noqa: E731
    a, b = np.maximum(np.arange(n) - HOT_SECONDS + 1, 0), np.minimum(np.arange(n) + TRADE, n)
    us, them = total(us_w)[b] - total(us_w)[a], total(them_w)[b] - total(them_w)[a]
    out = np.where(~hot, 0, np.where(them >= GOOD * us, 1, np.where(us >= GOOD * them, 3, 2)))
    for t in np.nonzero((out == 1) & (np.concatenate([[0], out[:-1]]) != 1))[0]:
        s = slice(max(t - GATHER, 0), t)
        out[s] = np.where(out[s] == 0, 4, out[s])
    return out


# 12-23 (apexearth): practise what paid. How often an order is shown by what came of it in the player's own game. Extra showings teach everything about the order
# but not who wins (order_only). "Act now" is learned from other moments (asks), so the pace stays the players'.
# The outcome says which of a kind to learn from, LEVEL how often the kind is shown (12-24: without it, turrets, shown 1.5 times beside extractors at 3 to 8, were half as likely
# to be chosen after 1,600 steps where players chose them, radars and the like too).
# 12-24: labs 2 -> 3, nano turrets 2 -> 1.5: against BARb one lab and 9.5 nano turrets at minute 12 (players 2.2 and 3.8), a lost lab never made good
# 12-24 evening: all 1. The outcome still says which of a kind to learn from, but each kind is shown as often as players ordered it. At 1.5 to 3, beside help and moves at 1, a
# commander was given a build at 61% of the moments players did at 43%, help 14 (19), moves 20 (35) (tools/lean_check.py): labs without helpers, commanders that stay
LEVEL = {1: 1.0, 0: 1.0, 4: 1.0, 2: 1.0, 6: 1.0, -1: 1.0}        # by Game.sort_of: extractors and converters, labs, nano turrets; energy; turrets; the rest
LAB_LEVEL = 1.0
AWAY = 150
MOST = 8      # and never more than this often for its outcome
PAID = {"raid": 3, "won": 1.5, "grew": 2.0, "built": 1.5, "works": 3.0, "extractor": 3.0, "rebuilt": 5.0, "wasted": 0.5, "dgun": 8.0, "dgun died": 0.25, "spent": 3.0, "got away": 5.0}
BUILT_IN, STOOD, REBUILD = 480, 180, 180      # seconds: a building ordered must be finished within, stand for, and an extractor's loss be made good within
SAME_SPOT = 16     # elmos: a building finished this near is the one ordered (12-25, tools/data_audit.py: 48 took in the neighbour of a row; 11% of energy, 9% of nano turrets called good were its)


NORMAL = ((3, 0.73), (6, 0.37), (10, 0.25), (15, 0.20), (25, 0.12), (1e9, 0.08))      # until minute: what players' income usually grows by (grew; 39 games, 12-23)


def grew(g, team, f, end):
    """Per frame: did income (metal + energy / 70) of a minute to two minutes on beat the last half minute's by 10 points more than is usual at that stage? 34-43% of
    moments at every stage; a flat 10% is 92% of the first three minutes and 45% of the late game. False too near the end to say."""
    fr, cum = g.money(team)
    if not len(fr) or not len(f):
        return np.zeros(len(f), bool)
    s = lambda x: cum[np.clip(np.searchsorted(fr, x), 0, len(fr) - 1)][:, [0, 5]] @ np.array([1, 1 / 70])      # noqa: E731
    was, will = s(f) - s(f - 30 * ex.FPS), (s(f + 120 * ex.FPS) - s(f + 60 * ex.FPS)) / 2
    usual = np.array([v for _, v in NORMAL])[np.searchsorted([m for m, _ in NORMAL], f / 1800, side="right")]
    return (f >= 30 * ex.FPS) & (f + 120 * ex.FPS <= end) & (was > 0) & (will > was * (1.1 + usual))


FULL, SPEND_IN, MORE = 0.8, 90, 1.25


def spent(g, team, f, end):
    """Per frame: was metal lying full (FULL of the storage over the last half minute) and did the side then get to spend MORE times as much (the mean from
    half a minute to SPEND_IN seconds on)? 12-24: ours sat on a full store 68 to 81% of minutes 8 to 16 against BARb, players 11%, so it had seen little of the way out."""
    e, out = g.econ[g.econ[:, 1] == team], np.zeros(len(f), bool)
    if len(e) < 2 or not len(f):
        return out
    t, z = e[:, 0], np.zeros((1, 2))
    cum = np.concatenate([z, np.cumsum(np.stack([e[:, 2] / np.maximum(e[:, 3], 1), e[:, 6]], 1), 0)])
    at = lambda v: np.searchsorted(t, v)        # noqa: E731
    mean = lambda a, b: (cum[b] - cum[a]) / np.maximum(b - a, 1)[:, None]       # noqa: E731
    F = ex.FPS
    before, after = mean(at(f - 30 * F), at(f)), mean(at(f + 30 * F), at(f + SPEND_IN * F))
    return (before[:, 0] > FULL) & (after[:, 1] > MORE * np.maximum(before[:, 1], 1)) & (f + SPEND_IN * F <= end)


# 12-25 (apexearth asked for more early raiding): in minutes 2-10 ours raids as often as players and as soon, with a third of the metal, and destroys a third
# (tools/raids.py). An army order to a place, up to RAID_LAST, where within RAID_IN seconds the side destroyed economy (extractor, converter, energy,
# constructor) nearer the enemy's start than its own, worth more (worth()) than the army it lost there: shown PAID["raid"] times.
RAID_LAST, RAID_IN, RAID_NEAR = 12 * 60, 45, 700


def raided(g, team, dec):
    """Per decision: is it an order that made a raid that paid?"""
    out, F, foes = np.zeros(len(dec), bool), ex.FPS, [t for t in g.start if g.ally_of(t) != g.ally_of(team)]
    if team not in g.start or not foes or not len(g.dead):
        return out
    d, k = g.dead[:, 2].astype(int), np.array([g.sort_of(i) for i in range(len(g.raw))])
    c = ex.STAT_NAMES.index
    own, his = np.array(g.start[team][:2], float), np.array([g.start[t][:2] for t in foes], float)
    xz = g.dead[:, 4:6]
    away = np.hypot(*(xz - own).T) > np.min([np.hypot(*(xz - h).T) for h in his], 0)
    eco = away & (g.dead[:, 6] == team) & np.isin(g.dead[:, 3], foes) & np.isin(k[d], (1, 2, 3)) & (g.raw[d, c("commander")] <= 0)
    K, L = g.dead[eco], g.dead[(g.dead[:, 3] == team) & (k[d] == 5)]
    if not len(K):
        return out
    cost = worth(g)
    metal = lambda q, f, x, z: cost[q[(q[:, 0] > f) & (q[:, 0] <= f + RAID_IN * F) & (np.hypot(q[:, 4] - x, q[:, 5] - z) < RAID_NEAR), 2].astype(int)].sum()        # noqa: E731
    for i, (f, grp, _) in enumerate(dec):
        o = grp[0]
        if f > RAID_LAST * F or k[int(o[3])] != 5:
            continue
        if o[4] in (10, 16) and o[16] >= 3:
            x, z = o[8], o[10]
        elif o[4] == 20 and o[16] == 1 and (K[:, 1] == o[8]).any():
            x, z = K[K[:, 1] == o[8]][0, 4:6]
        else:
            continue
        got = metal(K, f, x, z)
        out[i] = got > 0 and got > metal(L, f, x, z)
    return out


def payoff(g, team, dec, end):
    """Per decision of Game.decisions: how often to show it (PAID). A builder's building: finished and still standing STOOD seconds later (or at the end), an
    extractor more, one in the place of one lost most; never finished, or dead sooner: less. A d-gun: something killed and the commander alive a minute on, or
    dead with it. Times "won" for the side that won the game."""
    F, out, c = ex.FPS, np.ones(len(dec)), ex.STAT_NAMES.index
    fin, dead = g.fin[g.fin[:, 3] == team], g.dead[g.dead[:, 3] == team]
    died = {int(q[1]): q[0] for q in dead}
    by = {int(k): fin[fin[:, 2] == k] for k in np.unique(fin[:, 2])}
    mex = dead[g.raw[dead[:, 2].astype(int), c("metal_extract")] > 0]
    labs = dead[[g.sort_of(int(d)) == 0 for d in dead[:, 2]], 0] if len(dead) else dead[:, 0]
    kills = g.dead[(g.dead[:, 6] == team) & np.array([g.ally_of(int(t)) != g.ally_of(team) for t in g.dead[:, 3]], bool)]
    # a commander hurt in the last HOT_SECONDS, told straight to a place AWAY nearer home, alive LIVES later (12-24: ours stayed and died; players seldom do it, so it was seldom shown)
    hurt = g.units[(g.units[:, 3] == team) & (g.units[:, 16] >= HOT_LOST)]
    hurt, home = hurt[g.raw[hurt[:, 2].astype(int), c("commander")] > 0], np.array(g.start[team][:2], float) if team in g.start else None
    up = grew(g, team, np.array([d[0] for d in dec], float), end)
    for i, (f, grp, _) in enumerate(dec):
        r = grp[0]
        if r[4] < 0 and r[16] >= 3 and g.raw[int(r[3]), c("factory")] <= 0:
            q, good, rows = by.get(int(-r[4])), 0, grp[:8]
            if f + BUILT_IN * F > end and q is None:
                continue
            for s in rows:
                w = q[(q[:, 0] > f) & (q[:, 0] <= f + BUILT_IN * F) & (abs(q[:, 4] - s[8]) <= SAME_SPOT) & (abs(q[:, 5] - s[10]) <= SAME_SPOT)] if q is not None else ()
                good += len(w) > 0 and died.get(int(w[0, 1]), 1 << 40) - w[0, 0] > STOOD * F
            if 2 * good < len(rows):
                out[i] = PAID["wasted"] if f + BUILT_IN * F <= end else 1
            elif g.raw[int(-r[4]), c("metal_extract")] > 0:
                again = len(mex) and ((mex[:, 0] < f) & (mex[:, 0] > f - REBUILD * F) & (np.hypot(mex[:, 4] - r[8], mex[:, 5] - r[10]) < 100)).any()
                out[i] = PAID["rebuilt" if again else "extractor"]
            else:
                again = g.sort_of(int(-r[4])) == 0 and ((labs < f) & (labs > f - REBUILD * F)).any()       # a lab soon after one was lost
                out[i] = PAID["rebuilt" if again else "works" if g.sort_of(int(-r[4])) in (0, 4) else "built"]       # a lab or a nano turret: rare, and ours stand far off (12-23)
        elif r[4] == 10 and r[16] >= 3 and not int(r[5]) & 9 and home is not None and g.raw[int(r[3]), c("commander")] > 0:
            if (np.hypot(*(r[[8, 10]] - home)) < np.hypot(*(r[[6, 7]] - home)) - AWAY and died.get(int(r[2]), 1 << 40) - f > LIVES * F
                    and ((hurt[:, 1] == r[2]) & (hurt[:, 0] <= f) & (hurt[:, 0] > f - HOT_SECONDS * F)).any()):
                out[i] = PAID["got away"]
        elif r[4] == 105:
            k = kills[(kills[:, 0] >= f) & (kills[:, 0] <= f + 4 * F) & (np.hypot(kills[:, 4] - r[6], kills[:, 5] - r[7]) < 700)]
            if died.get(int(r[2]), 1 << 40) - f <= LIVES * F:
                out[i] = PAID["dgun died"]
            elif len(k):
                out[i] = PAID["dgun"]
    out[raided(g, team, dec)] = PAID["raid"]
    for i in np.nonzero(up)[0]:         # an order for metal, energy, a constructor or a nano turret, a lab's too
        r = dec[i][1][0]
        if r[4] < 0 and 1 <= g.sort_of(int(-r[4])) <= 4:
            out[i] *= PAID["grew"]
    for i in np.nonzero(spent(g, team, np.array([d[0] for d in dec], float), end))[0]:     # what they did then: anything built, by builders or labs
        if dec[i][1][0][4] < 0:
            out[i] *= PAID["spent"]
    kind = np.array([g.sort_of(int(-d[1][0][4])) if d[1][0][4] < 0 and d[1][0][16] >= 3 and g.raw[int(d[1][0][3]), c("factory")] <= 0 else 9 for d in dec])
    for k in np.unique(kind[kind != 9]):
        ex_ = np.array([g.raw[int(-d[1][0][4]), c("metal_extract")] > 0 if kind[i] == k else False for i, d in enumerate(dec)])
        for at in ((kind == k) & ex_, (kind == k) & ~ex_):       # extractors and converters apart (12-24): paid 3 and 1.5, in one group converters were shown 0.7 times
            if at.any():
                out[at] *= LEVEL.get(int(k), 1.0) / out[at].mean()
    # what labs are told to make: the same, each kind as often as players ordered it (12-24: "grew" and "spent" counted constructors and not fighting units: ours
    # said constructor at 58% of the moments players did at 41%, and one lab made them one by one for ten minutes)
    made = np.array([g.sort_of(int(-d[1][0][4])) if d[1][0][4] < 0 and g.raw[int(d[1][0][3]), c("factory")] > 0 and not int(d[1][0][5]) & 16 else 9 for d in dec])
    for k in np.unique(made[made != 9]):
        at = made == k
        out[at] *= LAB_LEVEL / out[at].mean()
    return out * (PAID["won"] if g.teams[team].get("won") else 1)


# Decisions cut into slices by what they are (concepts.slices, from stats; 12-24, apexearth's): army moves are 49% of them, an advanced lab 1 in 934. A rarer slice is
# shown more often, by the root of how much rarer than COMMON it is, up to RAREST times; and its say in WHETHER and WHAT (CHOICE) is divided by the same, so how often
# players do it stays what is learned (LEVEL above 1 taught builders to build twice as often as players), while where, how and with whom get the practice in full.
COMMON, RAREST, SHOWN_MOST = 0.02, 4.0, 12
CHOICE = {"act", "kind", "mode", "what"}
SHARES = Path(__file__).with_name("slices.json")
RARE = {s: float(np.clip((COMMON / v) ** 0.5, 1, RAREST)) for s, v in json.loads(SHARES.read_text()).items() if v > 0.0002} if SHARES.exists() else {}


def order_only(e):
    """An example that says nothing of who wins: an extra showing of an order for its outcome (payoff)."""
    return (*e[:3], ({**e[3][0], "won": -1}, e[3][1]))


def doomed(g, rows, n):
    """Per second (HOT_SECONDS from each hit on): 0 nobody of `rows` (unit rows at which it was hurt) hit, 1 hit and all of them dead within LIVES, 2 one lived."""
    out = np.zeros(n, np.int64)
    if not len(rows):
        return out
    died = {int(q[1]): q[0] for q in g.dead}
    dies = np.array([0 <= died.get(int(q[1]), 1 << 40) - q[0] <= LIVES * ex.FPS for q in rows])
    t = np.clip(rows[:, 0] // ex.FPS, 0, n - 1).astype(int)
    for v, m in ((1, dies), (2, ~dies)):         # one that lives counts over one that dies
        for s in range(HOT_SECONDS):
            i = t[m] + s
            out[i[i < n]] = v
    return out


def under_fire(g, team, last):
    """Per second of the game: (kind, times shown). kind 2 one of the team's commanders hurt in the HOT_SECONDS
    before, 3 a building of its own hurt or lost to an enemy, 4 an enemy near one that nothing guards (coming), 5 a constructor hurt, 1 a fight that cost it HOT_METAL, else 0. A
    hurt commander's moments are shown EMPHASIS[0] times when it
    is its side's last commander, fewer the more its side has (5 / commanders, at least EMPHASIS[1]): one of eight
    matters less (12-21 night). kind 6, 7: as 2 and 5, but it was dead within LIVES: shown DOOMED times. Which moments training shows more often; nothing
    in play reads it."""
    n = int(last // ex.FPS) + 1
    com = g.raw[:, ex.STAT_NAMES.index("commander")] > 0
    u = g.units[(g.units[:, 3] == team) & (g.units[:, 16] >= HOT_LOST)]
    u = u[com[u[:, 2].astype(int)]]
    hit = np.zeros(n, bool)
    hit[np.clip(u[:, 0] // ex.FPS, 0, n - 1).astype(int)] = True
    d = g.dead[g.dead[:, 3] == team]
    lost = np.bincount(np.clip(d[:, 0] // ex.FPS, 0, n - 1).astype(int), weights=g.raw[d[:, 2].astype(int), 0],
                       minlength=n)
    fight = fights(g, team, d, lost, n)
    kind = np.where(np.isin(fight, (1, 2, 3)), 1, 0)
    still = g.raw[:, ex.STAT_NAMES.index("speed")] <= 0
    b = g.units[(g.units[:, 3] == team) & (g.units[:, 16] >= HOT_LOST)]
    foes = [t for t, i in g.teams.items() if i.get("ally") != g.ally_of(team)]
    b, db = b[still[b[:, 2].astype(int)]], d[still[d[:, 2].astype(int)] & np.isin(d[:, 6], foes)]     # lost to an enemy
    raid = np.zeros(n, bool)
    raid[np.clip(np.concatenate([b[:, 0], db[:, 0]]) // ex.FPS, 0, n - 1).astype(int)] = True
    for f, *_ in coming(g, team, last):
        kind[f // ex.FPS:f // ex.FPS + 5] = 4
    kind[np.convolve(raid, np.ones(HOT_SECONDS))[:n] > 0] = 3
    w = g.units[(g.units[:, 3] == team) & (g.units[:, 16] >= CON_LOST)]     # a constructor hurt (12-23: ours never pull back)
    dw = w[:, 2].astype(int)
    w = w[(g.raw[dw, ex.STAT_NAMES.index("buildpower")] > 0) & ~still[dw] & ~com[dw]
          & (g.raw[dw, ex.STAT_NAMES.index("resurrect")] <= 0)]
    con = np.zeros(n, bool)
    con[np.clip(w[:, 0] // ex.FPS, 0, n - 1).astype(int)] = True
    kind[(np.convolve(con, np.ones(HOT_SECONDS))[:n] > 0) & ((kind == 0) | (kind == 1))] = 5
    for s in range(HOT_SECONDS):            # a commander hit at second t marks t .. t + HOT_SECONDS - 1
        kind[s:][hit[:n - s]] = 2
    side = [t for t, i in g.teams.items() if i.get("ally") == g.ally_of(team)]
    c = g.units[np.isin(g.units[:, 3], side) & com[g.units[:, 2].astype(int)]]     # a row per commander per second
    ncom = np.bincount(np.clip(c[:, 0] // ex.FPS, 0, n - 1).astype(int), minlength=n)
    kind[(kind == 2) & (doomed(g, u, n) == 1)] = 6
    kind[(kind == 5) & (doomed(g, w, n) == 1)] = 7
    for q in d[com[d[:, 2].astype(int)]]:        # and the way in: the WALKED seconds before a commander's death, but where one hit lived
        s = slice(max(int(q[0] // ex.FPS) - WALKED, 0), int(q[0] // ex.FPS) + 1)
        kind[s] = np.where(kind[s] == 2, 2, 6)
    times = np.ones(n)
    times[kind >= 6] = DOOMED
    times[kind == 1] = np.array([1, EMPHASIS[1], EVEN_TIMES, BAD_TIMES, 1])[fight[kind == 1]]
    times[(kind == 0) & (fight == 4)] = EMPHASIS[1]
    times[(kind == 3) | (kind == 4)] = EMPHASIS[2]
    times[kind == 5] = EMPHASIS[2]
    times[kind == 2] = np.maximum(EMPHASIS[1], np.round(EMPHASIS[0] / np.maximum(ncom[kind == 2], 1)))
    return kind, times


class Stream(torch.utils.data.IterableDataset):
    """Examples from games: every order up to `minutes`, plus as many moments drawn at random (10-frame steps) for
    act-now. Shuffled by drawing from a few open games at once; an example is built only when it is drawn."""

    # 12-22: a worker drained each game before closing it, so one 150,000-moment team game fed a quarter of its
    # stream for hours (train "won" loss 0.53 -> 0.03 in 10 minutes: the same few games). Now each visit to a game
    # takes at most VISIT random moments; every game comes once per pass, so each weighs about the same.
    POOL, VISIT = 12, 600
    # 12-22 (results/opening/2026-12-22-why-no-factory.md): the model reads a player's pace from his order history;
    # ours is sparse, so it played slow and stayed slow. This share of training moments see a thinned history:
    # each earlier order frame kept with a chance drawn from THIN_KEEP, the label as it was. Only the act-only moments
    # (a random frame, no order): thinning order moments too taught "no factory in the history, yet no factory"
    # (factory share of commander builds 0.092 -> 0.010 in 6,000 steps, results/opening/2026-12-22-why-no-factory.md).
    # Off since 12-22 (results/opening/2026-12-22-one-game.md): the slow pace came from act moments never asked
    # mid-burst (asks()), and thinning hid the very orders that question turns on.
    THIN, THIN_KEEP = 0.0, (0.15, 0.7)
    # 12-23 (results/opening/2026-12-22-bug-hunt.md): in its own games it copies its own last orders: a commander with 11+
    # queued got another order with chance 5.9% in 10 frames, 1.7% with its history hidden (players 1.2-2.3%); army sent at
    # enemies 19 -> 37%. This share of all moments sees no history at all, unlike thinning: an empty history late in a
    # game is no lie about what was built, it is plainly absent. The native AI can then play with it hidden (hide_history).
    # 0.35 -> 0.7 (12-23): players' next build order is of the same sort as the last 4 times in 5, so copying paid, and at
    # the moments they change over the model was no better than a guess for six hours of training (tools/why_energy.py).
    HIDE = 0.7

    # Training draws each of these stretches of the game equally often (12-22): by moments alone the first minute had
    # 5.5% and minutes 5-10 54%, as orders come 30 times as fast by then, while all that follows rests on the opening.
    # What is learned at a given time does not change by it: the clock is an input.
    # The aim (Game.aim) is hidden from this share of moments: there the network learns to name it, as it must in play each time the last one has run its time.
    # Shown, it is as old as in play: any age up to AIM_HOLD.
    HIDE_AIM = 0.4

    STAGES = (0, 0.5, 1, 2, 3, 5, 10, 20, 40)        # minutes

    def __init__(self, paths, minutes, shuffle=True, seed=0, emphasis=True, thin=False):
        """minutes 0: the whole game."""
        self.paths, self.last, self.shuffle, self.seed = list(paths), int(minutes * 60 * ex.FPS), shuffle, seed
        side = Path(self.paths[0]).parent / "sides.json" if self.paths else None     # {view name: [teams]}: only these sides of a game are learned (12-25: the people whose economy grew)
        self.sides = json.loads(side.read_text()) if side and side.exists() else {}
        self.emphasis = emphasis         # held-out checks score each moment once
        self.thin = thin                 # training only: thinned histories (THIN)

    def moments(self, g, rng):
        """(team, frame, rows of the order or None, orders before it) for one game. Moments under fire come
        EMPHASIS times (12-21 evening: rare and decisive, docs/next-model.md)."""
        out = []
        end = max(int(g.ufr.max()) if len(g.ufr) else 0, 20)
        last = min(self.last or end, end)       # no asks after the game is over (12-22: 5% of them, all "no")
        for team in g.players():
            if g.teams[team].get("ai") or team not in self.sides.get(g.meta["stem"] + ".npz", (team,)):      # never an AI's own orders
                continue
            last = min(self.last or end, end, g.gave_up.get(team, end))
            dec = g.decisions(team, last)
            mine = [(team, f, grp, nprev) for f, (_, grp, nprev) in zip(self.asked(dec), dec)]
            paid = payoff(g, team, dec, last) if self.emphasis else np.ones(len(dec))
            ticks = self.asks(dec, last)
            n = min(len(ticks), int(1.5 * len(dec)))
            mine += [(team, ticks[i][0], None, ticks[i][1]) for i in rng.choice(len(ticks), n, replace=False)]
            _, times = under_fire(g, team, last)
            rich = self.rich(g, team)
            of = concepts.slices(g) if self.emphasis and RARE else None
            went = own_times(g.meta["stem"], [m[1] for m in mine])
            if self.emphasis and g.meta["stem"] in BACKS:
                went = back_times(g.meta["stem"], team, [m[1] for m in mine])
            for j, m in enumerate(mine):
                k = times[min(m[1] // ex.FPS, len(times) - 1)] * (1 if went is None else went[j])
                if not self.emphasis:
                    out.append(m)
                    continue
                pay = paid[j] * (RICH if rich(m) else 1) if m[2] is not None else 1.0
                n = lambda v: int(v) + (rng.random() < v % 1)       # noqa: E731    0.25: one time in four
                pay = min(pay, MOST)
                often = min(RARE.get(of(m[2][0]), 1.0), max(SHOWN_MOST / max(pay, 1), 1)) if of and m[2] is not None else 1.0
                pay *= often
                out += [m + (False, 1 / often)] * n(k * min(pay, 1)) + [m + (True, 1 / often)] * n(k * max(pay - 1, 0))
        if self.shuffle:
            rng.shuffle(out)
        return out

    @staticmethod
    def rich(g, team):
        """Whether an order (moments' tuple) is a builder's, for a building, with metal over half full (RICH)."""
        e = g.econ[g.econ[:, 1] == team]

        def f(m):
            r = m[2][0]
            i = np.searchsorted(e[:, 0], m[1]) - 1
            return i >= 0 and r[4] < 0 and g.raw[int(r[3]), ex.STAT_NAMES.index("factory")] <= 0 and e[i, 2] > 0.5 * e[i, 3]
        return f

    @staticmethod
    def asked(dec):
        """The frame each order is drawn at in play: the last ask before it, where "act" is answered yes. 12-22: its
        parts were trained at the order's own frame, so in play they saw the order before at an age of 0 they never
        met in training."""
        out, f = [], 10
        for nf, _, _ in dec:
            out.append(f + 10 * max(0, (nf - f) // 10))
            f = nf
        return out

    @staticmethod
    def asks(dec, last):
        """[(frame, orders before it)]: every moment the AI in this player's place would ask "an order in the next
        10 frames?" (native/ai/ai.cpp): at once after each order, its own in the history, then every 10 frames until
        the next comes. 12-22: asked at random frames only, it was never asked between the orders of a burst, and
        the AI, which asks exactly there, answered no."""
        out, f, nprev = [], 10, 0
        for nf, grp, before in dec + [(last, (), 0)]:
            out.append((f, nprev))
            while f + 10 <= nf:
                f += 10
                out.append((f, nprev))
            f, nprev = nf, before + len(grp)
        return out

    def open(self, p, rng):
        try:
            g = ex.Game(p, int(rng.integers(8)) if self.thin and TURNS else 0)      # training only: held-out sets as they were played
        except (OSError, ValueError, KeyError, EOFError, zipfile.BadZipFile) as e:
            print("skip", p.name, e, flush=True)
            return None
        ms = self.moments(g, rng)
        if self.thin and ms:                        # training streams only: held-out sets pick as before
            at = np.searchsorted(np.array(self.STAGES) * 60 * ex.FPS, [m[1] for m in ms], side="right")
            n = np.bincount(at)
            w = 1.0 / n[at]
            n = self.VISIT
            if g.meta["stem"].startswith("own_"):       # as often as its stretches earned: stages evened out would undo that (review 12-25)
                w = np.ones(len(ms))
                f = np.arange(5400, max(int(g.ufr.max()), 5401), 30)
                n = min(n, max(1, int(n * own_times(g.meta["stem"], f).mean())))
            ms = [ms[i] for i in rng.choice(len(ms), n, p=w / w.sum())]
        return [g, ms]

    def __iter__(self):
        info = torch.utils.data.get_worker_info()
        # each worker its share of the games; with fewer games than workers (memorising runs), all of them (12-22: a
        # worker with none never gave a batch and the loader timed out)
        paths = self.paths[info.id::info.num_workers] if info and len(self.paths) >= info.num_workers else self.paths
        rng = np.random.default_rng(self.seed + (info.id if info else 0))
        while True:
            todo = list(paths)
            if self.shuffle:
                rng.shuffle(todo)
            pool = []
            while todo or pool:
                while todo and len(pool) < (self.POOL if self.shuffle else 1):
                    o = self.open(todo.pop(), rng)
                    if o:
                        pool.append(o)
                if not pool:
                    break
                i = int(rng.integers(len(pool)))
                g, ms = pool[i]
                team, f, grp, nprev, *extra = ms.pop()
                if not ms:
                    pool.pop(i)
                thin = None
                if self.thin and grp is None and rng.random() < self.THIN:     # act-only moments (see THIN)
                    thin = (int(rng.integers(1 << 31)), float(rng.uniform(*self.THIN_KEEP)))
                if self.thin and rng.random() < self.HIDE:
                    thin = (0, 0.0)
                aim = int(rng.integers(ex.AIM_HOLD * ex.FPS)) if self.thin and rng.random() >= self.HIDE_AIM else None
                e = g.example(team, f, grp, nprev, thin, aim)
                if extra and extra[1] != 1:
                    e = (*e[:3], ({**e[3][0], "say": extra[1]}, e[3][1]))
                yield order_only(e) if extra and extra[0] else e
            if not self.shuffle:
                return


def collate(batch, ctx=False):
    """ctx: the layout of a context model, [units, history, queue | map context], each block padded on its own;
    the token indices in the labels (sel, cell, tgt) are moved with their tokens."""
    if ctx:
        return collate_ctx(batch)
    B = len(batch)
    T = max(len(b[0]) for b in batch)
    O = max(max(len(b[3][1]) for b in batch), 1)
    tok = torch.zeros(B, T, ex.F)
    pad = torch.ones(B, T, dtype=torch.bool)
    opt = torch.zeros(B, O, ex.NSTAT)
    opad = torch.ones(B, O, dtype=torch.bool)
    sel = torch.zeros(B, T)
    pick = torch.zeros(B, T)      # one unit of the order's group, at random: the one drawn first in play
    y = {k: torch.full((B,), -1, dtype=torch.long) for k in HEADS + ["won", "aim"] if k != "sel"}
    has_sel = torch.zeros(B, dtype=torch.bool)
    fate = torch.full((B, T, 2), -1.0)      # per token: dies within 10 s, gets finished within a minute (Game.ahead)
    later, plan, plan_w = torch.full((B, ex.AHEAD), float("nan")), torch.full((B, ex.PLAN_N), float("nan")), torch.ones(B)
    say = torch.ones(B)          # a rare slice's weight in the choices (RARE)
    for i, (t, _, _, (yy, o)) in enumerate(batch):
        if "dies" in yy:
            fate[i, :len(t), 0], fate[i, :len(t), 1] = torch.from_numpy(yy["dies"]), torch.from_numpy(yy["gets"])
            later[i] = torch.from_numpy(yy["later"])
            plan[i], plan_w[i] = torch.from_numpy(yy["plan"]), yy["plan_w"]
        tok[i, :len(t)] = torch.from_numpy(t)
        pad[i, :len(t)] = False
        opt[i, :len(o)] = torch.from_numpy(o)
        opad[i, :len(o)] = False
        sel[i, :len(t)] = torch.from_numpy(yy["sel"])
        has_sel[i] = bool(yy["has_sel"])
        say[i] = yy.get("say", 1.0)
        nz = np.nonzero(yy["sel"])[0]
        if len(nz):
            pick[i, int(nz[int(torch.randint(len(nz), ()))])] = 1
        for k in y:
            y[k][i] = yy[k]
    glob = torch.from_numpy(np.stack([b[2] for b in batch]))
    return {"tok": tok, "pad": pad, "glob": glob, "opt": opt, "opad": opad, "sel": sel, "pick": pick,
            "has_sel": has_sel, "fate": fate, "later": later, "plan": plan, "plan_w": plan_w, "say": say, **y, "raw": [b[3][0]["raw"] for b in batch]}


def collate_ctx(batch):
    parts = [ctx_order(b[0]) for b in batch]
    Tq = max(nq for _, nq in parts)
    Tc = max(len(perm) - nq for perm, nq in parts)
    moved = []
    for (t, tuid, glob, (yy, o)), (perm, nq) in zip(batch, parts):
        where = np.empty(len(t), np.int64)       # old index -> new place
        where[perm[:nq]] = np.arange(nq)
        where[perm[nq:]] = Tq + np.arange(len(t) - nq)
        tok = np.zeros((Tq + Tc, t.shape[1]), np.float32)
        tok[where] = t
        y = dict(yy)
        y["sel"] = np.zeros(Tq + Tc, np.float32)
        y["sel"][where] = yy["sel"]
        for k in ("cell", "tgt"):
            if yy[k] >= 0:
                y[k] = int(where[yy[k]])
        for k in ("dies", "gets"):
            y[k] = np.full(Tq + Tc, -1, np.int8)
            y[k][where] = yy[k]
        moved.append((tok, tuid, glob, (y, o), where))
    b = collate([m[:4] for m in moved])
    for i, m in enumerate(moved):     # the empty rows between the two blocks are padding
        b["pad"][i] = True
        b["pad"][i, torch.from_numpy(m[4])] = False
    b["nq"] = Tq
    return b


class Block(nn.Module):
    """Pre-norm self-attention + feed-forward, on the fused attention kernel."""

    def __init__(self, heads=4):
        super().__init__()
        self.heads = heads
        self.n1, self.n2 = nn.LayerNorm(D), nn.LayerNorm(D)
        self.qkv, self.o = nn.Linear(D, 3 * D), nn.Linear(D, D)
        self.ff = nn.Sequential(nn.Linear(D, 4 * D), nn.GELU(), nn.Linear(4 * D, D))

    def forward(self, x, keep, ctx=None):
        """ctx: tokens that are read (keys and values after x's) but not updated."""
        B, T, _ = x.shape
        H, d = self.heads, D // self.heads
        q, k, v = self.qkv(self.n1(x)).view(B, T, 3, H, d).permute(2, 0, 3, 1, 4)
        if ctx is not None:
            kv = Fn.linear(self.n1(ctx), self.qkv.weight[D:], self.qkv.bias[D:])
            kc, vc = kv.view(B, ctx.shape[1], 2, H, d).permute(2, 0, 3, 1, 4)
            k, v = torch.cat([k, kc], 2), torch.cat([v, vc], 2)
        a = Fn.scaled_dot_product_attention(q, k, v, attn_mask=keep)
        x = x + self.o(a.transpose(1, 2).reshape(B, T, D))
        return x + self.ff(self.n2(x))


class CrossBlock(nn.Module):
    """Pre-norm cross-attention (x reads ctx) + feed-forward: x is updated, ctx only read. prior: one learned number
    per head added to the attention score of every marked ctx token (12-21 night: commanders, so no head has to
    find them among thousands of units); it starts at 0, training sets it."""

    def __init__(self, heads=8, prior=False):
        super().__init__()
        self.heads = heads
        self.nq, self.nc, self.n2 = nn.LayerNorm(D), nn.LayerNorm(D), nn.LayerNorm(D)
        self.q, self.kv, self.o = nn.Linear(D, D), nn.Linear(D, 2 * D), nn.Linear(D, D)
        self.ff = nn.Sequential(nn.Linear(D, 4 * D), nn.GELU(), nn.Linear(4 * D, D))
        self.prior = nn.Parameter(torch.zeros(heads)) if prior else None

    def forward(self, x, ctx, keep=None, mark=None):
        """keep [B, 1, 1, Tc] bool: real ctx tokens; mark [B, Tc]: 1 where the prior applies."""
        B, T, _ = x.shape
        H, d = self.heads, D // self.heads
        q = self.q(self.nq(x)).view(B, T, H, d).transpose(1, 2)
        k, v = self.kv(self.nc(ctx)).view(B, ctx.shape[1], 2, H, d).permute(2, 0, 3, 1, 4)
        mask = keep
        if self.prior is not None and mark is not None:
            mask = self.prior.view(1, H, 1, 1).to(q.dtype) * mark[:, None, None, :].to(q.dtype)
            if keep is not None:
                mask = mask.masked_fill(~keep, float("-inf"))
        a = Fn.scaled_dot_product_attention(q, k, v, attn_mask=mask)
        x = x + self.o(a.transpose(1, 2).reshape(B, T, D))
        return x + self.ff(self.n2(x))


LATENTS = 256      # the latent model's thinking slots (docs/next-model.md)
SHAPE = {"arch": "latent", "layers": 6, "latents": LATENTS, "back": 2}    # what train builds


class ActRead(nn.Module):
    """"An order now?" from the player's own units, their queues and the latest orders, read directly (12-22): from the
    shared scene row alone the chance was the same 0.10 with nothing ordered, in the middle of a burst and after it
    (tools/ask_probe.py). A few learned questions each pick tokens; with the largest values and the scene row.
    `up` hands the same reading to every later choice (unit, building, place): after one extractor and after two the
    place was the same guess, so spots were ordered twice, and shift on a queued build cancels it."""

    def __init__(self, w=128, q=8):
        super().__init__()
        self.inp = nn.Sequential(nn.Linear(ex.F, w), nn.GELU(), nn.Linear(w, w))
        self.k = nn.Linear(w, w)
        self.q = nn.Parameter(torch.randn(q, w) * 0.1)
        self.out = nn.Sequential(nn.Linear(q * w + w + D, D), nn.GELU(), nn.Linear(D, 1))
        self.up = nn.Linear(D, D)
        self.kinds = [ex.KINDS.index(k) for k in ("own", "history", "queue")]

    def forward(self, g, tok):
        off = (tok[:, :, self.kinds[0]] + tok[:, :, self.kinds[1]] + tok[:, :, self.kinds[2]]) <= 0
        x = self.inp(tok)
        a = (self.k(x) @ self.q.t() / math.sqrt(self.q.shape[1])).masked_fill(off[:, :, None], -1e4).softmax(1)
        r = (a.transpose(1, 2) @ x).flatten(1)
        top = x.masked_fill(off[:, :, None], -1e4).amax(1).clamp(min=-1e2)
        y = self.out[1](self.out[0](torch.cat([r, top, g], 1)))
        return self.out[2](y)[:, 0], self.up(y)


class Beside(nn.Module):
    """Scores for candidate squares from how each lies beside what is near: the offset on each axis to the K nearest
    things with a place (buildings, queued builds, recent orders, spots, rocks), in steps of `step` elmos. 12-22:
    `squares` sees only what lies inside each square, so a building could not be put in line with the one next to it
    (turbines in line with their neighbour: players 61%, ours 24%)."""
    K, R, W = 32, 24, 96

    def __init__(self, step):
        super().__init__()
        self.step = step
        self.dx, self.dz = nn.Embedding(2 * self.R + 1, self.W), nn.Embedding(2 * self.R + 1, self.W)
        self.nb, self.q = nn.Linear(D, self.W), nn.Linear(D, self.W)
        self.mid, self.out = nn.Linear(self.W, self.W), nn.Linear(self.W, 1)
        nn.init.zeros_(self.out.weight)             # a model trained without it loads and plays the same
        nn.init.zeros_(self.out.bias)

    def forward(self, h, xz, hide, corner, size, n, c):
        """[B, n * n]: xz [B, T, 2] places, hide [B, T] tokens left out, corner [B, 2] of the n x n squares of `size`."""
        mid = corner[:, None] + size * n / 2
        # equal distances and exact half steps are common on the build grid: broken the same way in every runtime
        far = torch.round((xz - mid).abs().amax(2)) + torch.cumsum(torch.ones_like(xz[:, :, 0]), 1) / 16384
        far = far.masked_fill(hide, 1e9)
        d, i = torch.topk(far, self.K, dim=1, largest=False)
        near = torch.gather(xz, 1, i[:, :, None].expand(-1, -1, 2))
        what = torch.gather(self.nb(h), 1, i[:, :, None].expand(-1, -1, self.W))
        k = torch.arange(n * n, device=h.device)
        at = corner[:, None] + (torch.stack([k % n, k // n], 1) + 0.5) * size          # [B, n * n, 2]
        off = torch.floor((at[:, :, None] - near[:, None]) / self.step + 0.6).clamp(-self.R, self.R).long() + self.R
        x = self.dx(off[..., 0]) + self.dz(off[..., 1]) + what[:, None] + self.q(c)[:, None, None]
        x = self.out(Fn.gelu(self.mid(Fn.gelu(x))))[..., 0]
        return (x * (d < self.R * self.step + size * n / 2)[:, None]).sum(2)


class Around(nn.Module):
    """Scores for a building's four facings from what stands around the place chosen for it, each seen from that facing: how far
    ahead of its front and how far to the side each of the K nearest things lies. 12-23: the facing was chosen before anything
    knew the place (only what is built and by whom), so a factory went up facing a wall or its own turbines: front shut 26%, players
    15% on Isidis and 5% on Comet, and what it made stayed in it for the whole game."""
    K, R, W, STEP = 32, 24, 96, 16

    def __init__(self):
        super().__init__()
        self.ahead, self.side = nn.Embedding(2 * self.R + 1, self.W), nn.Embedding(2 * self.R + 1, self.W)
        self.nb, self.q = nn.Linear(D, self.W), nn.Linear(2 * D, self.W)
        self.mid, self.own = nn.Linear(self.W, self.W), nn.Linear(D, 4)
        self.out = nn.Linear(self.W, 1)
        for m in (self.out, self.own):              # a model trained without it loads and plays the same
            nn.init.zeros_(m.weight)
            nn.init.zeros_(m.bias)
        self.register_buffer("dirs", torch.tensor(ex.FACE_DIR), persistent=False)

    def forward(self, h, xz, hide, at, c, hc):
        """[B, 4]: xz [B, T, 2] places, hide [B, T] tokens left out, at [B, 2] the place, c the order so far, hc its cell."""
        # equal distances are common on the build grid: broken the same way in every runtime
        far = torch.round((xz - at[:, None]).abs().amax(2)) + torch.cumsum(torch.ones_like(xz[:, :, 0]), 1) / 16384
        far = far.masked_fill(hide, 1e9)
        d, i = torch.topk(far, self.K, dim=1, largest=False)
        off = torch.gather(xz, 1, i[:, :, None].expand(-1, -1, 2)) - at[:, None]                      # [B, K, 2]
        what = torch.gather(self.nb(h), 1, i[:, :, None].expand(-1, -1, self.W))
        dx, dz = self.dirs[:, 0][None, :, None], self.dirs[:, 1][None, :, None]
        ahead, side = off[:, None, :, 0] * dx + off[:, None, :, 1] * dz, off[:, None, :, 0] * dz - off[:, None, :, 1] * dx
        row = lambda v: torch.floor(v / self.STEP + 0.6).clamp(-self.R, self.R).long() + self.R      # noqa: E731
        x = self.ahead(row(ahead)) + self.side(row(side)) + what[:, None] + self.q(torch.cat([c, hc], 1))[:, None, None]
        x = self.out(Fn.gelu(self.mid(Fn.gelu(x))))[..., 0]
        return (x * (d < self.R * self.STEP)[:, None]).sum(2) + self.own(hc)


class AtLab(nn.Module):
    """Adds to each map cell's score what its distance from our closest finished lab says, given the order so far (what is built, by whom). 12-24:
    nano turrets went 1,841 elmos from a lab (players 204); with the distance among the inputs of every cell 29% came within 400 (players 90%) after
    an hour: nothing carried it straight to the choice of the place."""
    W = 32

    def __init__(self):
        super().__init__()
        self.d, self.q, self.out = nn.Linear(4, self.W), nn.Linear(D, self.W), nn.Linear(self.W, 1)
        nn.init.zeros_(self.out.weight)             # a model from before it plays the same
        nn.init.zeros_(self.out.bias)

    def forward(self, tok, pick, c):
        n = ex.F - ex.SENSE + 9
        near = tok[:, :, n:n + 1]                   # exp(-distance / 512), 0: no lab
        unit = (pick[:, :, None] * tok[:, :, n:n + 2]).sum(1)[:, None].expand(-1, tok.shape[1], -1)     # the builder's own, and where its queue ends
        return self.out(Fn.gelu(self.d(torch.cat([near, near * near, unit], 2)) + self.q(c)[:, None]))[:, :, 0]


class Along(nn.Module):
    """What stands where a row would go, for its direction and its length. 12-24: both were chosen without anything about the
    ground beside the first building, so rows ran over the way out of our own labs: 1.6% of the buildings in a row near a standing lab,
    players 0 of 1,722. Each of the K nearest things is seen from the first building: in 8 directions for the direction, then in
    the one chosen, in steps of the row, for the length."""
    K, R, W, STEP, N = 48, 40, 64, 16, 34

    def __init__(self):
        super().__init__()
        self.ahead, self.side, self.nth = (nn.Embedding(2 * self.R + 1, self.W), nn.Embedding(2 * self.R + 1, self.W),
                                           nn.Embedding(self.N + 1, self.W))
        self.nb, self.q = nn.Linear(D, self.W), nn.Linear(D, self.W)
        self.mid, self.mid2 = nn.Linear(self.W, self.W), nn.Linear(self.W, self.W)
        self.to_dir, self.to_cs = nn.Linear(self.W, 1), nn.Linear(self.W, D)
        for m in (self.to_dir, self.to_cs):         # a model trained without it loads and plays the same
            nn.init.zeros_(m.weight)
            nn.init.zeros_(m.bias)
        a = torch.arange(8) * math.pi / 4
        self.register_buffer("eight", torch.stack([a.cos(), a.sin()], 1), persistent=False)
        self.register_buffer("sector", ((torch.arange(ex.NDIR) + 8) // 16) % 8, persistent=False)   # direction class -> which of the 8
        b = (torch.arange(ex.NDIR) + 0.5) * 2 * math.pi / ex.NDIR
        near = (b / (math.pi / 2)).round() * (math.pi / 2)      # a row along x or z is class 0, 32, 64, 96: its own axis, not half a class off
        b = torch.where(torch.arange(ex.NDIR) % 32 == 0, near, b)
        self.register_buffer("ways", torch.stack([b.cos(), b.sin()], 1), persistent=False)

    def look(self, h, xz, hide, at):
        """The K nearest things: offset from the place, what each is, whether it is near enough to count."""
        far = torch.round((xz - at[:, None]).abs().amax(2)) + torch.cumsum(torch.ones_like(xz[:, :, 0]), 1) / 16384
        d, i = torch.topk(far.masked_fill(hide, 1e9), self.K, dim=1, largest=False)
        off = torch.gather(xz, 1, i[:, :, None].expand(-1, -1, 2)) - at[:, None]
        return off, torch.gather(self.nb(h), 1, i[:, :, None].expand(-1, -1, self.W)), (d < self.R * self.STEP).to(h.dtype)

    def bin(self, v):
        return torch.floor(v / self.STEP + 0.5).clamp(-self.R, self.R).long() + self.R

    def directions(self, seen, cs):
        off, what, ok = seen
        dx, dz = self.eight[:, 0][None, :, None], self.eight[:, 1][None, :, None]
        a, s = off[:, None, :, 0] * dx + off[:, None, :, 1] * dz, off[:, None, :, 0] * dz - off[:, None, :, 1] * dx
        x = self.ahead(self.bin(a)) + self.side(self.bin(s)) + what[:, None] + self.q(cs)[:, None, None]
        return (self.to_dir(Fn.gelu(self.mid(Fn.gelu(x))))[..., 0] * ok[:, None]).sum(2)[:, self.sector]

    def length(self, seen, cs, gap, way):
        off, what, ok = seen
        v = self.ways[way.clamp(min=0)]
        a, s = off[:, :, 0] * v[:, :1] + off[:, :, 1] * v[:, 1:], off[:, :, 0] * v[:, 1:] - off[:, :, 1] * v[:, :1]
        n = torch.floor(a / (16.0 * gap.clamp(min=1).to(a.dtype))[:, None] + 1.5).clamp(0, self.N).long()    # 0: behind the first building
        x = self.ahead(self.bin(a)) + self.side(self.bin(s)) + self.nth(n) + what + self.q(cs)[:, None]
        return self.to_cs(Fn.gelu((Fn.gelu(self.mid2(Fn.gelu(x))) * ok[:, :, None]).sum(1)))


class InCell(nn.Module):
    """Scores for the map cells from what stands, is queued and was just ordered in each, and which of its metal spots
    are still free. 12-22: a cell token read only the shared slots, never its own contents, so the third starting extractor
    went to a spot already ordered with chance 0.40 and to the free one with 0.25 (spot_eval on held-out games)."""
    W, N, S, REACH = 96, 64, 512, 112.0        # width, cells a side at most, spots at most, a spot's things (elmos)

    def __init__(self):
        super().__init__()
        self.tok, self.h = nn.Linear(ex.F, self.W), nn.Linear(D, self.W)
        self.at_spot, self.spot = nn.Linear(self.W, self.W), nn.Linear(2 * self.W + 1, self.W)
        self.cell, self.q = nn.Linear(4 * self.W + D, self.W), nn.Linear(D, self.W)
        self.mid, self.out = nn.Linear(self.W, self.W), nn.Linear(self.W, 1)
        self.kinds = [ex.KINDS.index(k) for k in ("own", "ally", "enemy", "enemy_mem", "feature", "history", "queue")]   # feature: what a reclaim there gives
        nn.init.zeros_(self.out.weight)             # a model trained without it loads and plays the same
        nn.init.zeros_(self.out.bias)

    def forward(self, h, tok, xz, cellm, c):
        B, W = h.shape[0], self.W
        thing = tok[:, :, self.kinds].sum(2) > 0
        spotm = tok[:, :, ex.KINDS.index("spot")] > 0
        x = Fn.gelu(self.tok(tok) + self.h(h))
        # every thing to its nearest spot, if within reach: what is on, queued on or ordered on each spot
        pad = torch.zeros(B, self.S, device=h.device)
        s, i = torch.topk(torch.cat([spotm.float(), pad], 1), self.S, dim=1)      # the spots first, then filler
        # filler rows behind the tokens, so no index depends on the token count (an export froze a clamp to it)
        at = torch.gather(torch.cat([xz, torch.zeros(B, self.S, 2, device=h.device, dtype=xz.dtype)], 1), 1, i[:, :, None].expand(-1, -1, 2)).masked_fill((s <= 0)[:, :, None], 1e7)
        d, j = (xz[:, :, None] - at[:, None]).pow(2).sum(3).min(2)
        on = (thing & (d < self.REACH ** 2)).to(x.dtype)[:, :, None]
        zero = torch.zeros(B, self.S, W + 1, device=h.device, dtype=x.dtype)
        held = zero.scatter_add(1, j[:, :, None].expand(-1, -1, W + 1), torch.cat([self.at_spot(x), torch.ones_like(on)], 2) * on)
        sx = torch.gather(torch.cat([x, torch.zeros(B, self.S, W, device=h.device, dtype=x.dtype)], 1), 1, i[:, :, None].expand(-1, -1, W))
        sp = Fn.gelu(self.spot(torch.cat([sx, held[:, :, :W], (held[:, :, W:] > 0).to(x.dtype)], 2))) * (s > 0)[:, :, None]
        # both pooled into the cells of the grid (its corner: the first cell's)
        zero_at = xz.masked_fill(~cellm[:, :, None], 1e9).amin(1) - ex.CELL / 2
        def slot(p):
            g = torch.floor((p - zero_at[:, None]) / ex.CELL).clamp(0, self.N - 1).long()
            return g[:, :, 1] * self.N + g[:, :, 0]
        def pool(k, v):
            z = torch.zeros(B, self.N * self.N, v.shape[2], device=h.device, dtype=v.dtype)
            return z.scatter_add(1, k[:, :, None].expand(-1, -1, v.shape[2]), v)
        mine = slot(xz)
        both = torch.cat([pool(slot(at.clamp(max=1e6)), torch.cat([sp, sp * 0 + (s > 0)[:, :, None] * Fn.gelu(self.mid(sp))], 2)),
                          pool(mine, torch.cat([x, self.at_spot(x)], 2) * thing[:, :, None])], 2)
        own = torch.gather(both, 1, mine[:, :, None].expand(-1, -1, 4 * W))
        y = Fn.gelu(self.cell(torch.cat([own.sign() * torch.log1p(own.abs()), h], 2)) + self.q(c)[:, None])
        return self.out(Fn.gelu(self.mid(y)))[:, :, 0]


class Reach(nn.Module):
    """Adds to each place's or target's score what its distance from the unit drawn first, and from the end of that
    unit's queue, says (missing-inputs review, 12-22: worth 0.03 to 0.04 nats a choice; the scores saw neither)."""
    W = 48

    def __init__(self):
        super().__init__()
        self.d, self.q, self.out = nn.Linear(10, self.W), nn.Linear(D, self.W), nn.Linear(self.W, 1)
        nn.init.zeros_(self.out.weight)             # a model from before it plays the same
        nn.init.zeros_(self.out.bias)

    def forward(self, tok, pick, c):
        o, n = len(ex.KINDS) + ex.NSTAT, ex.F - ex.NEW
        at = tok[:, :, o + 2:o + 4]
        unit = (pick[:, :, None] * tok).sum(1)
        x = []
        for p in (unit[:, o + 2:o + 4], unit[:, n + 8:n + 10]):
            d = (at - p[:, None]) * 4               # in 1,024 elmos
            x += [d.clamp(-4, 4), torch.log1p(16 * (d.pow(2).sum(2, keepdim=True) + 1e-8).sqrt()) / 3]
        # 12-23: how much of the ground there this unit can get to, and whether that is known (it flies, or no map)
        g = ex.F - ex.GLANCE
        member = unit[:, g:g + ex.REACH_N]
        x += [(tok[:, :, g + ex.REACH_N:g + 2 * ex.REACH_N] * member[:, None]).sum(2, keepdim=True),
              member.sum(1)[:, None, None].expand(-1, tok.shape[1], 1)]
        # 12-23 night: how long this unit, at the health it has, would live under the fire known to cover that ground; and whether it has any
        fire = torch.exp(5 * tok[:, :, n + 15:n + 16].clamp(0, 4)) - 1      # not expm1: ONNX has none
        hp = (torch.exp(10 * unit[:, -1:].clamp(0, 2)) - 1)[:, :, None]
        x += [torch.exp(-hp / (fire + 1e-3) / 10), torch.exp(-hp / 1000)[:, :, 0:1].expand(-1, tok.shape[1], 1)]
        return self.out(Fn.gelu(self.d(torch.cat(x, 2)) + self.q(c)[:, None]))[:, :, 0]


class Odds(nn.Module):
    """Adds what our army there and around the unit drawn first is against the enemy army known there (12-23: ours sent 0.7 of the army it knew of
    there, players 1.4 to 1.5, though 84% of what it lost outnumbered it had known of). For places: at each place. For who comes along: at the place chosen, with the
    army around each unit that could come. The metal is in the tokens already (Game.glance: within about 1,000 elmos), as logs: never as one against the other."""
    W = 32

    def __init__(self):
        super().__init__()
        self.d, self.q, self.out = nn.Linear(8, self.W), nn.Linear(D, self.W), nn.Linear(self.W, 1)
        nn.init.zeros_(self.out.weight)             # a model from before it plays the same
        nn.init.zeros_(self.out.bias)

    def forward(self, tok, pick, c, place=None):
        """place: the token index of the place chosen (-1 none); None: every token is a place."""
        k = ex.F - ex.GLANCE + 2 * ex.REACH_N
        near = torch.exp(5 * tok[:, :, k:k + 2].clamp(0, 3)) - 1          # our army, theirs (metal)
        unit = (pick[:, :, None] * near).sum(1)[:, None].expand(-1, tok.shape[1], -1)
        if place is None:
            us, them, come = near[:, :, :1], near[:, :, 1:], unit[:, :, :1]
        else:
            at = near[torch.arange(len(place), device=place.device), place.clamp(min=0)] * (place >= 0)[:, None]
            us, them, come = at[:, None, :1].expand(-1, tok.shape[1], 1), at[:, None, 1:].expand(-1, tok.shape[1], 1), near[:, :, :1]
        lg = lambda a, b: ((torch.log(a + 100) - torch.log(b + 100)) / 2).clamp(-3, 3)      # noqa: E731
        x = [lg(us, them), lg(come, them), lg(us + come, them), lg(unit[:, :, :1], them), torch.log1p(them) / 5, torch.log1p(us) / 5,
             torch.log1p(come) / 5, (them > 0).to(tok.dtype)]
        return self.out(Fn.gelu(self.d(torch.cat(x, 2)) + self.q(c)[:, None]))[:, :, 0]


class Leave(nn.Module):
    """Adds to each place's score whether the unit drawn first would be further from the armed enemies near it there than where it stands, and what fire covers the place
    against what reaches it now, with its health (12-26: told a commander had 2 s to live and 12% health, the network's moves led away from the enemy as often as unhurt, 47%;
    players 24% unhurt, 55% under 30% health. All of it was in the tokens, never one place against the other). Learned from the orders like the rest."""
    W, NEARBY = 48, 700.0

    def __init__(self):
        super().__init__()
        self.d, self.q, self.out = nn.Linear(14, self.W), nn.Linear(D, self.W), nn.Linear(self.W, 1)
        nn.init.zeros_(self.out.weight)             # a model from before it plays the same
        nn.init.zeros_(self.out.bias)

    def facts(self, tok, pick):
        o, n, dps = len(ex.KINDS) + ex.NSTAT, ex.F - ex.NEW, len(ex.KINDS) + ex.STAT_NAMES.index("ground_dps")
        tok = tok.float()
        at = tok[:, :, o:o + 2] * 8
        unit = (pick[:, :, None] * tok).sum(1)
        me = unit[:, o:o + 2] * 8                   # in 1,024 elmos
        foe = tok[:, :, ex.KINDS.index("enemy")] * (tok[:, :, dps] > 0)
        gap = ((at - me[:, None]).pow(2).sum(2) + 1e-6).sqrt()
        w = foe * torch.exp(-gap * 1024 / self.NEARBY)
        some = w.sum(1, keepdim=True)
        mid = (w[:, :, None] * at).sum(1) / (some + 1e-6)
        off = ((at - mid[:, None]).pow(2).sum(2) + 1e-6).sqrt() - ((me - mid).pow(2).sum(1, keepdim=True) + 1e-6).sqrt()
        there = some > 0.01
        off = torch.where(there, off, torch.zeros_like(off)).clamp(-3, 3)
        size = torch.log1p(some) * there
        fire = torch.exp(5 * tok[:, :, n + 15].clamp(0, 4)) - 1
        here = (torch.exp(5 * unit[:, n + 12:n + 13].clamp(0, 4)) - 1)          # that reaches it now or within SOON seconds
        less = (torch.log(fire + 30) - torch.log(here + 30)) / 3
        hurt, dying, lost = 1 - unit[:, o + 4:o + 5].clamp(0, 1), unit[:, n + 13:n + 14], unit[:, n + 18:n + 19]
        wide = lambda v: v.expand(-1, tok.shape[1])      # noqa: E731
        x = [off, off * hurt, off * dying, off * lost, off * size, off.clamp(-.3, .3) * 3, less, less * hurt, less * dying, less * lost, wide(hurt), wide(dying), wide(size), wide(there.to(off.dtype))]
        return torch.stack(x, 2).to(self.d.weight.dtype)

    def forward(self, tok, pick, c):
        return self.out(Fn.gelu(self.d(self.facts(tok, pick)) + self.q(c)[:, None]))[:, :, 0]


class Purse(nn.Module):
    """What the two bars at the top of the screen show: how full metal and energy are, whether each is filling or emptying and how fast. The scene had the
    amounts as logs only, where half full and full are 0.14 apart, and the choice of what to build did not follow them (12-23, held-out players: labs and nano
    turrets 1.4% of builds with metal under a tenth, 15.2% over half; the model 4.2 and 9.7, the same with the metal numbers of the other kind of moment)."""
    STEPS = (50, 150, 300, 450, 600, 900, 1500)      # 12-26: the energy in the bank in steps; with 20 it called for d-guns (500 a shot) as often as with 950

    def __init__(self):
        super().__init__()
        self.a, self.b = nn.Linear(16 + len(self.STEPS), 64), nn.Linear(64, D)
        nn.init.zeros_(self.b.weight)             # a model from before it plays the same
        nn.init.zeros_(self.b.bias)

    def forward(self, x):
        """x: the scene (examples.Game.glob): from 1 on amount, storage, asked, income, spent of metal, then of energy, as log / 5."""
        out = []
        for i in (1, 6):
            now, room, ask, inc, out_ = (torch.exp(5 * x[:, i:i + 5].float().clamp(0, 4)) - 1).unbind(1)
            known = (room > 1).float()                  # hidden from this moment (scene()): all 0
            fill = (now / (room + 1)).clamp(0, 1)
            out += [known * v for v in (fill, torch.sigmoid(20 * (fill - 0.9)), torch.sigmoid(20 * (0.1 - fill)), (inc - ask) / (inc + ask + 1), (inc - out_) / (inc + out_ + 1),
                                        torch.tanh(30 * (inc - out_) / (room + 1)), torch.log1p(inc) / 5, torch.ones_like(fill))]
        out += [known * torch.sigmoid(12 * torch.log((now + 10) / s)) for s in self.STEPS]
        return self.b(Fn.gelu(self.a(torch.stack(out, 1).to(self.a.weight.dtype))))


class OpeningNet(nn.Module):
    def __init__(self, layers=4, ctx=False, nmode=None, arch="pairs", latents=LATENTS, back=2):
        """arch "latent" (12-21 evening, docs/next-model.md): `latents` slots read every token, think among
        themselves, and every token reads back from them (`back` rounds): the cost grows with the token count, not
        its square, so 20,000 units fit. "pairs": every token reads every other (the models before)."""
        """ctx: the map context (features, metal spots, cells) is read by the other tokens in every layer but not
        updated itself; its cost no longer grows with the square of the token count. The batches are then
        collate(..., ctx=True)."""
        super().__init__()
        self.ctx = ctx
        if ctx:
            self.cff = nn.Sequential(nn.LayerNorm(D), nn.Linear(D, 2 * D), nn.GELU(), nn.Linear(2 * D, D))
        self.inp = nn.Sequential(nn.Linear(ex.F, D), nn.GELU(), nn.Linear(D, D))
        self.ginp = nn.Sequential(nn.Linear(NG, D), nn.GELU(), nn.Linear(D, D))
        self.register_buffer("no_xy", torch.ones(()))       # 1: where a thing stands on the map is not told, only from the own start and its neighbours (seen())
        self.hid = nn.Parameter(torch.zeros(len(SCENE_GROUPS), D))     # says that a group is hidden (scene())
        self.arch = arch
        if arch == "latent":
            self.lat = nn.Parameter(torch.randn(latents, D) * 0.02)
            self.reads = nn.ModuleList(CrossBlock(prior=True) for _ in range(layers))
            self.blocks = nn.ModuleList(Block(heads=8) for _ in range(layers))
            self.backs = nn.ModuleList(CrossBlock() for _ in range(back))
        else:
            self.blocks = nn.ModuleList(Block() for _ in range(layers))
        self.norm = nn.LayerNorm(D)
        # the known enemy, pooled (mean and max of its tokens), straight into the decision (12-22: the enemy in view
        # moved the build choice by 0.3 points, players by 4-5; results/opening/2026-12-21-scouting-reaction.md).
        # Zero at first, so a model trained without it loads and plays the same.
        self.foe = nn.Linear(2 * D, D)
        nn.init.zeros_(self.foe.weight)
        nn.init.zeros_(self.foe.bias)
        self.act = nn.Linear(D, 1)
        self.act_read = ActRead()
        nn.init.zeros_(self.act_read.out[2].weight)     # a model trained without it loads and plays the same
        nn.init.zeros_(self.act_read.out[2].bias)
        nn.init.zeros_(self.act_read.up.weight)
        nn.init.zeros_(self.act_read.up.bias)
        self.sel_q = nn.Linear(D, D)
        self.sel_k = nn.Linear(D, D)
        self.kind = nn.Linear(D, NK)
        self.kind_emb = nn.Embedding(NK, D)
        nmode = nmode or ex.NMODE     # models before 12-21 16:00 have 8 (shift ctrl alt only)
        self.mode = nn.Linear(D, nmode)
        self.mode_emb = nn.Embedding(nmode, D)
        self.state = nn.Linear(D, 3)       # move state, fire state, repeat: the value
        self.opt_in = nn.Sequential(nn.Linear(ex.NSTAT, D), nn.GELU(), nn.Linear(D, D))
        self.what_q = nn.Linear(D, D)
        self.cell_q = nn.Linear(D, D)
        self.cell_k = nn.Linear(D, D)
        self.fine = nn.Sequential(nn.Linear(2 * D, D), nn.GELU(), nn.Linear(D, 64))
        self.fine_emb = nn.Embedding(64, D)
        self.finer = nn.Sequential(nn.Linear(2 * D, D), nn.GELU(), nn.Linear(D, 16))
        self.slot_v, self.slot_k, self.slot_q = nn.Linear(D, D), nn.Linear(D, D), nn.Linear(D, D)
        self.fine_pos, self.finer_pos = nn.Parameter(torch.zeros(64, D)), nn.Parameter(torch.zeros(16, D))
        self.near, self.nearer = Beside(16), Beside(8)
        self.incell = InCell()
        self.to_cell, self.to_tgt = Reach(), Reach()
        self.odds_cell, self.odds_with = Odds(), Odds()
        self.leave = Leave()
        self.purse = Purse()
        self.to_with = Reach()      # 12-23: how far each unit that could come along is (ours took builders along from 451 elmos, players 40)
        self.face = nn.Linear(D, 4)
        self.around = Around()
        self.sees = True          # off for a model trained without it: its exported form has no such input
        self.tgt_q = nn.Linear(D, D)
        self.tgt_k = nn.Linear(D, D)
        self.with_q, self.with_k, self.with_p = nn.Linear(D, D), nn.Linear(D, D), nn.Linear(D, D)
        self.won = nn.Sequential(nn.Linear(D, D), nn.GELU(), nn.Linear(D, 1))   # will this side win: learned, not played
        # what comes next (12-23), learned, not played: each own unit's fate, the side's state in a minute
        self.ahead = nn.ModuleDict({"fate": nn.Sequential(nn.Linear(2 * D, D), nn.GELU(), nn.Linear(D, 2)),
                                    "later": nn.Sequential(nn.Linear(D, D), nn.GELU(), nn.Linear(D, ex.AHEAD)),
                                    "plan": nn.Sequential(nn.Linear(D, D), nn.GELU(), nn.Linear(D, ex.PLAN_N)),
                                    "aim": nn.Sequential(nn.Linear(D, D), nn.GELU(), nn.Linear(D, ex.AIM_K))})      # played: drawn, then shown to it
        # per order kind, the token kinds its target may be (examples.TGT_TOKENS, from players' orders); other kinds
        # any. Not saved with the weights: every model gets the table of this code.
        ok = torch.ones(NK, len(ex.KINDS))
        for ki, cmd in enumerate(ex.ORDER_KINDS):
            if cmd in ex.TGT_TOKENS:
                ok[ki] = torch.tensor([float(k in ex.TGT_TOKENS[cmd]) for k in ex.KINDS])
        self.register_buffer("tgt_ok", ok, persistent=False)
        self.group = True       # has the "with" head (models before 12-21 do not: load_net sets it)
        # the gesture's line (docs/gestures.md), given the group that takes it: spacing, direction, build count
        self.span_g, self.span_n = nn.Linear(D, D), nn.Embedding(8, D)
        self.gap = nn.Linear(D, ex.NGAP)
        self.gap_emb = nn.Embedding(ex.NGAP, D)
        self.dir = nn.Linear(D, ex.NDIR)
        self.dir_emb = nn.Embedding(ex.NDIR, D)
        self.sn = nn.Linear(D, ex.NSN)
        self.sn_emb = nn.Embedding(ex.NSN, D)       # a grid (12-23): rows, and the step to the next, given the row
        self.rows = nn.Linear(D, ex.NROWS)
        self.rows_emb = nn.Embedding(ex.NROWS, D)
        self.across = nn.Linear(D, ex.NACROSS)
        self.grids = True
        self.rad = nn.Linear(D, ex.NRAD)     # a circle's size, given its place (12-22 night)
        self.areas = True       # has it, and the order kinds that came with it
        self.along, self.sees_row = Along(), True
        self.at_lab = AtLab()
        self.span = True        # has the line parts (models before 12-21 evening do not)

    def seen(self, tok):
        """The tokens as they are read in: without their raw place on the map (12-25, apexearth's: a place should be known by what is near it). The scores of
        places still measure distances with it."""
        o = len(ex.KINDS) + ex.NSTAT
        rest = 1 - self.no_xy
        return torch.cat([tok[:, :, :o], tok[:, :, o:o + 2] * rest, tok[:, :, o + 2:]], 2)

    def encode(self, b):
        if self.arch == "latent":
            return self.encode_latent(b)
        if self.ctx:
            return self.encode_ctx(b)
        x = torch.cat([sum(self.scene(b))[:, None], self.inp(self.seen(b["tok"]))], 1)
        pad = torch.cat([torch.zeros_like(b["pad"][:, :1]), b["pad"]], 1)
        keep = ~pad[:, None, None, :]
        for blk in self.blocks:
            x = blk(x, keep)
        h = self.norm(x)
        return h[:, 0], h[:, 1:]

    def encode_latent(self, b):
        """The scene (glob, then the slots) reads the tokens, thinks, and every token reads back: g the scene's
        first slot, h one row per token."""
        x = self.inp(self.seen(b["tok"]))
        B = x.shape[0]
        scene, purse = self.scene(b)       # the bars: read by the scene, and once more straight into every choice
        lat = torch.cat([(scene + purse)[:, None], self.lat[None].expand(B, -1, -1).to(x.dtype)], 1)
        keep = ~b["pad"][:, None, None, :]
        # commanders (own, allied, enemy, and what an enemy decoy imitates): the reads' learned prior applies to them
        mark = (b["tok"][:, :, len(ex.KINDS) + ex.STAT_NAMES.index("commander")] > 0).float()
        for read, think in zip(self.reads, self.blocks):
            lat = read(lat, x, keep, mark)
            lat = think(lat, None)
        h = x
        for back in self.backs:
            h = back(h, lat)
        return self.norm(lat[:, 0]) + purse, self.norm(h)

    def encode_ctx(self, b):
        nq = b["nq"]
        x = self.inp(self.seen(b["tok"]))
        xq = torch.cat([sum(self.scene(b))[:, None], x[:, :nq]], 1)
        xc = x[:, nq:]
        xc = xc + self.cff(xc)
        pad = torch.cat([torch.zeros_like(b["pad"][:, :1]), b["pad"]], 1)
        keep = ~pad[:, None, None, :]
        for blk in self.blocks:
            xq = blk(xq, keep, xc)
        h = self.norm(torch.cat([xq, xc], 1))
        return h[:, 0], h[:, 1:]

    def scene(self, b):
        """The scene's numbers, read in. In training each group of them is hidden from a moment with chance HIDE_SCENE, at random
        (12-23), so that no one of them is leant on alone; a mark says so, as 0 would read as "no energy". Never in play."""
        x = b["glob"]
        x = torch.cat([x[:, :16], x[:, 16:18] * (1 - self.no_xy), x[:, 18:]], 1)       # nor the own start's raw place
        if not self.training:
            return self.ginp(x), self.purse(x)
        gone = torch.rand(x.shape[0], len(SCENE_GROUPS), device=x.device) < HIDE_SCENE
        cols = torch.zeros(len(SCENE_GROUPS), x.shape[1], device=x.device)
        for i, c in enumerate(SCENE_GROUPS):
            cols[i, c] = 1
        x = x * (1 - (gone.float() @ cols).clamp(max=1))
        return self.ginp(x) + gone.to(self.hid.dtype) @ self.hid, self.purse(x)

    def squares(self, h, xz, corner, size, n, pos, q, pad):
        """Scores for the n x n squares from `corner`, each `size` elmos: from what lies in each square (metal spots,
        buildings, queued builds, rocks) and the square's place."""
        ij = torch.floor((xz - corner[:, None]) / size).long()
        inside = (ij >= 0).all(2) & (ij < n).all(2) & ~pad
        slot = (ij[:, :, 1] * n + ij[:, :, 0]).clamp(0, n * n - 1)
        v = self.slot_v(h) * inside[:, :, None]
        sq = torch.zeros(h.shape[0], n * n, h.shape[2], device=h.device, dtype=v.dtype)
        sq = sq.scatter_add(1, slot[:, :, None].expand(-1, -1, h.shape[2]), v)
        return ((self.slot_k(sq + pos) @ q[:, :, None])[:, :, 0] / math.sqrt(D))

    def forward(self, b):
        """Logits for every part, each given the player's actual earlier parts (teacher forcing)."""
        g, h = self.encode(b)
        return self.heads(g, h, b)

    def heads(self, g, h, b):
        """Every part's logits from the encoded scene, given the earlier parts in b (in play: the ones drawn)."""
        neg = -1e9
        own = b["tok"][:, :, ex.KINDS.index("own")] > 0
        cellm = b["tok"][:, :, ex.KINDS.index("cell")] > 0
        tk = b["tok"]
        foe = ((tk[:, :, ex.KINDS.index("enemy")] + tk[:, :, ex.KINDS.index("enemy_mem")]) > 0)[:, :, None]
        has = foe.sum(1)
        n_foe = has.clamp(min=1)
        g = g + self.foe(torch.cat([(h * foe).sum(1) / n_foe, h.masked_fill(~foe, -1e4).amax(1) * (has > 0)], 1))
        more, recent = self.act_read(g, self.seen(b["tok"]))
        out = {"act": self.act(g)[:, 0] + more, "won": self.won(g)[:, 0], "aim": self.ahead["aim"](g)}
        if "fate" in b:       # only in training: play has no use for it
            out["fate"] = self.ahead["fate"](torch.cat([h, g[:, None].expand_as(h)], 2))
            out["later"] = self.ahead["later"](g)
            out["plan"] = self.ahead["plan"](g)
        g = g + recent
        out["sel"] = (self.sel_k(h) @ self.sel_q(g)[:, :, None])[:, :, 0] / math.sqrt(D)
        out["sel"] = out["sel"].masked_fill(~own, neg)
        hp = (b["pick"][:, :, None] * h).sum(1)       # the unit drawn first
        c = g + hp
        out["kind"] = self.kind(c)
        c = c + self.kind_emb(b["kind"].clamp(min=0))
        out["mode"] = self.mode(c)
        c = c + self.mode_emb(b["mode"].clamp(min=0))
        out["state"] = self.state(c)
        oe = self.opt_in(b["opt"])
        out["what"] = (oe @ self.what_q(c)[:, :, None])[:, :, 0].masked_fill(b["opad"], neg)
        idx = b["what"].clamp(min=0)
        c = c + oe[torch.arange(len(idx)), idx] * (b["what"] >= 0)[:, None]
        o = len(ex.KINDS) + ex.NSTAT
        xz = b["tok"][:, :, o:o + 2] * 8192
        out["cell"] = ((self.cell_k(h) @ self.cell_q(c)[:, :, None])[:, :, 0] / math.sqrt(D)
                       + self.incell(h, self.seen(b["tok"]), xz, cellm, c)
                       + self.to_cell(tk, b["pick"], c) + self.at_lab(tk, b["pick"], c) + self.odds_cell(tk, b["pick"], c) + self.leave(tk, b["pick"], c)).masked_fill(~cellm, neg)
        hc = h[torch.arange(len(idx)), b["cell"].clamp(min=0)]
        corner = xz[torch.arange(len(idx)), b["cell"].clamp(min=0)] - ex.CELL / 2   # a cell token sits at its centre
        q = self.slot_q(c + hc)
        out["fine"] = self.fine(torch.cat([c, hc], 1)) + self.squares(h, xz, corner, 64, 8, self.fine_pos, q, b["pad"])
        hide = b["pad"] | cellm
        out["fine"] = out["fine"] + self.near(h, xz, hide, corner, 64, 8, c)
        fi = b["fine"].clamp(min=0)
        corner2 = corner + torch.stack([fi % 8, fi // 8], 1) * 64
        out["finer"] = (self.finer(torch.cat([c, hc + self.fine_emb(fi)], 1))
                        + self.squares(h, xz, corner2, 16, 4, self.finer_pos, q, b["pad"])
                        + self.nearer(h, xz, hide, corner2, 16, 4, c))
        out["face"] = self.face(c)
        if self.sees:
            fr = b["finer"].clamp(min=0)
            at = corner2 + torch.stack([fr % 4, fr // 4], 1) * 16 + 8
            out["face"] = out["face"] + self.around(h, xz, hide, at, c, hc)
        allow = (b["tok"][:, :, :len(ex.KINDS)] @ self.tgt_ok[b["kind"].clamp(min=0)][:, :, None])[:, :, 0] > 0
        out["tgt"] = ((self.tgt_k(h) @ self.tgt_q(c)[:, :, None])[:, :, 0] / math.sqrt(D)
                       + self.to_tgt(tk, b["pick"], c)).masked_fill(
            b["pad"] | ~allow, neg)
        out["rad"] = self.rad(c + hc * (b["cell"] >= 0)[:, None])
        # the other own units given the same order, each its own yes or no, once the order is known
        qw = self.with_q(c + hc * (b["cell"] >= 0)[:, None] + self.with_p(hp))
        out["with"] = ((self.with_k(h) @ qw[:, :, None])[:, :, 0] / math.sqrt(D) + self.to_with(tk, b["pick"], c)
                       + self.odds_with(tk, b["pick"], c, b["cell"])).masked_fill(
            ~own | (b["pick"] > 0), neg)
        if self.span:
            # the group: in training the player's (sel), in play the unit drawn first and those that joined
            grp = b.get("grp", b.get("sel", b["pick"]))
            cnt = grp.sum(1)
            gs = (grp[:, :, None] * h).sum(1) / cnt.clamp(min=1)[:, None]
            nb = torch.log2(cnt.clamp(min=1)).floor().long().clamp(max=7)
            cs = c + hc * (b["cell"] >= 0)[:, None] + self.span_g(gs) + self.span_n(nb)
            out["gap"] = self.gap(cs)
            cs = cs + self.gap_emb(b["gap"].clamp(min=0))
            out["dir"] = self.dir(cs)
            if self.sees and self.sees_row:
                seen = self.along.look(h, xz, hide, at)
                out["dir"] = out["dir"] + self.along.directions(seen, cs)
            cs = cs + self.dir_emb(b["dir"].clamp(min=0))
            if self.sees and self.sees_row:
                cs = cs + self.along.length(seen, cs, b["gap"], b["dir"])
            out["sn"] = self.sn(cs)
            if self.grids:
                cs = cs + self.sn_emb(b["sn"].clamp(min=0))
                out["rows"] = self.rows(cs)
                out["across"] = self.across(cs + self.rows_emb(b["rows"].clamp(min=0)))
        return {k: v.float() for k, v in out.items()}


PLAN_MEAN = 1.5       # about the mean of the winners' double count: divided out, so the step stays as long


def counts(b):
    """How many examples each part of the loss applies to: as losses() counts them, from the batch alone."""
    n = {"act": b["act"] >= 0, "won": b["won"] >= 0, "dies": b["fate"][:, :, 0] >= 0, "gets": b["fate"][:, :, 1] >= 0, "later": ~torch.isnan(b["later"]),
         "plan": ~torch.isnan(b["plan"]), "sel": b["has_sel"], "with": b["has_sel"]}
    if "aim" in b:
        n["aim"] = b["aim"] >= 0
    for k in PARTS:
        n[k] = (b[k] >= 0) & b["has_sel"] if k in GIVEN else b[k] >= 0
    return {k: int(m.sum()) for k, m in n.items()}


PARTS = ("kind", "mode", "state", "what", "cell", "fine", "finer", "face", "tgt", "gap", "dir", "sn", "rad", "rows", "across")
GIVEN = ("gap", "dir", "sn", "rows", "across")      # the line is read given the group; none seen, nothing to learn


def losses(out, b):
    """Loss per part over the examples it applies to, each by its own weight, over their count; and the count. Never over the sum of the weights: a moment alone in its piece
    then counted in full whatever its weight (12-24: rare orders, mostly in big late moments that fill a piece alone, counted up to 4 times too much)."""
    res = {}
    say = b["say"] if "say" in b else torch.ones(len(b["act"]), device=b["act"].device)      # held-out questions weigh the same
    m = b["act"] >= 0
    if m.any():
        w = say[m]
        res["act"] = ((Fn.binary_cross_entropy_with_logits(out["act"][m], b["act"][m].float(), reduction="none") * w).mean(), int(m.sum()))
    m = b["won"] >= 0
    if m.any() and "won" in out:
        res["won"] = (Fn.binary_cross_entropy_with_logits(out["won"][m], b["won"][m].float()), int(m.sum()))
    if "fate" in out:
        for i, k in enumerate(("dies", "gets")):
            m = b["fate"][:, :, i] >= 0
            if m.any():
                res[k] = (Fn.binary_cross_entropy_with_logits(out["fate"][:, :, i][m], b["fate"][:, :, i][m]), int(m.sum()))
        m = ~torch.isnan(b["later"])
        if m.any():
            res["later"] = (Fn.smooth_l1_loss(out["later"][m], b["later"][m], beta=0.2), int(m.sum()))
        m = ~torch.isnan(b["plan"])
        if m.any():         # what the side goes on to finish, lose and earn: the winners' count twice
            w = b["plan_w"][:, None].expand_as(m)[m] / PLAN_MEAN
            res["plan"] = ((Fn.smooth_l1_loss(out["plan"][m], b["plan"][m], beta=0.2, reduction="none") * w).mean(), int(m.sum()))
    m = b["aim"] >= 0 if "aim" in b else b["act"] < -1
    if m.any() and "aim" in out:        # the winners' count twice, as in plan
        w = b["plan_w"][m] / PLAN_MEAN
        res["aim"] = ((Fn.cross_entropy(out["aim"][m], b["aim"][m], reduction="none") * w).mean(), int(m.sum()))
    m = b["has_sel"]
    if m.any():     # the chance of the actual set: the selected units against the rest, as a share
        lp = torch.log_softmax(out["sel"][m], 1)
        s = b["sel"][m]
        res["sel"] = (-(lp * s).sum(1).div(s.sum(1)).mean(), int(m.sum()))
        lw = out["with"][m]     # summed over the own units that could join, per order
        yw = (s - b["pick"][m]).clamp(min=0)
        res["with"] = ((Fn.binary_cross_entropy_with_logits(lw, yw, reduction="none") * (lw > -1e8)).sum(1).mean(),
                       int(m.sum()))
    for k in PARTS:
        if k not in out:
            continue
        m = b[k] >= 0
        if k in GIVEN:
            m = m & b["has_sel"]
        if m.any():
            w = say[m] if k in CHOICE else torch.ones_like(say[m])
            res[k] = ((Fn.cross_entropy(out[k][m], b[k][m], reduction="none") * w).mean(), int(m.sum()))
    return res


def to_dev(b, dev):
    return {k: v.to(dev, non_blocking=True) if torch.is_tensor(v) else v for k, v in b.items()}


def save_whole(obj, path):
    """torch.save that never leaves a half-written file under its name (snap_deploy and train_watch read them)."""
    tmp = path.with_suffix(".tmp")
    torch.save(obj, tmp)
    tmp.replace(path)


def widen_stats(w, width, tokens):
    """An input layer's weight [D, old width] for more unit stats per type (stats v5, 12-21): each block of a type's
    stats (own, mean and max over what it builds) keeps its old columns first; the new stats start at 0, so the
    widened model computes what the old one did until training moves them. tokens: the token layer (kinds first,
    the other columns after the stats)."""
    head = len(ex.KINDS) if tokens else 0
    tail_new = width - head - ex.NSTAT
    old_raw = (w.shape[1] - head - tail_new) // 3
    if old_raw <= 0 or head + 3 * old_raw + tail_new != w.shape[1]:
        raise RuntimeError("cannot widen a layer of width %d to %d" % (w.shape[1], width))
    out = torch.zeros(w.shape[0], width, dtype=w.dtype, device=w.device)
    out[:, :head] = w[:, :head]
    for p in range(3):
        out[:, head + p * ex.RAW:head + p * ex.RAW + old_raw] = w[:, head + p * old_raw:head + (p + 1) * old_raw]
    out[:, head + ex.NSTAT:] = w[:, head + 3 * old_raw:]
    return out


# the older kind each of the nine kinds of 12-22 night starts as: circles of reclaim, resurrect, repair, attack, set
# target; set target, resurrect one wreck, a lab's stop, dgun
LIKE = (90, 90, 40, 20, 20, 20, 90, 5, 16)


def fit_old(old, net):
    """An older checkpoint's weights fitted to net's input widths: more unit stats (widen_stats), scene inputs and
    token columns added at the end (12-21 night: commanders alive; an own unit flies when idle) get weights of 0, so
    the model computes what it did; an order kind added before "other" (12-21 night: fly/land, 145) starts as a copy
    of fire state's, less likely by e^2."""
    own = net.state_dict()
    reads = [k for k, w in own.items() if w.dim() == 2 and w.shape[1] == ex.F]     # every layer that reads whole tokens
    for k in reads + ["opt_in.0.weight"]:
        if k in old and k in own and old[k].shape != own[k].shape:
            w, width = old[k], own[k].shape[1]
            if k.startswith("opt_in"):
                old[k] = widen_stats(w, width, False)
                continue
            # the token layer: its old tail (the columns after the stats) was 25 wide before the flies column, 26
            # before the idle columns (12-22), 28 now. Widths alone are ambiguous (223 fits 63 stats + 25 or 62 + 28),
            # so take the tail that leaves the most stats (review 12-22: stats grew only before the tail did).
            head, new_tail = len(ex.KINDS), width - len(ex.KINDS) - ex.NSTAT
            fits = [(n // 3, t) for t in (25, 26, 28, 35, 39, 44, 45, 48, 52, 54, 76, 85) for n in [w.shape[1] - head - t]
                    if t <= new_tail and n > 0 and n % 3 == 0 and n // 3 <= ex.RAW]
            if not fits:
                raise RuntimeError("cannot fit a token layer of width %d to %d" % (w.shape[1], width))
            _, t = max(fits)
            w2 = widen_stats(w, head + ex.NSTAT + t, True)
            old[k] = torch.cat([w2, w2.new_zeros(w2.shape[0], new_tail - t)], 1)
    for k in ("to_cell.d.weight", "to_tgt.d.weight"):      # 12-23: two more facts of each place
        if k in old and old[k].shape[1] < own[k].shape[1]:
            old[k] = torch.cat([old[k], old[k].new_zeros(old[k].shape[0], own[k].shape[1] - old[k].shape[1])], 1)
    k = "purse.a.weight"                       # 12-26: the energy steps
    if k in old and old[k].shape[1] < own[k].shape[1]:
        old[k] = torch.cat([old[k], old[k].new_zeros(old[k].shape[0], own[k].shape[1] - old[k].shape[1])], 1)
    k = "ginp.0.weight"
    if k in old and k in own and old[k].shape[1] < own[k].shape[1]:
        old[k] = torch.cat([old[k], old[k].new_zeros(old[k].shape[0], own[k].shape[1] - old[k].shape[1])], 1)
    if "hid" in old and old["hid"].shape[0] < own["hid"].shape[0]:      # a new group of scene numbers (12-24)
        old["hid"] = torch.cat([old["hid"], old["hid"].new_zeros(own["hid"].shape[0] - old["hid"].shape[0], old["hid"].shape[1])])
    fire = ex.ORDER_KINDS.index(45)
    for k in ("kind.weight", "kind.bias", "kind_emb.weight"):
        if k not in old or k not in own:
            continue
        if old[k].shape[0] == 17:
            row = old[k][fire:fire + 1] - (2 if k == "kind.bias" else 0)
            old[k] = torch.cat([old[k][:-1], row, old[k][-1:]], 0)
        if old[k].shape[0] == 18 and own[k].shape[0] == NK:    # 12-22 night: each starts as the kind most like it, rarer
            like = [ex.ORDER_KINDS.index(c) for c in LIKE]
            old[k] = torch.cat([old[k][:-1], old[k][like] - (3 if k == "kind.bias" else 0), old[k][-1:]], 0)
    return old


def load_net(path, dev="cuda"):
    """A trained model on dev, in eval mode; its `ctx` says which batch layout it reads. An older model is fitted
    to today's inputs (fit_old); parts it lacks start at their initial values (the commander priors at 0)."""
    ck = torch.load(path, map_location=dev)
    shape = ck.get("shape", {})          # arch, layers (models before 12-21 evening: none, the pairs model)
    net = OpeningNet(ctx=ck.get("ctx", False), nmode=ck["net"]["mode.weight"].shape[0], **shape).to(dev).eval()
    missing = net.load_state_dict(fit_old(ck["net"], net), strict=False).missing_keys
    if any(not k.startswith(("no_xy", "with_", "to_with.", "won.", "ahead.", "hid", "span_", "gap", "dir", "sn.", "sn_emb", "rows", "across", "around.", "along.", "at_lab.", "foe.", "act_read.", "near.", "nearer.", "incell.", "rad.", "to_cell.", "to_tgt.", "odds_", "purse.", "leave.")) and not k.endswith(".prior")
           for k in missing):
        raise RuntimeError("model lacks %s" % missing)
    if "no_xy" in missing:       # trained with it
        net.no_xy.zero_()
    net.group = not any(k.startswith("with_") for k in missing)
    net.span = not any(k.startswith("gap") for k in missing)
    net.grids = not any(k.startswith("rows") for k in missing)
    net.sees = not any(k.startswith("around.") for k in missing)
    net.sees_row = not any(k.startswith("along.") for k in missing)
    net.areas = not any(k.startswith("rad.") for k in missing)
    net.aims = not any(k.startswith("ahead.aim") for k in missing)      # it can name an aim: exported as l_aim
    return net


TURNS = True    # each visit to a game sees it mirrored or turned one of 8 ways (12-25; tools/turns.py: a building's facing was learnt by the map's sides)
TIMES = {}      # a game named n times in the --games file is drawn n times a pass (12-23: team games 3, beside 1,755 1v1s)
ONLY = None     # --games <file>: train and check on only the games named in it, one file name a line (12-22: narrow runs)


def views(split, held):
    paths = sorted(p for p in ex.VIEWS.glob("*.npz") if not p.name.endswith(".tmp.npz"))   # .tmp: being written
    if split == "same":       # memorising runs (12-22): checked on the very games they train on
        return [p for p in paths if ONLY is None or p.name in ONLY]
    if ONLY is not None:
        paths = [p for p in paths if p.name in ONLY]
    else:
        paths = [p for p in paths if not p.name.startswith("own_")]
    return [p for p in paths if held_out(p, split) == held]


EMA = 0.9995          # the averaged weights' decay per step (about 2,000 steps, ten minutes); 0: none
MICRO = 48000         # a batch goes through the card in pieces of at most this many padded tokens, one step for all (12-23: his other game took 4.6 GB
                      # of the card, training spilled out of it and did 38 steps in 10 minutes)
TOK_BUDGET = 96000    # a batch's padded tokens (12-21 evening: a big team game's moment has up to ~25,000 tokens)
MAX_B = 64            # and at most this many examples


def by_budget(examples):
    """Lists of examples whose padded size (most tokens x count) stays within TOK_BUDGET, at most MAX_B each."""
    buf, most = [], 0
    for e in examples:
        t = len(e[0])
        if buf and (max(most, t) * (len(buf) + 1) > TOK_BUDGET or len(buf) >= MAX_B):
            yield buf
            buf, most = [], 0
        buf.append(e)
        most = max(most, t)
    if buf:
        yield buf


SORT_BUF = 256        # moments a worker gathers and sorts by size before cutting batches (12-21 review: 43% padding
                      # unsorted, 12% sorted; 1.5x moments per padded token)


class Budget(torch.utils.data.IterableDataset):
    """A Stream's examples in batches by size (by_budget): each worker gathers SORT_BUF moments, sorts them by token
    count, cuts batches, and gives them out in shuffled order. A batch of big moments is then small; train() weighs
    each batch's loss by its count, so every moment counts the same."""

    def __init__(self, stream, seed=0):
        self.stream, self.seed = stream, seed

    def __iter__(self):
        info = torch.utils.data.get_worker_info()
        rng = np.random.default_rng(self.seed + 7919 * (info.id if info else 0))
        buf = []
        for e in self.stream:
            buf.append(e)
            if len(buf) >= SORT_BUF:
                yield from self.cut(buf, rng)
                buf = []
        if buf:
            yield from self.cut(buf, rng)

    @staticmethod
    def cut(buf, rng):
        bs = list(by_budget(sorted(buf, key=lambda e: len(e[0]))))
        for i in rng.permutation(len(bs)):
            yield bs[i]


def pieces(b):
    """The batch in rows' pieces of at most MICRO padded tokens each, padding none of a piece's rows needs cut off."""
    B, T = b["tok"].shape[:2]
    n = max(1, min(B, -(-B * T // MICRO)))
    if n == 1:
        return [b]
    out = []
    for r in np.array_split(np.arange(B), n):
        i, j = int(r[0]), int(r[-1]) + 1
        t = T if "nq" in b else int((~b["pad"][i:j]).any(0).nonzero()[-1]) + 1
        out.append({k: v if k == "nq" else v[i:j, :t] if torch.is_tensor(v) and v.dim() > 1 and v.shape[1] == T and k in ROWS_OF_TOKENS else v[i:j]
                    for k, v in b.items()})
    return out


ROWS_OF_TOKENS = ("tok", "pad", "sel", "pick", "fate")


def batches(tr, minutes, seed, workers, ctx):
    """Training batches without end. A loader whose worker died or stalled is replaced by a new one (12-21: when the
    machine ran out of memory commit, a worker lost its batch and the run waited for it forever)."""
    k = 0
    while True:
        dl = torch.utils.data.DataLoader(Budget(Stream(tr, minutes, seed=seed + 1000 * k, thin=True), seed=seed + 1000 * k),
                                         batch_size=None, pin_memory=True,
                                         num_workers=workers, collate_fn=functools.partial(collate, ctx=ctx),
                                         persistent_workers=True, prefetch_factor=4, timeout=300,
                                         in_order=False)     # whichever batch is ready: in turns, three workers stood done while one gathered team games (12-23: 26 steps a minute, not 100)
        try:
            yield from dl
            return
        except RuntimeError as e:
            print("data loader failed (%s): starting a new one" % str(e).strip().splitlines()[0][:150], flush=True)
            k += 1
            del dl
            time.sleep(60)


VAL_BATCHES = 60      # ~2,900 held-out examples, the same at every check
GAIN = 0.002          # a check must beat the last one that counted as progress by this share to count as progress (12-23: 0.005 of the best so far, which
                      # crept down with it: slow and steady never counted; it falls 0.01 to 0.02 of about 12 in 1,000 steps)
PATIENCE = 8          # checks without progress before the run stops
LR_FLOOR = 0.1       # 12-22: the step size falls on a cosine over the run to this share (it was halved at each check
                     # without 0.5% gain: v11d ended at x0.0156 while still improving, the halving set by noise)
OPENING_MIN = 10       # whole-game runs also score the first minutes on their own
SIDE = {"won": 0.2, "dies": 2.0, "gets": 0.5, "later": 1.0, "plan": 2.0, "aim": 0.5}      # what is learned beside the orders: weights, and left out of the stop rule
WON_WEIGHT = 0.2      # the win guess: one label per side per game, so it memorises games; kept light (12-21 review)


VAL_CACHE = Path("G:/bar-ai-archive/val-cache")    # held-out sets as built, by the code and games that made them


def val_set(split, minutes, ctx, opening=False, hot=False):
    """val_examples, from VAL_CACHE when this code (examples.py, opening_net.py) has built it for these games."""
    paths = views(split, True)
    key = hashlib.md5()
    for src in (Path(ex.__file__), Path(__file__)):
        key.update(src.read_bytes())
    key.update(repr((split, minutes, opening, hot, VAL_BATCHES, [p.name for p in paths])).encode())
    cache = VAL_CACHE / (key.hexdigest() + ".pkl")
    if cache.exists():
        with open(cache, "rb") as fh:
            exs = pickle.load(fh)
        print("held-out check%s: %d examples, from %s" % (" (openings)" if opening else " (commander under fire)"
                                                          if hot else "", len(exs), cache.name), flush=True)
    else:
        exs = val_examples(paths, minutes, opening, hot)
        VAL_CACHE.mkdir(parents=True, exist_ok=True)
        with open(cache.with_suffix(".tmp"), "wb") as fh:
            pickle.dump(exs, fh, protocol=pickle.HIGHEST_PROTOCOL)
        cache.with_suffix(".tmp").replace(cache)
    return [functools.partial(collate, bt, ctx=ctx) for bt in by_budget(exs)]


def val_examples(paths, minutes, opening=False, hot=False):
    """Fixed batches from held-out games, drawn once: every check scores the same examples, a few moments from each
    held-out game (12-21 review: drawn from a stream they came from about 4 games). Kept unpadded; collated per
    check. opening: only moments in a game's first OPENING_MIN minutes (whole-game runs report the opening apart,
    to see it forgotten). hot: only moments with the player's commander under fire (under_fire 2), the score for
    pulling back (12-21 evening)."""
    rng = np.random.default_rng(12345)
    per = max(1, -(-VAL_BATCHES * 48 // max(len(paths), 1)))
    with ProcessPoolExecutor(VAL_WORKERS) as pool:       # each game its own random numbers, so the split does not matter (12-23)
        got = pool.map(functools.partial(val_game, paths, minutes, opening, hot, per, ONLY), range(len(paths)))
        exs = [e for x in got for e in x]
    rng.shuffle(exs)
    exs = exs[:VAL_BATCHES * 48]
    print("held-out check%s: %d examples from %d games" % (" (openings)" if opening else " (commander under fire)" if hot
                                                         else "", len(exs), len(paths)),
          flush=True)
    return exs


VAL_WORKERS = 4


def val_game(paths, minutes, opening, hot, per, only, i):
    """val_examples for one held-out game."""
    global ONLY
    ONLY = only
    rng = np.random.default_rng([12345, i])
    s = Stream(paths, minutes, shuffle=True, seed=12345, emphasis=False)
    exs = []
    for p in paths[i:i + 1]:
        o = s.open(p, rng)
        if o:
            g, ms = o
            if opening:
                ms = [m for m in ms if m[1] < OPENING_MIN * 60 * ex.FPS]
            if hot:
                last = s.last or max(int(g.ufr.max()) if len(g.ufr) else 0, 20)
                fire = {t: under_fire(g, t, last)[0] for t in {m[0] for m in ms}}
                ms = [m for m in ms if fire[m[0]][min(m[1] // ex.FPS, len(fire[m[0]]) - 1)] == 2]
            exs += [g.example(*m) for m in ms[:per]]       # moments come shuffled
    return [(e[0].astype(np.float16),) + tuple(e[1:]) for e in exs]    # kept at half size (12-21: 3 sets of big moments)


def val_loss(net, vs, dev):
    """The held-out loss: per part, and in all, each part counted as often as it occurs, per order given. (Until 12-23 the plain sum of the parts:
    the spacing between a grid's rows, 8 examples of 2,880, weighed as much as which unit, 1,130, and moved the total by a whole point.)"""
    net.eval()
    tot = {}
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
        for mk in vs:
            with torch.random.fork_rng(devices=[]):      # the unit drawn first is the same at every check (12-23: it alone moved the total by 0.13)
                torch.manual_seed(7)
                b = mk()
            b = to_dev(b, dev)
            for k, (v, n) in losses(net(b), b).items():
                r = tot.setdefault(k, [0.0, 0])
                r[0] += float(v) * n
                r[1] += n
    net.train()
    per = {k: s / max(n, 1) for k, (s, n) in tot.items()}
    # SIDE and "with" are reported apart: 1% of the orders hold 44% of who comes along, and its swings hid 0.07 of real progress in 8,000 steps (12-23)
    return sum(s for k, (s, n) in tot.items() if k not in SIDE and k != "with") / max(tot.get("kind", [0, 0])[1], 1), per


YOUNG_LR = 8.0


def young_inputs(net):
    """[(weights, new columns)]: the inputs --init had nothing for (fit_old starts them at 0) in the layers that read whole tokens and the scene's. Inside layers
    already trained the run's own step size left them at a tenth of a usual column's weight after 1,400 steps (12-22), so they step YOUNG_LR times as far.
    Only while new (review 12-24): the newest 170 or so scene numbers and all parts of YOUNG stepped 8 times as far in every run, which was most of the rise
    of the held-out loss after each restart."""
    out = []
    for k, w in net.named_parameters():
        if w.dim() == 2 and (w.shape[1] == ex.F or k == "ginp.0.weight"):
            c = (w.detach() == 0).all(0).nonzero()[:, 0]
            if len(c):
                out.append((w, c))
    return out


KNOCK_EVERY = 5.0      # minutes


def knock(net, opt, share):
    """Sets a random `share` of the body's weights to 0, and their momentum, to grow back another way (12-23, the user's idea: the
    model settles within half an hour). At 30% the held-out loss goes 22.3 -> 24.0 at once, at 50% 26.2 (8 games)."""
    with torch.no_grad():
        for k, p in net.named_parameters():
            if p.dim() == 2 and k.split(".")[0] in ("reads", "blocks", "backs"):
                keep = torch.rand_like(p) >= share
                p.mul_(keep)
                if "exp_avg" in opt.state.get(p, {}):
                    opt.state[p]["exp_avg"].mul_(keep)


def train(hours, minutes, out, split, workers=6, seed=0, ctx=False, init=None, every=30.0, lr=3e-4, save=10.0,
          pause=True, share=0.0, state=None):
    """Trains until the held-out loss stops improving, or `hours`. Every `every` minutes: the loss on fixed held-out
    batches, a snapshot snap-<minutes>.pt, and a line in snaps.jsonl (tools/train_watch.py plays each in a game);
    model.pt is the best so far. The step size follows a cosine over `hours` (LR_FLOOR); PATIENCE checks in a row without a GAIN
    end the run. init: start from that model's weights (parts it lacks start new) instead of
    from nothing."""
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    if (out / "snaps.jsonl").exists():      # a second run would reuse names and its games would be skipped
        raise SystemExit("%s already holds a run (snaps.jsonl): use a new --out" % out)
    torch.manual_seed(seed)
    dev = "cuda"
    tr = [p for p in views(split, False) for _ in range(TIMES.get(p.name, 1))]
    mine = sum(p.name.startswith("own_") for p in tr)
    print("own games: %d of %d lines" % (mine, len(tr)), flush=True)
    if 2 * mine > len(tr):
        raise SystemExit("over half of the games are our own: at least half stays players' (12-25)")
    # 12-23: 261 games came in without their senders, and what the game and widgets ordered in them was taught as the
    # player's choice (a lone wait left our labs stopped for good)
    bare = [p.name for p in tr + views(split, True) if not (ex.SENDERS / p.name).exists() and not p.name.startswith("own_")]      # ours: the log says what was chosen, hits are inside
    if bare:
        raise SystemExit("%d games have no senders file (tools/senders.py), first %s" % (len(bare), bare[:2]))
    bare = [p.name for p in tr + views(split, True) if not (ex.HITS / p.name).exists() and not p.name.startswith("own_")]
    if bare:
        raise SystemExit("%d games have no hits file (tools/hits.py), first %s" % (len(bare), bare[:2]))
    print("train games %d, held out %d (%s split)" % (len(tr), len(views(split, True)), split), flush=True)
    dl = batches(tr, minutes, int(time.time()) % 1000003 if init else seed, workers, ctx)     # a restart does not begin with the last one's games (review 12-24)
    net = OpeningNet(ctx=ctx, **SHAPE).to(dev)
    print("model: %s, %.1f M weights" % (SHAPE, sum(p.numel() for p in net.parameters()) / 1e6), flush=True)
    if init:
        old = fit_old(torch.load(init, map_location=dev)["net"], net)
        own = net.state_dict()
        sd = {k: v for k, v in old.items() if k in own and own[k].shape == v.shape}
        res = net.load_state_dict(sd, strict=False)     # a part whose shape changed starts new
        net.no_xy.fill_(1)        # from here on, whatever it started from
        print("started from %s; new parts: %s" % (init, sorted({k.split(".")[0] for k in res.missing_keys})
                                                   or "none"), flush=True)
    vs = val_set(split, minutes, ctx)
    vs_open = val_set(split, minutes, ctx, opening=True) if not minutes or minutes > OPENING_MIN else None
    vs_hot = val_set(split, minutes, ctx, hot=True)
    best, _ = val_loss(net, vs, dev)
    best_hot = val_loss(net, vs_hot, dev)[0] if vs_hot else float("inf")
    print("held-out loss at start %.4f, commander under fire %.4f" % (best, best_hot), flush=True)
    mark, mark_hot = best, best_hot
    # parts new to a trained model learn faster than the rest: at the run's own step size the placement part took 15 min
    # for what it learns in one at 10 times that (12-22)
    new = set(res.missing_keys) if init else set()
    young = [q for k, q in net.named_parameters() if k in new]
    ids = {id(q) for q in young}
    opt = torch.optim.AdamW([{"params": [q for q in net.parameters() if id(q) not in ids], "times": 1.0},
                             {"params": young, "times": YOUNG_LR}], lr=lr, weight_decay=0.01)
    fresh = young_inputs(net) if init else []
    print("learning %g times faster, new to this start: %d weights in %s; input columns %s" % (YOUNG_LR, sum(q.numel() for q in young), sorted({".".join(k.split(".")[:2]) for k in new})
                                                                                  or "none", [len(c) for _, c in fresh] or "none"), flush=True)
    # an average of the recent weights (12-22: rare choices like the first factory swung from save to save:
    # 0.092 -> 0.017 of commander builds); checks, saves and deploys use it, training moves net
    ema = copy.deepcopy(net).eval() if EMA else net
    ema_p, net_p = list(ema.parameters()), list(net.parameters())
    if state:           # the last run as it stood: weights before averaging, and the optimiser's running means, where the shapes still fit (review 12-24)
        st, n = torch.load(state, map_location=dev), 0
        with torch.no_grad():
            for k, q in net.named_parameters():
                if k in st["raw"] and st["raw"][k].shape == q.shape:
                    q.copy_(st["raw"][k])
                if k in st["opt"] and st["opt"][k]["exp_avg"].shape == q.shape:
                    opt.state[q] = {a: v.clone() for a, v in st["opt"][k].items()}
                    n += 1
        print("carried on from %s: optimiser state of %d of %d weights" % (state, n, len(net_p)), flush=True)
    t0, step, run, checked = time.time(), 0, {}, 0.0
    total, bad, next_check = hours * 3600, 0, every * 60
    next_knock = KNOCK_EVERY * 60 if share else float("inf")
    next_save = save * 60 if save else float("inf")   # a weights-only save between checks, for games by hand
    sched = lambda s, t: min(1.0, s / 500) * (LR_FLOOR + (1 - LR_FLOOR) * 0.5 * (1 + math.cos(math.pi * min(t / total, 1.0))))  # noqa: E731
    for b in dl:
        if pause and time.time() - checked > 60:      # the check takes about a second (--no-pause: he said training may run)
            checked = time.time()
            if machine.his_game_running():
                print("his game is running: training paused", flush=True)
                while machine.his_game_running():
                    time.sleep(60)
                t0 += time.time() - checked     # the pause does not use up the training time
        for gr in opt.param_groups:
            gr["lr"] = lr * gr["times"] * sched(step, time.time() - t0)
        w = b["tok"].shape[0] / 48
        opt.zero_grad(set_to_none=True)
        whole = counts(b)
        for q in pieces(b):
            q = to_dev(q, dev)
            with torch.autocast("cuda", dtype=torch.bfloat16):
                ls = losses(net(q), q)
            # each part's mean over the whole batch, whatever pieces it is cut into; batches vary in count (Budget)
            (sum(v * SIDE.get(k, 1.0) * n / whole[k] for k, (v, n) in ls.items()) * w).backward()
            for k, (v, n) in ls.items():       # summed on the card, read every 500 steps
                r = run.setdefault(k, [0.0, 0])
                r[0] = r[0] + v.detach() * n
                r[1] += n
        nn.utils.clip_grad_norm_(net.parameters(), w)     # the cap scales with the weight, so clipping keeps it (review)
        was = [w[:, c].detach().clone() for w, c in fresh]
        opt.step()
        with torch.no_grad():
            for (w, c), v in zip(fresh, was):
                w[:, c] += (YOUNG_LR - 1) * (w[:, c] - v)
        if EMA:
            with torch.no_grad():
                torch._foreach_lerp_(ema_p, net_p, 1 - (EMA if init else min(EMA, (1 + step) / (10 + step))))   # warm: short runs from nothing
        step += 1
        if step % 500 == 0:
            print("step %d  %.0f min  " % (step, (time.time() - t0) / 60) +
                  "  ".join("%s %.3f" % (k, s / max(n, 1)) for k, (s, n) in run.items()), flush=True)
            run = {}
        done = time.time() - t0 > total
        if time.time() - t0 >= next_save and time.time() - t0 < next_check - 60:
            next_save += save * 60
            save_whole({"net": ema.state_dict(), "step": step, "split": split, "minutes": minutes, "ctx": ctx, "shape": SHAPE},
                       out / ("save-%07d.pt" % step))
        elif time.time() - t0 >= next_save:
            next_save += save * 60
        if time.time() - t0 >= next_check or done:
            mins, began = round((time.time() - t0) / 60), time.time()
            next_check += every * 60
            v, per = val_loss(ema, vs, dev)
            v_open = val_loss(ema, vs_open, dev)[0] if vs_open else None
            v_hot = val_loss(ema, vs_hot, dev)[0] if vs_hot else float("inf")
            ck = {"net": ema.state_dict(), "step": step, "split": split, "minutes": minutes, "ctx": ctx, "shape": SHAPE}
            name = "snap-%07d" % step
            save_whole(ck, out / (name + ".pt"))
            save_whole({"name": name, "raw": net.state_dict(), "opt": {k: opt.state[q] for k, q in net.named_parameters() if q in opt.state}}, out / "state.pt")       # for --state
            # progress: the whole check, or the commander-under-fire moments alone (rare; 12-21 evening)
            better = v < mark * (1 - GAIN) or v_hot < mark_hot * (1 - GAIN)
            if better:
                mark, mark_hot = min(mark, v), min(mark_hot, v_hot)
            best_hot = min(best_hot, v_hot)
            if v < best:
                best = v
                torch.save(ck, out / "model.pt")
            bad = 0 if better else bad + 1
            line = {"name": name, "minutes": mins, "step": step, "val": round(v, 4),
                    "val_opening": None if v_open is None else round(v_open, 4), "best": round(best, 4), "progress": better,
                    "val_hot": round(v_hot, 4), "best_hot": round(best_hot, 4),
                    "lr": opt.param_groups[0]["lr"], "by_count": True, "parts": {k: round(x, 4) for k, x in per.items()}}
            with open(out / "snaps.jsonl", "a") as fh:
                fh.write(json.dumps(line) + "\n")
            print("check %d min: held-out loss %.4f (best %.4f), commander under fire %.4f (best %.4f)%s%s" % (
                mins, v, best, v_hot, best_hot, "" if v_open is None else ", first %d minutes %.4f" % (OPENING_MIN, v_open),
                "" if better else ", no progress %d of %d" % (bad, PATIENCE)) +
                "\n  parts: " + "  ".join("%s %.3f" % (k, per[k]) for k in ("act", "sel", "kind", "mode", "what", "cell", "won", "dies", "gets", "later", "plan", "aim") if k in per),
                flush=True)
            if bad >= PATIENCE:
                print("levelled off: stopping", flush=True)
                break
            t0 += time.time() - began    # a check uses no training time (12-24: 20 minutes each with his game on, the next one due at once)
        if done:
            break
        if time.time() - t0 >= next_knock:       # after a save or check, so those see it grown back
            next_knock += KNOCK_EVERY * 60
            save_whole({"net": net.state_dict(), "step": step, "split": split, "minutes": minutes, "ctx": ctx, "shape": SHAPE},
                       out / ("knock-%07d.pt" % step))       # as it was before; the last 6 stay
            for old in sorted(out.glob("knock-*.pt"))[:-6]:
                old.unlink()
            knock(net, opt, share)
            print("step %d: %.0f%% of the body's weights knocked out" % (step, 100 * share), flush=True)
    print("done", step, "steps", flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    opt_ = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    if "--games" in a:
        TIMES = Counter(ln.strip() for ln in open(opt_("--games", ""), encoding="utf-8") if ln.strip())
        ONLY = set(TIMES)
    if a[:1] == ["train"]:
        train(opt_("--hours", 12.0), opt_("--minutes", 8.0), opt_("--out", "G:/bar-ai-archive/models/opening"),
              opt_("--split", "game"), opt_("--workers", 6), ctx="--ctx" in a, init=opt_("--init", "") or None,
              every=opt_("--every", 30.0), lr=opt_("--lr", 3e-4), save=opt_("--save", 10.0),
              pause="--no-pause" not in a, share=opt_("--knock", 0.0), state=opt_("--state", "") or None)
    elif a[:1] == ["eval"]:
        import opening_eval
        opening_eval.main(a[1], opt_("--split", "game"))
    else:
        print(__doc__)
        raise SystemExit(1)
