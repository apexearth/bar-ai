"""First 5 min: constructors: how many, what they are told, how long without orders; players against ours."""
import sys, glob
import numpy as np
from pathlib import Path
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import examples as ex
I = ex.STAT_NAMES.index
def one(p):
    g = ex.Game(Path(p)); n = g.meta["names"]; nm = lambda d: n[int(d)] if isinstance(n, list) else n.get(str(int(d)), "?")
    con = (np.array(g.is_builder) > 0) & (g.raw[:, I("speed")] > 0) & (g.raw[:, I("commander")] <= 0) & (g.raw[:, I("factory")] <= 0); out = []
    for t in g.players():
        u = g.units[(g.units[:, 3] == t) & (g.ufr < 9000)]; u = u[con[u[:, 2].astype(int)] & (u[:, 9] >= .999)]; first = {int(i): u[u[:, 1] == i][0, 0] for i in set(u[:, 1])}
        alive = [len(set(u[(u[:, 0] >= m * 1800 - 30) & (u[:, 0] < m * 1800), 1])) for m in (2, 3, 4, 5)]
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < 9000) & con[g.orders[:, 3].astype(int)]]
        C = Counter((nm(-r[4])[3:] if r[4] < 0 else {10: "move", 25: "guard", 90: "reclaim", 40: "repair", 0: "stop", 16: "fight", 2: "remove"}.get(int(r[4]), "c%d" % r[4])) for r in o)
        # first order after it is finished; share of checks with an empty queue; distance of the first build from the lab
        wait = [min([r[0] - f for r in o if r[2] == i and r[0] >= f - 60] or [9000 - f]) / 30 for i, f in first.items()]
        idle = []
        for i, f in first.items():
            for k in range(int(f) + 90, 9000, 150):
                if not len(u[(u[:, 1] == i) & (u[:, 0] >= k - 30) & (u[:, 0] < k)]): continue
                q = g.queue_at(i, k); idle.append(q is None or g.queues[q][2] == 0)
        out.append((alive, C, wait, idle, len(first)))
    return out
def show(name, R):
    C = sum((r[1] for r in R), Counter()); N = sum(r[4] for r in R); W = [w for r in R for w in r[2]]; D = [i for r in R for i in r[3]]
    print(name, len(R), "sides | alive at 2,3,4,5 min, mean", np.mean([r[0] for r in R], 0).round(1).tolist(), "| orders per constructor %.1f | first order after, s p50/90 %s | nothing queued %.0f%% of the time" % (sum(C.values()) / max(N, 1), np.percentile(W, [50, 90]).round(1).tolist() if W else "-", 100 * np.mean(D) if D else -1)); print("    orders per side", {k: round(v / len(R), 1) for k, v in C.most_common(12)})
if __name__ == "__main__":
    ns = [str(ex.VIEWS / l.strip()) for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()][::9]
    with ProcessPoolExecutor(5) as p: show("players", [r for x in p.map(one, ns) for r in x])
    for d in sys.argv[1:]: show("ours " + d[-15:], one(glob.glob(d + "/view-full/*.npz")[0]))
