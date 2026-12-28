#!/usr/bin/env python3
"""Do army units get the fight and attack orders players give? At players' own army orders in held-out games: how often it was move, fight, attack, against the chance the
network gives, as it stands and with choices under a twentieth of the likeliest left out (as in play); apart: no fight order by that player in the last 3 minutes.

    python tools/fight_lean.py <run folder> <checkpoint name> [--part i/n] [--n 800] [--seconds 60]        -> rows, and <scratch>/fight_lean-<i>.npy"""
import os
import sys
import time
from pathlib import Path

import numpy as np
import torch

a = sys.argv[1:]
RUN = Path(a[0])
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
OUT = Path(os.environ.get("LEAN_OUT", "G:/bar-ai-archive/tools-scratch"))
K = {c: ex.ORDER_KINDS.index(c) for c in (10, 16, 20)}


def show(R, name):
    if len(R) < 20:
        return
    r = np.random.default_rng(0)
    games = np.unique(R[:, 0])
    boot = [np.concatenate([np.nonzero(R[:, 0] == g)[0] for g in r.choice(games, len(games))]) for _ in range(300)]
    out = []
    for j, c in enumerate((10, 16, 20)):
        did, p, q = R[:, 4] == c, R[:, 5 + j], R[:, 8 + j]
        lo, hi = np.percentile([p[b].mean() / max(1e-9, did[b].mean()) for b in boot], [5, 95])
        out.append("%s %.1f%% / %.1f%% (%.2f, %.2f-%.2f), in play %.1f%%" % ({10: "move", 16: "fight", 20: "attack"}[c], 100 * did.mean(), 100 * p.mean(), p.mean() / max(1e-9, did.mean()), lo, hi, 100 * q.mean()))
    f = R[R[:, 4] == 16]
    print("%-26s %5d orders %3d games: %s; where they chose fight it gives %.0f%%" % (name, len(R), len(games), "; ".join(out), 100 * f[:, 6].mean() if len(f) else 0), flush=True)


def table(R):
    show(R, "all")
    for n, m in (("1v1", R[:, 2] <= 3), ("team games", R[:, 2] > 3), ("minutes 0-10", R[:, 1] < 18000), ("minutes 10-20", (R[:, 1] >= 18000) & (R[:, 1] < 36000)), ("minutes 20+", R[:, 1] >= 36000),
                 ("a fight order lately", R[:, 3] > 0), ("none for 3 minutes", R[:, 3] == 0)):
        show(R[m], n)


if __name__ == "__main__":
    if a[0] == "sum":
        raise SystemExit
    T0 = time.time()
    torch.set_num_threads(2)
    on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
    i, n = (int(x) for x in opt("--part", "0/1").split("/"))
    paths, net = on.views("game", True)[i::n], on.load_net(RUN / (a[1] + ".pt"), "cuda").eval()
    R, rng = [], np.random.default_rng(3 + i)
    for gi in rng.permutation(len(paths)):
        g = ex.Game(paths[gi])
        o = g.z["orders"] if hasattr(g, "z") else np.load(paths[gi], allow_pickle=True)["orders"]
        D = [(t, *d) for t in g.players() for d in g.decisions(t, 10 ** 9) if d[1] is not None and int(d[1][0][4]) in K and g.sort_of(int(d[1][0][3])) == 5]
        for t, f, grp, nprev in [D[k] for k in rng.permutation(len(D))[:20]]:
            b = on.collate([g.example(t, f, grp, nprev)], ctx=False)
            b = {k: (v.float() if v.dtype == torch.float16 else v).to("cuda") if torch.is_tensor(v) else v for k, v in b.items()}
            with torch.no_grad():
                p = torch.softmax(net(b)["kind"][0].float(), 0).cpu().numpy()
            q = np.where(p < 0.05 * p.max(), 0, p)
            q /= q.sum()
            late = ((o[:, 1] == t) & (o[:, 4] == 16) & (o[:, 0] < f) & (o[:, 0] > f - 5400)).any()
            R.append([gi * n + i, f, len(g.teams), late, int(grp[0][4]), *(p[K[c]] for c in K), *(q[K[c]] for c in K)])
        if len(R) >= opt("--n", 800) or time.time() - T0 > opt("--seconds", 60):
            break
    R = np.array(R, float)
    np.save(OUT / ("fight_lean-%d.npy" % i), R)
    table(R)
