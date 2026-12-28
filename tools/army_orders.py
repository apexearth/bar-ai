"""Army handling at equal army size: a minute at a time from minute 4 to 20. Orders to armed units, units per order, share of the army ordered that minute, share within 800 of its densest point. Players, ours vs BARb."""
import sys, glob, json; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"; sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import numpy as np, examples as ex
from concurrent.futures import ProcessPoolExecutor
def one(a):
    p, seat = a; g = ex.Game(p if ":" in p else ex.VIEWS / p); T = g.players(); out = []
    if len(T) != 2: return out
    army = np.array([g.sort_of(d) == 5 for d in range(len(g.raw))]); end = g.econ[-1, 0]
    for t in ([seat] if seat is not None else T):
        D = [x for x in g.decisions(t, min(int(end), 36000)) if x[1] is not None and army[int(x[1][0][3])]]
        f = np.array([x[0] for x in D])
        for m in range(4, 20):
            if end < (m + 1) * 1800: break
            s = g.snapshot(m * 1800 + 900); s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]; s = s[army[s[:, 2].astype(int)]]; n = len(s)
            if n < 3: continue
            now = [D[i][1] for i in np.nonzero((f > m * 1800) & (f <= (m + 1) * 1800))[0]]; mv = [o for o in now if int(o[0][4]) in (10, 16)]
            xy = s[:, 4:6].astype(float); near = (np.hypot(*(xy[:, None] - xy[None]).transpose(2, 0, 1)) < 800).sum(1).max() / n
            ids = {int(u) for o in now for u in o[:, 2]}
            out.append((n, m, len(now), len(mv), np.mean([len(set(o[:, 2])) for o in now]) if now else np.nan, len(ids & {int(u) for u in s[:, 1]}) / n, near))
    return out
if __name__ == "__main__":
    P = [(x.strip(), None) for n, k in (("isih.txt", 24), ("comet12.txt", 12)) for x in [q for q in open(S + n) if q.strip()][:k]]
    B = [(x, json.loads(l)["seat"]) for r in ("isidis25", "isidis26", "isidis27", "isidis29") for l in open("G:/bar-ai-archive/models/%s/vs-barb.jsonl" % r) for x in glob.glob("G:/bar-ai-archive/native-smoke/%s/view-full/*.npz" % json.loads(l)["game"])]
    with ProcessPoolExecutor(2) as pool:
        for n, L in (("players", P), ("ours", B)):
            a = np.array([r for o in pool.map(one, L) for r in o], float)
            for lo, hi in ((3, 10), (10, 20), (20, 40), (40, 80), (80, 999)):
                q = a[(a[:, 0] >= lo) & (a[:, 0] < hi)]
                if len(q): x = np.nanmean(q, 0); print("%-8s army %2d-%3d: %4d minutes (mean minute %4.1f), orders %5.1f, moves %5.1f a minute, units an order %4.1f, army ordered %.0f%%, together %.0f%%" % (n, lo, hi, len(q), x[1], x[2], x[3], x[4], 100 * x[5], 100 * x[6]), flush=True)
