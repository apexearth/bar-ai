"""An extractor was lost to the enemy in the last 3 minutes and its spot is still empty: do builders' building orders take it again, as often as players' do?
At those orders (first 15 minutes): the chance of an extractor at all, and, when one is ordered, the chance given to the lost spot; against what was chosen.
    python tools/retake_lean.py <run folder> <checkpoint> [--seconds 60] [--views <list file>]"""
import sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; RUN = Path(a[0]); sys.path.insert(0, str(Path(__file__).resolve().parent))
from approach import barb  # noqa: E402
for m in ("examples", "ground"): sys.modules.pop(m, None)
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex, opening_net as on  # noqa: E402
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
T0, I, o8, NEAR = time.time(), ex.STAT_NAMES.index, len(ex.KINDS) + ex.NSTAT, 260
on.ONLY = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval(); own = opt("--views", "")
paths = [Path(x.strip()) for x in open(own)] if own else on.views("game", True); rng = np.random.default_rng(4); W, C, H, N, looks = [], [], [], [], []
for gi in rng.permutation(len(paths)):
    if time.time() - T0 > opt("--seconds", 60): break
    p = paths[gi]; g = ex.Game(p); R = g.raw; mex, lab = R[:, I("metal_extract")] > 0, R[:, I("factory")] > 0; T = g.players()
    if len(T) != 2: continue
    for t in T:
        if t in barb(p): continue
        e = [x for x in T if x != t][0]; end = min(27000, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9)); dd = g.dead[:, 2].astype(int)
        L = g.dead[(g.dead[:, 3] == t) & (g.dead[:, 6] == e) & mex[dd] & (g.dead[:, 0] < end)]
        Q = [d for d in g.decisions(t, end) if d[1] is not None and d[1][0, 4] < 0 and d[1][0, 16] >= 3 and not lab[int(d[1][0, 3])]]; use = []
        for q in Q:
            l = L[(L[:, 0] < q[0]) & (L[:, 0] > q[0] - 5400)]
            if not len(l): continue
            s = g.snapshot(q[0]); s = s[(s[:, 3] == t) & mex[s[:, 2].astype(int)]]
            l = l[[not (np.hypot(s[:, 4] - x, s[:, 5] - z) < 100).any() for x, z in l[:, 4:6]]]
            if len(l): use.append((q, l))
        looks.append((gi, len(use), len(Q)))
        for q, l in [use[k] for k in rng.permutation(len(use))[:16 if not own else 60]]:
            x = g.example(t, *q); r = q[1][0]; ops = g.opts.get(int(r[3]), [])[:ex.MAX_OPT]; M = np.array([bool(mex[int(d)]) for d in ops])
            if not M.any(): continue
            b = on.to_dev(on.collate([x], ctx=net.ctx), "cuda")
            with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16): y = net(b)
            w = torch.softmax(y["what"][0, :len(ops)].float(), 0).cpu().numpy(); hit = bool(mex[int(-r[4])]); W.append((gi, hit, w[M].sum(), q[0] / 1800)); i = x[3][0]["cell"]
            if not hit or i < 0: continue
            pr = torch.softmax(y["cell"][0].float(), 0).cpu().numpy(); xz = b["tok"][0, :len(pr), o8:o8 + 2].float().cpu().numpy() * 8192
            v = g.snapshot(q[0]); v = v[(v[:, 3] == e) & (R[v[:, 2].astype(int), I("ground_dps")] > 0) & ((v[:, 10].astype(int) >> 2 * g.ally_of(t) & 3) > 0)]
            for hot, S in ((1, H), (0, N)):
                z = l[[(np.hypot(v[:, 4] - c, v[:, 5] - d) < 700).any() == hot for c, d in l[:, 4:6]]]
                if len(z): m = (np.hypot(xz[:, None, 0] - z[None, :, 4], xz[:, None, 1] - z[None, :, 5]) < NEAR).any(1); S.append((gi, m[i], pr[m].sum(), q[0] / 1800))
            at = (np.hypot(xz[:, None, 0] - l[None, :, 4], xz[:, None, 1] - l[None, :, 5]) < NEAR).any(1); C.append((gi, at[i], pr[at].sum(), q[0] / 1800))
k = np.array(looks, float); print("building orders with a lost spot empty: %.1f a side of %.1f" % (k[:, 1].mean(), k[:, 2].mean()))
for name, L in (("an extractor ordered", W), ("the lost spot, of extractors", C), ("a lost spot, enemy known there", H), ("a lost spot, none known there", N)):
    L = np.array(L, float).reshape(-1, 4)
    for n, lo, hi in (("all", 0, 99), ("minutes 5-10", 5, 10), ("minutes 10-15", 10, 15)):
        q = L[(L[:, 3] >= lo) & (L[:, 3] < hi)]
        if len(q) < 15: continue
        G = np.unique(q[:, 0]); by = np.array([q[q[:, 0] == g, 1:3].sum(0) for g in G]); z = np.array([by[rng.integers(len(G), size=len(G))].sum(0) for _ in range(400)]); lo_, hi_ = np.percentile(z[:, 1] / np.maximum(z[:, 0], .5), (5, 95))
        print("%-30s %-14s %4d, %2d games: chosen %4.1f%% network %4.1f%% | %.2f (%.2f-%.2f)" % (name, n, len(q), len(G), 100 * q[:, 1].mean(), 100 * q[:, 2].mean(), q[:, 2].sum() / max(q[:, 1].sum(), .5), lo_, hi_))
