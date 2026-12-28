"""Orders and finished units by kind and stage, a side. made.py players | ours <views>"""
import sys, numpy as np
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex
I = ex.STAT_NAMES.index; SP = ((0, 3), (3, 6), (6, 10)); C = ("con", "nano", "lab", "extractor", "turret", "army", "energy", "other")
def one(v):
    g = ex.Game(v); raw = g.raw; fin = np.load(v)["fin"]; bp, sp, com, fac = raw[:, I("buildpower")] > 0, raw[:, I("speed")] > 0, raw[:, I("commander")] > 0, raw[:, I("factory")] > 0
    en = raw[:, I("energy_make")] + raw[:, I("wind")] + raw[:, I("tidal")] - np.minimum(raw[:, I("energy_upkeep")], 0) > 0; gd = raw[:, I("ground_dps")] > 0
    cl = np.select([bp & sp & ~com, bp & ~sp & ~fac, fac, raw[:, I("metal_extract")] > 0, gd & ~sp, gd & sp, en], range(7), 7); out = []
    for t in g.players():
        end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9)); o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] < 0)]; f = fin[fin[:, 3] == t]; dd = g.dead[g.dead[:, 3] == t]; r = []
        for a, b in SP:
            lo, hi = a * 1800, b * 1800
            if end < hi - 900: r.append(None); continue
            c = lambda x, col: np.bincount(cl[x[(x[:, 0] >= lo) & (x[:, 0] < hi)][:, col].astype(int)], minlength=8)
            q = o.copy(); q[:, 4] = -q[:, 4]; r.append([c(q, 4), c(f, 2), c(dd, 2)])
        out.append(r)
    return out
if __name__ == "__main__":
    if sys.argv[1] == "players": n = [str(ex.VIEWS / l.strip()) for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()]; V = n[::len(n) // 24][:24]
    else: V = sys.argv[2:]
    with ProcessPoolExecutor(4) as p: R = [s for r in p.map(one, V) for s in r]
    for i, (a, b) in enumerate(SP):
        A = np.array([s[i] for s in R if s[i] is not None], float)
        if len(A): print("%-7s %d-%-2d (%d sides) ordered/finished/lost: " % (sys.argv[1], a, b, len(A)), "  ".join("%s %.1f/%.1f/%.1f" % (c, *A[:, :, k].mean(0)) for k, c in enumerate(C)))
