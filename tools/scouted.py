"""How much of the enemy's standing buildings (by metal) a side has ever had in sight, by minute, and in the last 3 minutes; and how many of its units that
move were past the middle in those 3 minutes. 1v1s; players against ours vs BARb; the last lines each of our games.    python tools/scouted.py <view> ..."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on, approach
I = ex.STAT_NAMES.index
M = (5, 10, 15, 20, 25, 30)


def one(a):
    p, ours = a
    g = ex.Game(p); R = g.raw; metal = R[:, I("metal")]; still = R[:, I("speed")] <= 0; T = g.players(); foe = approach.barb(p) if ours else set(); out = []
    if len(T) != 2: return out
    for t in T:
        e = [x for x in T if x != t][0]
        if t in foe: continue
        end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9), g.gave_up.get(e, 10 ** 9)); u = g.units[(g.units[:, 3] == e) & still[g.units[:, 2].astype(int)]]; al = g.ally_of(t)
        see = u[((u[:, 10].astype(int) >> (2 * al)) & 1) > 0]; mine = g.units[(g.units[:, 3] == t) & ~still[g.units[:, 2].astype(int)]]; A, B = np.array(g.start[t], float), np.array(g.start[e], float)
        for m in M:
            f = m * 1800
            if f > end: break
            s = g.snapshot(f); b = s[(s[:, 3] == e) & (s[:, 9] >= 1) & still[s[:, 2].astype(int)]]; w = metal[b[:, 2].astype(int)]
            ever, late = (np.isin(b[:, 1], see[(see[:, 0] <= f) & (see[:, 0] > lo), 1]) for lo in (-1, f - 5400))
            q = mine[(mine[:, 0] <= f) & (mine[:, 0] > f - 5400)]; past = np.hypot(q[:, 4] - B[0], q[:, 5] - B[1]) < np.hypot(q[:, 4] - A[0], q[:, 5] - A[1])
            out.append((m, w[ever].sum() / max(w.sum(), 1), w[late].sum() / max(w.sum(), 1), len(np.unique(q[past, 1])), Path(p).parent.parent.name if ours else ""))
    return out


if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    with ProcessPoolExecutor(5) as pool:
        for n, L in (("players", [(p, 0) for p in on.views("game", True) + on.views("game", False)[::3]]), ("ours", [(p, 1) for p in sys.argv[1:]])):
            a = [r for o in pool.map(one, L, chunksize=2) for r in o]
            for m in M:
                q = np.array([r[1:4] for r in a if r[0] == m])
                if len(q): print("%-7s minute %2d: %3d sides | of his buildings ever seen %2.0f%% (middle %2.0f), in the last 3 minutes %2.0f%% | own units past the middle in those %4.0f" % (n, m, len(q), 100 * q[:, 0].mean(), 100 * np.median(q[:, 0]), 100 * q[:, 1].mean(), np.median(q[:, 2])))
        for x in sorted({r[4] for r in a}): print("  ", x, " ".join("%d: %.0f/%.0f%%" % (r[0], 100 * r[1], 100 * r[2]) for r in a if r[4] == x))
