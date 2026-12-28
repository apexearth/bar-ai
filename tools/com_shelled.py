"""A commander hit by a gun that outranges him (ground gun, a mover or a building): is the gun known to his side, and what does he do in the next 10 and 20 s? Ours against players' 1v1s.
    python tools/com_shelled.py "<glob of our views>" ... [--seconds 40]
An episode starts with the first such hit after 20 s without one. Away: further from the gun by 60 or more; at it: nearer by 60."""
import glob, sys, time
from collections import Counter
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402
a = sys.argv[1:]; G = [x for x in a if "*" in x or x.endswith(".npz")]; S = int(a[a.index("--seconds") + 1]) if "--seconds" in a else 40; c = ex.STAT_NAMES.index


def side(g, t, H, name):
    R = g.raw; al = g.ally_of(t); e, ef = g.eview[al], g.eframes[al]; own = g.units[g.units[:, 3] == t] if hasattr(g, "units") else None
    U = own[R[own[:, 2].astype(int), c("commander")] > 0]
    dead = {int(d[1]): int(d[0]) for d in g.dead}; everyone = g.units
    for u in np.unique(U[:, 1]):
        p = U[U[:, 1] == u]; h = g.hits[g.hits[:, 2] == u]; o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 2] == u), 0]; reach = R[int(p[0, 2]), c("range")]; last = -1e9; full = R[int(p[0, 2]), c("health")]
        for r in h:
            f, by = int(r[0]), int(r[1]); q = everyone[everyone[:, 1] == by]
            if not len(q) or int(q[0, 3]) == t: continue
            d = int(q[0, 2]); q = q[np.abs(q[:, 0] - f).argmin()]
            if R[d, c("ground_dps")] <= 0 or R[d, c("range")] <= reach * 1.3 or R[d, c("fly")] > 0: continue
            new, last = f - last > 600, f
            if not new: continue
            at = lambda k: p[min(np.searchsorted(p[:, 0], k), len(p) - 1)]      # noqa: E731
            z = at(f); d0 = np.hypot(z[4] - q[4], z[5] - q[5])
            if d0 < reach: continue                                             # he could answer it
            s = e[(ef > f - 300) & (ef <= f) & (e[:, 1] == by)]; H["n"] += 1; H["gun not known"] += not len(s); H["a mover's"] += R[d, c("speed")] > 0
            died = dead.get(int(u), 1 << 30) - f; i = np.searchsorted(o, f); H["order in 5 s"] += i < len(o) and o[i] - f <= 150
            for k in (300, 600):
                if died <= k: H["dead in %d s" % (k // 30)] += 1; continue
                y = at(f + k); m = np.hypot(y[4] - q[4], y[5] - q[5]) - d0; H["%d s: away" % (k // 30)] += m >= 60; H["%d s: at it" % (k // 30)] += m <= -60; H["%d s: neither" % (k // 30)] += abs(m) < 60
            H["dead in 60 s"] += died <= 1800; H["lost in 20 s"] += h[(h[:, 0] >= f) & (h[:, 0] < f + 600), 3].sum() / full
            if name: print("   %s seat %d, minute %.1f: gun %s at %.0f (reach %.0f), %s, health %.0f%%, %s" % (name, t, f / 1800, g.meta.get("names", {}).get(str(d)), d0, R[d, c("range")], "known" if len(s) else "NOT KNOWN", 100 * z[8], "died %.0f s later" % (died / 30) if died < 3600 else "lived 2 min"))


def show(n, k, H):
    N = max(H["n"], 1); print("%s: %d sides, %d times" % (n, k, H["n"])); print("   " + ", ".join("%s %.0f%%" % (q, 100 * H[q] / N) for q in ("a mover's", "gun not known", "order in 5 s", "10 s: away", "10 s: at it", "10 s: neither", "20 s: away", "20 s: at it", "20 s: neither", "dead in 20 s", "dead in 60 s", "lost in 20 s")))


if __name__ == "__main__":
    H, k = Counter(), 0
    for p in sorted(q for x in G for q in glob.glob(x)):
        g = ex.Game(p)
        for t in g.players():
            if t not in barb(p): side(g, t, H, Path(p).parts[-3]); k += 1
    show("ours", k, H); H, k, t0 = Counter(), 0, time.time(); L = sorted({x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt", encoding="utf-8") if "Isidis" in x or "Comet" in x})
    for x in np.random.default_rng(5).permutation(L):
        if time.time() - t0 > S: break
        g = ex.Game(ex.VIEWS / x); T = [t for t in g.players() if not g.teams[t].get("ai")]
        if len(T) == 2 and len(g.hits):
            for t in T: side(g, t, H, ""); k += 1
    show("players", k, H)
