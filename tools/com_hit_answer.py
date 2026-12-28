"""A commander starts losing health fast (5% within 5 s, after 20 s without): does his side give him an order that replaces what he was doing (not one put at the end of his list), and how soon?
By what he was at: a build list, or nothing. Ours against players' 1v1s.   python tools/com_hit_answer.py ours "<glob>" ... | players <part 0-3> [seconds]"""
import glob, sys, time
from collections import Counter
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402
c = ex.STAT_NAMES.index


def side(g, t, H):
    R = g.raw; U = g.units[(g.units[:, 3] == t)]; U = U[R[U[:, 2].astype(int), c("commander")] > 0]; dead = {int(d[1]): int(d[0]) for d in g.dead}
    for u in np.unique(U[:, 1]):
        p = U[U[:, 1] == u]; full = R[int(p[0, 2]), c("health")]; h = g.hits[(g.hits[:, 2] == u) & (g.hits[:, 1] != u)]; o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 2] == u)]
        new = o[((o[:, 5].astype(int) & 9) == 0) & (o[:, 4] != 2), 0]; last = -1e9; cum = np.concatenate([[0], np.cumsum(h[:, 3])])
        for i, f in enumerate(h[:, 0]):
            j = np.searchsorted(h[:, 0], f - 150); hard = cum[i + 1] - cum[j] >= .05 * full
            if not hard: continue
            fresh, last = f - last > 600, f
            if not fresh: continue
            z = p[max(np.searchsorted(p[:, 0], f, side="right") - 1, 0)]; k = "building" if z[11] < 0 and z[11] != -1 else "idle" if z[11] == -1 else "other"; e = new[new >= f]; w = (e[0] - f) / 30 if len(e) else 1e9; died = (dead.get(int(u), 1 << 30) - f) / 30
            for q in ("all", k):
                H[q, "n"] += 1; H[q, "2 s"] += w <= 2; H[q, "5 s"] += w <= 5; H[q, "10 s"] += w <= 10; H[q, "died in 60 s"] += died <= 60; H[q, "died, never told"] += died <= 60 and w > died


def show(n, k, H):
    print("%s: %d sides" % (n, k))
    for q in ("all", "building", "other", "idle"):
        N = max(H[q, "n"], 1); print("   %-9s %4d times: a new order within 2 s %.0f%%, 5 s %.0f%%, 10 s %.0f%%; dead within a minute %.0f%%, of those never told anything %.0f%%" % (q, H[q, "n"], *[100 * H[q, x] / N for x in ("2 s", "5 s", "10 s", "died in 60 s")], 100 * H[q, "died, never told"] / max(H[q, "died in 60 s"], 1)))


if __name__ == "__main__":
    H, k = Counter(), 0
    if sys.argv[1] == "ours":
        for p in sorted(q for x in sys.argv[2:] for q in glob.glob(x)):
            g = ex.Game(p)
            for t in g.players():
                if t not in barb(p): side(g, t, H); k += 1
        show("ours", k, H)
    else:
        t0, S = time.time(), float(sys.argv[3]) if len(sys.argv) > 3 else 45; L = sorted({x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt", encoding="utf-8") if x.strip()})
        for x in [L[j] for j in np.random.default_rng(3).permutation(len(L))][int(sys.argv[2])::4]:
            if time.time() - t0 > S: break
            g = ex.Game(ex.VIEWS / x); T = [t for t in g.players() if not g.teams[t].get("ai")]
            if len(T) == 2 and len(g.hits):
                for t in T: side(g, t, H); k += 1
        show("players, part " + sys.argv[2], k, H)
