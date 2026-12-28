#!/usr/bin/env python3
"""A push that is going badly: is it turned round? Ours against players, 1v1s. (12-25)

    python tools/push_back.py [--players 200] [--ours 200] [--each]

A push: ground army of 1,500 metal or more past the middle of the map. Going badly: within 30 s it lost 40% of that, and at least 400 metal is left. From that moment
on, for the units left: ordered within 10 s and 20 s at all, and to a place nearer home than they stand (200 or more); how far they had moved after 20 s; share of their
metal alive after 60 s. New units ordered past the middle in the next 60 s. One event a minute a side at most. BARb's side left out."""
import glob
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402

I = ex.STAT_NAMES.index
SPLIT = ("all", "met more than it had left", "met less than it had left")


def one(a):
    p, ours = a
    try:
        g = ex.Game(p)
        T = [int(t) for t in g.start]
        if len(T) != 2:
            return []
        R, out, skip = g.raw, [], barb(p) if ours else set()
        m = R[:, 0]
        army = (R[:, I("speed")] > 0) & (R[:, I("ground_dps")] > 0) & (R[:, I("fly")] <= 0) & (R[:, I("buildpower")] <= 0) & (R[:, I("commander")] <= 0)
        gun = (R[:, I("ground_dps")] > 0) & (R[:, I("fly")] <= 0)
        end = int(g.ufr.max())
        dead = {}
        for r in g.dead:
            dead.setdefault(int(r[1]), []).append(int(r[0]))
        for t in T:
            if t in skip:
                continue
            foe = T[1 - T.index(t)]
            A, B = np.array(g.start[t][:2], float), np.array(g.start[foe][:2], float)
            L = np.hypot(*(B - A))
            ax, last = (B - A) / L, -10 ** 9
            O = g.orders[g.orders[:, 1] == t]
            stop = min(end, int(g.gave_up.get(t, end)), int(g.gave_up.get(foe, end)))
            for f in range(5 * 1800, stop - 2700, 150):
                if f - last < 1800:
                    continue
                s = g.snapshot(f)
                s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
                s = s[army[s[:, 2].astype(int)]]
                s = s[(s[:, 4:6] - A) @ ax > .55 * L]
                v = m[s[:, 2].astype(int)]
                if v.sum() < 1500:
                    continue
                alive = lambda u, at: not any(f < x <= at for x in dead.get(int(u), ()))      # noqa: E731
                k = np.array([alive(u, f + 900) for u in s[:, 1]])
                if v[~k].sum() < .4 * v.sum() or v[k].sum() < 400:
                    continue
                last, h = f, f + 900                # noted 30 s on: h
                q = g.snapshot(h)
                q = q[np.isin(q[:, 1], s[k, 1]) & (q[:, 3] == t)]
                if not len(q):
                    continue
                mid, val = np.median(q[:, 4:6], 0), m[q[:, 2].astype(int)]
                e = g.snapshot(h)
                e = e[(e[:, 3] == foe) & gun[e[:, 2].astype(int)] & (e[:, 9] >= 1)]
                near = m[e[np.hypot(*(e[:, 4:6] - mid).T) < 900, 2].astype(int)].sum()
                w = O[(O[:, 0] > f) & (O[:, 0] <= h + 600)]
                w = w[np.isin(w[:, 2], q[:, 1])]
                pos = {int(r[1]): r[4:6] for r in q}
                got, back = {10: 0., 20: 0., 0: 0.}, {10: 0., 20: 0., 0: 0.}
                for u, x in zip(q[:, 1], val):
                    z = w[w[:, 2] == u]
                    home = [r[0] for r in z if r[4] in (10, 16) and r[16] >= 3 and (np.array([r[8], r[10]]) - pos[int(u)]) @ ax < -200]
                    for n in (0, 10, 20):
                        lo, hi = (f, h) if n == 0 else (h, h + 30 * n)
                        got[n] += x * any(lo < r <= hi for r in z[:, 0])
                        back[n] += x * any(lo < r <= hi for r in home)
                q2 = g.snapshot(h + 600)
                q2 = q2[np.isin(q2[:, 1], q[:, 1])]
                gone = np.average([(r[4:6] - pos[int(r[1])]) @ ax for r in q2]) if len(q2) else np.nan
                live = sum(x for u, x in zip(q[:, 1], val) if not any(h < y <= h + 1800 for y in dead.get(int(u), ()))) / val.sum()
                out.append((Path(p).stem[:19], t, h / 1800, v.sum(), val.sum(), near, back[0] / val.sum(), got[10] / val.sum(), back[10] / val.sum(), got[20] / val.sum(), back[20] / val.sum(), gone, live))
        return out
    except (KeyError, ValueError, IndexError) as err:
        return repr(err)


def show(n, rows, sides):
    R = np.array([r[2:] for r in rows], float)
    print("%s: %d sides, %d pushes going badly (%.2f a side)" % (n, sides, len(R), len(R) / max(sides, 1)))
    for name, k in zip(SPLIT, (np.ones(len(R), bool), R[:, 3] > R[:, 2], R[:, 3] <= R[:, 2])):
        q = R[k]
        if len(q):
            print("   %-26s %3d | sent home while losing %2.0f%% | next 10 s: any order %2.0f%%, home %2.0f%% | 20 s: any %2.0f%%, home %2.0f%% | moved in 20 s %+5.0f (home is -) | alive after 60 s %2.0f%%, all dead in %2.0f%%" % (
                name, len(q), *(100 * q[:, j].mean() for j in (4, 5, 6, 7, 8)), np.nanmean(q[:, 9]), 100 * q[:, 10].mean(), 100 * (q[:, 10] == 0).mean()))


if __name__ == "__main__":
    a = sys.argv
    opt = lambda n, d: int(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    P = sorted(glob.glob("G:/bar-ai-archive/views-full/*Isidis*.npz"))
    random.Random(3).shuffle(P)
    O = sorted(glob.glob("G:/bar-ai-archive/native-smoke/202612*/view*/*.npz"), reverse=True)[:opt("--ours", 200)]
    jobs = [(p, False) for p in P[:opt("--players", 200)]] + [(p, True) for p in O]
    with ProcessPoolExecutor(6) as e:
        res = list(e.map(one, jobs, chunksize=2))
    print("failed", sum(isinstance(r, str) for r in res), {r for r in res if isinstance(r, str)})
    for n, w in (("players", False), ("ours", True)):
        x = [(j, r) for j, r in zip(jobs, res) if j[1] == w and not isinstance(r, str)]
        rows = [y for _, r in x for y in r]
        show(n, rows, sum(2 - (len(barb(j[0])) if w else 0) for j, _ in x))
        if "--each" in a and w:
            for y in rows:
                print("     ", y[0], "seat %d at %.1f: %d, left %d, near them %d | home %.2f %.2f %.2f, moved %.0f, alive %.2f" % (*y[1:6], y[6], y[8], y[10], y[11], y[12]))
