#!/usr/bin/env python3
"""Would judging stretches of our own games teach what we want? What a stretch looked like, against what came of it. (12-25)

    python tools/stretch_score.py ours=<glob of views> players=<list of view names>[:n] ...

A stretch: 2 minutes of a side with its commander alive, from minute 3 to 15. What it looked like: share of the time its commander was over 2,000
from home with under 300 metal of own army within 900. What came of it: the game lost (commander dead, or given up) in the 4 minutes after the stretch; in those minutes the
change in extractors, its share of the metal both sides lost, metal finished in units and buildings against metal made. Shown by
how alone he was, and with the time of game held even (each group's mean is of the 2-minute steps, weighted alike). 1v1s; BARb's side left out."""
import glob
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402

I = ex.STAT_NAMES.index
STEP, AFTER = 3600, 7200


def one(v):
    try:
        g, out = ex.Game(v), []
        P, raw, end = g.players(), g.raw, int(g.ufr.max())
        if len(P) != 2:
            return out
        com, cost = raw[:, I("commander")] > 0, raw[:, I("metal")]
        army = (raw[:, I("ground_dps")] > 0) & (raw[:, I("speed")] > 0) & ~com
        ext = raw[:, I("metal_extract")] > 0
        def lost(t):         # its commander dead, or it gave up
            x = [r[0] for r in g.dead if r[3] == t and com[int(r[2])]]
            return min(min(x) if x else 10 ** 9, g.gave_up.get(t, 10 ** 9))
        for t in P:
            if t in barb(v):
                continue
            U = g.units[g.units[:, 3] == t]
            d = U[:, 2].astype(int)
            C, A, X = U[com[d]], U[army[d] & (U[:, 9] >= 1)], U[ext[d] & (U[:, 9] >= 1)]
            die, won = lost(t), lost(P[1 - P.index(t)])
            at = lambda B, f: B[np.searchsorted(B[:, 0], f - 45):np.searchsorted(B[:, 0], f, "right")]
            count = lambda B, f: len(np.unique(at(B, f)[:, 1]))
            D = g.dead[~com[g.dead[:, 2].astype(int)]]
            for f in range(5400, 27000, STEP):
                f1, f2 = f + STEP, f + STEP + AFTER
                if min(die, won, end) <= f1 or (f2 > end and min(die, won) > f2):       # over, or cut off by the clock with nothing known
                    continue
                q = C[(C[:, 0] >= f) & (C[:, 0] < f1)][::10]
                if not len(q):
                    continue
                alone = []
                for r in q:
                    b = at(A, r[0])
                    b = b[np.hypot(b[:, 4] - r[4], b[:, 5] - r[5]) < 900]
                    alone.append(np.hypot(r[4] - g.start[t][0], r[5] - g.start[t][1]) > 2000 and cost[b[:, 2].astype(int)].sum() < 600)      # two looks in 45 frames
                w = D[(D[:, 0] >= f1) & (D[:, 0] < f2)]
                mine = cost[w[w[:, 3] == t, 2].astype(int)].sum()
                both = cost[w[:, 2].astype(int)].sum()
                out.append(((f - 5400) // STEP, np.mean(alone), die < f2 and die <= won, count(X, min(f2, end, die - 60, won - 60)) - count(X, f1), mine / both if both > 300 else np.nan))
        return out
    except (KeyError, ValueError, IndexError) as err:
        return repr(err)


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        sys.exit(__doc__)
    for spec in sys.argv[1:]:
        name, p = spec.split("=", 1)
        if ".txt" in p:
            p, n = p.rsplit(".txt", 1)
            V = [x.strip() for x in open(p + ".txt", encoding="utf-8") if x.strip()]
            V = [str(ex.VIEWS / x) for x in V[::max(1, len(V) // int(n.strip(":") or 9999))] if (ex.VIEWS / x).exists()]
        else:
            V = glob.glob(p)
        with ProcessPoolExecutor(4) as pool:
            got = list(pool.map(one, V))
        R = np.array([x for g in got if not isinstance(g, str) for x in g], float).reshape(-1, 5)
        print("%s: %d games (%d failed), %d stretches" % (name, len(V), sum(isinstance(g, str) for g in got), len(R)))
        G = (("near or with army (under 20%)", R[:, 1] < .2), ("between", (R[:, 1] >= .2) & (R[:, 1] < .8)), ("alone out there (80% on)", R[:, 1] >= .8))
        both = [k for k in np.unique(R[:, 0]) if all(((R[:, 0] == k) & m).sum() >= 5 for _, m in (G[0], G[2]))]
        for what, m in G:
            q = R[m]
            ev = lambda c: np.mean([np.nanmean(q[q[:, 0] == k, c]) for k in both if (q[:, 0] == k).any()]) if both else np.nan      # noqa: E731
            print("  %-30s %4d | lost within 4 min %3.0f%% (even time %3.0f%%) | extractors %+5.1f (%+5.1f) | its share of the losses %3.0f%% (%3.0f%%)" % (
                what, len(q), 100 * q[:, 2].mean(), 100 * ev(2), q[:, 3].mean(), ev(3), 100 * np.nanmean(q[:, 4]), 100 * ev(4)))
