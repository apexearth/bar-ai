"""Lab build orders, minutes 4 to 15: share that are constructors, and new builder power queued (constructors+nanos+labs) by all, when the bank is full or not and build power per metal income is low or not."""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
def one(a):
    p, seat = a; g = ex.Game(p if ":" in p else ex.VIEWS / p); T = g.players(); out = []; c = ex.STAT_NAMES.index
    if len(T) != 2: return out
    idx = {}
    for t in ([seat] if seat is not None else T):
        e = g.econ[g.econ[:, 1] == t]
        for f, o, npv in [d for d in g.decisions(t, 27000) if d[1] is not None and d[0] > 7200]:
            r = o[0]
            if r[4] >= 0: continue
            k = g.sort_of(int(-r[4]) if int(-r[4]) < len(g.raw) else 0); lab = g.raw[int(r[3]), c("factory")] > 0
            x = e[min(np.searchsorted(e[:, 0], f), len(e) - 1)]; q = f // 300
            if q not in idx:
                s = g.snapshot(int(f)); s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]; idx[q] = g.raw[s[:, 2].astype(int), c("buildpower")].sum()
            out.append((lab, k, x[2] > .9 * x[3], idx[q] / max(x[5], 5), x[2] < .1 * x[3]))
        idx = {}
    return out
if __name__ == "__main__":
    P = [(x.strip(), None) for n, k in (("isih.txt", 30), ("comet12.txt", 12)) for x in [q for q in open(S + n) if q.strip()][:k]]
    B = [(x, json.loads(l)["seat"]) for r in ("isidis25", "isidis26", "isidis27", "isidis29", "isidis30") for l in open("G:/bar-ai-archive/models/%s/vs-barb.jsonl" % r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
    with ProcessPoolExecutor(3) as pool:
        for n, L in (("players", P), ("ours", B)):
            a = np.array([r for o in pool.map(one, L) for r in o], float)
            for full in (0, 1):
                for low in (0, 1):
                    q = a[(a[:, 2] == full) & ((a[:, 3] < 35) == low)]; l, b = q[q[:, 0] == 1], q[q[:, 0] == 0]
                    if len(l) and len(b): print("%-8s bank %-8s build power for its income %-4s: lab orders %4d, constructors %.0f%% | builders' orders %4d, nanos %.0f%% labs %.0f%% extractors %.0f%% energy %.0f%% turrets %.0f%%" % (n, "FULL" if full else "not full", "low" if low else "ok", len(l), 100 * (l[:, 1] == 3).mean(), len(b), *[100 * (b[:, 1] == j).mean() for j in (4, 0, 1, 2, 6)]), flush=True)
