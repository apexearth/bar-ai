"""Why a lab goes unhelped: are the builders away from it, or near it and doing something else? Commander and constructors, from the first lab
to minute 5 and minutes 5 to 10, 1v1s: share of the time near a finished lab (within 600), helping when near (current order repair or guard), what
else they do when near, how many constructors. Players against ours vs BARb (versions to 30, and from 31).
    python tools/lab_near.py"""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
NEAR = 600
def one(a):
    p, seat = a; g = ex.Game(p if ":" in p else ex.VIEWS / p); T = g.players(); out = []; c = ex.STAT_NAMES.index; R = g.raw
    if len(T) != 2 and seat is None: return out
    end = g.econ[-1, 0]; k = np.array([g.sort_of(d) for d in range(len(R))])
    for t in ([seat] if seat is not None else T):
        u = g.units[g.units[:, 3] == t]; L = u[(k[u[:, 2].astype(int)] == 0) & (u[:, 9] >= 1)]
        if not len(L): continue
        f0 = int(L[:, 0].min())
        for w, (lo, hi) in enumerate(((f0, 9000), (9000, 18000))):
            if end < hi or hi - lo < 1800: continue
            acc = {0: [], 1: []}; looks = 0
            for f in range(lo + 60, hi, 150):
                s = g.snapshot(f); s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]; d = s[:, 2].astype(int); lab = s[k[d] == 0]; looks += 1
                if not len(lab): continue
                for who, m in ((0, R[d, c("commander")] > 0), (1, (k[d] == 3) & (R[d, c("commander")] <= 0) & (R[d, c("speed")] > 0))):
                    for r in s[m]:
                        q = int(r[11]); near = np.hypot(lab[:, 4] - r[4], lab[:, 5] - r[5]).min() < NEAR
                        acc[who].append((near, q in (25, 40), q < -1, q == -1 or q == 0, q in (10, 16)))
            for who in (0, 1):
                x = np.array(acc[who], float).reshape(-1, 5)
                if len(x): n = x[x[:, 0] > 0]; out.append((w, who, len(x) / looks, x[:, 0].mean(), *(n[:, 1:].mean(0) if len(n) else [np.nan] * 4), (x[:, 0] * x[:, 1]).sum() / looks))
    return out
def games(files): return [(x, json.loads(l)["seat"]) for r in files for l in open(r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
if __name__ == "__main__":
    M = "G:/bar-ai-archive/models/%s/vs-barb.jsonl"
    P = [(x.strip(), None) for n, k in (("isih.txt", 24), ("comet12.txt", 12)) for x in [q for q in open(S + n) if q.strip()][:k]]
    B = games([M % r for r in ("isidis25", "isidis26", "isidis27", "isidis29", "isidis30")]); N = games([M % r for r in ("isidis31", "isidis34")] + ["G:/bar-ai-archive/tools-scratch/hello/vs-barb.jsonl"])
    with ProcessPoolExecutor(3) as pool:
        for n, L in (("players", P), ("ours to 30", B), ("ours 31 on", N)):
            a = np.array([r for o in pool.map(one, L) for r in o], float)
            for w in (0, 1):
                for who in (0, 1):
                    q = a[(a[:, 0] == w) & (a[:, 1] == who)]; x = np.nanmean(q, 0)
                    print("%-10s %-8s %-12s (%2d) alive %.1f | near a lab %3.0f%% | when near: helps %3.0f%%, builds %3.0f%%, nothing %3.0f%%, walks %3.0f%% | helpers at labs %.2f" % (n, ("to 5", "5-10")[w], ("commander", "constructors")[who], len(q), x[2], *(100 * x[3:8]), x[8]), flush=True)
