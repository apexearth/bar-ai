#!/usr/bin/env python3
"""BARAI_ECO identity check (the Fable session 11-29: the economy model starts as G2 exactly). Builds the same examples
from recordings with an eco.txt.gz, runs a model on them, and saves every head's output; run once with BARAI_ECO unset
and G2, once with BARAI_ECO=1 and G2 loaded widened (the new inputs' weights zero), then compare:

    python tools/armynet/eco_check.py run <out.npz> <model.pt> <recording .npz> [...] [--n 64]
    python tools/armynet/eco_check.py compare <off.npz> <on.npz>
'run' also prints the economy inputs it saw (BARAI_ECO=1), so a run where they are all zero shows as such.
"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO, ECO_S, SCALARS, Game, collate  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402


def run(out, model_path, games, n):
    torch.manual_seed(0)
    dev = "cpu"
    model = ArmyNet(*arch_of(model_path)).to(dev)
    load_widened(model, model_path, dev)
    model.eval()
    exs = []
    for p in games:
        g = Game(p, rng=np.random.default_rng(0))
        picks = sorted(g.examples)[:: max(len(g.examples) // n, 1)][:n]
        if not picks:
            # our own games have no human decisions to pick: fixed moments for each team instead
            last = int(g.frames.max())
            teams = sorted({int(t) for t in np.unique(g.uteam) if t >= 0 and int(t) in g.ally_of})
            picks = [(t, f) for f in range(1800, last, max((last - 1800) // max(n // max(len(teams), 1), 1), 10))
                     for t in teams][:n]
            picks = [(t, f - f % 10) for t, f in picks]
        for team, f in picks:
            e = g.example(team, f)
            if len(e["tok"]):
                exs.append(e)
    outs = {}
    with torch.no_grad():
        for i in range(0, len(exs), 16):
            b = collate(exs[i:i + 16])
            o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"))
            for k, v in o.items():
                if torch.is_tensor(v):
                    outs.setdefault(k, []).append(v.float().numpy().reshape(v.shape[0], -1))
    np.savez(out, **{k: np.concatenate([x for x in v if x.shape[1] == v[0].shape[1]]) for k, v in outs.items()})
    print("%d examples from %d games, ECO %d, scalars %d" % (len(exs), len(games), ECO, SCALARS))
    if ECO:
        s = np.stack([e["scal"][-ECO_S:] for e in exs])
        print("economy known in %d of %d; scalar means %s" % (int(s[:, 0].sum()), len(s),
                                                             " ".join("%.3f" % v for v in s.mean(0))))
        gch = np.stack([e["grid"][-2:].sum(axis=(1, 2)) for e in exs])
        print("build layers summed, mean per example: remaining %.3f, share %.3f" % tuple(gch.mean(0)))


def compare(a, b):
    x, y = np.load(a), np.load(b)
    worst = 0.0
    for k in x.files:
        if k not in y.files or x[k].shape != y[k].shape:
            print("%s: shapes differ %s %s" % (k, x[k].shape, y[k].shape if k in y.files else None))
            worst = float("inf")
            continue
        d = float(np.abs(x[k] - y[k]).max()) if x[k].size else 0.0
        worst = max(worst, d)
        print("%-8s %s max abs diff %.3g" % (k, x[k].shape, d))
    print("IDENTICAL" if worst == 0.0 else "max diff %.3g" % worst)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["run"]:
        n = int(a[a.index("--n") + 1]) if "--n" in a else 64
        rest = [v for i, v in enumerate(a[1:]) if v != "--n" and (i == 0 or a[i] != "--n")]
        run(rest[0], rest[1], rest[2:], n)
    elif a[:1] == ["compare"]:
        compare(a[1], a[2])
    else:
        print(__doc__)
