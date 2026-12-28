"""Does the network give orders as often as players, and does it settle into its own pace? Random looks, minutes 3-15: an order in the next 10 frames,
what happened against the chance given, by how many orders (presses) the side gave in the minute before.
    python tools/pace.py <run folder> <checkpoint> [--seconds 60] [--views <list file>] [--learned] [--hide]
    (--learned: games it was trained on; --hide: its own order history hidden)"""
import sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; RUN = Path(a[0]); sys.path.insert(0, str(Path(__file__).resolve().parent))
from approach import barb  # noqa: E402
for m in ("examples", "ground"): sys.modules.pop(m, None)
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex, opening_net as on  # noqa: E402
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
T0 = time.time(); on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval(); own = opt("--views", "")
paths = [Path(x.strip()) for x in open(own)] if own else on.views("game", "--learned" not in a); rng = np.random.default_rng(4); A = []
for gi in rng.permutation(len(paths)):
    if time.time() - T0 > opt("--seconds", 60): break
    p = paths[gi]; g = ex.Game(p)
    for t in g.players():
        if t in barb(p): continue
        end = min(27000, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9)) - 20
        if end < 9000: continue
        O = g.orders[g.orders[:, 1] == t]; D = np.array([d[0] for d in g.decisions(t, end) if d[1] is not None])
        F = [int(k) for k in rng.integers(5400, end, opt("--each", 24))]; E = [g.example(t, k, None, int(np.searchsorted(O[:, 0], k)), (0, 0.0) if "--hide" in a else None) for k in F]
        for z in range(0, len(F), 12):
            b = on.to_dev(on.collate(E[z:z + 12], ctx=net.ctx), "cuda")
            with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16): pa = torch.sigmoid(net(b)["act"].float()).cpu().numpy()
            for k, q in zip(F[z:z + 12], pa): A.append((gi, ((D > k - 1800) & (D <= k)).sum(), ((D > k) & (D <= k + 10)).any(), q, k))
L = np.array(A, float)
for n, m in [("all", L[:, 1] >= 0)] + [("%d-%d a minute" % (l, h), (L[:, 1] >= l) & (L[:, 1] < h)) for l, h in ((0, 15), (15, 30), (30, 50), (50, 80), (80, 999))] + [("minutes %d-%d" % (l, h), (L[:, 4] >= l * 1800) & (L[:, 4] < h * 1800)) for l, h in ((3, 6), (6, 10), (10, 15))]:
    q = L[m]
    if len(q) < 30: continue
    G = np.unique(q[:, 0]); by = np.array([[q[q[:, 0] == g, 2].sum(), q[q[:, 0] == g, 3].sum()] for g in G]); z = np.array([by[rng.integers(len(G), size=len(G))].sum(0) for _ in range(400)]); lo, hi = np.percentile(z[:, 1] / np.maximum(z[:, 0], .5), (5, 95))
    print("%-16s %5d looks %3d games, presses in the minute before %5.1f: happened %4.1f%% network %4.1f%% | %.2f (%.2f-%.2f)" % (n, len(q), len(G), q[:, 1].mean(), 100 * q[:, 2].mean(), 100 * q[:, 3].mean(), q[:, 3].sum() / max(q[:, 2].sum(), .5), lo, hi))
