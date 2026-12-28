"""What does the network lean on? Players' moments of held-out games against games it trained on, each part of what it sees hidden in turn: how much worse it gets. A part that
names the map or the game helps more in games it trained on than in new ones.
    python tools/leans.py <run folder> <snapshot> [--seconds 25]"""
import random, sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; RUN = Path(a[0]); SEC = int(a[a.index("--seconds") + 1]) if "--seconds" in a else 25
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex, opening_net as on, concepts  # noqa: E402
torch.set_num_threads(4); on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
O, GROUPS = len(ex.KINDS) + ex.NSTAT, [("sel", "with", "kind"), ("what",), ("cell",), ("fine",), ("act",)]
Q = {}
for name, held in (("new games", True), ("trained on", False)):
    P = [p for p in on.views("game", held) if p.stat().st_size < 1.2e7]; random.Random(11).shuffle(P); S, t0, G = on.Stream(P, 0, seed=1, emphasis=False), time.time(), []
    for i, p in enumerate(P):
        if time.time() - t0 > SEC: break
        g = ex.Game(p); of = concepts.slices(g); ms = [m for m in S.moments(g, np.random.default_rng(i)) if m[2] is not None]; r = np.random.default_rng(i).permutation(len(ms))
        b = [ms[j] for j in r if of(ms[j][2][0]).startswith("build")][:10] + [ms[j] for j in r if not of(ms[j][2][0]).startswith("build")][:6]
        if len(b) == 16: G.append(([g.example(*m) for m in b], [g.example(*m, (0, 0.0)) for m in b]))
    Q[name] = G; print(name, len(G), "games,", 16 * len(G), "orders, 10 of 16 builds", flush=True)
net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval(); XZ = [False]; plain = net.inp.forward


def inp(x):
    if XZ[0]:
        x = x.clone(); x[:, :, O:O + 2] = 0
    return plain(x)


net.inp.forward = inp


def score(E, hide):
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16), torch.random.fork_rng(devices=[]):
        torch.manual_seed(7); b = on.to_dev(on.collate(E, ctx=net.ctx), "cuda"); XZ[0] = hide == "raw x/y"
        for w, c in (("map numbers (wind, tide, size, own start)", slice(11, 18)), ("own rating", slice(18, 19)), ("clock", slice(0, 1))):
            if hide == w: b["glob"][:, c] = 0.0 if w != "own rating" else 0.6
        if hide == "map numbers (wind, tide, size, own start)": b["glob"][:, c11] = MEAN[c11]
        r = on.losses(net(b), b); XZ[0] = False
    return [sum(float(r[k][0]) * r[k][1] for k in g if k in r and r[k][1]) / len(E) for g in GROUPS]


c11 = list(range(11, 18)); MEAN = torch.tensor(np.mean([e[2] for G in Q.values() for q in G for e in q[0]], 0), device="cuda", dtype=torch.float32); rng = np.random.default_rng(0)
print("worse by (an order's error), hidden:                      " + "  ".join("%-20s" % "+".join(g) for g in GROUPS))
for name, G in Q.items():
    base = np.array([score(q[0], None) for q in G]); print("%-11s as it is %37s" % (name, "") + "  ".join("%-20s" % ("%.3f" % v) for v in base.mean(0)))
    for h in ("its own last orders", "map numbers (wind, tide, size, own start)", "raw x/y", "own rating", "clock"):
        d = np.array([score(q[1] if h.startswith("its") else q[0], h) for q in G]) - base; z = rng.integers(len(G), size=(400, len(G))); lo, hi = np.percentile(d[z].mean(1), (5, 95), axis=0)
        print("%-11s %-45s" % (name, h) + "  ".join("%-20s" % ("%+.3f (%+.2f %+.2f)" % t) for t in zip(d.mean(0), lo, hi)), flush=True)
