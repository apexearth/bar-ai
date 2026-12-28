"""Early raiding, minutes 2-10 of 1v1s: army at the enemy's economy (extractors, energy, constructors) on his side of the middle. Players (held-out Isidis
1v1s and learned ones) against ours vs BARb. A raid: army units within 600 of such a thing of his; a new one after 30 s without. A side's killed economy
is what its own units destroyed of it.    python tools/raids.py <view of our game> ..."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on, approach
I = ex.STAT_NAMES.index
COL = ("raids by minute 5", "raids by minute 10", "first raid, minute (10 if none)", "share of 5 s looks at his economy", "metal in a raid at its most", "his economy killed by 5", "his economy killed by 10", "army lost past the middle by 10", "own economy killed by 10", "army metal alive at 5", "army metal alive at 10")


def one(a):
    p, ours = a
    g = ex.Game(p); R = g.raw; metal = R[:, I("metal")]; k = np.array([g.sort_of(d) for d in range(len(R))])
    army = (k == 5) & (R[:, I("ground_dps")] > 0) & (R[:, I("speed")] > 0); eco = np.isin(k, (1, 2, 3)) & (R[:, I("commander")] <= 0); T = g.players(); foe = approach.barb(p) if ours else set(); out = []
    if len(T) != 2 or g.ufr.max() < 18000: return out
    for t in T:
        e = [x for x in T if x != t][0]
        if t in foe or min(g.gave_up.get(t, 1e9), g.gave_up.get(e, 1e9)) < 18000: continue
        A, B = np.array(g.start[t], float), np.array(g.start[e], float); far = lambda x, z: np.hypot(x - B[0], z - B[1]) < np.hypot(x - A[0], z - A[1])      # noqa: E731
        raids, last, looks, big, first = [], -9999, 0, [], 10.0; F = range(3600, 18000, 150); al = {}
        for f in F:
            s = g.snapshot(f); d = s[:, 2].astype(int); u = s[(s[:, 3] == t) & army[d] & (s[:, 9] >= 1)]; w = s[(s[:, 3] == e) & eco[d]]
            u = u[far(u[:, 4], u[:, 5])]; w = w[far(w[:, 4], w[:, 5])]
            if not len(u) or not len(w): continue
            m = metal[u[(np.hypot(u[:, None, 4] - w[None, :, 4], u[:, None, 5] - w[None, :, 5]) < 600).any(1), 2].astype(int)].sum()
            if m:
                looks += 1
                if f - last > 900: raids.append(f); big.append(0)
                big[-1] = max(big[-1], m); last = f
        D = g.dead[g.dead[:, 0] < 18000]; dd = D[:, 2].astype(int)
        kill = lambda who, by, h: metal[dd[(D[:, 3] == who) & (D[:, 6] == by) & eco[dd] & (D[:, 0] < h)]].sum()      # noqa: E731
        lost = (D[:, 3] == t) & (D[:, 6] == e) & army[dd] & far(D[:, 4], D[:, 5])
        for m in (9000, 17990): s = g.snapshot(m); al[m] = metal[s[(s[:, 3] == t) & (s[:, 9] >= 1) & army[s[:, 2].astype(int)], 2].astype(int)].sum()
        out.append((sum(f < 9000 for f in raids), len(raids), (raids[0] if raids else 18000) / 1800, looks / len(F), np.mean(big) if big else np.nan, kill(e, t, 9000), kill(e, t, 18000), metal[dd[lost]].sum(), kill(t, e, 18000), al[9000], al[17990]))
    return out


if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    P = on.views("game", True) + on.views("game", False)[::2]
    with ProcessPoolExecutor(4) as pool:
        a, b = [np.array([r for o in pool.map(one, L, chunksize=2) for r in o], float) for L in ([(p, 0) for p in P], [(p, 1) for p in sys.argv[1:]])]
    print("%-38s players (%d sides): middle, mean | ours (%d): middle, mean" % ("", len(a), len(b)))
    for j, n in enumerate(COL): print("%-38s %7.2f %7.2f | %7.2f %7.2f" % (n, np.nanmedian(a[:, j]), np.nanmean(a[:, j]), np.nanmedian(b[:, j]), np.nanmean(b[:, j])))
