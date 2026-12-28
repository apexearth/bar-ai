#!/usr/bin/env python3
"""Does a side feed its army in small bits into a bigger one? (12-23)   python tools/piecemeal.py <from min> <to min> <name>=<views.txt or folder glob> ...

At every death of an armed unit that moves on the ground: the metal of its side's army and of the enemy's within 900 elmos, 3 s before
(all there are, seen or not). BARb's own side is left out. Outnumbered: theirs is over twice ours. Again: this side lost army there (within 1,000) 30 to 180 s before,
outnumbered too. Known: at the death its side had at least half of that enemy army in sight or in its memory (5 min)."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, lo, hi = a
    g, n = ex.Game(p), Counter()
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    army = (c("speed") > 0) & (c("fly") <= 0) & (c("ground_dps") > 0) & (c("commander") <= 0) & (c("buildpower") <= 0)
    metal, sides, before = c("metal"), [t for t in g.players() if "BARb" not in g.teams[t].get("name", "")], {t: [] for t in g.players()}
    n["sides"] += len(sides)
    for d in g.dead[np.argsort(g.dead[:, 0], kind="stable")]:
        f, t, k = int(d[0]), int(d[3]), int(d[2])
        if t not in sides or not army[k] or not lo * 1800 <= f < hi * 1800 or f >= g.gave_up.get(t, 1 << 30):
            continue
        s = g.snapshot(max(f - 90, 1))
        s = s[army[s[:, 2].astype(int)] & (s[:, 9] >= 1)]
        s = s[np.hypot(s[:, 4] - d[4], s[:, 5] - d[5]) < 900]
        al = np.array([g.ally_of(int(x)) for x in s[:, 3]])
        v = metal[s[:, 2].astype(int)]
        us, them = v[al == g.ally_of(t)].sum() if len(s) else 0, v[al != g.ally_of(t)].sum() if len(s) else 0
        m = metal[k]
        n["lost"] += m
        if them <= 0:
            n["no army"] += m
            continue
        if them > 2 * max(us, m):
            n["out"] += m
            e, _, known, _, _ = g.enemies(t, max(f - 90, 1))
            e = e[army[e[:, 2].astype(int)] & known.astype(bool)] if len(e) else e
            n["known"] += m * ((metal[e[:, 2].astype(int)][np.hypot(e[:, 4] - d[4], e[:, 5] - d[5]) < 1200].sum() if len(e) else 0) >= them / 2)
            n["again"] += m * any(900 <= f - q[0] <= 5400 and np.hypot(q[1] - d[4], q[2] - d[5]) < 1000 for q in before[t])
            before[t].append((f, d[4], d[5]))
    return n


if __name__ == "__main__":
    lo, hi = float(sys.argv[1]), float(sys.argv[2])
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[3:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n = sum(pool.map(one, [(f, lo, hi) for f in files]), Counter())
            L, o = max(n["lost"], 1), max(n["out"], 1)
            print("%-15s %3d sides, %5.0f metal of army lost each: %.0f%% to turrets or commanders alone, %.0f%% outnumbered two to one or worse; of those %.0f%% where it had lost so 30-180 s before, %.0f%% to an army it knew of" % (
                name, n["sides"], n["lost"] / max(n["sides"], 1), 100 * n["no army"] / L, 100 * n["out"] / L, 100 * n["again"] / o, 100 * n["known"] / o), flush=True)
