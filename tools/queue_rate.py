"""Orders per minute to a builder by how much it has queued, and share of the time so.  qrate.py players | ours <views>"""
import sys, numpy as np
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex
I = ex.STAT_NAMES.index; E = (0, 1, 3, 6, 11, 21, 999)
def one(v):
    g = ex.Game(v); raw = g.raw; com = raw[:, I("commander")] > 0; mob = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0) & (raw[:, I("resurrect")] <= 0); T = np.zeros((2, 3, 6)); O = np.zeros((2, 3, 6)); W = np.zeros((2, 3, 6)); st = {}
    for t in g.players():
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 9] >= 1) & (g.units[:, 0] < 18000)]; u = u[mob[u[:, 2].astype(int)]]; o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < 18000)]; ns = 0
        def ql(uid, f):
            q = g.queue_at(int(uid), int(f)); return 0 if q is None else int(g.queues[q, 2])
        for uid in np.unique(u[:, 1]):
            x = u[u[:, 1] == uid]; c = 0 if com[int(x[0, 2])] else 1
            for r in x[::2]: f = r[0]; T[c, 0 if f < 5400 else 1 if f < 10800 else 2, np.searchsorted(E, ql(uid, f), "right") - 1] += 2 / 60
            last = -1
            for r in o[o[:, 2] == uid]:
                if r[0] == last or r[4] in (45, 50, 115, 145): continue
                last = r[0]; s = 0 if r[0] < 5400 else 1 if r[0] < 10800 else 2; k = np.searchsorted(E, ql(uid, r[0] - 1), "right") - 1; O[c, s, k] += 1
                if not (int(r[5]) & 9) and r[4] not in (1, 2): W[c, s, k] += ql(uid, r[0] - 1)
                ns += r[4] == 0
        st[t] = ns
    return len(g.players()), T, O, W, list(st.values())
if __name__ == "__main__":
    if sys.argv[1] == "players": n = [str(ex.VIEWS / l.strip()) for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()]; V = n[::len(n) // 20][:20]
    else: V = sys.argv[2:]
    with ProcessPoolExecutor(4) as p: R = list(p.map(one, V))
    S = sum(r[0] for r in R); T, O, W = (sum(r[i] for r in R) for i in (1, 2, 3)); print("==", sys.argv[1], S, "sides; stops to builders a side:", sorted(sum((r[4] for r in R), []))[-12:])
    for c, n in enumerate(("com", "con")):
        for s, m in enumerate(("0-3", "3-6", "6-10")): print("  %s %-4s | " % (n, m) + "  ".join("%s queued: %2.0f%% of time, %4.1f orders/min" % (q, 100 * T[c, s, k] / T[c, s].sum(), O[c, s, k] / max(T[c, s, k], .01)) for k, q in enumerate(("0", "1-2", "3-5", "6-10", "11-20", "21+"))) + " | thrown away %.1f a side" % (W[c, s].sum() / S))
