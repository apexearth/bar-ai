"""Do rare decisions still improve in a run, or are they drowned out by common ones? Held-out games: the error at players' own orders, one slice (concepts.py) at
a time, for snapshots of one run, against the first one named; paired, 90% range by redrawing games. Slices sorted from most to least common.
    python tools/rare_progress.py <run folder> <snapshot> <snapshot> ... [--each 90] [--seconds 150]"""
import collections, json, random, sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
RUN = Path(a[0]); CK = [x for x in a[1:a.index("--each") if "--each" in a else len(a)] if x.startswith(("snap", "save", "model", "start"))]
sys.path.insert(0, str(RUN / "frozen/tools"))
import opening_net as on, concepts  # noqa: E402
torch.set_num_threads(4)
on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
share = json.loads(on.SHARES.read_text()); EACH, t0 = opt("--each", 90), time.time()
paths = on.views("game", True); random.Random(5).shuffle(paths); S = on.Stream(paths, 0, shuffle=True, seed=1, emphasis=False); E = collections.defaultdict(list); games = 0
for i, p in enumerate(paths):
    if time.time() - t0 > opt("--seconds", 80): break
    o = S.open(p, np.random.default_rng([5, i]))
    if not o: continue
    g, ms = o; of = concepts.slices(g); n = collections.Counter(); games += 1
    for m in (ms[j] for j in np.random.default_rng(i).permutation(len(ms))):
        if m[2] is None: continue
        s = of(m[2][0])
        if n[s] < 3 and len(E[s]) < EACH: n[s] += 1; E[s].append((i, g.example(*m)))
E = {s: v for s, v in E.items() if len(v) >= 30 and len({q[0] for q in v}) >= 12}
print("%d held-out games, %d slices, %d orders, made in %.0f s" % (games, len(E), sum(map(len, E.values())), time.time() - t0), flush=True)
KEYS = ("act", "sel", "with", "kind", "mode", "what", "cell", "tgt")


def score(net, E):
    """An order's whole error, averaged over these."""
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16), torch.random.fork_rng(devices=[]):
        torch.manual_seed(7); b = on.to_dev(on.collate(E, ctx=net.ctx), "cuda"); r = on.losses(net(b), b)
    return sum(float(v) * n for k, (v, n) in r.items() if k in KEYS and n) / len(E)


R = {}
for ck in CK:
    net = on.load_net(RUN / (ck + ".pt"), "cuda").eval()
    for s, v in E.items():       # six orders at a time, in the order of the games: a piece is two or three games
        for z in range(0, len(v), 6): R.setdefault((s, ck), []).append(score(net, [e for _, e in v[z:z + 6]]))
    del net; torch.cuda.empty_cache(); print("  %s done at %.0f s" % (ck, time.time() - t0), flush=True)
rng, D = np.random.default_rng(0), {}
for s in sorted(E, key=lambda s: -share.get(s, 0)):
    gi = np.arange(len(R[s, CK[0]])); U = gi; base = np.array(R[s, CK[0]]); line = []
    for ck in CK[1:]:
        d = np.array(R[s, ck]) - base; by = np.array([d[gi == u].sum() for u in U]); c = np.array([(gi == u).sum() for u in U])
        z = rng.integers(len(U), size=(500, len(U))); b = by[z].sum(1) / c[z].sum(1); line.append("%+.3f (%+.2f %+.2f)" % (d.mean(), *np.percentile(b, (5, 95)))); D.setdefault(ck, []).append((share.get(s, 0), d.mean()))
    print("%-36s %6.2f%% of orders, %3d: error %6.3f | %s" % (s[:36], 100 * share.get(s, 0), len(E[s]), base.mean(), "  ".join(line)))
for ck in CK[1:]:
    q = np.array(D[ck]); print("%s against %s, mean change per slice: over 2%% of orders %+.3f, 0.5-2%% %+.3f, under 0.5%% %+.3f" % (ck, CK[0], *[q[(q[:, 0] >= l) & (q[:, 0] < h), 1].mean() for l, h in ((.02, 9), (.005, .02), (0, .005))]))
