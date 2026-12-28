#!/usr/bin/env python3
"""What builders are told to build, at held-out players' own building orders: how often they chose each kind, against the network's chance; by stage, and when energy was nearly full.

    python tools/build_lean.py <run folder> <checkpoint> <i>/<n> <minutes> <out.json>        one part, on the CPU
    python tools/build_lean.py show <out.json> ..."""
import json
import os
import sys
import time

import numpy as np

NAMES = ("extractor", "adv extractor", "converter", "energy", "lab", "nano", "turret", "other")
if sys.argv[1] == "show":
    a = [r for f in sys.argv[2:] for r in json.load(open(f))]
    G, rng = sorted({r[0] for r in a}), np.random.default_rng(0)
    for name, ok in (("minute 1-10", lambda r: r[1] <= 10), ("minute 10-20", lambda r: 10 < r[1] <= 20), ("minute 20+", lambda r: r[1] > 20), ("energy over 90% full", lambda r: r[2] > .9),
                     ("minute 10+, energy over 90% full", lambda r: r[2] > .9 and r[1] > 10)):
        q = [r for r in a if ok(r)]
        print("%s: %d orders, %d games" % (name, len(q), len({r[0] for r in q})))
        for j, n in enumerate(NAMES):
            w = np.array([[r[0], r[3] == j, r[4][j]] for r in q], float)
            if not w[:, 1].sum():
                continue
            z = []
            for _ in range(200):
                m = rng.choice(np.unique(w[:, 0]), len(np.unique(w[:, 0])))
                x = np.concatenate([w[w[:, 0] == g] for g in m])
                z.append(x[:, 2].mean() / max(x[:, 1].mean(), 1e-4))
            hit = w[w[:, 1] == 1, 2]
            print("   %-14s player %5.1f%% network %5.1f%% | %.2f (%.2f to %.2f) | where the player did, network %.0f%%" % (
                n, 100 * w[:, 1].mean(), 100 * w[:, 2].mean(), w[:, 2].mean() / w[:, 1].mean(), *np.percentile(z, (5, 95)), 100 * hit.mean()))
    sys.exit()
os.environ["CUDA_VISIBLE_DEVICES"] = ""
D, ck, part, mins, dest = sys.argv[1:6]
sys.path.insert(0, D + "/frozen/tools")
import torch  # noqa: E402
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

i, n = map(int, part.split("/"))
torch.set_num_threads(2)
T0, c, out = time.time(), ex.STAT_NAMES.index, []
net = on.load_net("%s/%s.pt" % (D, ck), "cpu").eval()
on.ONLY = {x.strip() for x in open(os.environ.get("LEAN_LIST", D + "/games.txt"), encoding="utf-8") if x.strip()}
V = on.views("game", True)
for gi in np.random.default_rng(8).permutation(len(V))[i::n]:
    if time.time() - T0 > 60 * float(mins):
        break
    g = ex.Game(V[gi])
    mx, fac = g.raw[:, c("metal_extract")], g.raw[:, c("factory")] > 0
    top = mx[mx > 0].min() * 1.5 if (mx > 0).any() else 1e9
    sort = lambda d: (1 if mx[d] > top else 0 if mx[d] > 0 else {1: 2, 2: 3, 0: 4, 4: 5, 6: 6}.get(int(g.sort_of(int(d))), 7))      # noqa: E731
    Q = [(t, *d) for t in g.players() for d in g.decisions(t, 1 << 30) if d[1] is not None and d[1][0, 4] < 0 and d[1][0, 16] >= 3 and not fac[int(d[1][0, 3])] and d[0] > 1800]
    Q = [Q[z] for z in np.random.default_rng(int(gi)).permutation(len(Q))[:int(os.environ.get("LEAN_EACH", 48))]]
    for z in range(0, len(Q), 8):
        E = [g.example(*q) for q in Q[z:z + 8]]
        b = on.collate(E, ctx=False)
        b = {k: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for k, v in b.items()}
        with torch.no_grad():
            w = net(b)["what"].float()
        for y, q in enumerate(Q[z:z + 8]):
            r = q[2][0]
            op = g.opts.get(int(r[3]), [])[:ex.MAX_OPT]
            p, s = torch.softmax(w[y, :len(op)], 0).numpy(), [0.0] * len(NAMES)
            for d, x in zip(op, p):
                s[sort(int(d))] += float(x)
            if not op:      # nothing on its list in this version of the game
                continue
            e = g.econ[g.econ[:, 1] == q[0]]
            e = e[min(np.searchsorted(e[:, 0], q[1]), len(e) - 1)]
            out.append((int(gi), q[1] / 1800, float(e[7] / max(e[8], 1)), sort(int(-r[4])), s, sort(int(op[int(p.argmax())]))))
    json.dump(out, open(dest, "w"))
