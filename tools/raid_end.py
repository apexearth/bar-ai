"""What becomes of army sent at a raider (an enemy near a building nothing guards, first 10 minutes; opening_net.coming): how far off the nearest and
the sent units are, how much goes against how much of the enemy is there, are they sent elsewhere before they get there, how near they get, does it die.
Players (held-out Isidis 1v1s) against ours vs BARb.   python tools/raid_end.py <view of our game> ..."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on, approach
I = ex.STAT_NAMES.index
COL = "sent, nearest army when seen, sent units' distance, metal sent / enemy metal within 800, secs to first order, sent elsewhere within 30 s, nearest a sent unit gets in 45 s, a sent unit gets within its range, enemy dead in 60 s, raider speed, metal of raider".split(", ")


def one(a):
    p, ours = a
    g = ex.Game(p); R = g.raw; metal, speed, rng_ = R[:, I("metal")], R[:, I("speed")], R[:, I("range")]
    army = (R[:, I("ground_dps")] > 0) & (speed > 0) & (R[:, I("commander")] <= 0) & (R[:, I("buildpower")] <= 0); out = []
    foe = approach.barb(p) if ours else set()
    for t in g.players():
        if t in foe: continue
        o = g.orders[(g.orders[:, 1] == t) & army[g.orders[:, 3].astype(int)]]; seen = {}
        for f, uid, x, z in on.coming(g, t, min(18000, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))):
            if f - seen.get(uid, -9999) < 1800: continue
            seen[uid] = f; s = g.snapshot(f); d = s[:, 2].astype(int); u = s[(s[:, 3] == t) & army[d] & (s[:, 9] >= 1)]
            if not len(u): continue
            e = s[(s[:, 1] == uid)]
            if not len(e): continue
            en = s[(s[:, 3] != t) & army[d] & (np.hypot(s[:, 4] - x, s[:, 5] - z) < 800)]
            h = np.hypot(u[:, 4] - x, u[:, 5] - z); w = o[(o[:, 0] > f) & (o[:, 0] <= f + 600)]
            at = lambda w: (w[:, 8] == uid) | ((np.abs(w[:, 8] - x) < 1200) & (np.abs(w[:, 10] - z) < 1200) & (w[:, 16] >= 3))
            hit = at(w); go = set(w[hit, 2].astype(int)); m = np.array([int(q) in go for q in u[:, 1]]); dead = ((g.dead[:, 1] == uid) & (g.dead[:, 0] > f) & (g.dead[:, 0] <= f + 1800)).any()
            r = [bool(m.any()), h.min()] + [np.nan] * 6 + [dead, speed[int(e[0, 2])], metal[int(e[0, 2])]]
            if m.any():
                f1 = w[hit, 0].min(); l = o[(o[:, 0] > f1) & (o[:, 0] <= f1 + 900) & np.isin(o[:, 2], list(go)) & (o[:, 16] >= 3)]
                away = {int(q) for q in l[~at(l), 2]}; best, reach = 1e9, False
                for k in range(int(f1), int(f1) + 1350, 60):
                    v = g.snapshot(k); foe1 = v[v[:, 1] == uid]
                    if not len(foe1): break
                    mine = v[np.isin(v[:, 1].astype(int), list(go))]
                    if not len(mine): break
                    q = np.hypot(mine[:, 4] - foe1[0, 4], mine[:, 5] - foe1[0, 5]); best = min(best, q.min()); reach |= bool((q < rng_[mine[:, 2].astype(int)]).any())
                r[2:8] = [np.median(h[m]), metal[u[m, 2].astype(int)].sum() / max(metal[en[:, 2].astype(int)].sum(), 1), (f1 - f) / 30, len(away) / len(go), best, reach]
            out.append(r)
    return out


if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    J = [("players", [(p, 0) for p in on.views("game", True)]), ("ours", [(p, 1) for p in sys.argv[1:]])]
    with ProcessPoolExecutor(4) as pool:
        for n, L in J:
            A = np.array([r for o in pool.map(one, L, chunksize=2) for r in o], float); S = A[A[:, 0] > 0]
            print("%s: %d raiders with army about, sent at %.0f%%" % (n, len(A), 100 * A[:, 0].mean()))
            for name, lo, hi in (("nearest army under 800", 0, 800), ("800-1600", 800, 1600), ("over 1600", 1600, 1e9)):
                q = A[(A[:, 1] >= lo) & (A[:, 1] < hi)]
                if len(q): print("   %-24s %4d (%2.0f%%): sent %3.0f%%, dead in a minute: sent %3.0f%% (%d) not sent %3.0f%%" % (name, len(q), 100 * len(q) / len(A), 100 * q[:, 0].mean(), 100 * q[q[:, 0] > 0, 8].mean(), (q[:, 0] > 0).sum(), 100 * q[q[:, 0] == 0, 8].mean()))
            for j in range(1, len(COL)): print("   when sent: %-48s middle %7.2f  mean %7.2f" % (COL[j], np.nanmedian(S[:, j]), np.nanmean(S[:, j])))
