#!/usr/bin/env python3
"""What becomes of each building ordered? (12-23: ours order 30 extractors in minutes 3-6 and finish 6; players 11 and 10)

    python tools/order_fate.py players [n] | <view.npz> ...

Every build order to a mobile builder: started (a building of that kind stands there within 4 minutes), else what came first after it on that
builder: wiped (an order without shift or to the front that is no insert), taken out (the same place given again with shift, or a remove), the
builder died, or none of these (blocked, or still waiting). One row per place: a place ordered again within 4 minutes counts once more as 'again'."""
import sys
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
SP = ((0, 3), (3, 6), (6, 10))
WAIT = 4 * 1800


def one(v):
    g = ex.Game(v)
    raw = g.raw
    com = raw[:, I("commander")] > 0
    still = raw[:, I("speed")] <= 0
    dead = {int(r[1]): int(r[0]) for r in g.dead}
    end = int(g.ufr.max())
    out = []
    for t in g.players():
        u = g.units[(g.units[:, 3] == t)]
        u = u[still[u[:, 2].astype(int)]]
        _, i = np.unique(u[:, 1], return_index=True)
        first = u[i]                                  # each building's first row
        o = g.orders[g.orders[:, 1] == t]
        by = defaultdict(list)
        for r in o:
            by[int(r[2])].append(r)
        for uid, rows in by.items():
            for k, r in enumerate(rows):
                d = int(-r[4])
                if d <= 0 or raw[int(r[3]), I("speed")] <= 0 or r[16] < 3 or r[0] >= 18000:
                    continue
                x, z, f = r[8], r[10], r[0]
                near = (np.abs(first[:, 4] - x) < 40) & (np.abs(first[:, 5] - z) < 40) & (first[:, 2] == d)
                st = first[near & (first[:, 0] >= f - 30) & (first[:, 0] < f + WAIT), 0]
                before = (near & (first[:, 0] < f - 30)).any()
                fate, after = None, 0
                until = st.min() if len(st) else f + WAIT
                for q in rows[k + 1:]:
                    if q[0] > until:
                        break
                    if q[0] == f and int(q[5]) & 1:
                        continue
                    if q[4] < 0 and int(q[5]) & 1 and abs(q[8] - x) < 24 and abs(q[10] - z) < 24:
                        fate, after = "taken out", q[0] - f
                        break
                    if q[4] == 2:
                        continue
                    if q[4] in (45, 50, 115, 145, 34571, 34570) or q[4] > 1000 or q[4] == 1 or int(q[5]) & 8:
                        continue                      # state buttons and inserts leave the queue
                    if not int(q[5]) & 1:
                        fate, after = "wiped by " + ("stop" if q[4] == 0 else "build" if q[4] < 0 else "move" if q[4] == 10 else "guard" if q[4] == 25 else "repair" if q[4] == 40 else "other"), q[0] - f
                        break
                if len(st):
                    fate = "started" if fate is None else "started anyway"
                elif before:
                    fate = "stood already"
                elif fate is None:
                    fate = "builder died" if dead.get(uid, 10 ** 9) < f + WAIT else "game over" if end < f + WAIT else "waiting or blocked"
                out.append((f / 1800, bool(com[int(r[3])]), raw[d, I("metal_extract")] > 0, fate, after / 30))
    return len(g.players()), out


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        print(__doc__)
        raise SystemExit
    if sys.argv[1] == "players":
        names = [ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if ln.strip()]
        k = int(sys.argv[2]) if len(sys.argv) > 2 else 20
        V = [str(ex.VIEWS / x) for x in names[::max(1, len(names) // k)][:k]]
    else:
        V = sys.argv[1:]
    with ProcessPoolExecutor(4) as p:
        R = list(p.map(one, V))
    n = sum(r[0] for r in R)
    T = [y for r in R for y in r[1]]
    print("== %s, %d sides" % ("players" if sys.argv[1] == "players" else "ours", n))
    for a, b in SP:
        for c in (True, False):
            for m in (True, False):
                q = [y for y in T if a <= y[0] < b and y[1] == c and y[2] == m]
                if len(q) < 5:
                    continue
                k = Counter(y[3] for y in q)
                w = [y[4] for y in q if y[3].startswith("wiped") or y[3] == "taken out"]
                print("%2d-%-2d %-3s %-9s %5.1f a side | %s | lost after %.0f s (median)" % (a, b, "com" if c else "con", "extractor" if m else "other", len(q) / n,
                      "  ".join("%s %.0f%%" % (e, 100 * z / len(q)) for e, z in k.most_common(8)), np.median(w) if w else 0))
