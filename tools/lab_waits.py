"""Every wait on a lab/other: from the order rows; and how long a lab's queue has a wait at its head."""
import sys, numpy as np
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex
I = ex.STAT_NAMES.index
def one(v):
    g = ex.Game(v); raw = g.raw; fac = raw[:, I("factory")] > 0; bld = (raw[:, I("buildpower")] > 0) & ~fac; o = g.orders; res = []; w = o[o[:, 4] == 5]
    z = np.load(v); gen = ex.generated(z); zo = z["orders"]; gw = int((gen & (zo[:, 4] == 5)).sum())
    kinds = Counter(("lab" if fac[int(r[3])] else "builder" if bld[int(r[3])] else "army", int(r[5]) & 31) for r in w)
    spans = []; end = int(g.ufr.max())
    labs = np.unique(g.units[fac[g.units[:, 2].astype(int)], 1])
    for u in labs:
        st = None; q = [i for i in g.qidx.get(int(u), [])]
        for i in q:
            n, s = int(g.queues[i, 2]), int(g.queues[i, 3]); wt = n > 0 and int(g.qitems[s, 0]) == 5; f = int(g.queues[i, 0])
            if wt and st is None: st = f
            if not wt and st is not None: spans.append((st, f, 0)); st = None
        if st is not None:
            dd = g.dead[g.dead[:, 1] == u]; e = int(dd[-1, 0]) if len(dd) and dd[-1, 0] > st else end; spans.append((st, e, 1))
    lw = [(int(r[0]) // 30, int(r[1]), int(r[2]), int(r[5]) & 31) for r in w if fac[int(r[3])]]
    return kinds, spans, len(labs), len(g.players()), gw, lw
if __name__ == "__main__":
    K, SPN, nl, ns, gw, LW = Counter(), [], 0, 0, 0, []
    with ProcessPoolExecutor(4) as p:
        for k, s, a, b, c, lw in p.map(one, sys.argv[2:]): K += k; SPN += s; nl += a; ns += b; gw += c; LW.append(lw)
    d = np.array([(b - a) / 30 for a, b, _ in SPN]) if SPN else np.zeros(0); op = np.array([x[2] for x in SPN], bool)
    print(sys.argv[1], ns, "sides", nl, "labs | wait orders kept", dict(K), "generated", gw, "| lab waits at the head:", len(d), "never lifted", op.sum(), "seconds: median %.0f, 80%% %.0f, max %.0f; over 60 s %d" % (np.median(d), np.quantile(d, .8), d.max(), (d > 60).sum()) if len(d) else "")
    if sys.argv[1] == "ours": print(LW, [(a // 30, b // 30, o) for a, b, o in SPN])
