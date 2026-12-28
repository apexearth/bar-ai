#!/usr/bin/env python3
"""Can the part that compares the danger at a place with the danger here (opening_net.Leave) learn from players to leave when hurt? Only that part is trained, on moves of commanders shot in the last 5 s.

    python tools/leave_trial.py collect <run> <checkpoint> <out.pt> <i>/<n> [--held] [--seconds 150]      what the finished network sees and thinks at those moves
    python tools/leave_trial.py train <held.pt> <part.pt> ...                                      train, then compare on held-out games: error, share leading away by health"""
import sys
import time
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

a = sys.argv[1:]
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731


def collect(run, ck, out, part):
    T0, c = time.time(), ex.STAT_NAMES.index
    on.ONLY = {x.strip() for x in open(run + "/games.txt", encoding="utf-8") if x.strip()}
    net = on.load_net("%s/%s.pt" % (run, ck), "cuda").eval()
    got = {}
    net.leave.register_forward_pre_hook(lambda m, x: got.update(x=m.facts(x[0], x[1]), c=x[2]))
    i, n = map(int, part.split("/"))
    P = [str(p) for p in on.views("game", "--held" in a)]
    P = list(np.random.default_rng(5).permutation(P))[i::n]
    rows, games = [], 0
    for p in P:
        if time.time() - T0 > opt("--seconds", 150):
            break
        g = ex.Game(Path(p))
        com, o, games = g.raw[:, c("commander")] > 0, len(ex.KINDS) + ex.NSTAT, games + 1
        Q = []
        for t in g.players():
            foes = [k for k in g.teams if g.ally_of(k) != g.ally_of(t)]
            hits = np.sort(g.hits[np.isin(g.hit_by, foes) & (g.hit_on == t) & np.isin(g.hits[:, 2], np.unique(g.units[(g.units[:, 3] == t) & com[g.units[:, 2].astype(int)], 1])), 0])
            if not len(hits):
                continue
            for d in g.decisions(t, 1 << 30):
                if d[1] is not None and int(d[1][0, 4]) == 10 and com[int(d[1][0, 3])] and len(d[1]) == 1:
                    k = np.searchsorted(hits, d[0])
                    if k > 0 and d[0] - hits[k - 1] < 150:
                        Q.append((t, *d))
        Q = [Q[k] for k in np.random.default_rng(1).permutation(len(Q))[:24]]
        for z in range(0, len(Q), 8):
            E = [g.example(*q, thin=(0, 0.0)) for q in Q[z:z + 8]]
            b = on.to_dev(on.collate(E, ctx=net.ctx), "cuda")
            with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
                y = net(b)["cell"].float().cpu()
            x, cc, cell = got["x"].float().cpu(), got["c"].float().cpu(), (b["tok"][:, :, ex.KINDS.index("cell")] > 0).cpu()
            hp = (b["pick"][:, :, None] * b["tok"].float()).sum(1)[:, o + 4].cpu()
            for k in range(len(E)):
                w = int(b["cell"][k])
                m = cell[k].nonzero()[:, 0]
                if w < 0 or not cell[k, w]:
                    continue
                rows.append((x[k, m].half(), cc[k].half(), y[k, m], int((m == w).nonzero()[0, 0]), float(hp[k]), Path(p).name))
    torch.save(rows, out)
    print(len(rows), "moves,", games, "games,", "%.0f s" % (time.time() - T0))


def batch(R):
    n = max(len(r[2]) for r in R)
    x, y = torch.zeros(len(R), n, R[0][0].shape[1]), torch.full((len(R), n), -1e9)
    for i, r in enumerate(R):
        x[i, :len(r[2])], y[i, :len(r[2])] = r[0].float(), r[2]
    return x.cuda(), torch.stack([r[1].float() for r in R]).cuda(), y.cuda(), torch.tensor([r[3] for r in R]).cuda()


def score(m, x, c):
    return m.out(on.Fn.gelu(m.d(x) + m.q(c)[:, None]))[:, :, 0]


def report(name, m, H):
    out = []
    with torch.no_grad():
        for z in range(0, len(H), 32):
            x, c, y, w = batch(H[z:z + 32])
            y = y + (score(m, x, c) if m else 0)
            p, far = torch.softmax(y, 1), x[:, :, 0] > 0.15
            e = torch.nn.functional.cross_entropy(y, w, reduction="none")
            real = far[torch.arange(len(w)), w]
            out += list(zip(e.tolist(), (p * far).sum(1).tolist(), real.tolist(), (x[:, 0, 13] > 0).tolist(), [r[4] for r in H[z:z + 32]]))
    r = np.array(out, float)
    r = r[r[:, 3] > 0]
    print("%-9s" % name + "  ".join("%s (%d): error %.3f, away %2.0f%% (players %2.0f%%)" % (n, k.sum(), r[k, 0].mean(), 100 * r[k, 1].mean(), 100 * r[k, 2].mean()) for n, k in (
        ("health > 60%", r[:, 4] > .6), ("30-60%", (r[:, 4] <= .6) & (r[:, 4] > .3)), ("< 30%", r[:, 4] <= .3), ("all", r[:, 4] > -1)) if k.any()), flush=True)


def train(held, parts):
    H, R = torch.load(held, weights_only=False), [r for p in parts for r in torch.load(p, weights_only=False)]
    print(len(R), "moves to learn from,", len(H), "held out", len({r[5] for r in H}), "games")
    report("before", None, H)
    torch.manual_seed(1)
    m = on.Leave().cuda()
    opt_, rng = torch.optim.AdamW(m.parameters(), lr=1e-3, weight_decay=0.02), np.random.default_rng(0)
    low = np.array([4.0 if r[4] < .3 else 2.0 if r[4] < .6 else 1.0 for r in R]) if "--weigh" in a else np.ones(len(R))
    for s in range(1, opt("--steps", 1500) + 1):
        x, c, y, w = batch([R[i] for i in rng.choice(len(R), 64, p=low / low.sum())])
        loss = torch.nn.functional.cross_entropy(y + score(m, x, c), w)
        opt_.zero_grad()
        loss.backward()
        opt_.step()
        if s % (opt("--steps", 1500) // 5) == 0:
            report("step %d" % s, m, H)


if a[0] == "collect":
    collect(*a[1:5])
else:
    train(a[1], [x for x in a[2:] if x.endswith(".pt")])
