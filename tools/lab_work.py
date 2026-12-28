"""What each lab does: share of its time with something under construction in it, how fast that grows vs the lab's own speed, waits, repeat, queue mix, gap to next unit."""
import sys, numpy as np
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex
I = ex.STAT_NAMES.index; SP = ((0, 3), (3, 6), (6, 10))
def one(v):
    g = ex.Game(v); raw = g.raw; U = g.units; fac = raw[:, I("factory")] > 0; sp = raw[:, I("speed")] > 0; bp = raw[:, I("buildpower")]; bt = raw[:, ex.STAT_NAMES.index("buildtime")] if "buildtime" in ex.STAT_NAMES else None
    con = (bp > 0) & sp; out = []
    for t in g.players():
        end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9)); T = U[(U[:, 3] == t) & (U[:, 0] <= end)]; d = T[:, 2].astype(int); L = T[fac[d]]; Y = T[sp[d] & (T[:, 9] < 1)]
        by = {}
        for r in Y: by.setdefault(int(r[0]), []).append(r)
        for a, b in SP:
            if end < b * 1800 - 900: continue
            l = L[(L[:, 0] >= a * 1800) & (L[:, 0] < b * 1800) & (L[:, 9] >= 1)]
            if not len(l): continue
            n = busy = q0 = 0; rate = []; prev = {}; kinds = [0, 0]; reps = 0; ql = []
            for r in l:
                n += 1; f = int(r[0]); near = [y for y in by.get(f, []) if np.hypot(y[4] - r[4], y[5] - r[5]) < 100]
                if near:
                    y = near[0]; busy += 1; k = (int(r[1]), int(y[1])); kinds[int(con[int(y[2])])] += 1
                    if k in prev and f - prev[k][0] <= 330: rate.append((y[9] - prev[k][1]) * (bt[int(y[2])] if bt is not None else 1) * 30 / (f - prev[k][0]) / bp[int(r[2])])
                    prev[k] = (f, y[9])
                qi = g.queue_at(int(r[1]), f)
                m = g.queues[qi, 2] if qi is not None else 0; q0 += m == 0; ql.append(m)
            o = g.orders[(g.orders[:, 1] == t) & np.isin(g.orders[:, 2], np.unique(l[:, 1])) & (g.orders[:, 0] >= a * 1800) & (g.orders[:, 0] < b * 1800)]
            out.append((a, n / 60 / (b - a) , busy / n, np.mean(rate) if rate else np.nan, np.mean(np.array(rate) < .05) if rate else np.nan, kinds[1] / max(busy, 1), q0 / n, np.median(ql), (o[:, 4] == 5).sum(), ((o[:, 4] == 115) & (o[:, 8] == 1)).sum(), ((o[:, 4] == 115) & (o[:, 8] == 0)).sum(), ((o[:, 4] < 0) & con[np.clip(-o[:, 4], 0, len(con) - 1).astype(int)]).sum(), (o[:, 4] == 2).sum(), ((o[:, 4] < 0) & ((o[:, 5].astype(int) & 16) > 0)).sum()))
    return out
if __name__ == "__main__":
    print([s for s in ex.STAT_NAMES if "time" in s or "build" in s])
    with ProcessPoolExecutor(4) as p: R = np.array([s for r in p.map(one, sys.argv[2:]) for s in r], float)
    for a, b in SP:
        r = R[R[:, 0] == a]; m = np.nanmean(r[:, 1:], 0)
        if len(r): print("%-7s %d-%d %2d sides | lab-minutes/min %.2f | building %2.0f%% of the time, speed %.2f x its own, stuck %2.0f%% | on constructors %2.0f%% | empty queue %2.0f%%, length %.0f | waits %.1f repeat on %.1f off %.1f con orders %.1f removes %.1f right-click %.1f" % (sys.argv[1], a, b, len(r), m[0], 100 * m[1], m[2], 100 * m[3], 100 * m[4], 100 * m[5], *m[6:]))
