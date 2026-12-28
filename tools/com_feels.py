#!/usr/bin/env python3
"""A commander is being shot by the enemy: does the network act on it? Each such second (at most --each a game), what it would do as it is, and with parts of what it is told about HIM changed.

    python tools/com_feels.py <run folder> <checkpoint> --list <views, one a line, "@seat" for our side>  |  --players      [--part 0/2] [--seconds 60] [--out x.json]
    python tools/com_feels.py show <x.json> ...

Per second (3 looks, one every 10 frames): chance of any order; of an order to him; and if to him: chance it is a move, a build, a d-gun; and a move's chance to lead away from the
enemies near (150 or more further from their middle than he is). "real": what the player (or our own game) did in that second.
calm: his own danger columns and health loss at 0 (range, fire, seconds left, enemies near); doomed: health lost and seconds left as if he had 2 s; weak: that, and 12% health; broke / energy: 20 or 950 energy of 1,000 in the bank (a d-gun shot takes 500). History hidden, as a fair view of the scene."""
import json
import sys
import time
from pathlib import Path

import numpy as np

a = sys.argv[1:]
CASES = ("as it is", "calm", "doomed", "weak", "broke", "energy")
if a[0] == "show":
    R = [r for f in a[1:] for r in json.load(open(f))]
    rng = np.random.default_rng(0)
    for name, ok in (("all", lambda r: True), ("health over half", lambda r: r["hp"] > .5), ("health under half", lambda r: r["hp"] <= .5), ("dead within 10 s", lambda r: r["dead"])):
        q = [r for r in R if ok(r)]
        if not q:
            continue
        G = sorted({r["g"] for r in q})
        print("%s: %d seconds, %d games | real: an order to him %.0f%%, of these a move %.0f%%, a build %.0f%%, d-gun %.0f%%" % (
            name, len(q), len(G), 100 * np.mean([r["did"] > "" for r in q]), *(100 * np.mean([r["did"] == k for r in q if r["did"]] or [0]) for k in ("move", "build", "dgun"))))
        for c in CASES:
            v = np.array([r[c] for r in q])
            by = [np.array([r[c][1] for r in q if r["g"] == g]) for g in G]
            z = [np.mean(np.concatenate([by[i] for i in rng.integers(len(G), size=len(G))])) for _ in range(200)]
            w = v[:, 1] / max(v[:, 1].sum(), 1e-9)
            print("   %-9s any order %3.0f%% | to him %4.1f%% (%.1f to %.1f) | then a move %2.0f%%, build %2.0f%%, d-gun %2.0f%% | the move leads away %2.0f%%" % (
                c, 100 * v[:, 0].mean(), 100 * v[:, 1].mean(), *(100 * np.percentile(z, (5, 95))), *(100 * (v[:, k] * w).sum() for k in (2, 3, 4, 5))))
    sys.exit()

import torch  # noqa: E402

opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
RUN = Path(a[0])
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

T0, c = time.time(), ex.STAT_NAMES.index
N, G0, S0 = ex.F - ex.NEW, ex.F - ex.GLANCE, ex.F - ex.SENSE
FEEL = [N + 17, N + 18, N + 19, N + 11, N + 12, N + 13, N + 14, G0 + 2 * ex.REACH_N + 3, G0 + 2 * ex.REACH_N + 4, G0 + 2 * ex.REACH_N + 5, S0 + 7]
MOVE, BUILD, DG = ex.ORDER_KINDS.index(10), ex.ORDER_KINDS.index("build"), ex.ORDER_KINDS.index(ex.DGUN)


def main():
    on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
    net = on.load_net("%s/%s.pt" % (RUN, a[1]), "cuda").eval()
    if "--players" in a:
        P = [(p, None) for p in np.random.default_rng(3).permutation([str(p) for p in on.views("game", True)])]
    else:
        P = [(x.rsplit("@", 1)[0], [int(x.rsplit("@", 1)[1])]) for x in open(opt("--list", ""), encoding="utf-8").read().splitlines() if x]
    i_, n_ = (int(x) for x in opt("--part", "0/1").split("/"))
    out = []
    for gi, (p, seats) in enumerate(P[i_::n_]):
        if time.time() - T0 > opt("--seconds", 60):
            break
        g = ex.Game(Path(p))
        com, o = g.raw[:, c("commander")] > 0, len(ex.KINDS) + ex.NSTAT
        for t in seats if seats else g.players():
            foes = [k for k in g.teams if g.ally_of(k) != g.ally_of(t)]
            U = g.units[(g.units[:, 3] == t) & com[g.units[:, 2].astype(int)]]
            for u in np.unique(U[:, 1]):
                h = g.hits[(g.hits[:, 2] == u) & np.isin(g.hit_by, foes)]
                S = np.unique(h[:, 0] // 30).astype(int)
                S = S[S > 60]
                S = np.random.default_rng(gi).permutation(S)[:opt("--each", 24)]
                died = [int(d[0]) for d in g.dead if int(d[1]) == u and int(d[3]) == t]
                T = g.orders[g.orders[:, 1] == t]
                E, keep = [], []
                for s in S:
                    f = int(s) * 30 + 30
                    row = U[(U[:, 1] == u) & (U[:, 0] <= f)]
                    foe = g.units[np.isin(g.units[:, 3], foes) & (np.abs(g.units[:, 0] - f) <= 30)]
                    if not len(row) or f - row[-1, 0] > 60 or not len(foe):
                        continue
                    me = row[-1]
                    near = foe[np.hypot(foe[:, 4] - me[4], foe[:, 5] - me[5]) < 1500]
                    if not len(near):
                        continue
                    n = int(np.searchsorted(T[:, 0], f))
                    mine = T[(T[:, 2] == u) & (T[:, 0] >= f) & (T[:, 0] < f + 30)]
                    k = int(mine[0, 4]) if len(mine) else None
                    E.append(g.example(t, f, None, n, thin=(0, 0.0)))
                    keep.append((me, near[:, 4:6].mean(0), {"g": Path(p).name[:40], "f": f, "hp": float(me[8]), "dead": any(f <= d <= f + 300 for d in died),
                                 "did": "" if k is None else "build" if k < 0 else "move" if k == 10 else "dgun" if k == ex.DGUN else "other"}))
                for j in range(0, len(E), 8):
                    b = on.to_dev(on.collate(E[j:j + 8], ctx=net.ctx), "cuda")
                    tok = b["tok"].float()
                    own = (tok[:, :, ex.KINDS.index("own")] > 0)
                    pos = tok[:, :, o:o + 2] * 8192
                    at = []
                    for y, (me, _, _) in enumerate(keep[j:j + 8]):
                        d = (pos[y] - torch.tensor(me[4:6].astype(np.float32), device="cuda")).norm(dim=1) + 1e6 * ~own[y] + 1e5 * (tok[y, :, len(ex.KINDS) + c("commander")] <= 0)
                        at.append(int(d.argmin()))
                    B = torch.arange(len(at), device="cuda")
                    at = torch.tensor(at, device="cuda")
                    for case in CASES:
                        x = tok.clone()
                        if case in ("calm", "doomed", "weak"):
                            for k in FEEL:
                                x[B, at, k] = 0 if case == "calm" else x[B, at, k]
                        if case in ("doomed", "weak"):
                            x[B, at, N + 17], x[B, at, N + 18] = .15, .6
                            x[B, at, N + 19] = x[B, at, N + 13] = x[B, at, S0 + 7] = float(np.exp(-.2))
                        if case == "weak":
                            x[B, at, o + 4], x[B, at, S0 + 8] = .12, float(np.log1p(.12 * 3500) / 10)
                        q = dict(b, tok=x.to(b["tok"].dtype))
                        q["pick"] = torch.zeros_like(b["pick"])
                        q["pick"][B, at] = 1
                        q["kind"] = torch.full_like(b["kind"], MOVE)
                        q["mode"] = torch.zeros_like(b["mode"])
                        with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
                            if case in ("broke", "energy"):      # his side's energy: 20, or 950 of 1,000
                                q["glob"] = b["glob"].clone()
                                q["glob"][:, 6], q["glob"][:, 7] = float(ex.slog(np.float64(20 if case == "broke" else 950)) / 5), float(ex.slog(np.float64(1000)) / 5)
                            r = net(q)
                        act, sel, kind, cell = torch.sigmoid(r["act"]).cpu().numpy(), torch.softmax(r["sel"], 1)[B, at].cpu().numpy(), torch.softmax(r["kind"], 1).cpu().numpy(), torch.softmax(r["cell"], 1).cpu().numpy()
                        xy = pos.cpu().numpy()
                        for y, (me, mid, rec) in enumerate(keep[j:j + 8]):
                            far = np.hypot(*(xy[y] - mid).T) >= np.hypot(*(me[4:6] - mid)) + 150
                            rec[case] = [float(1 - (1 - act[y]) ** 3), float(1 - (1 - act[y] * sel[y]) ** 3), float(kind[y, MOVE]), float(kind[y, BUILD]), float(kind[y, DG]), float(cell[y][far].sum())]
                out += [r for _, _, r in keep]
    json.dump(out, open(opt("--out", "com_feels.json"), "w"))
    print(len(out), "seconds,", len({r["g"] for r in out}), "games")


if __name__ == "__main__":
    main()
