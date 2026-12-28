"""At moments the metal bank is over 90% full, minutes 5 to 15: what holds the builders? Share of build power by what it is on, energy bank, labs working. Ours vs BARb, players."""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
def one(a):
    p, seat = a; g = ex.Game(p if ":" in p else ex.VIEWS / p); T = g.players(); out = []; c = ex.STAT_NAMES.index; end = g.econ[-1, 0]
    if len(T) != 2: return out
    for t in ([seat] if seat is not None else T):
        e = g.econ[g.econ[:, 1] == t]
        for f in range(9000, int(min(end, 27000)), 450):
            r = e[min(np.searchsorted(e[:, 0], f), len(e) - 1)]
            s = g.snapshot(f); s = s[(s[:, 3] == t)]; d = s[:, 2].astype(int); k = np.array([g.sort_of(int(x)) for x in d]); up = s[:, 9] >= 1; bp = g.raw[d, c("buildpower")]
            lab = up & (k == 0); mob = up & (bp > 0) & (g.raw[d, c("speed")] > 0); nano = up & (k == 4)
            sites = (~up) & (g.raw[d, c("speed")] <= 0); units = (~up) & (g.raw[d, c("speed")] > 0)
            out.append((r[2] > .9 * r[3], r[7] < .1 * r[8], lab.sum(), units.sum() / max(lab.sum(), 1), mob.sum(), (s[mob, 11] == -1).mean() if mob.any() else 0, nano.sum(), sites.sum(), bp[up].sum(), r[5], r[10]))
    return out
if __name__ == "__main__":
    P = [(x.strip(), None) for n, k in (("isih.txt", 20), ("comet12.txt", 8)) for x in [q for q in open(S + n) if q.strip()][:k]]
    B = [(x, json.loads(l)["seat"]) for r in ("isidis27", "isidis29", "isidis30") for l in open("G:/bar-ai-archive/models/%s/vs-barb.jsonl" % r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
    with ProcessPoolExecutor(2) as pool:
        for n, L in (("players", P), ("ours", B)):
            a = np.array([r for o in pool.map(one, L) for r in o], float)
            for full in (1, 0):
                q = a[a[:, 0] == full]; m = q.mean(0); print("%-8s bank %-8s %4.0f%% of moments (%d) | energy empty %.0f%% labs %.1f, being made per lab %.2f | builders %.1f, no order %.0f%% | nanos %.1f | buildings going up %.1f | build power %.0f | income metal %.1f energy %.0f" % (n, "FULL" if full else "not full", 100 * len(q) / len(a), len(q), 100 * m[1], m[2], m[3], m[4], 100 * m[5], m[6], m[7], m[8], m[9], m[10]), flush=True)
