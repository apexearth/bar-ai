"""Extractors lost to the enemy in the first 15 minutes of 1v1s: how fast, to what, what stood by, and is the spot taken again. Players (Isidis)
against ours vs BARb. An attacker: enemy units that can hurt it within 700 of it in the 3 s before it died.
    python tools/mex_lost.py <view of our game> ..."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on, approach
I = ex.STAT_NAMES.index
SPANS = ((0, 5), (5, 10), (10, 15))
COL = ("had been finished", "attackers there, metal", "of it planes", "of it the commander", "own turrets within 500, metal", "own army within 800, metal", "own army alive, metal", "a turret stood there (share)",
       "taken again within 1 minute", "within 3 minutes", "distance home, share of the way")


def one(a):
    p, ours = a
    g = ex.Game(p); R = g.raw; metal = R[:, I("metal")]; k = np.array([g.sort_of(d) for d in range(len(R))])
    mex = R[:, I("metal_extract")] > 0; com = R[:, I("commander")] > 0; fly = R[:, I("fly")] > 0
    army = (k == 5) & (R[:, I("speed")] > 0); hurts = (R[:, I("ground_dps")] > 0); tur = (k == 6) & hurts
    T = g.players(); foe = approach.barb(p) if ours else set(); rows, sides = [], []
    if len(T) != 2: return rows, sides
    for t in T:
        e = [x for x in T if x != t][0]
        if t in foe: continue
        end = min(27000, int(g.ufr.max()), g.gave_up.get(t, 1e9), g.gave_up.get(e, 1e9))
        A, B = np.array(g.start[t], float), np.array(g.start[e], float)
        fin = g.fin[(g.fin[:, 3] == t) & mex[g.fin[:, 2].astype(int)]]
        D = g.dead[(g.dead[:, 3] == t) & (g.dead[:, 6] == e) & (g.dead[:, 0] < end) & mex[g.dead[:, 2].astype(int)]]
        for lo, hi in SPANS:
            if end < hi * 1800 - 60: continue
            held = [(mex[(s := g.snapshot(f))[:, 2].astype(int)] & (s[:, 3] == t) & (s[:, 9] >= 1)).sum() for f in range(lo * 1800 + 300, hi * 1800, 600)]
            n = ((D[:, 0] >= lo * 1800) & (D[:, 0] < hi * 1800)).sum()
            sides.append((lo, n, np.mean(held), held[-1], ((fin[:, 0] >= lo * 1800) & (fin[:, 0] < hi * 1800)).sum()))
        for f, uid, d, _, x, z, _ in D[:, :7]:
            s = np.concatenate([g.snapshot(max(f - q, 0)) for q in (0, 30, 60, 90)]); _, i = np.unique(s[:, 1], return_index=True); s = s[i]
            dd = s[:, 2].astype(int); far = np.hypot(s[:, 4] - x, s[:, 5] - z); m = metal[dd]; o, w = s[:, 3] == t, s[:, 3] == e
            at = w & hurts[dd] & (far < 700) & (s[:, 9] >= 1); mt = o & tur[dd] & (far < 500) & (s[:, 9] >= 1); ar = o & army[dd] & hurts[dd] & (s[:, 9] >= 1)
            again = fin[(fin[:, 0] > f) & (np.hypot(fin[:, 4] - x, fin[:, 5] - z) < 100), 0]; wait = (again.min() - f) / 1800 if len(again) else 99
            a0, b0 = np.hypot(x - A[0], z - A[1]), np.hypot(x - B[0], z - B[1])
            rows.append((f / 1800, uid in fin[:, 1], m[at].sum(), m[at & fly[dd]].sum(), m[at & com[dd]].sum(), m[mt].sum(), m[ar & (far < 800)].sum(), m[ar].sum(), mt.any(), wait < 1, wait < 3, a0 / max(a0 + b0, 1)))
    return rows, sides


if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    P = on.views("game", True) + on.views("game", False)[::2]
    with ProcessPoolExecutor(4) as pool:
        out = [list(pool.map(one, L, chunksize=2)) for L in ([(p, 0) for p in P], [(p, 1) for p in sys.argv[1:]])]
    for lo, hi in SPANS:
        print("\nminutes %d-%d" % (lo, hi))
        for name, o in zip(("players", "ours"), out):
            r = np.array([x for a, _ in o for x in a if lo <= x[0] < hi], float).reshape(-1, len(COL) + 1); s = np.array([x for _, b in o for x in b if x[0] == lo], float).reshape(-1, 5)
            print("%-8s %3d sides: lost %.1f a side, finished %.1f, held on average %.1f, at the end %.1f; lost per held and minute %.3f" % (name, len(s), *s[:, [1, 4, 2, 3]].mean(0), s[:, 1].sum() / max(s[:, 2].sum() * 5, 1)))
            if len(r): print("         " + "; ".join("%s %.2f" % (c, v) if v < 3 else "%s %.0f" % (c, v) for c, v in zip(COL, r[:, 1:].mean(0))) + "; middle attackers %.0f, own army alive %.0f" % (np.median(r[:, 2]), np.median(r[:, 7])))
