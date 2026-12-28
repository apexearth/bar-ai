#!/usr/bin/env python3
"""How often is army sent at an enemy known to be stronger, and what comes of it? Ours, other AIs and people, team games too. (12-26)
    python tools/feeding.py <from min> <to min> <name>[@<part of a player's name>]=<views.txt or folder glob> ...     (@!x: every name without x)
    FEED_JOBS (default 4): processes.

An attack: units of a seat's ground army told to move or fight to a place nearer to the enemy known there (within 900 elmos of the place, seen in the last
5 min for units, buildings until seen gone; 300 metal or more) than they are now; one per 10 s and place. Ours: the units sent and all the side's army within
900 of the place, allies' too. Theirs: their known ground army there and their known armed buildings. Inferior: ours under 3/4 of theirs; badly: under half.
What came of it, in the 60 s after: metal of the units sent that died, against the enemy metal (anything) that died within 1,200 of the place.
Fed: inferior, half or more of what was sent died, and it cost more than it killed."""
import glob
import os
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, lo, hi, who = a
    g, out, sunk = ex.Game(p), [], set()      # sunk: rows of g.dead lost in a feeding attack, each once
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    army = (c("speed") > 0) & (c("fly") <= 0) & (c("ground_dps") > 0) & (c("commander") <= 0) & (c("buildpower") <= 0)
    tower = (c("speed") <= 0) & (c("ground_dps") > 0)
    metal, last_f = c("metal"), g.units[-1, 0]
    name = lambda t: str(g.teams[t].get("name", ""))    # noqa: E731
    seats = [t for t in g.players() if not who or ((who[1:] not in name(t)) if who[0] == "!" else (who in name(t)))]
    o = g.orders[np.isin(g.orders[:, 4], (10, 16)) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] >= lo * 1800) & (g.orders[:, 0] < hi * 1800)]
    dead, played, gone_all = g.dead, 0.0, 0.0
    dm = metal[dead[:, 2].astype(int)]
    ally = {t: g.ally_of(t) for t in g.teams}
    da = np.array([ally.get(int(t), -1) for t in dead[:, 3]])
    for t in seats:
        played += max(min(hi, last_f / 1800) - lo, 0)
        w = (dead[:, 3] == t) & army[dead[:, 2].astype(int)] & (dead[:, 0] >= lo * 1800) & (dead[:, 0] < hi * 1800)
        gone_all += dm[w].sum()
        mine, last = o[(o[:, 1] == t) & army[o[:, 3].astype(int)]], []
        for f in np.unique(mine[:, 0]):
            q = mine[mine[:, 0] == f]
            to, frm = np.median(q[:, [8, 10]], 0), np.median(q[:, 6:8], 0)
            if any(f - b < 300 and np.hypot(*(to - z)) < 900 for b, z in last[-6:]):
                continue
            e, _, known, _, _ = g.enemies(t, int(f))
            if not len(e):
                continue
            d = e[:, 2].astype(int)
            e = e[(army[d] | tower[d]) & known.astype(bool)]
            e = e[np.hypot(e[:, 4] - to[0], e[:, 5] - to[1]) < 900]
            d = e[:, 2].astype(int)
            them, walls = metal[d].sum(), metal[d][tower[d]].sum()
            if them < 300:
                continue
            mid = np.median(e[:, 4:6], 0)
            if np.hypot(*(frm - mid)) < np.hypot(*(to - mid)) + 200:
                continue
            last.append((f, to))
            s = g.snapshot(int(f))
            s = s[army[s[:, 2].astype(int)] & (s[:, 9] >= 1)]
            v, al = metal[s[:, 2].astype(int)], np.array([ally.get(int(x), -1) for x in s[:, 3]]) == ally[t]
            there = np.hypot(s[:, 4] - to[0], s[:, 5] - to[1]) < 900
            sent = np.isin(s[:, 1], q[:, 2]) & (s[:, 3] == t)
            soon = (dead[:, 0] >= f) & (dead[:, 0] < f + 1800)
            fell = soon & np.isin(dead[:, 1], s[sent, 1]) & (dead[:, 3] == t)
            lost = dm[fell].sum()
            kill = dm[soon & (da != ally[t]) & (da >= 0) & (np.hypot(dead[:, 4] - to[0], dead[:, 5] - to[1]) < 1200)].sum()
            us = v[(sent | there) & al].sum()
            if us < .75 * them and lost > 0 and lost >= .5 * v[sent].sum() and lost > kill:
                sunk.update(np.flatnonzero(fell & w))
            out.append((v[sent].sum(), us, v[al].sum(), them, walls, lost, kill))
    return len(seats), played, gone_all, out, dm[sorted(sunk)].sum() if sunk else 0.0


if __name__ == "__main__":
    lo, hi = float(sys.argv[1]), float(sys.argv[2])
    with ProcessPoolExecutor(int(os.environ.get("FEED_JOBS", 4))) as pool:
        for a in sys.argv[3:]:
            name, src = a.split("=", 1)
            name, _, who = name.partition("@")
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            R = list(pool.map(one, [(str(f), lo, hi, who) for f in files]))
            n, mins, gone, A = sum(r[0] for r in R), sum(r[1] for r in R), sum(r[2] for r in R), np.array([x for r in R for x in r[3]], float).reshape(-1, 7)
            if not len(A):
                print("%-22s %3d games, %3d seats: no attacks" % (name, len(files), n), flush=True)
                continue
            sent, us, whole, them, walls, lost, kill = A.T
            odds = us / them
            inf, bad, good = odds < .75, odds < .5, odds >= 1
            fed = inf & (lost >= .5 * np.maximum(sent, 1)) & (lost > kill) & (sent > 0)
            pay = lambda m: "x%.2f" % (kill[m].sum() / max(lost[m].sum(), 1)) if m.any() else "-"      # noqa: E731
            print("%-22s %3d games, %3d seats, %4d attacks, %.1f a seat in 10 min | inferior %.0f%%, badly %.0f%%, stronger %.0f%%, middle odds %.2f | fed %.0f%% of attacks, %.1f a seat in 10 min, "
                  "%.0f%% of all army metal lost | killed for each metal lost: inferior %s, stronger %s | inferior ones: the side's whole army was enough in %.0f%%; towers are %.0f%% of what they faced" % (
                      name, len(files), n, len(A), 10 * len(A) / max(mins, 1), 100 * inf.mean(), 100 * bad.mean(), 100 * good.mean(), np.median(odds), 100 * fed.mean(), 10 * fed.sum() / max(mins, 1),
                      100 * sum(r[4] for r in R) / max(gone, 1), pay(inf), pay(good), 100 * (whole[inf] >= them[inf]).mean() if inf.any() else 0, 100 * walls[inf].sum() / max(them[inf].sum(), 1)), flush=True)
