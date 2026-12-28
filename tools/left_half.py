"""Started, then left for another: a building begun by one builder, under 90% done, when that builder is ordered (not queued) to build something else. Per 100
buildings begun, by sort; how many of those went to the same kind within 600, and was the first ever finished. Ours against players (Isidis and Comet 1v1s).
    python tools/left_half.py "<glob of our views>" ... [--seconds 50]"""
import collections as c, glob, sys, time
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402
a = sys.argv[1:]; G = [x for x in a if "*" in x or x.endswith(".npz")]; S = int(a[a.index("--seconds") + 1]) if "--seconds" in a else 50
NAMES = {0: "lab", 1: "extractor/converter", 2: "energy", 4: "nano turret", 6: "turret"}; spd = ex.STAT_NAMES.index("speed")


def side(g, t, n):
    end = g.gave_up.get(t, 1 << 30); u = g.units[(g.units[:, 3] == t) & (g.units[:, 0] <= end)]; b = u[(g.raw[u[:, 2].astype(int), spd] <= 0)]
    b = b[np.lexsort((b[:, 0], b[:, 1]))]; cut = np.r_[0, np.nonzero(np.diff(b[:, 1]))[0] + 1, len(b)]; half = c.defaultdict(list)
    for i, j in zip(cut[:-1], cut[1:]):
        if j <= i or b[i, 9] >= 1: continue
        k = g.sort_of(int(b[i, 2]))
        if k in NAMES: n[k, "begun"] += 1; half[int(b[i, 2])].append((b[i:j, 0], b[i:j, 9], b[i, 4], b[i, 5], b[j - 1, 9] >= 1, k))
    o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] <= end)]; m = o[(o[:, 4] < 0) & ((o[:, 5].astype(int) & 9) == 0) & (o[:, 16] >= 3)]; done = set()
    cmd = {}
    for r in m:
        f, w = r[0], int(r[2]); q = u[(u[:, 0] < f) & (u[:, 0] >= f - 31) & (u[:, 1] == w)]
        if not len(q) or q[-1, 11] >= 0: continue
        d = int(-q[-1, 11])
        for z, (fr, sh, x, y, fin, k) in enumerate(half.get(d, ())):
            i = np.searchsorted(fr, f) - 1
            if i < 0 or i >= len(fr) or fr[i] < f - 31 or not 0 < sh[i] < .9 or np.hypot(x - q[-1, 12], y - q[-1, 13]) > 40 or (d, z) in done or np.hypot(x - r[8], y - r[10]) < 24: continue
            done.add((d, z)); n[k, "left"] += 1; n[k, "same near"] += int(-r[4]) == d and np.hypot(x - r[8], y - r[10]) < 600; n[k, "never done"] += not fin


def show(name, n, s):
    print("%s: %d sides" % (name, s))
    for k, w in NAMES.items():
        B, L = n[k, "begun"], n[k, "left"]
        if B: print("   %-20s begun %5d, left part-built for another %4d = %4.1f in 100; for the same kind close by %3d; never finished %3d" % (w, B, L, 100 * L / B, n[k, "same near"], n[k, "never done"]))


n, s = c.Counter(), 0
for p in sorted(q for x in G for q in glob.glob(x)):
    g = ex.Game(p)
    for t in g.players():
        if t not in barb(p): side(g, t, n); s += 1
show("ours", n, s); L = [x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt", encoding="utf-8")]; L = sorted({x for x in L if "Isidis" in x or "Comet" in x}); n, s, t0 = c.Counter(), 0, time.time()
for x in np.random.default_rng(2).permutation(L):
    if time.time() - t0 > S: break
    g = ex.Game(ex.VIEWS / x); T = [t for t in g.players() if not g.teams[t].get("ai")]
    if len(T) == 2:
        for t in T: side(g, t, n); s += 1
show("players", n, s)
