"""An order to put an extractor back on a spot lost to the enemy (first 15 minutes, 1v1s; the first such order after each loss, within 3 minutes): what
becomes of it in the 2 minutes after (--all: of every order for an extractor on a spot with none, once a spot in 3 minutes, to compare): finished; else the builder died; else sent elsewhere by an order that is not queued; else still alive with it.
    python tools/retake_end.py <view of our game> ..."""
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on, approach
I = ex.STAT_NAMES.index
END = ("finished", "finished after he was called off or died", "builder died", "sent elsewhere", "stopped or removed", "neither")


def one(a):
    p, ours, every = a
    g = ex.Game(p); R = g.raw; metal = R[:, I("metal")]; mex = R[:, I("metal_extract")] > 0; com = R[:, I("commander")] > 0
    gun = (R[:, I("ground_dps")] > 0); T = g.players(); foe = approach.barb(p) if ours else set(); out = []
    if len(T) != 2: return out
    for t in T:
        e = [x for x in T if x != t][0]
        if t in foe: continue
        end = min(27000, int(g.ufr.max()) - 3600, g.gave_up.get(t, 1e9), g.gave_up.get(e, 1e9)); O = g.orders[g.orders[:, 1] == t]
        F = g.fin[(g.fin[:, 3] == t) & mex[g.fin[:, 2].astype(int)]]; D = g.dead[(g.dead[:, 3] == t) & (g.dead[:, 6] == e) & (g.dead[:, 0] < end) & mex[g.dead[:, 2].astype(int)]]
        B = O[(O[:, 4] < 0) & (O[:, 16] >= 3)]; B = B[mex[(-B[:, 4]).astype(int)]]
        if every:
            D, last = [], {}
            for b in B[B[:, 0] < end]:
                c = (round(b[8] / 64), round(b[10] / 64))
                if b[0] - last.get(c, -9999) >= 5400: last[c] = b[0]; D.append((b[0] - 1, 0, 0, 0, b[8], b[10]))
            D = np.array(D, float).reshape(-1, 6)
        for f, _, _, _, x, z in D[:, :6]:
            q = B[(B[:, 0] > f) & (B[:, 0] < f + 5400) & (np.hypot(B[:, 8] - x, B[:, 10] - z) < 100)]
            if not len(q): out.append((f / 1800, 0)); continue
            r = q[0]; u, h = r[2], r[0]; s = g.snapshot(h); me = s[s[:, 1] == u]
            if not len(me): continue
            d = np.hypot(me[0, 4] - x, me[0, 5] - z); w = s[(s[:, 3] == e) & gun[s[:, 2].astype(int)]]; foes = metal[w[np.hypot(w[:, 4] - x, w[:, 5] - z) < 700, 2].astype(int)].sum()
            fin = F[(F[:, 0] > h) & (np.hypot(F[:, 4] - x, F[:, 5] - z) < 100), 0]; fin = fin.min() if len(fin) else 1e9
            k = g.dead[(g.dead[:, 1] == u) & (g.dead[:, 0] > h), 0]; k = k.min() if len(k) else 1e9
            n = O[(O[:, 2] == u) & (O[:, 0] > h) & (O[:, 0] < min(h + 3600, fin, k)) & ((O[:, 5].astype(int) & 9) == 0)]; n = n[~np.isin(n[:, 4], (34, 45, 50, 115))]
            n = n[~((n[:, 4] < 0) & (np.hypot(n[:, 8] - x, n[:, 10] - z) < 100))]; m = n[0, 0] if len(n) else 1e9; first = min(fin, k, m, h + 3600)
            what = 5 if first == h + 3600 else 2 if first == k else 0 if first == fin else 4 if n[0, 4] in (0, 2, 5) else 3
            if fin < h + 3600 and what in (2, 3, 4): what = 1
            kind = "" if what != 3 and what != 1 or not len(n) else "build" if n[0, 4] < 0 else {10: "move", 40: "repair", 25: "guard", 90: "reclaim", 16: "fight", 1: "insert"}.get(int(n[0, 4]), str(int(n[0, 4])))
            out.append((f / 1800, 1, (h - f) / 30, d, foes, bool(com[int(me[0, 2])]), bool(int(r[5]) & 1), what, (first - h) / 30, kind))
    return out


if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    P = on.views("game", True) + on.views("game", False)[::2]
    ev = "--all" in sys.argv
    with ProcessPoolExecutor(4) as pool:
        A = [[r for o in pool.map(one, L, chunksize=2) for r in o] for L in ([(p, 0, ev) for p in P], [(p, 1, ev) for p in sys.argv[1:] if p != "--all"])]
    for lo, hi in ((0, 5), (5, 10), (10, 15)):
        print("minutes %d-%d" % (lo, hi))
        for name, a in zip(("players", "ours"), A):
            a = [r for r in a if lo <= r[0] < hi]; q = [r for r in a if r[1]]
            if not q: continue
            v = np.array([r[2:7] for r in q], float); c = Counter(r[7] for r in q)
            print("  %-8s %4d lost, ordered again %2.0f%% | after %.0f s (middle), builder %.0f off, enemy army there %.0f metal (mean; none %2.0f%%), commander %2.0f%%, queued %2.0f%%" % (
                name, len(a), 100 * len(q) / len(a), np.median(v[:, 0]), np.median(v[:, 1]), v[:, 2].mean(), 100 * (v[:, 2] == 0).mean(), 100 * v[:, 3].mean(), 100 * v[:, 4].mean()))
            print("           " + ", ".join("%s %2.0f%%" % (END[k], 100 * c[k] / len(q)) for k in range(6)) + " | sent elsewhere after %.0f s, to: " % np.median([r[8] for r in q if r[7] == 3] or [0]) + ", ".join("%s %d%%" % (k, 100 * n / max(c[3], 1)) for k, n in Counter(r[9] for r in q if r[7] == 3).most_common(5)))
