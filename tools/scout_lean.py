"""Does the network send units into ground it has not seen lately, as players do? At army orders with a place, from minute 8, 1v1s: the chance given to the map's
squares not in sight for 3 minutes, apart on the enemy's half; against the share of such places the player (or our game) chose. By how many units are sent.
    python tools/scout_lean.py <run folder> <checkpoint> [--seconds 60] [--views <list file>]"""
import sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; RUN = Path(a[0]); sys.path.insert(0, str(Path(__file__).resolve().parent))
from approach import barb  # noqa: E402
for m in ("examples", "ground"): sys.modules.pop(m, None)
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex, opening_net as on  # noqa: E402
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
T0, o8 = time.time(), len(ex.KINDS) + ex.NSTAT; on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval(); own = opt("--views", ""); paths = [Path(x.strip()) for x in open(own)] if own else on.views("game", True); rng = np.random.default_rng(4); P = []
for gi in rng.permutation(len(paths)):
    if time.time() - T0 > opt("--seconds", 60): break
    g = ex.Game(paths[gi]); T = g.players()
    if len(T) != 2: continue
    for t in T:
        if t in barb(paths[gi]): continue
        e = [x for x in T if x != t][0]; end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9)); A, B = np.array(g.start[t], float), np.array(g.start[e], float)
        D = [d for d in g.decisions(t, end) if d[1] is not None and d[0] > 14400 and g.sort_of(int(d[1][0][3])) == 5 and d[1][0][4] in (10, 16) and d[1][0][16] >= 3]
        for q in [D[k] for k in rng.permutation(len(D))[:20 if not own else 60]]:
            x = g.example(t, *q); i = x[3][0]["cell"]
            if i < 0: continue
            b = on.to_dev(on.collate([x], ctx=net.ctx), "cuda")
            with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16): pr = torch.softmax(net(b)["cell"][0].float(), 0).cpu().numpy()
            xz = b["tok"][0, :len(pr), o8:o8 + 2].float().cpu().numpy() * 8192; at = g.saw(g.ally_of(t), q[0]); j = np.clip((xz // ex.NEAR_SQ).astype(int), 0, [at.shape[1] - 1, at.shape[0] - 1])
            s = at[j[:, 1], j[:, 0]]; dark = (s < 0) | (q[0] - 300 * s.astype(int) > 5400); his = np.hypot(*(xz - B).T) < np.hypot(*(xz - A).T); m = dark & his
            P.append((gi, len(np.unique(q[1][:, 2])), dark[i], pr[dark].sum(), m[i], pr[m].sum(), q[0] / 1800))
P = np.array(P, float)
for n, m in (("all", P[:, 1] > 0), ("one unit", P[:, 1] == 1), ("2-5 units", (P[:, 1] > 1) & (P[:, 1] < 6)), ("6 or more", P[:, 1] > 5), ("from minute 15", P[:, 6] >= 15)):
    q = P[m]
    if len(q) < 15: continue
    G = np.unique(q[:, 0]); by = np.array([q[q[:, 0] == g][:, 2:6].sum(0) for g in G]); z = np.array([by[rng.integers(len(G), size=len(G))].sum(0) for _ in range(400)]); r = lambda i: "%.2f (%.2f-%.2f)" % (q[:, i + 1].sum() / max(q[:, i].sum(), .5), *np.percentile(z[:, i - 1] / np.maximum(z[:, i - 2], .5), (5, 95)))      # noqa: E731
    print("%-15s %4d orders %2d games | to ground unseen for 3 min: chosen %4.1f%% network %4.1f%% = %s | on his half: %4.1f%% / %4.1f%% = %s" % (n, len(q), len(G), 100 * q[:, 2].mean(), 100 * q[:, 3].mean(), r(2), 100 * q[:, 4].mean(), 100 * q[:, 5].mean(), r(4)))
