#!/usr/bin/env python3
"""Builders' walks to building sites: how long, and do they end in building? (12-23: ours walk twice as much of the time as players')

    python tools/build_trips.py players [n] | <view.npz> ...

A trip: seconds in a row in which a builder's current order is a build on one spot out of its reach. It ends: reached (building there next),
changed (another order took its place), dropped (no order), dead. Per side and stage: seconds walked in trips of each end, the length of a trip,
the spot's distance at the start; for changed ones what order came just before (same builder, up to 2 s): front of queue, instead, shift, none."""
import glob
import sys
from collections import Counter, defaultdict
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
    com = raw[:, I("commander")] > 0
    mob = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0) & (raw[:, I("resurrect")] <= 0)
    dead = {int(r[1]): int(r[0]) for r in g.dead}
    out = []
    for t in g.players():
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 9] >= 1) & (g.units[:, 0] < 18000)]
        u = u[mob[u[:, 2].astype(int)]]
        o = g.orders[g.orders[:, 1] == t]
        for uid in np.unique(u[:, 1]):
            x = u[u[:, 1] == uid]
            x = x[np.argsort(x[:, 0])]
            d = int(x[0, 2])
            oo = o[o[:, 2] == uid]
            dist = np.hypot(x[:, 12] - x[:, 4], x[:, 13] - x[:, 5])
            far = (x[:, 11] < -1) & (dist > raw[d, I("build_range")] + 60)
            i = 0
            while i < len(x):
                if not far[i]:
                    i += 1
                    continue
                j = i
                while j + 1 < len(x) and far[j + 1] and x[j + 1, 11] == x[i, 11] and abs(x[j + 1, 12:14] - x[i, 12:14]).max() < 9:
                    j += 1
                sec = (x[j, 0] - x[i, 0]) / 30 + 1
                why = ""
                if j + 1 >= len(x):
                    end = "dead" if uid in dead else "game over"
                elif x[j + 1, 11] == x[i, 11] and abs(x[j + 1, 12:14] - x[i, 12:14]).max() < 9:
                    end = "reached"
                elif x[j + 1, 11] == -1:
                    end = "dropped"
                else:
                    end = "changed"
                if end in ("changed", "dropped"):
                    if dist[j] < raw[d, I("build_range")] + 160:
                        end = "reached"     # built or taken by another within the second
                    else:
                        r = oo[(oo[:, 0] > x[j, 0] - 60) & (oo[:, 0] <= x[j + 1, 0])]
                        why = "no order of its own" if not len(r) else "front" if r[-1, 4] == 1 else "shift" if int(r[-1, 5]) & 1 else "instead"
                out.append((t, x[i, 0] / 1800, bool(com[d]), sec, dist[i], end, why))
                i = j + 1
    return len(g.players()), out


def go(name, V):
    with ProcessPoolExecutor(4) as p:
        R = list(p.map(one, V))
    n = sum(r[0] for r in R)
    T = [y for r in R for y in r[1]]
    print("== %s, %d sides" % (name, n))
    for a, b in SP:
        for c in (True, False):
            q = [y for y in T if a <= y[1] < b and y[2] == c]
            if not q:
                continue
            s, k, w = defaultdict(float), Counter(), Counter()
            for y in q:
                s[y[5]] += y[3]
                k[y[5]] += 1
                if y[6]:
                    w[y[6]] += 1
            tot = sum(s.values())
            print("%2d-%-2d %-3s trips %.1f a side, start %.0f away (90%%: %.0f), %.0f s walked a side | of the walking: %s | trips: %s | ended early by: %s" % (
                a, b, "com" if c else "con", len(q) / n, np.median([y[4] for y in q]), np.percentile([y[4] for y in q], 90), tot / n,
                "  ".join("%s %.0f%%" % (e, 100 * z / tot) for e, z in sorted(s.items(), key=lambda z: -z[1])),
                "  ".join("%s %.0f%%" % (e, 100 * z / len(q)) for e, z in k.most_common()),
                "  ".join("%s %.0f%%" % (e, 100 * z / max(sum(w.values()), 1)) for e, z in w.most_common())))


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        print(__doc__)
    elif sys.argv[1] == "players":
        names = [ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if ln.strip()]
        k = int(sys.argv[2]) if len(sys.argv) > 2 else 20
        go("players", [str(ex.VIEWS / x) for x in names[::max(1, len(names) // k)][:k]])
    else:
        go("ours", sys.argv[1:])
