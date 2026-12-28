#!/usr/bin/env python3
"""A commander on its way to where the enemies its side has seen would kill it: does it turn back? (12-23)

    python tools/turn_back.py <name>=<views.txt or folder glob> ...

Deadly: the known enemies that reach a place (turrets remembered, units seen in the last 10 s) take the health it has within 20 s.
A walk: where it stands is not deadly, the place it heads for (its command's target) is, first such second after 20 s without.
Ends: it gets another place (turned), the enemies there are gone, it stands where it is deadly (went in), or 30 s pass.
Also: health lost in the 20 s after going in, and dead within 60 s. First 20 minutes."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(p):
    g = ex.Game(p)
    c = lambda n: g.raw[:, ex.STAT_NAMES.index(n)]      # noqa: E731
    gun, com, still = c("ground_dps") > 0, c("commander") > 0, c("speed") <= 0
    n, lost = Counter(), []
    for t in g.players():
        n["sides"] += 1
        u = g.units[(g.units[:, 3] == t) & com[g.units[:, 2].astype(int)] & (g.units[:, 0] < 36000)]
        died = {int(r[1]): r[0] for r in g.dead if com[int(r[2])]}
        for uid in np.unique(u[:, 1]):
            r = u[u[:, 1] == uid]
            r = r[np.unique(r[:, 0] // 30, return_index=True)[1]]      # one row a second
            walk, quiet = None, 20
            for q in r:
                f = int(q[0])
                e, _, known, age, _ = g.enemies(t, f)
                k = gun[e[:, 2].astype(int)] & known.astype(bool) & (e[:, 9] >= 1) & (still[e[:, 2].astype(int)] | (age <= 10)) if len(e) else np.zeros(0, bool)
                E = e[k] if len(e) else e
                reach, dps = (c(n)[E[:, 2].astype(int)] if len(E) else np.zeros(0) for n in ("range", "ground_dps"))
                hp = q[8] * c("health")[int(q[2])]
                ins = lambda x, z: bool(len(E)) and bool(dps[np.hypot(E[:, 4] - x, E[:, 5] - z) < reach].sum() * 20 >= hp)      # noqa: E731
                here, there = ins(q[4], q[5]), q[12] > 0 and q[12] < ex.POS_MAX and ins(q[12], q[13])
                if walk is None:
                    if there and not here and quiet >= 20:
                        walk = (f, q[12], q[13])
                        n["walks"] += 1
                    quiet = 0 if there or here else quiet + 1
                    continue
                end = "went in" if here else None if there and f - walk[0] < 900 else "still walking" if there else \
                    "turned" if ins(walk[1], walk[2]) else "enemies gone"
                if end:
                    n[end] += 1
                    if end == "went in":
                        a = r[(r[:, 0] >= f) & (r[:, 0] < f + 600)]
                        lost.append(a[0, 8] - a[:, 8].min())
                        n["dead in a minute"] += f <= died.get(int(uid), 1e9) < f + 1800
                    walk, quiet = None, 0
    return n, lost


if __name__ == "__main__":
    with ProcessPoolExecutor(3) as pool:
        for a in sys.argv[1:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n, lost = Counter(), []
            for m, w in pool.map(one, files):
                n.update(m)
                lost += w
            w = max(n["walks"], 1)
            print("%-15s %3d sides, %.1f walks into death each: turned %.0f%%, went in %.0f%%, enemies gone %.0f%%, still walking %.0f%% | in: health lost in 20 s %.0f%%, dead within a minute %.0f%%" % (
                name, n["sides"], n["walks"] / max(n["sides"], 1), *(100 * n[k] / w for k in ("turned", "went in", "enemies gone", "still walking")),
                100 * np.mean(lost) if lost else 0, 100 * n["dead in a minute"] / max(n["went in"], 1)), flush=True)
