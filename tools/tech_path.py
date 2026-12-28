#!/usr/bin/env python3
"""The way to the second tier, and what nano turrets are for: when the first advanced lab is begun and done, nano turrets by then and after, share of them in reach of a lab; time without any lab after having had one.

    python tools/tech_path.py [--views <npz>:<seat> ...]     1v1 recordings of 15 minutes and more; or our games
An advanced lab: a factory that costs over 1.8 times the cheapest one seen in the game's types that has a constructor able to build an extractor of the better kind."""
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
        if not len(e) or (seats is None and (e[-1, 0] < 27000 or len(np.unique(e[:, 1])) > 3)):
            return []
    g = ex.Game(p)
    T = [int(t) for t in g.players()]
    if seats is None and len(T) != 2:
        return []
    c, R, end, out = ex.STAT_NAMES.index, g.raw, int(g.ufr[-1]), []
    k = np.array([g.sort_of(d) for d in range(len(R))])
    mx = R[:, c("metal_extract")]
    good = {d for d in range(len(R)) if mx[d] > mx[mx > 0].min() * 1.5}
    cons = {d for d, op in g.opts.items() if R[int(d), c("speed")] > 0 and good & {int(x) for x in op}}
    adv = np.array([k[d] == 0 and bool(cons & {int(x) for x in g.opts.get(d, [])}) for d in range(len(R))])
    for t in (seats if seats is not None else T):
        u = g.units[g.units[:, 3] == t]
        d = u[:, 2].astype(int)
        begun, done = u[adv[d]][:1], u[adv[d] & (u[:, 9] >= 1)][:1]
        row = {"won": bool(g.teams[t].get("won")), "end": end / 1800, "begun": begun[0, 0] / 1800 if len(begun) else np.nan, "done": done[0, 0] / 1800 if len(done) else np.nan}
        had, none = False, 0
        for f in range(1800, end, 900):
            s = g.snapshot(f)
            s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
            q = s[:, 2].astype(int)
            n, lab = s[k[q] == 4], s[k[q] == 0]
            had |= len(lab) > 0
            none += had and not len(lab)
            if f % 9000 == 0:
                near = [np.hypot(*(lab[:, 4:6] - x[4:6]).T).min() < R[int(x[2]), c("build_range")] + 64 if len(lab) else False for x in n]
                row[f // 1800] = (len(n), sum(near), len(lab), int(adv[lab[:, 2].astype(int)].sum()))
        row["none"] = none / 2
        out.append(row)
    return out


def show(name, r):
    b, dn = np.array([x["begun"] for x in r]), np.array([x["done"] for x in r])
    print("%s: %d sides, %.0f min in the middle | advanced lab begun by minute 10 %.0f%%, 15 %.0f%%, 20 %.0f%%; done by 20 %.0f%%; begun at %.1f in the middle of those | minutes with no lab after having one: %.1f, over 2 min %.0f%%" % (
        name, len(r), np.median([x["end"] for x in r]), *[100 * np.mean([v <= m for v, x in zip(b, r) if x["end"] >= m]) for m in (10, 15, 20)], 100 * np.mean([v <= 20 for v, x in zip(dn, r) if x["end"] >= 20]),
        np.nanmedian(b), np.mean([x["none"] for x in r]), 100 * np.mean([x["none"] > 2 for x in r])))
    for m in (5, 10, 15, 20, 25):
        for has, lab in ((0, "no advanced lab"), (1, "with one")):
            q = np.array([x[m] for x in r if m in x and (x[m][3] > 0) == has], float)
            if len(q):
                print("   minute %2d, %-15s %4d sides: nano turrets %4.1f, in reach of a lab %3.0f%%, labs %.1f" % (m, lab, len(q), q[:, 0].mean(), 100 * q[:, 1].sum() / max(q[:, 0].sum(), 1), q[:, 2].mean()))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--views"]:
        show("ours", [x for v in a[1:] for x in one((v.rsplit(":", 1)[0], [int(s) for s in v.rsplit(":", 1)[1].split(",")]))])
    else:
        L = sorted(Path("G:/bar-ai-archive/views-full").glob("2*.npz"))
        L = [L[i] for i in np.random.default_rng(1).permutation(len(L))[:700]]
        with ProcessPoolExecutor(4) as pool:
            r = [x for y in pool.map(one, [(str(p), None) for p in L], chunksize=8) for x in y]
        show("players who won", [x for x in r if x["won"]])
        show("players who lost", [x for x in r if not x["won"]])
