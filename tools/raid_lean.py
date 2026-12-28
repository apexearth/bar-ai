"""At a raider's coming (raid_end.py), does the network send army at it as the player did? Of army orders with a place in the 20 s after: share that
goes within 1,200 of the raider (as it stands then), chosen against the chance given to those squares; and how often any army order comes at all.
    python tools/raid_lean.py <run folder> <checkpoint> [--seconds 60] [--views <glob list file>]     (--views: our own games, our seats)"""
import sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; RUN = Path(a[0]); sys.path.insert(0, str(Path(__file__).resolve().parent))
from approach import barb  # noqa: E402
for m in ("examples", "ground"): sys.modules.pop(m, None)
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex, opening_net as on  # noqa: E402
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
T0, I, o8 = time.time(), ex.STAT_NAMES.index, len(ex.KINDS) + ex.NSTAT
on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval(); own = opt("--views", "")
paths = [Path(x.strip()) for x in open(own)] if own else on.views("game", True); rng = np.random.default_rng(4); P, A = [], []


def ask(E):
    b = on.to_dev(on.collate(E, ctx=net.ctx), "cuda")
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16): return b, net(b)


for gi in rng.permutation(len(paths)):
    if time.time() - T0 > opt("--seconds", 60): break
    p = paths[gi]; g = ex.Game(p); R = g.raw
    army = (R[:, I("ground_dps")] > 0) & (R[:, I("speed")] > 0) & (R[:, I("commander")] <= 0) & (R[:, I("buildpower")] <= 0); far = {}
    for t in g.players():
        if t in barb(p): continue
        O = g.orders[g.orders[:, 1] == t]; D = [d for d in g.decisions(t, 18600) if d[1] is not None]; DF = np.array([d[0] for d in D]); seen = {}; C = []
        for f, uid, x, z in on.coming(g, t, min(18000, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))):
            if f - seen.get(uid, -9999) < 1800: continue
            seen[uid] = f; s = g.snapshot(f); u = s[(s[:, 3] == t) & army[s[:, 2].astype(int)] & (s[:, 9] >= 1)]
            if len(u): C.append((f, uid, np.hypot(u[:, 4] - x, u[:, 5] - z).min()))
        for z in rng.permutation(len(C))[:12]:
            f, uid, near = C[z]; W = [D[i] for i in np.nonzero((DF > f) & (DF <= f + 600))[0] if army[int(D[i][1][0][3])] and D[i][1][0][4] in (10, 16) and D[i][1][0][16] >= 3]
            for q in [W[k] for k in rng.permutation(len(W))[:2]]:
                e = g.example(t, *q); v = g.snapshot(q[0]); r = v[v[:, 1] == uid]
                if e[3][0]["cell"] < 0 or not len(r): continue
                b, y = ask([e]); pr = torch.softmax(y["cell"][0].float(), 0).cpu().numpy(); xz = b["tok"][0, :, o8:o8 + 2].float().cpu().numpy() * 8192
                m = (np.abs(xz[:len(pr), 0] - r[0, 4]) < 1200) & (np.abs(xz[:len(pr), 1] - r[0, 5]) < 1200); P.append((gi, near, m[e[3][0]["cell"]], pr[m].sum()))
            F = [int(k) for k in rng.choice(np.arange(f + 1, f + 600, 10), 2, replace=False)]; E = [g.example(t, k, None, int(np.searchsorted(O[:, 0], k))) for k in F]; b, y = ask(E)
            pa, se = torch.sigmoid(y["act"].float()).cpu().numpy(), torch.softmax(y["sel"].float(), 1).cpu().numpy()
            for j, k in enumerate(F):
                d = {int(q[1]): int(q[2]) for q in g.snapshot(k)}; w = sum(float(se[j, x]) for x in np.nonzero(E[j][0][:, 0] > 0)[0] if army[d.get(int(E[j][1][x]), 0)] and int(E[j][1][x]) in d)
                nx = O[(O[:, 0] > k) & (O[:, 0] <= k + 10)]; A.append((gi, near, bool(len(nx)) and army[int(nx[0, 3])], pa[j] * w))


def show(name, L):
    L = np.array(L, float)
    for n, lo, hi in (("all", 0, 1e9), ("army 800-1600 off", 800, 1600), ("over 1600", 1600, 1e9)):
        q = L[(L[:, 1] >= lo) & (L[:, 1] < hi)]
        if len(q) < 15: continue
        G = np.unique(q[:, 0]); by = np.array([[q[q[:, 0] == g, 2].sum(), q[q[:, 0] == g, 3].sum()] for g in G]); z = np.array([by[rng.integers(len(G), size=len(G))].sum(0) for _ in range(400)]); lo_, hi_ = np.percentile(z[:, 1] / np.maximum(z[:, 0], .5), (5, 95))
        print("%-34s %-18s %4d, %2d games: chosen %4.1f%% network %4.1f%% | %.2f (%.2f-%.2f)" % (name, n, len(q), len(G), 100 * q[:, 2].mean(), 100 * q[:, 3].mean(), q[:, 3].sum() / max(q[:, 2].sum(), .5), lo_, hi_))


show("army orders that go at it", P); show("an army order in the next 10 frames", A)
