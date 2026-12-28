"""A side far ahead: does its army stand, and does it know where the enemy's labs are? 1v1s, a look every 30 s from minute 8: ground army of 2,500 metal or
more and 1.5 times the enemy's. Of the ground army there 2 minutes ago, the share within 150 of where it stood; army past the middle; army orders in those
2 minutes; the enemy's finished labs ever in sight; nearest army to a lab of his. Players against ours vs BARb.    python tools/ahead.py <view> ..."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on, approach
I = ex.STAT_NAMES.index


def one(a):
    p, ours = a
    g = ex.Game(p); R = g.raw; metal = R[:, I("metal")]; k = np.array([g.sort_of(d) for d in range(len(R))]); T = g.players(); foe = approach.barb(p) if ours else set(); out = []
    army = (k == 5) & (R[:, I("ground_dps")] > 0) & (R[:, I("speed")] > 0)
    if len(T) != 2: return out
    for t in T:
        e = [x for x in T if x != t][0]
        if t in foe: continue
        end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9), g.gave_up.get(e, 10 ** 9)); A, B = np.array(g.start[t], float), np.array(g.start[e], float)
        V = g.eview[g.ally_of(t)]; vf = g.eframes[g.ally_of(t)]; al = g.ally_of(t); first = {}
        L = g.units[(g.units[:, 3] == e) & (k[g.units[:, 2].astype(int)] == 0)]; bit = (L[:, 10].astype(int) >> (2 * al)) & 1
        for r, b in zip(L, bit):
            if b: first.setdefault(int(r[1]), r[0])
        O = g.orders[(g.orders[:, 1] == t) & army[g.orders[:, 3].astype(int)], 0]
        for f in range(14400, end, 900):
            s = g.snapshot(f); d = s[:, 2].astype(int); u, w = (s[(s[:, 3] == x) & (s[:, 9] >= 1) & army[d]] for x in (t, e)); m = metal[u[:, 2].astype(int)]
            if m.sum() < 2500 or m.sum() < 1.5 * metal[w[:, 2].astype(int)].sum(): continue
            q = {int(x[1]): x for x in g.snapshot(f - 3600)}; old = np.array([int(x[1]) in q for x in u]); still = np.array([int(x[1]) in q and np.hypot(x[4] - q[int(x[1])][4], x[5] - q[int(x[1])][5]) < 150 for x in u])
            lab = s[(s[:, 3] == e) & (s[:, 9] >= 1) & (k[d] == 0)]; past = np.hypot(u[:, 4] - B[0], u[:, 5] - B[1]) < np.hypot(u[:, 4] - A[0], u[:, 5] - A[1])
            out.append((hash(str(p)) % 10 ** 6, m[still].sum() / max(m[old].sum(), 1), m[past].sum() / m.sum(), ((O > f - 3600) & (O <= f)).sum(), np.mean([first.get(int(x[1]), 1e9) <= f for x in lab]) if len(lab) else np.nan,
                        min(np.hypot(u[:, None, 4] - lab[None, :, 4], u[:, None, 5] - lab[None, :, 5]).min(1).mean(), 1e5) if len(lab) else np.nan, f / 1800, (end - f) / 1800))
    return out


if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    with ProcessPoolExecutor(4) as pool:
        for n, L in (("players", [(p, 0) for p in on.views("game", True) + on.views("game", False)[::2]]), ("ours", [(p, 1) for p in sys.argv[1:]])):
            a = np.array([r for o in pool.map(one, L, chunksize=2) for r in o], float)
            for m0, m1 in ((8, 15), (15, 25), (25, 99)):
                q = a[(a[:, 6] >= m0) & (a[:, 6] < m1)]
                if len(q): print("%-7s min %2d-%2d: %4d looks %3d games | stands still %2.0f%%, looks with over 30%% still %2.0f%% | past the middle %2.0f%% | army orders in 2 min %4.0f (middle) | his labs ever seen %3.0f%%, none known %2.0f%% | army to his nearest lab %5.0f | game goes on for %.1f min (middle)" % (n, m0, m1, len(q), len(set(q[:, 0])), 100 * q[:, 1].mean(), 100 * (q[:, 1] > .3).mean(), 100 * q[:, 2].mean(), np.median(q[:, 3]), 100 * np.nanmean(q[:, 4]), 100 * np.nanmean(q[:, 4] == 0), np.nanmean(q[:, 5]), np.median(q[:, 7])))
