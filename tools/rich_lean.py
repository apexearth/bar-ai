#!/usr/bin/env python3
"""The chance the network gives a LAB at builders' single building orders, by metal bank and finished labs standing: at held-out players' own orders, or at ours (12-26).
At players' orders level with them, but low at ours: it does not know the situations it gets itself into. Low at both: it did not learn it.
    python tools/rich_lean.py <run folder> <checkpoint> <i>/<n> <minutes> <out.json> [--list <file of view@seat>]     one part, on the CPU
    python tools/rich_lean.py show <out.json> ..."""
import json, os, sys, time
import numpy as np
if sys.argv[1] == "show":
    a = [r for f in sys.argv[2:] for r in json.load(open(f))]; rng = np.random.default_rng(0)
    for rich in (True, False):
        for lab in (0, 1, 2):
            q = np.array([(r[0], r[4], r[5], r[6]) for r in a if (r[2] >= .8) == rich and min(r[3], 2) == lab], float)
            if len(q) < 8: continue
            G = np.unique(q[:, 0]); by = {g: q[q[:, 0] == g] for g in G}
            z = [np.concatenate([by[g] for g in rng.choice(G, len(G))])[:, 1:3].mean(0) for _ in range(500)]; lo, hi = 100 * np.percentile(z, (5, 95), 0)
            print("bank %s 80%%, %s: %4d orders, %3d games | a lab was ordered %.1f%% (%.1f to %.1f) | network's chance %.1f%% (%.1f to %.1f)" % ("over " if rich else "under", ("no lab", "one lab", "two or more")[lab], len(q), len(G), 100 * q[:, 1].mean(), lo[0], hi[0], 100 * q[:, 2].mean(), lo[1], hi[1]))
    sys.exit()
os.environ["CUDA_VISIBLE_DEVICES"] = ""
D, ck, part, mins, dest = sys.argv[1:6]; sys.path.insert(0, D + "/frozen/tools")
import torch, examples as ex, opening_net as on      # noqa: E401, E402
i, n = map(int, part.split("/")); torch.set_num_threads(2); T0, c, out = time.time(), ex.STAT_NAMES.index, []
net = on.load_net("%s/%s.pt" % (D, ck), "cpu").eval()
if "--list" in sys.argv:
    V = [x.rpartition("@") for x in open(sys.argv[sys.argv.index("--list") + 1], encoding="utf-8").read().split("\n") if x]; V = [(v[0], int(v[2])) for v in V]
else:
    on.ONLY = {x.strip() for x in open(D + "/games.txt", encoding="utf-8") if x.strip()}; V = [(v, None) for v in on.views("game", True)]
for gi in np.random.default_rng(8).permutation(len(V))[i::n]:
    if time.time() - T0 > 60 * float(mins): break
    g = ex.Game(V[gi][0]); fac = g.raw[:, c("factory")] > 0; keep = {True: [], False: []}
    for t in (g.players() if V[gi][1] is None else [V[gi][1]]):
        e = g.econ[g.econ[:, 1] == t]
        for d in g.decisions(t, 1 << 30):
            if d[1] is None or d[1][0, 4] >= 0 or d[1][0, 16] < 3 or fac[int(d[1][0, 3])] or not 4 * 1800 <= d[0] < 15 * 1800: continue
            x = e[min(np.searchsorted(e[:, 0], d[0]), len(e) - 1)]; w = g.snapshot(d[0]); labs = int((fac[w[:, 2].astype(int)] & (w[:, 3] == t) & (w[:, 9] >= 1)).sum()); s = float(x[2] / max(x[3], 1))
            keep[s >= .8].append(((t, *d), s, labs))
    Q = [k[z] for k, m in ((keep[True], 40), (keep[False], 12)) for z in np.random.default_rng(int(gi)).permutation(len(k))[:m]]
    for z in range(0, len(Q), 8):
        b = on.collate([g.example(*q[0]) for q in Q[z:z + 8]], ctx=False); b = {k: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for k, v in b.items()}
        with torch.no_grad(): w = net(b)["what"].float()
        for y, (q, s, labs) in enumerate(Q[z:z + 8]):
            op = g.opts.get(int(q[2][0, 3]), [])[:ex.MAX_OPT]
            if not len(op): continue
            p = torch.softmax(w[y, :len(op)], 0).numpy(); L = fac[np.array(op, int)]; out.append((int(gi), q[1] / 1800, s, labs, int(fac[int(-q[2][0, 4])]), float(p[L].sum()), int(L.any())))
    json.dump(out, open(dest, "w"))
print("done", len(out), "%.0f s" % (time.time() - T0))
