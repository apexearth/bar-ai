"""First 5 min, players and ours: actions (one drag or click over many units = 1) by kind; army moves replaced soon; action rate with enemies near."""
import sys, glob
import numpy as np
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import examples as ex
I = ex.STAT_NAMES.index; KN = ["build (con/com)", "lab queue", "army move/fight/attack", "con/com move/guard/reclaim", "other"]
def one(p):
    g = ex.Game(Path(p)); fac = g.raw[:, I("factory")] > 0; spd = g.raw[:, I("speed")] > 0; bld = np.array(g.is_builder) > 0; out = []
    for t in g.players():
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < 9000)]; d = o[:, 3].astype(int); c = o[:, 4]; mv = np.isin(c, [10, 16, 20, 15, 25, 90, 40, 21])
        army = spd[d] & ~bld[d]; k = np.full(len(o), 4); k[(c < 0) & ~fac[d]] = 0; k[fac[d]] = 1; k[mv & army] = 2; k[mv & bld[d] & ~fac[d]] = 3
        def acts(m):     # same kind and command within a third of a second = one action
            r = o[m]; n = 0; last = {}
            for f, cc in r[:, [0, 4]]:
                q = "b%d" % cc if cc < 0 else cc
                if f - last.get(q, -99) > 10: n += 1
                last[q] = f
            return n
        A = [[acts((k == j) & (o[:, 0] >= m * 1800) & (o[:, 0] < (m + 1) * 1800)) for m in range(5)] for j in range(5)]
        a = o[(k == 2) & (o[:, 5].astype(int) % 2 == 0)]; gaps = [np.diff(np.unique(a[a[:, 2] == u, 0])) / 30 for u in set(a[:, 2])]; gp = np.concatenate(gaps) if gaps else np.zeros(0)
        # each 5 s: is one of its army units within 700 elmos of an enemy thing? the army actions then
        near = [0, 0]; na = [0, 0]; U = g.units[(g.ufr < 9000)]; ar = spd[U[:, 2].astype(int)] & ~bld[U[:, 2].astype(int)]
        for w in range(12, 60):
            s = U[(U[:, 0] >= w * 150) & (U[:, 0] < w * 150 + 30)]; m = ar[(U[:, 0] >= w * 150) & (U[:, 0] < w * 150 + 30)]
            q = s[(s[:, 3] == t) & m][:, 4:6]; e = s[(s[:, 3] != t)][:, 4:6]
            if not len(q): continue
            h = int(len(e) > 0 and (np.abs(q[:, None] - e[None]).max(2) < 700).any()); near[h] += 1; na[h] += acts((k == 2) & (o[:, 0] >= w * 150) & (o[:, 0] < w * 150 + 150))
        out.append((A, [(k == j).sum() for j in range(5)], (gp < 1).sum(), (gp < 3).sum(), len(gp) + len(gaps), near, na))
    return out
def show(name, R):
    A = np.array([r[0] for r in R], float); print(name, len(R), "sides")
    for j, kn in enumerate(KN): print("   %-28s actions a minute, median %s | orders in 5 min %d" % (kn, np.median(A[:, j], 0).astype(int).tolist(), np.median([r[1][j] for r in R])))
    n = sum(r[4] for r in R); N = np.sum([r[5] for r in R], 0); a = np.sum([r[6] for r in R], 0)
    print("   army orders replaced by a new one within 1 s %.0f%%, 3 s %.0f%% | army actions a minute: no enemy near %.0f, enemy near %.0f (time near %.0f%%)" % (100 * sum(r[2] for r in R) / max(n, 1), 100 * sum(r[3] for r in R) / max(n, 1), 12 * a[0] / max(N[0], 1), 12 * a[1] / max(N[1], 1), 100 * N[1] / max(N.sum(), 1)))
if __name__ == "__main__":
    ns = [str(ex.VIEWS / l.strip()) for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()][::7]
    with ProcessPoolExecutor(5) as p: show("players", [r for x in p.map(one, ns) for r in x])
    show("ours", [r for d in sys.argv[1:] for r in one(glob.glob(d + "/view-full/*.npz")[0])])
