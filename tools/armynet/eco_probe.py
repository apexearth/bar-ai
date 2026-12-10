#!/usr/bin/env python3
"""Does the economy model move its army home while a factory is under construction? (the Fable session 11-29, step 4)

States: in held-out games with an eco.txt.gz v2, each (side, second) where the side has a factory under construction
(N lines, share built under MAX_BUILT), at most PER_GAME per game. Each state twice: as is, and with that side's
factories under construction taken out of the economy inputs only (their N rows dropped, so the build scalars and
the two build layers are recomputed without them); every other input is the same. A model whose economy weights are
zero (G2 loaded under BARAI_ECO=1) gives exactly the same output on both, so any difference is the economy pathway.

Per own unit, from the place distribution (softmax over cells): the expected position on the base axis (0 our
buildings, 1 theirs) and the expected distance to the nearest factory under construction; the act probability; the
kind mix. Reported: the mean change (with minus without; negative axis = toward home) over states, a sign test, and
splits by the factory's share built and by enemy army within NEAR_R of it.

    BARAI_ECO=1 BARAI_ABSENT=1 python tools/armynet/eco_probe.py <model.pt> [--games N] [--roots DIR ...] [--any]
(--any: training games too, for testing the probe itself)
"""
import math
import random
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO, G, Game, base_axis, collate, find_games  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, eco_games, held_out  # noqa: E402

MAX_BUILT = 0.9
PER_GAME = 20
NEAR_R = 1500.0
KIND_NAMES = ("stop", "move", "fight", "attack", "patrol", "other")


def sign_p(d):
    """Two-sided sign test p for the differences d (zeros dropped)."""
    d = [x for x in d if x != 0]
    n, k = len(d), sum(1 for x in d if x > 0)
    if n == 0:
        return 1.0
    k = min(k, n - k)
    p = sum(math.comb(n, i) for i in range(k + 1)) / 2 ** n
    return min(1.0, 2 * p)


def states(g, rng):
    out = []
    for team, n in g.eco_n.items():
        if team not in g.ally_of or not len(n):
            continue
        fac = g.eco_fac[np.clip(n[:, 1].astype(np.int64), 0, len(g.eco_fac) - 1)] & (n[:, 4] < MAX_BUILT)
        secs = np.unique(n[fac, 0]).astype(np.int64)
        secs = secs[secs >= 1800]
        if len(secs):
            pick = sorted(rng.sample(list(secs), min(PER_GAME, len(secs))))
            out += [(int(team), int(f)) for f in pick]
    return out


def run_pair(model, g, team, f):
    n = g.eco_n[team]
    at = n[:, 0] == f
    fac = at & g.eco_fac[np.clip(n[:, 1].astype(np.int64), 0, len(g.eco_fac) - 1)]
    fx, fz, fb = n[fac, 2], n[fac, 3], n[fac, 4]
    e1 = g.example(team, f)
    g.eco_n[team] = n[~fac]
    try:
        e0 = g.example(team, f)
    finally:
        g.eco_n[team] = n
    if not len(e1["tok"]):
        return None
    # one state per batch, as serve runs it (rows of one batch can be summed in a different order)
    outs = []
    for e in (e1, e0):
        b = collate([e])
        with torch.no_grad():
            outs.append(model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask")))
    o = {k: [outs[0][k][0], outs[1][k][0]] for k in ("cells", "act", "kind")}
    m = b["mask"][0].numpy().astype(bool)
    sx, sz = g.mapx / G, g.mapz / G
    ax = base_axis(e1["grid"], sx, sz, g.mapx, g.mapz)
    cz, cx = np.mgrid[0:G, 0:G]
    px, pz = ((cx + .5) * sx).ravel(), ((cz + .5) * sz).ravel()
    cell_axis = np.asarray(ax(px, pz), np.float64)
    dfac = np.min(np.hypot(px[:, None] - fx[None], pz[:, None] - fz[None]), axis=1)
    res = []
    for i in (0, 1):
        p = torch.softmax(o["cells"][i].float(), -1).numpy()[m]
        act = torch.sigmoid(o["act"][i].float()).numpy()[m]
        kind = torch.softmax(o["kind"][i].float(), -1).numpy()[m]
        res.append((float((p @ cell_axis).mean()), float((p @ dfac).mean()), float(act.mean()), kind.mean(0)))
    # enemy army near the factory: the side's view (visible enemy units, grid layer 7) within NEAR_R
    vis = e1["grid"][7]
    near = False
    if vis.sum() > 0:
        zz, xx = np.nonzero(vis > 0)
        ex, ez = (xx + .5) * sx, (zz + .5) * sz
        near = bool((np.hypot(ex[:, None] - fx[None], ez[:, None] - fz[None]) <= NEAR_R).any())
    return res, float(fb.mean()), near


def main(a):
    model_path = a[0]
    ng = int(a[a.index("--games") + 1]) if "--games" in a else 30
    roots = [a[i + 1] for i, x in enumerate(a) if x == "--roots"] or ROOTS
    if not ECO:
        raise SystemExit("run with BARAI_ECO=1")
    dev = "cpu"
    model = ArmyNet(*arch_of(model_path)).to(dev)
    load_widened(model, model_path, dev)
    model.eval()
    games = [p for p in eco_games(find_games(roots)) if held_out(p) or "--any" in a]
    rng = random.Random(0)
    rng.shuffle(games)
    rows = []
    for p in games[:ng]:
        g = Game(p, rng=np.random.default_rng(0))
        for team, f in states(g, rng):
            r = run_pair(model, g, team, f)
            if r is not None:
                rows.append(r)
    if not rows:
        print("no states (held-out games with sidecars and a factory under construction): %d games" % len(games))
        return
    d_axis = [r[0][0][0] - r[0][1][0] for r in rows]
    d_dist = [r[0][0][1] - r[0][1][1] for r in rows]
    d_act = [r[0][0][2] - r[0][1][2] for r in rows]
    d_kind = np.mean([r[0][0][3] - r[0][1][3] for r in rows], axis=0)
    print("%s: %d states from %d held-out games with sidecars" % (model_path, len(rows), min(ng, len(games))))
    print("with a factory under construction minus without (economy inputs only):")
    print("  axis of the expected place  mean %+.4f (negative = toward home), sign test p %.3g, %d of %d toward home"
          % (np.mean(d_axis), sign_p(d_axis), sum(1 for x in d_axis if x < 0), len(d_axis)))
    print("  distance to the factory     mean %+.1f elmos, p %.3g" % (np.mean(d_dist), sign_p(d_dist)))
    print("  act probability             mean %+.4f, p %.3g" % (np.mean(d_act), sign_p(d_act)))
    print("  kind mix                    %s" % " ".join("%s %+.4f" % (k, v) for k, v in zip(KIND_NAMES, d_kind)))
    for lab, sel in (("share built < .5", [r[1] < .5 for r in rows]), ("share built >= .5", [r[1] >= .5 for r in rows]),
                     ("enemy within %.0f" % NEAR_R, [r[2] for r in rows]),
                     ("no enemy within %.0f" % NEAR_R, [not r[2] for r in rows])):
        x = [v for v, s in zip(d_axis, sel) if s]
        if x:
            print("  %-22s axis %+.4f (n %d, p %.3g)" % (lab, np.mean(x), len(x), sign_p(x)))
    print("exactly zero on every state: %s" % all(v == 0 for v in d_axis + d_dist + d_act))


if __name__ == "__main__":
    main(sys.argv[1:])
