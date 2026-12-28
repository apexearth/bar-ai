#!/usr/bin/env python3
"""Units a lab began and threw away before they were done, and the order that did it (12-23: ours order more constructors than players and finish fewer)

    python tools/lab_aborts.py players [n] | <label> <view.npz> ...

A mobile unit first seen under construction, then finished, or gone with no attacker (thrown away), or killed by an enemy, or still in the works at
10 minutes. For the thrown away: how far it was built, the metal it had taken, and the lab's last orders in the 2 s before (front = put in at the front)."""
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
SP = ((0, 3), (3, 6), (6, 10))


def one(v):
    g = ex.Game(v)
    raw = g.raw
    fac, mob = raw[:, I("factory")] > 0, raw[:, I("speed")] > 0
    con, cost = mob & (raw[:, I("buildpower")] > 0), raw[:, I("metal")]
    dead = {}
    for r in g.dead:
        dead.setdefault(int(r[1]), []).append((int(r[0]), int(r[6])))
    out = []
    for t in g.players():
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 0] < 18000)]
        d = u[:, 2].astype(int)
        labs = u[fac[d]]
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < 18060)]
        o = o[fac[o[:, 3].astype(int)]]
        m = u[mob[d]]
        for uid in np.unique(m[:, 1]):
            x = m[m[:, 1] == uid]
            x = x[np.argsort(x[:, 0])]
            if x[0, 9] >= 1:
                continue
            f0, k = int(x[0, 0]), int(x[0, 2])
            end = [y for y in dead.get(int(uid), []) if y[0] >= f0]
            built = float(x[-1, 9])
            why = ""
            if (x[:, 9] >= 1).any():
                fate = "finished"
            elif not end:
                fate = "in the works" if x[-1, 0] > 17900 else "gone unseen"
            else:
                fate = "thrown away" if end[0][1] < 0 else "killed"
            if fate == "thrown away":
                f = end[0][0]
                near = labs[(np.abs(labs[:, 0] - f) <= 330)]
                lab = int(near[np.argmin(np.hypot(near[:, 4] - x[-1, 4], near[:, 5] - x[-1, 5])), 1]) if len(near) else -1
                q = o[(o[:, 2] == lab) & (o[:, 0] >= f - 60) & (o[:, 0] <= f + 2)]
                say = []
                for r in q:
                    c, md = int(r[4]), int(r[5])
                    same = "itself" if c == -k else "another"
                    say.append(("take out %s" % same if md & 16 else "%s at front" % same if md & 4 else "%s at end" % same) if c < 0 else
                               "insert" if c == 1 else "remove" if c == 2 else "wait" if c == 5 else "stop production" if c == ex.STOP_LAB else "order %d" % c)
                why = say[-1] if say else ("lab died" if any(abs(y[0] - f) < 60 for y in dead.get(lab, [])) else "no order")
            out.append((f0 / 1800, bool(con[k]), fate, built, built * float(cost[k]), why))
    return len(g.players()), out


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        print(__doc__)
        raise SystemExit
    if sys.argv[1] == "players":
        names = [ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if ln.strip()]
        k = int(sys.argv[2]) if len(sys.argv) > 2 else 24
        V = [str(ex.VIEWS / x) for x in names[::max(1, len(names) // k)][:k]]
    else:
        V = sys.argv[2:]
    with ProcessPoolExecutor(4) as p:
        R = list(p.map(one, V))
    n = sum(r[0] for r in R)
    T = [y for r in R for y in r[1]]
    print("== %s, %d sides" % (sys.argv[1], n))
    for a, b in SP:
        for c in (True, False):
            q = [y for y in T if a <= y[0] < b and y[1] == c]
            w = [y for y in q if y[2] == "thrown away"]
            if q:
                print("%d-%-2d %-11s begun %5.1f a side | %s | thrown away at %.0f%% built (median), %.0f metal a side" % (a, b, "constructor" if c else "army", len(q) / n,
                      "  ".join("%s %.0f%%" % (e, 100 * z / len(q)) for e, z in Counter(y[2] for y in q).most_common()), 100 * np.median([y[3] for y in w]) if w else 0, sum(y[4] for y in w) / n))
    print("what threw them away:", Counter(y[5] for y in T if y[2] == "thrown away").most_common(10))
