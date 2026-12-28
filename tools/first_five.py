"""python tools/first_five.py <test game folder> ...   First five minutes, ours against players on Isidis: each count at 1..5 min as a share of the players' median, and how many of our sides are
inside the players' middle 80%."""
import sys, glob
import numpy as np
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import examples as ex, self_check
K = ["build orders", "factories", "extractors", "buildings", "mobile units"]
def one(p):
    # orders of builders and labs only: most orders are quick army moves replaced within seconds (12-22), a matter of fighting
    g = ex.Game(Path(p)); n = lambda t, m: int(((g.orders[:, 1] == t) & (g.orders[:, 4] < 0) & (g.orders[:, 0] < m * 1800)).sum())
    return [[[n(t, m) if k == K[0] else self_check.counts(g, t, m)[k] for k in K] for m in (1, 2, 3, 4, 5)] for t in g.players()]
if __name__ == "__main__":
    ns = [str(ex.VIEWS / l.strip()) for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()][::6]
    with ProcessPoolExecutor(5) as p: P = np.array([s for r in p.map(one, ns) for s in r], float)
    lo, md, hi = np.percentile(P, [10, 50, 90], axis=0); print("players", len(P), "sides")
    O = np.array([s for d in sys.argv[1:] for s in one(glob.glob(d + "/view-full/*.npz")[0])], float); ok = (O >= lo) & (O <= hi)
    for i, k in enumerate(K): print("%-13s" % k, " ".join("min %d: ours %s | players %d-%d-%d;" % (m + 1, "/".join("%d" % v for v in O[:, m, i]), lo[m, i], md[m, i], hi[m, i]) for m in range(5)))
    print("inside the players' middle 80%%: %.0f%% of %d readings (a player: %.0f%%)" % (100 * ok.mean(), ok.size, 100 * ((P >= lo) & (P <= hi)).mean()), "| by side", (100 * ok.mean((1, 2))).round().tolist(), "| by kind", dict(zip(K, (100 * ok.mean((0, 1))).round().tolist())))
