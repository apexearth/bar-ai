#!/usr/bin/env python3
"""How far out the commander stands, minute by minute: 0 at the own start, 1 at the enemy's; what takes him there (his far orders); own army near. Player 1v1s against our games with BARb.

    python tools/com_where.py [--run isidis27 ...]      by minute; and for the first time past 0.45: the order that sent him"""
import collections
import glob
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, seat = a
    g = ex.Game(p)
    T = [int(t) for t in g.players()]
    if len(T) != 2 or any(t not in g.start for t in T):
        return []
    com, out = g.raw[:, ex.STAT_NAMES.index("commander")] > 0, []
    for t in ([seat] if seat is not None else T):
        me, foe = np.array(g.start[t][:2], float), np.array(g.start[[x for x in T if x != t][0]][:2], float)
        way = foe - me
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 9] >= 1)]
        c = u[com[u[:, 2].astype(int)]]
        if not len(c):
            continue
        c = c[c[:, 1] == c[0, 1]]
        at = lambda xy: float(((np.asarray(xy, float) - me) @ way) / (way @ way))      # noqa: E731
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 2] == c[0, 1]) & (g.orders[:, 16] >= 3)]
        far = [at(x[[8, 10]]) for x in o]
        first = next((("build %d" % g.sort_of(int(-x[4])) if x[4] < 0 else "move" if x[4] == 10 else "other") for x, d in zip(o, far) if d > .45), None)
        rows = []
        for m in range(1, 16):
            r = c[(c[:, 0] > m * 1800 - 900) & (c[:, 0] <= m * 1800 + 900)]
            if len(r):
                s = g.snapshot(m * 1800)
                s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
                q = np.array([g.sort_of(int(d)) == 5 for d in s[:, 2]], bool)
                rows.append((m, np.mean([at(x[4:6]) for x in r]), int((np.hypot(*(s[q, 4:6] - r[len(r) // 2, 4:6]).T) < 700).sum()), int(q.sum())))
        out.append((rows, first))
    return out


if __name__ == "__main__":
    a = sys.argv[1:]
    runs = a[a.index("--run") + 1:] if "--run" in a else ["isidis27", "isidis29", "isidis30", "isidis31"]
    V = Path("G:/bar-ai-archive/views-full")
    P = [(str(p), None) for p in sorted(V.glob("2*Isidis*.npz"))[::4] + sorted(V.glob("2*Comet Catcher*.npz"))[::4]]
    B = [(x, json.loads(q)["seat"]) for r in runs for f in glob.glob("G:/bar-ai-archive/models/%s/vs-barb.jsonl" % r) for q in open(f)
         for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(q)["game"])]
    with ProcessPoolExecutor(3) as pool:
        for n, L in (("players", P), ("ours", B)):
            R = [r for o in pool.map(one, L) for r in o]
            print(n, len(R), "sides; first order past 0.45:", collections.Counter(r[1] for r in R).most_common(7))
            for lo, hi in ((1, 2), (3, 4), (5, 6), (7, 8), (9, 11), (12, 15)):
                q = np.array([x for r in R for x in r[0] if lo <= x[0] <= hi], float)
                if len(q):
                    print("  minute %2d-%2d (%3d): out %.2f middle, %.2f at 90%% | past the middle %.0f%% | army near %.1f of %.1f" % (
                        lo, hi, len(q), np.median(q[:, 1]), np.percentile(q[:, 1], 90), 100 * (q[:, 1] > .5).mean(), q[:, 2].mean(), q[:, 3].mean()), flush=True)
