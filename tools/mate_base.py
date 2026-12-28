"""Whose base is it built in? Team games: each building ordered, is it in a teammate's base: within NEAR of 3 or more of one teammate's finished buildings and
more of theirs than of ours. By sort of building, our games against players' (sides weigh alike).
    python tools/mate_base.py [--seconds 55] [--each 60]"""
import collections as c, glob, json, sys, time
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402
a = sys.argv[1:]; opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
NEAR, T, EACH = 600, opt("--seconds", 55), opt("--each", 60)
NAMES = {0: "lab", 1: "extractor/converter", 2: "energy", 4: "nano turret", 6: "turret"}; spd = ex.STAT_NAMES.index("speed")


def side(g, t, mates, rng):
    end = g.gave_up.get(t, 1 << 30)
    o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] < 0) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] < end)]
    S = np.array([g.sort_of(int(-x)) for x in o[:, 4]]); n = c.defaultdict(list)
    for k in NAMES:
        q = o[S == k]
        for r in q[rng.permutation(len(q))[:EACH]]:
            s = g.snapshot(int(r[0]) - 1); s = s[(g.raw[s[:, 2].astype(int), spd] <= 0) & (s[:, 9] >= 1) & (np.hypot(s[:, 4] - r[8], s[:, 5] - r[10]) < NEAR)]
            w = s[:, 3].astype(int); most = max((w == m).sum() for m in mates)
            n[k].append(most >= 3 and most > (w == t).sum())
    return {k: (np.mean(v), len(v)) for k, v in n.items()}


def run(paths, ours):
    t0, rng, A, games = time.time(), np.random.default_rng(3), [], 0
    for p in paths:
        if time.time() - t0 > T: break
        g = ex.Game(p); foe = barb(p) if ours else set(); games += 1
        P = [t for t in g.players() if t not in foe and (ours or not g.teams[t].get("ai"))]
        for t in (P if ours else rng.permutation(P)[:4]):
            m = [u for u in g.teams if u != t and g.teams[u].get("ally") == g.ally_of(t)]
            if m: A.append(side(g, int(t), m, rng))
    print("%s: %d games, %d sides" % ("ours" if ours else "players", games, len(A)))
    for k, name in NAMES.items():
        v = [(x[k]) for x in A if k in x]
        if v: print("   %-20s in a teammate's base %5.1f%% of %d orders" % (name, 100 * np.average([q[0] for q in v]), sum(q[1] for q in v)))


V = []
for q in sorted(glob.glob("G:/bar-ai-archive/native-smoke/2026122[2-5]-*/view-full/*.npz")):
    try: m = json.loads(str(np.load(q)["meta"]))
    except Exception: continue
    if len([t for t in m["teams"].values() if t.get("ai")]) >= 4: V.append(q)
if "--players" not in a:
    print("games:", [Path(v).parts[-3] for v in V]); run(V, True)
if "--ours" not in a:
    L = sorted({x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt", encoding="utf-8")}); L = [n for n in L if (ex.VIEWS / n).stat().st_size > 1.2e7]
    run([ex.VIEWS / n for n in np.random.default_rng(8).permutation(L)], False)
