"""How far the commander walks and builds in the first 5 minutes.  python tools/com_walks.py p | o <view.npz> ..."""
import sys, glob, numpy as np
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex
I = ex.STAT_NAMES.index
def go(name, V):
    dist = {k: [] for k in ("extractor", "energy", "turret", "other")}; own = []; walk = []; n = sides = 0; again = 0
    for v in V:
        g = ex.Game(v); raw = g.raw; com = raw[:, I("commander")] > 0; sp = raw[:, I("speed")]
        en = raw[:, I("energy_make")] + raw[:, I("wind")] + raw[:, I("tidal")] - np.minimum(raw[:, I("energy_upkeep")], 0) > 0
        for t in g.players():
            sides += 1; U = g.units[(g.units[:, 3] == t) & (g.units[:, 0] < 9000)]; c = U[com[U[:, 2].astype(int)]]; c = c[c[:, 1] == c[0, 1]]; walk.append(np.hypot(np.diff(c[:, 4]), np.diff(c[:, 5])).sum()); s0 = c[0, 4:6]
            o = g.orders[(g.orders[:, 2] == c[0, 1]) & (g.orders[:, 4] < 0) & (g.orders[:, 0] < 9000) & (g.orders[:, 16] >= 3)]; px = None
            for r in o:
                d = int(-r[4]); k = "extractor" if raw[d, I("metal_extract")] > 0 else "energy" if en[d] else "turret" if raw[d, I("ground_dps")] > 0 and sp[d] <= 0 else "other"
                prev = px if (int(r[5]) & 1 and px is not None) else (r[6], r[7]); dist[k].append(np.hypot(r[8] - prev[0], r[10] - prev[1])); own.append(np.hypot(r[8] - s0[0], r[10] - s0[1])); px = (r[8], r[10])
    print("== %s, %d sides, first 5 min: commander walks median %.0f (all: %s)" % (name, sides, np.median(walk), " ".join("%.0f" % w for w in sorted(walk)[:14])))
    for k, x in dist.items():
        if x: print("   %-9s %.1f orders a side, step from the one before / from where it stands: median %.0f, 90%% %.0f, over 600: %.0f%%" % (k, len(x) / sides, np.median(x), np.percentile(x, 90), 100 * np.mean(np.array(x) > 600)))
    print("   builds farther than 1200 from its start: %.0f%%" % (100 * np.mean(np.array(own) > 1200)))
if sys.argv[1] == "p":
    import opening_net as on; on.ONLY = {l.strip() for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}; go("players", [str(p) for p in on.views("game", True)[:20]])
else: go("ours", sys.argv[2:])
