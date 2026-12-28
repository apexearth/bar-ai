#!/usr/bin/env python3
"""Reclaiming the own lab: how often, was it the last one, was another being built or ordered already, and what lab came next and when.

    python tools/lab_reclaim.py [--views <npz>:<seat> ...]      a sample of recorded 1v1s of 10 minutes and more; or our games"""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, seats = a
    with np.load(p) as z:
        e = z["econ"]
        if not len(e) or (seats is None and (e[-1, 0] < 18000 or len(np.unique(e[:, 1])) > 3)):
            return []
    g = ex.Game(p)
    T = [int(t) for t in g.players()]
    if seats is None and len(T) != 2:
        return []
    end, metal, out = int(g.ufr[-1]), g.raw[:, 0], []
    k = np.array([g.sort_of(d) for d in range(len(g.raw))])
    for t in (seats if seats is not None else T):
        u = g.units[g.units[:, 3] == t]
        lab = {int(x[1]): int(x[2]) for x in u if k[int(x[2])] == 0}
        o = g.orders[g.orders[:, 1] == t]
        rec = o[(o[:, 4] == 90) & (o[:, 16] == 1) & np.isin(o[:, 8], list(lab) or [-1])]
        died = {int(x[1]): x[0] for x in g.dead if int(x[1]) in lab and int(x[3]) == t}
        new = o[(o[:, 4] < 0) & (o[:, 16] >= 3)]
        new = new[k[(-new[:, 4]).astype(int)] == 0]
        ev, seen = [], set()
        for r in rec:
            uid = int(r[8])
            if uid in seen:
                continue
            seen.add(uid)
            gone = died.get(uid)
            if gone is None or gone < r[0] or gone > r[0] + 5400:
                continue
            s = g.snapshot(int(gone) + 1)
            s = s[(s[:, 3] == t) & (k[s[:, 2].astype(int)] == 0) & (s[:, 1] != uid)]
            begun = u[(u[:, 0] >= r[0] - 1800) & np.isin(u[:, 1], [x for x in lab if x != uid])]
            first = {}
            for x in begun:
                first.setdefault(int(x[1]), x[0])
            nxt = [f for i, f in first.items() if f >= r[0] - 900]
            nd = new[(new[:, 0] >= r[0] - 1800)][:1]
            ev.append((gone / 1800, int((s[:, 9] >= 1).sum()), int((s[:, 9] < 1).sum()), (min(nxt) - gone) / 30 if nxt else np.nan, bool(len(nd) and metal[int(-nd[0, 4])] > 1.8 * metal[lab[uid]]),
                       bool(((new[:, 0] < r[0]) & (new[:, 0] > r[0] - 1800)).any()), (end - gone) / 1800))
        out.append((bool(g.teams[t].get("won")), ev))
    return out


def show(n, r):
    v = np.array([x for _, e in r for x in e], float)
    print("%s: %d sides, reclaimed an own lab: %.0f%% (%d times)" % (n, len(r), 100 * np.mean([len(e) > 0 for _, e in r]), len(v)))
    if len(v):
        q = v[(v[:, 1] == 0) & (v[:, 6] > 2)]
        print("   it was the last finished lab: %d (minute %.1f in the middle). Of those: another lab going up as it went %.0f%%, one ordered in the minute before %.0f%%; a new lab begun within 1 min %.0f%%, 2 min %.0f%%, never seen %.0f%%; the next one dear (advanced) %.0f%%" % (
            len(q), np.median(q[:, 0]) if len(q) else 0, 100 * (q[:, 2] > 0).mean(), 100 * q[:, 5].mean(), 100 * (q[:, 3] <= 60).mean(), 100 * (q[:, 3] <= 120).mean(), 100 * np.isnan(q[:, 3]).mean(), 100 * q[:, 4].mean()))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--views"]:
        show("ours", [x for v in a[1:] for x in one((v.rsplit(":", 1)[0], [int(s) for s in v.rsplit(":", 1)[1].split(",")]))])
    else:
        L = sorted(Path("G:/bar-ai-archive/views-full").glob("2*.npz"))
        L = [L[i] for i in np.random.default_rng(1).permutation(len(L))[:700]]
        with ProcessPoolExecutor(4) as pool:
            r = [x for y in pool.map(one, [(str(p), None) for p in L], chunksize=8) for x in y]
        show("players who won", [x for x in r if x[0]])
        show("players who lost", [x for x in r if not x[0]])
