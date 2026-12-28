#!/usr/bin/env python3
"""Buildings ordered where enemy turrets the side knows of can hit the builder (12-23): python tools/under_guns.py <minutes> <name>=<views.txt or glob> ...

An order counts when a finished enemy building with a ground weapon, known then (examples.Game.enemies), reaches its site. Per builder
type: share of build orders, share of those with own army metal within 900 elmos of the site worth the turrets or more, share
where the builder is dead within 60 s; and orders a side. BARb's side left out."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, last, ours = a
    g, n = ex.Game(p), Counter()
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    com, gun = c("commander") > 0, (c("ground_dps") > 0) & (c("speed") <= 0)
    army = (c("speed") > 0) & (c("ground_dps") > 0) & (c("buildpower") <= 0)
    lost = {}
    for d in g.dead:
        lost.setdefault(int(d[1]), []).append(d[0])
    for t in g.players():
        if ours and "BARb" in str(g.teams[t]):
            continue
        n["sides"] += 1
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] < 0) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] <= last)]
        for f in np.unique(o[:, 0]):
            k = o[o[:, 0] == f]
            e, now, known, age, seen = g.enemies(t, int(f) - 1)
            ed = g.looks[e[:, 2].astype(int)] if len(e) else np.zeros(0, int)
            m = (known > 0) & gun[ed] & (e[:, 9] >= 1) if len(e) else np.zeros(0, bool)
            for r in k:
                w = "commander" if com[int(r[3])] else "constructors"
                n[w] += 1
                if not m.any():
                    continue
                n[w, "met"] += 1
                hit = m & (np.hypot(e[:, 4] - r[8], e[:, 5] - r[10]) <= c("range")[ed])
                if not hit.any():
                    continue
                n[w, "under"] += 1
                n[w, "turret"] += bool(gun[int(-r[4])])
                s = g.snapshot(int(f))
                s = s[(s[:, 3] == t) & army[s[:, 2].astype(int)]]
                n[w, "army"] += c("metal")[s[np.hypot(s[:, 4] - r[8], s[:, 5] - r[10]) < 900, 2].astype(int)].sum() >= c("metal")[ed[hit]].sum()
                n[w, "dead"] += any(f < x <= f + 1800 for x in lost.get(int(r[2]), ()))
    return n


if __name__ == "__main__":
    m = float(sys.argv[1])
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[2:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n = sum(pool.map(one, [(f, m * 1800, not src.endswith(".txt")) for f in files]), Counter())
            print("%-15s %3d sides |" % (name, n["sides"]), " | ".join("%s: %d orders under known turrets, %.1f a side, %.1f%% of those given while it knew of any turret; %.0f%% of them turrets, %.0f%% with army there, %.0f%% dead in 60 s" % (
                w, n[w, "under"], n[w, "under"] / max(n["sides"], 1), 100 * n[w, "under"] / max(n[w, "met"], 1), *(100 * n[w, k] / max(n[w, "under"], 1) for k in ("turret", "army", "dead")))
                for w in ("commander", "constructors")), flush=True)
