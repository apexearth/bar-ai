#!/usr/bin/env python3
"""The second economy probe: does the model place its army differently when poor vs rich? (the Fable session 11-29)

States: random seconds (minute 3+) of held-out games with an eco.txt.gz v2, PER_GAME per game, the side's own B
fields as recorded. Each state run with only the economy scalars' source (the B fields) replaced, every other input
the same:
  stall vs float   same income; stall: stored 0, pull 1.5x income; float: stored 0.9x storage, pull 0.6x income
  half vs double   income (and pull, energy income/pull, army spend with it) x0.5 vs x2; stored share kept
Reported per contrast (second minus first): the expected place's axis (0 our buildings, 1 theirs), its mass in the
enemy half, the act probability, kind mix; sign tests. A model with zero economy weights gives exactly zero.

    BARAI_ECO=1 BARAI_ABSENT=1 python tools/armynet/eco_probe2.py <model.pt> [--games N] [--any]
"""
import random
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO, G, Game, base_axis, collate, find_games  # noqa: E402
from eco_probe import KIND_NAMES, sign_p  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, eco_games, held_out  # noqa: E402

PER_GAME = 20


def stall(b):
    mi, mp, mst, msto, ei, ep, est, army = b
    return [mi, 1.5 * mi, 0.0, msto, ei, ep, est, army]


def flt(b):
    mi, mp, mst, msto, ei, ep, est, army = b
    return [mi, 0.6 * mi, 0.9 * msto, msto, ei, ep, est, army]


def scale(k):
    def f(b):
        mi, mp, mst, msto, ei, ep, est, army = b
        return [mi * k, mp * k, mst, msto, ei * k, ep * k, est, army * k]
    return f


CONTRASTS = (("stall -> float", stall, flt), ("half -> double income", scale(0.5), scale(2.0)))


def outputs(model, g, team, f, fb):
    base = Game.eco_b_at
    g.eco_b_at = lambda t_, f_: fb(base(g, t_, f_)) if base(g, t_, f_) is not None else None
    try:
        e = g.example(team, f)
    finally:
        del g.eco_b_at
    if not len(e["tok"]):
        return None
    b = collate([e])
    with torch.no_grad():
        o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"))
    m = b["mask"][0].numpy().astype(bool)
    sx, sz = g.mapx / G, g.mapz / G
    ax = base_axis(e["grid"], sx, sz, g.mapx, g.mapz)
    cz, cx = np.mgrid[0:G, 0:G]
    cell_axis = np.asarray(ax(((cx + .5) * sx).ravel(), ((cz + .5) * sz).ravel()), np.float64)
    p = torch.softmax(o["cells"][0].float(), -1).numpy()[m]
    act = torch.sigmoid(o["act"][0].float()).numpy()[m]
    kind = torch.softmax(o["kind"][0].float(), -1).numpy()[m]
    return (float((p @ cell_axis).mean()), float((p @ (cell_axis > 0.5)).mean()), float(act.mean()),
            kind.mean(0))


def main(a):
    if not ECO:
        raise SystemExit("run with BARAI_ECO=1")
    import yield_guard
    yield_guard.start()
    model_path = a[0]
    ng = int(a[a.index("--games") + 1]) if "--games" in a else 30
    model = ArmyNet(*arch_of(model_path))
    load_widened(model, model_path, "cpu")
    model.eval()
    roots = [a[i + 1] for i, x in enumerate(a) if x == "--roots"] or ROOTS
    games = [p for p in eco_games(find_games(roots)) if held_out(p) or "--any" in a]
    rng = random.Random(0)
    rng.shuffle(games)
    res = {c[0]: [] for c in CONTRASTS}
    for p in games[:ng]:
        g = Game(p, rng=np.random.default_rng(0))
        for team in g.eco_r:
            if team not in g.ally_of:
                continue
            secs = [int(f) for f in g.eco_r[team][:, 0] if f >= 5400 and int(f) % 30 == 0]
            for f in sorted(rng.sample(secs, min(PER_GAME, len(secs)))):
                if g.eco_b_at(team, f) is None:
                    continue
                for name, f0, f1 in CONTRASTS:
                    r0, r1 = outputs(model, g, team, f, f0), outputs(model, g, team, f, f1)
                    if r0 is not None and r1 is not None:
                        res[name].append((r1[0] - r0[0], r1[1] - r0[1], r1[2] - r0[2], r1[3] - r0[3]))
    print("%s: %d games" % (model_path, min(ng, len(games))))
    for name, rows in res.items():
        if not rows:
            continue
        da, dh, dc = [r[0] for r in rows], [r[1] for r in rows], [r[2] for r in rows]
        dk = np.mean([r[3] for r in rows], 0)
        print("%s (second minus first), %d states:" % (name, len(rows)))
        print("  axis of the expected place  mean %+.4f, %d of %d forward, sign p %.3g"
              % (np.mean(da), sum(1 for x in da if x > 0), len(da), sign_p(da)))
        print("  place mass in enemy half    mean %+.4f, sign p %.3g" % (np.mean(dh), sign_p(dh)))
        print("  act probability             mean %+.4f, sign p %.3g" % (np.mean(dc), sign_p(dc)))
        print("  kind mix                    " + " ".join("%s %+.4f" % (k, v) for k, v in zip(KIND_NAMES, dk)))
        print("  exactly zero on every state: %s" % all(x == 0 for x in da + dh + dc))


if __name__ == "__main__":
    main(sys.argv[1:])
