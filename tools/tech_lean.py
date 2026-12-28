#!/usr/bin/env python3
"""The build orders of builders able to build an advanced lab, minute 5 on (copied from build_lean.py): how often players chose one against the network's chance. All of the players'
orders of that kind are looked at, beside 32 others a game weighted up to the rest; `show` weighs them.
What builders are told to build, at held-out players' own building orders: how often they chose each kind, against the network's chance; by stage, and when energy was nearly full.

    python tools/tech_lean.py <run folder> <checkpoint> <i>/<n> <minutes> <out.json>        one part, on the CPU
    python tools/tech_lean.py show <out.json> ..."""
import json
import os
import sys
import time

import numpy as np

NAMES = ("extractor", "adv extractor", "converter", "energy", "lab", "nano", "turret", "other", "adv lab")
if sys.argv[1] == "show":
    a = [r for f in sys.argv[2:] for r in json.load(open(f))]
    G, rng = sorted({r[0] for r in a}), np.random.default_rng(0)
    for name, ok in (("minute 5-10", lambda r: r[1] <= 10), ("minute 10-20", lambda r: 10 < r[1] <= 20), ("minute 20+", lambda r: r[1] > 20), ("no advanced lab yet", lambda r: not r[6])):
        q = [r for r in a if ok(r)]
        print("%s: %d orders looked at, %d games" % (name, len(q), len({r[0] for r in q})))
        for j in (8, 4, 5, 2):
            w = np.array([[r[0], (r[3] == j) * r[5], r[4][j] * r[5], r[5]] for r in q], float)
            if not w[:, 1].sum():
                continue
            ids = np.unique(w[:, 0])
            S = np.array([w[w[:, 0] == g, 1:].sum(0) for g in ids])
            z = [x[1] / max(x[0], 1e-9) for x in (S[rng.integers(0, len(ids), len(ids))].sum(0) for _ in range(400))]
            hit = np.array([r[4][j] for r in q if r[3] == j])
            tot = S.sum(0)
            print("   %-10s player %5.2f%% network %5.2f%% | %.2f (%.2f to %.2f) | where the player did (%d), network %.0f%%" % (
                NAMES[j], 100 * tot[0] / tot[2], 100 * tot[1] / tot[2], tot[1] / tot[0], *np.percentile(z, (5, 95)), len(hit), 100 * hit.mean()))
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
on.ONLY = {x.strip() for x in open(D + "/games.txt", encoding="utf-8") if x.strip()}
V = on.views("game", True)
for gi in np.random.default_rng(8).permutation(len(V))[i::n]:
    if time.time() - T0 > 60 * float(mins):
        break
    g = ex.Game(V[gi])
    mx, fac = g.raw[:, c("metal_extract")], g.raw[:, c("factory")] > 0
    top = mx[mx > 0].min() * 1.5 if (mx > 0).any() else 1e9
    cons = {d for d, op in g.opts.items() if g.raw[int(d), c("speed")] > 0 and any(mx[int(x)] > top for x in op)}
    adv = {int(d) for d in range(len(mx)) if fac[d] and cons & {int(x) for x in g.opts.get(d, [])}}
    first = {t: min((x[0] for x in g.fin if int(x[2]) in adv and int(x[3]) == t), default=1 << 40) for t in g.players()}
    sort = lambda d: (8 if int(d) in adv else 1 if mx[d] > top else 0 if mx[d] > 0 else {1: 2, 2: 3, 0: 4, 4: 5, 6: 6}.get(int(g.sort_of(int(d))), 7))      # noqa: E731
    Q = [(t, *d) for t in g.players() for d in g.decisions(t, 1 << 30) if d[1] is not None and d[1][0, 4] < 0 and d[1][0, 16] >= 3 and not fac[int(d[1][0, 3])] and d[0] > 9000 and adv & {int(x) for x in g.opts.get(int(d[1][0, 3]), [])}]
    yes, no = [q for q in Q if int(-q[2][0, 4]) in adv], [q for q in Q if int(-q[2][0, 4]) not in adv]
    pick = [no[z] for z in np.random.default_rng(int(gi)).permutation(len(no))[:32]]
    Q, W = yes + pick, [1.0] * len(yes) + [len(no) / max(len(pick), 1)] * len(pick)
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
            e = g.econ[g.econ[:, 1] == q[0]]
            e = e[min(np.searchsorted(e[:, 0], q[1]), len(e) - 1)]
            out.append((int(gi), q[1] / 1800, float(e[7] / max(e[8], 1)), sort(int(-r[4])), s, W[z + y], bool(first[q[0]] < q[1])))
    json.dump(out, open(dest, "w"))
