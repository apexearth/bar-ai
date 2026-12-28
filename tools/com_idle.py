"""The commander with nothing to do: share of each 3 minutes with no order in hand (-1) and not moving, per game of ours, and players' spread. Does a game that starts idle stay idle?
    python tools/com_idle.py "<glob of our views>" ... [--players 40]"""
import glob, sys, time
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402
a = sys.argv[1:]; NP = int(a[a.index("--players") + 1]) if "--players" in a else 40; G = [x for x in a if "*" in x or x.endswith(".npz")]; C = ex.STAT_NAMES.index("commander"); STEP, N = 5400, 7


def side(g, t):
    u = g.units[(g.units[:, 3] == t) & (g.raw[g.units[:, 2].astype(int), C] > 0)]
    if not len(u): return None
    k = u[u[:, 1] == u[0, 1]]; k = k[np.argsort(k[:, 0])]; end = min(g.gave_up.get(t, 1 << 30), k[-1, 0]); k = k[k[:, 0] <= end]
    still = np.r_[False, np.hypot(np.diff(k[:, 4]), np.diff(k[:, 5])) < 4]; idle = still & (k[:, 11] == -1) & (k[:, 9] >= 1); out = []
    for i in range(N):
        m = (k[:, 0] >= max(i * STEP, 300)) & (k[:, 0] < (i + 1) * STEP); out.append(idle[m].mean() if m.sum() > 60 else np.nan)
    o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 2] == k[0, 1]) & (g.orders[:, 0] <= end)]
    return out, len(o) / max(k[-1, 0] / 1800, 1), end / 1800


def show(n, r): print("%-34s " % n + " ".join("  -" if np.isnan(x) else "%3.0f" % (100 * x) for x in r[0]) + "   orders to him a minute %4.1f, to minute %4.1f" % r[1:])


if __name__ == "__main__":
    print("share of the time idle (%), minutes " + " ".join("%d-%d" % (3 * i, 3 * i + 3) for i in range(N)))
    A = []
    for p in sorted(q for x in G for q in glob.glob(x)):
        g = ex.Game(p)
        for t in g.players():
            if t not in barb(p):
                r = side(g, t)
                if r: A.append(r[0]); show(Path(p).parts[-3] + " side %d" % t, r)
    L = [x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt", encoding="utf-8")]; L = sorted({x for x in L if "Isidis" in x or "Comet" in x}); P = []; t0 = time.time()
    for n in np.random.default_rng(2).permutation(L)[:NP]:
        if time.time() - t0 > 60: break
        g = ex.Game(ex.VIEWS / n); T = [t for t in g.players() if not g.teams[t].get("ai")]
        if len(T) == 2: P += [r[0] for r in (side(g, t) for t in T) if r]
    for n, Q in (("ours", A), ("players", P)):
        Q = np.array(Q, float); print("%-8s %3d sides, middle: %s | one in ten above: %s" % (n, len(Q), " ".join("%3.0f" % (100 * np.nanmedian(Q[:, i])) for i in range(N)), " ".join("%3.0f" % (100 * np.nanpercentile(Q[:, i], 90)) for i in range(N))))
        x, y = Q[:, 0:2].mean(1), np.nanmean(Q[:, 2:4], 1); m = ~np.isnan(x + y); print("         idle in minutes 0-6 goes with idle in 6-12: %.2f (%d)" % (np.corrcoef(x[m], y[m])[0, 1], m.sum()))
