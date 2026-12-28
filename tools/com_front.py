#!/usr/bin/env python3
"""How far forward commanders stand, and how alone (12-23): python tools/com_front.py <name>=<views.txt or folder glob> ...

Every 10 s of a living commander, per stretch of minutes: how far along the way from its start to the enemy's it stands (0 home, 1 theirs);
share of the time past the middle; share past the middle with less own army within 900 than enemy army known of there; dead by then.
Only sides our AI or a person plays: BARb's own side in our games is left out."""
import glob
import sys
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SPANS = ((0, 5), (5, 10), (10, 15), (15, 20))


def one(p):
    g, out = ex.Game(p), []
    c = lambda n: g.raw[:, ex.STAT_NAMES.index(n)]      # noqa: E731
    com = c("commander") > 0
    army = (c("speed") > 0) & (c("fly") <= 0) & (c("ground_dps") > 0) & ~com & (c("buildpower") <= 0)
    T = g.players()
    if len(T) != 2:
        return out
    end = g.ufr.max()
    for t in T:
        if "BARb" in g.teams[t].get("name", ""):
            continue
        a, b = np.array(g.start[t], float), np.array(g.start[T[1 - T.index(t)]], float)
        u = g.units[(g.units[:, 3] == t) & com[g.units[:, 2].astype(int)]]
        for i, (lo, hi) in enumerate(SPANS):
            if end < lo * 1800 + 900:
                continue
            r = u[(u[:, 0] >= lo * 1800) & (u[:, 0] < hi * 1800)]
            r = r[np.unique(r[:, 0] // 300, return_index=True)[1]]
            w = []
            for q in r:
                at = float(np.dot(q[4:6] - a, b - a) / np.dot(b - a, b - a))
                alone = 0
                if at > 0.5:
                    s = g.snapshot(int(q[0]))
                    near = s[(np.hypot(s[:, 4] - q[4], s[:, 5] - q[5]) < 900) & army[s[:, 2].astype(int)]]
                    m = c("metal")[near[:, 2].astype(int)]
                    alone = m[near[:, 3] == t].sum() <= m[near[:, 3] != t].sum()
                w.append((at, at > 0.5, alone))
            out.append((i, w, not len(u) or u[-1, 0] < min(hi * 1800, end) - 60))
    return out


if __name__ == "__main__":
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[1:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            D = defaultdict(list)
            for r in pool.map(one, files):
                for i, w, dead in r:
                    D[i].append((w, dead))
            print("%-15s" % name, " | ".join("%d-%d min (%d): at %.2f, past the middle %.0f%%, there without an army of its own as big %.0f%%, dead %.0f%%" % (
                *SPANS[i], len(D[i]), *(lambda W: (W[:, 0].mean(), 100 * W[:, 1].mean(), 100 * W[:, 2].mean()))(np.array([x for w, _ in D[i] for x in w] or [(0, 0, 0)], float)),
                100 * np.mean([d for _, d in D[i]])) for i in sorted(D)), flush=True)
