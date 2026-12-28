"""Up to minute 5: guard (25) and repair (40) orders aimed at the own lab or what is in it, per side, by commander or constructor: in the lessons, and in the raw recording before anything is left out. And who the helpers near the lab are."""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
def one(a):
    p, seat = a; p = p if ":" in p else str(ex.VIEWS / p); g = ex.Game(p); T = g.players(); out = []; c = ex.STAT_NAMES.index
    if len(T) != 2: return out
    raw = np.load(p)["orders"]; k = np.array([g.sort_of(d) for d in range(len(g.raw))]); com = g.raw[:, c("commander")] > 0
    for t in ([seat] if seat is not None else T):
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 0] <= 9300)]; kind = {int(x[1]): int(x[2]) for x in u}; labs = {i for i, d in kind.items() if k[d] == 0}; row = []
        for O in (g.orders, raw):
            o = O[(O[:, 1] == t) & (O[:, 0] <= 9000)]; o = o[np.isin(o[:, 4], (25, 40)) & (o[:, 16] == 1)]
            hit = np.array([int(x) in labs for x in o[:, 8]], bool) if len(o) else np.zeros(0, bool); o = o[hit]; d = o[:, 3].astype(int)
            row += [(com[d]).sum(), (~com[d] & (k[d] == 3)).sum()]
        cmds = u[(u[:, 9] >= 1) & np.isin(u[:, 11], (25, 40))]; d = cmds[:, 2].astype(int); n = max(len(np.unique(u[:, 0])), 1)
        out.append(row + [100 * (com[d] & (cmds[:, 11] == 25)).sum() / n, 100 * (com[d] & (cmds[:, 11] == 40)).sum() / n, 100 * ((k[d] == 3) & ~com[d] & (cmds[:, 11] == 25)).sum() / n, 100 * ((k[d] == 3) & ~com[d] & (cmds[:, 11] == 40)).sum() / n])
    return out
if __name__ == "__main__":
    P = [(x.strip(), None) for n, k in (("isih.txt", 30), ("comet12.txt", 12)) for x in [q for q in open(S + n) if q.strip()][:k]]
    B = [(x, json.loads(l)["seat"]) for r in ("isidis25", "isidis26", "isidis27", "isidis29", "isidis30") for l in open("G:/bar-ai-archive/models/%s/vs-barb.jsonl" % r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
    with ProcessPoolExecutor(3) as pool:
        for n, L in (("players", P), ("ours", B)):
            a = np.array([r for o in pool.map(one, L) for r in o], float); x = a.mean(0)
            print("%-8s (%d sides) help-the-lab orders by minute 5: lessons commander %.2f constructors %.2f | raw commander %.2f constructors %.2f | time commander guards %.0f%% repairs %.0f%%, a constructor guards %.0f%% repairs %.0f%%" % (n, len(a), *x), flush=True)
