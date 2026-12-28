"""Constructors per side up to minutes 5, 10, 15: finished, lost, how far from the start they died; labs' output by metal; units ordered."""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
def one(a):
    p, seat = a; g = ex.Game(p if ":" in p else ex.VIEWS / p); T = g.players(); out = []
    if len(T) != 2: return out
    end = g.econ[-1, 0]; k = np.array([g.sort_of(d) for d in range(len(g.raw))]); m = g.raw[:, ex.STAT_NAMES.index("metal")]
    for t in ([seat] if seat is not None else T):
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 9] >= 1)]; _, i = np.unique(u[:, 1], return_index=True); b = u[i]; d = np.array(g.dead); d = d[d[:, 3] == t] if len(d) else np.zeros((0, 7)); kb, kd = k[b[:, 2].astype(int)], k[d[:, 2].astype(int)] if len(d) else np.zeros(0)
        dc = {int(x) for x in d[:, 1]}; sx, sz = g.start.get(t, (0, 0)); far = np.hypot(d[:, 4] - sx, d[:, 5] - sz) if len(d) else np.zeros(0)
        for w in (5, 10, 15):
            if end < w * 1800: break
            f = w * 1800; n, l = b[:, 0] <= f, d[:, 0] <= f; mob = n & np.isin(kb, (3, 5)); mm = m[b[mob, 2].astype(int)].sum(); done = np.isin(d[:, 1], b[:, 1])
            out.append((w, (n & (kb == 3)).sum(), (l & done & (kd == 3)).sum(), (n & (kb == 5)).sum(), (l & done & (kd == 5)).sum(), (n & (kb == 4)).sum(), (l & done & (kd == 4)).sum(), (n & (kb == 0)).sum(), far[l & done & (kd == 3)].mean() if (l & done & (kd == 3)).any() else np.nan))
    return out
if __name__ == "__main__":
    P = [(x.strip(), None) for n, k in (("isih.txt", 30), ("comet12.txt", 12)) for x in [q for q in open(S + n) if q.strip()][:k]]
    B = [(x, json.loads(l)["seat"]) for r in ("isidis25", "isidis26", "isidis27", "isidis29", "isidis30") for l in open("G:/bar-ai-archive/models/%s/vs-barb.jsonl" % r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
    with ProcessPoolExecutor(3) as pool:
        for n, L in (("players", P), ("ours", B)):
            a = np.array([r for o in pool.map(one, L) for r in o], float)
            for w in (5, 10, 15):
                q = a[a[:, 0] == w]; x = np.nanmean(q, 0); print("%-8s by minute %2d (%2d sides): constructors made %4.1f lost %4.1f (%.0f from the start) | army made %5.1f lost %5.1f | nanos made %4.1f lost %.1f | labs %.1f" % (n, w, len(q), x[1], x[2], x[8], x[3], x[4], x[5], x[6], x[7]), flush=True)
