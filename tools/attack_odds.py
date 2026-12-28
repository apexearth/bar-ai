#!/usr/bin/env python3
"""When a side sends army towards an enemy army it knows of, are the odds good? (12-23)
    python tools/attack_odds.py <from min> <to min> <name>=<views.txt or folder glob> ...

An attack: units of its ground army told to move or fight to a place nearer to the enemy army known there (within 900 elmos of the place, 300 metal or more,
seen in the last 5 min) than they are now. Ours: the units sent and the army already within 900 of the place. One attack per 10 s and place. Whole: the side's
whole ground army. Really: what stood there, seen or not. BARb's side is left out. One process: may run beside his game."""
import glob
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(p, lo, hi):
    g, out = ex.Game(p), []
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    army = (c("speed") > 0) & (c("fly") <= 0) & (c("ground_dps") > 0) & (c("commander") <= 0) & (c("buildpower") <= 0)
    metal = c("metal")
    sides = [t for t in g.players() if "BARb" not in g.teams[t].get("name", "")]
    o = g.orders[np.isin(g.orders[:, 4], (10, 16)) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] >= lo * 1800) & (g.orders[:, 0] < hi * 1800)]
    for t in sides:
        mine, last = o[(o[:, 1] == t) & army[o[:, 3].astype(int)]], []
        for f in np.unique(mine[:, 0]):
            q = mine[mine[:, 0] == f]
            to, frm = np.median(q[:, [8, 10]], 0), np.median(q[:, 6:8], 0)
            if any(f - a < 300 and np.hypot(*(to - b)) < 900 for a, b in last[-6:]):
                continue
            e, _, known, _, _ = g.enemies(t, int(f))
            if not len(e):
                continue
            e = e[army[e[:, 2].astype(int)] & known.astype(bool)]
            e = e[np.hypot(e[:, 4] - to[0], e[:, 5] - to[1]) < 900]
            them = metal[e[:, 2].astype(int)].sum()
            if them < 300 or np.hypot(*(frm - np.median(e[:, 4:6], 0))) < np.hypot(*(to - np.median(e[:, 4:6], 0))) + 200:
                continue
            last.append((f, to))
            s = g.snapshot(int(f))
            s = s[army[s[:, 2].astype(int)] & (s[:, 9] >= 1)]
            v, own = metal[s[:, 2].astype(int)], s[:, 3] == t
            al = np.array([g.ally_of(int(x)) for x in s[:, 3]]) == g.ally_of(t)
            there = np.hypot(s[:, 4] - to[0], s[:, 5] - to[1]) < 900
            sent = np.isin(s[:, 1], q[:, 2]) & own
            out.append((v[sent].sum(), v[(sent | there) & al].sum(), v[own].sum(), them, v[there & ~al].sum()))
    return len(sides), out


if __name__ == "__main__":
    lo, hi = float(sys.argv[1]), float(sys.argv[2])
    for a in sys.argv[3:]:
        name, src = a.split("=", 1)
        files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
        R = [one(f, lo, hi) for f in files]
        n, A = sum(r[0] for r in R), np.array([x for r in R for x in r[1]], float).reshape(-1, 5)
        if not len(A):
            print("%-14s %3d sides, no attacks" % (name, n), flush=True)
            continue
        odds, whole = A[:, 1] / A[:, 3], A[:, 2] / A[:, 3]
        bad = odds < .5
        print("%-14s %3d sides, %4d attacks (%.1f a side): ours against the known army there: middle %.2f, under half %.0f%%, bigger %.0f%% | of the whole army sent %.0f%% | "
              "under half: whole army would have been enough %.0f%% | really there against known: middle %.2f" % (
                  name, n, len(A), len(A) / max(n, 1), np.median(odds), 100 * bad.mean(), 100 * (odds > 1).mean(), 100 * np.median(A[:, 0] / np.maximum(A[:, 2], 1)),
                  100 * (whole[bad] >= 1).mean() if bad.any() else 0, np.median(A[:, 4] / A[:, 3])), flush=True)
