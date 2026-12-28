"""The first lab, from done to minute 5 and 5 to 10: when it was done, share of the time with a unit being made in it, units a minute, their metal and build time, metal and energy empty, builders helping (within build range, guarding or repairing), bank."""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
def one(a):
    p, seat = a; g = ex.Game(p if ":" in p else ex.VIEWS / p); T = g.players(); out = []; c = ex.STAT_NAMES.index
    if len(T) != 2 and seat is None: return out
    end = g.econ[-1, 0]; k = np.array([g.sort_of(d) for d in range(len(g.raw))]); R = g.raw
    for t in ([seat] if seat is not None else T):
        u = g.units[(g.units[:, 3] == t)]; L = u[(k[u[:, 2].astype(int)] == 0) & (u[:, 9] >= 1)]
        if not len(L): continue
        f0 = L[:, 0].min(); lab = L[L[:, 0] == f0][0]; done = u[(u[:, 9] >= 1)]; _, i = np.unique(done[:, 1], return_index=True); b = done[i]; e = g.econ[g.econ[:, 1] == t]
        for w, (lo, hi) in enumerate(((f0, 9000), (9000, 18000))):
            if end < hi or hi - lo < 1800: continue
            busy, hlp = [], []
            for f in range(int(lo) + 60, int(hi), 150):
                s = g.snapshot(f); s = s[s[:, 3] == t]; d = s[:, 2].astype(int); near = np.hypot(s[:, 4] - lab[4], s[:, 5] - lab[5])
                busy.append(((s[:, 9] < 1) & (R[d, c("speed")] > 0) & (near < 110)).any())
                hlp.append(((s[:, 9] >= 1) & (R[d, c("buildpower")] > 0) & (k[d] != 0) & (R[d, c("speed")] > 0) & (near < 400) & np.isin(s[:, 11], (25, 40))).sum())
            x = e[(e[:, 0] > lo) & (e[:, 0] <= hi)]; m = b[(b[:, 0] > lo) & (b[:, 0] <= hi) & np.isin(k[b[:, 2].astype(int)], (3, 5))]; d = m[:, 2].astype(int)
            out.append((w, f0 / 30, np.mean(busy), len(m) / (hi - lo) * 1800, R[d, 0].mean() if len(d) else np.nan, R[d, c("buildtime")].mean() if len(d) else np.nan, np.mean(hlp), (x[:, 2] < .05 * x[:, 3]).mean(), (x[:, 7] < .05 * x[:, 8]).mean(), x[:, 5].mean(), x[:, 10].mean()))
    return out
if __name__ == "__main__":
    P = [(x.strip(), None) for n, k in (("isih.txt", 24), ("comet12.txt", 12)) for x in [q for q in open(S + n) if q.strip()][:k]]
    def games(files): return [(x, json.loads(l)["seat"]) for r in files for l in open(r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
    M = "G:/bar-ai-archive/models/%s/vs-barb.jsonl"
    B = games([M % r for r in ("isidis25", "isidis26", "isidis27", "isidis29", "isidis30")]); N = games([M % r for r in ("isidis31", "isidis34")] + ["G:/bar-ai-archive/tools-scratch/hello/vs-barb.jsonl"])
    with ProcessPoolExecutor(3) as pool:
        for n, L in (("players", P), ("ours to 30", B), ("ours 31 on", N)):
            a = np.array([r for o in pool.map(one, L) for r in o], float)
            for w in (0, 1):
                q = a[a[:, 0] == w]; x = np.nanmean(q, 0); print("%-8s %-12s (%2d): first lab done %3.0f s | busy %.0f%% | units %.1f a minute, metal %.0f, build time %.0f each | helpers %.2f | metal empty %.0f%% energy empty %.0f%% | income %.1f / %.0f" % (n, ("lab to min 5", "min 5-10")[w], len(q), x[1], 100 * x[2], x[3], x[4], x[5], x[6], 100 * x[7], 100 * x[8], x[9], x[10]), flush=True)
