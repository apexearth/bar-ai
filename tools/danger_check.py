#!/usr/bin/env python3
"""What a commander or constructor does when enemies that can kill it are upon it (12-23: ours stood building until it died).

    python tools/danger_check.py <save.pkl> players <part> <parts> | <save.pkl> <view.npz>[|team] ...
    python tools/danger_check.py show <save.pkl> ...

A danger moment: enemies in the side's sight whose guns reach the unit (range + 40) could kill it, at its health now, in under SECONDS;
the first such moment, and again only after 20 s without one. Counted: is it farther from those enemies 5 s later (by 60 elmos or more), dead within
10 / 30 s, and was it given a move away, or any order at all, within 3 s."""
import pickle
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
SECONDS = 20


def side(g, t):
    raw, out = g.raw, []
    a = g.ally_of(t)
    U = g.units
    d = U[:, 2].astype(int)
    com = raw[:, I("commander")] > 0
    con = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0) & ~com
    ally = {int(x): g.ally_of(int(x)) for x in np.unique(U[:, 3])}
    foe = np.array([ally[int(x)] != a for x in np.unique(U[:, 3])])[np.searchsorted(np.unique(U[:, 3]), U[:, 3])]
    seen = ((U[:, 10].astype(int) >> (2 * a)) & 1) > 0
    E = U[foe & seen & (U[:, 9] >= 1) & (raw[d, I("ground_dps")] > 0)]
    if not len(E):
        return out
    fr, st = np.unique(E[:, 0], return_index=True)
    at = {int(f): (i, j) for f, i, j in zip(fr, st, np.r_[st[1:], len(E)])}
    dead = {int(r[1]): int(r[0]) for r in g.dead[g.dead[:, 3] == t]}
    end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
    for kind, m in (("commander", com), ("constructor", con)):
        mine = U[(U[:, 3] == t) & m[d] & (U[:, 9] >= 1) & (U[:, 0] < end)]
        for u in np.unique(mine[:, 1]):
            x = mine[mine[:, 1] == u]
            o = g.orders[g.orders[:, 2] == u]
            last = -10 ** 9
            for r in x:
                k = at.get(int(r[0]))
                if k is None:
                    continue
                e = E[k[0]:k[1]]
                s = raw[e[:, 2].astype(int)]
                near = np.hypot(e[:, 4] - r[4], e[:, 5] - r[5]) <= s[:, I("range")] + 40
                dps = s[near, I("ground_dps")].sum()
                hp = r[8] * raw[int(r[2]), I("health")]
                if dps <= 0 or hp / dps > SECONDS:
                    continue
                new = r[0] - last > 600
                last = r[0]
                if not new:
                    continue
                cx, cz = e[near, 4].mean(), e[near, 5].mean()
                d0 = np.hypot(r[4] - cx, r[5] - cz)
                y = x[(x[:, 0] > r[0]) & (x[:, 0] <= r[0] + 150)]
                d1 = np.hypot(y[-1, 4] - cx, y[-1, 5] - cz) if len(y) else d0
                q = o[(o[:, 0] >= r[0]) & (o[:, 0] <= r[0] + 90)]
                away = [z for z in q if z[4] == 10 and np.hypot(z[8] - cx, z[10] - cz) > d0 + 60]
                dt = dead.get(int(u), 10 ** 9) - r[0]
                out.append((kind, r[0] / 1800, hp / dps, d1 - d0 >= 60, 0 <= dt <= 300, 0 <= dt <= 900, bool(len(away)), bool(len(q))))
    return out


def show(files):
    R = [x for f in files for x in pickle.load(open(f, "rb"))]
    for kind in ("commander", "constructor"):
        for lo, hi in ((0, 5), (5, 20)):
            A = [x for x in R if x[0] == kind and lo <= x[2] < hi]
            if A:
                b = np.array([x[3:] for x in A], float).mean(0) * 100
                print("%-11s dead in %2d-%-2d s: %4d times | farther away 5 s later %3.0f%% | order within 3 s %3.0f%%, a move away %3.0f%% | died within 10 s %3.0f%%, 30 s %3.0f%%" % (
                    kind, lo, hi, len(A), b[0], b[4], b[3], b[1], b[2]))


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        print(__doc__)
    elif a[0] == "show":
        show(a[1:])
    else:
        if a[1] == "players":
            import opening_net as on
            on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
            V = [str(v) for v in on.views("game", True)[int(a[2])::int(a[3])]]
        else:
            V = a[1:]
        out = []
        for v in V:
            v, only = (v.rsplit("|", 1) + [None])[:2] if "|" in v else (v, None)
            g = ex.Game(v)
            for t in g.players():
                if only is None or t == int(only):
                    out += side(g, t)
        pickle.dump(out, open(a[0], "wb"))
