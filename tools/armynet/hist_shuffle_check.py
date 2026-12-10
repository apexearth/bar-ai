#!/usr/bin/env python3
"""Does a history checkpoint's play read its history inputs? (the Fable session 11-30). The same held-out states with
their history block replaced by the block of a state from ANOTHER game (on-distribution, unlike zeros): change in act
probability, in each unit's cell distribution (total variation), in the attack heads' probabilities; and the attack
heads' log loss with real vs shuffled history against the base rate. CPU, 2 threads, below-normal priority.

    BARAI_HIST=1 BARAI_ABSENT=1 python tools/armynet/hist_shuffle_check.py <model.pt> [--games 4] [--frames 5]
        [--ll-games 40] [--ll-frames 10] [--block base]   (base: shuffle the 10 base scalars instead, an anchor)

The first set is hist_export_check.py's (the first held-out games with a cache, frames spread past minute 3).
"""
import random
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import BASE_SCALARS, ECO_END, HIST_S, Game, collate, find_games, reveal  # noqa: E402
from history import cache_path  # noqa: E402
from model import ArmyNet, arch_of  # noqa: E402
from train import ROOTS, held_out  # noqa: E402

IN = ("grid", "scal", "tok", "mask", "etok", "emask")
SL = slice(0, BASE_SCALARS) if "--block" in sys.argv and "base" in sys.argv else slice(ECO_END, None)


def states(games, frames, reveal_seed=None):
    """reveal_seed: each state as serve's rounds show it (data.reveal, a random share of units marked as decided),
    the same draw for every model; their lossmask is then False."""
    out = []
    rr = random.Random(reveal_seed) if reveal_seed is not None else None
    for gi, p in enumerate(games):
        g = Game(p)
        fs = sorted({f for t, f in g.examples if f % 300 == 0 and f > 3 * 1800})
        fs = fs[::max(1, len(fs) // frames)][:frames]
        for f in fs:
            t = sorted({t for t, ff in g.examples if ff == f})[0]
            ex = g.example(t, f)
            out.append((gi, collate([reveal(ex, rr) if rr else ex])))
    return out


def shuffled(st):
    """Each state's history block from the next state (in a rotation) that belongs to another game."""
    n = len(st)
    blocks = []
    for i, (gi, _b) in enumerate(st):
        j = (i + 1) % n
        while st[j][0] == gi:
            j = (j + 1) % n
        blocks.append(st[j][1]["scal"][..., SL].clone())
    return blocks


def run(m, b, hist=None):
    ii = [b[k] for k in IN]
    if hist is not None:
        ii[1] = ii[1].clone()
        ii[1][..., SL] = hist
    with torch.no_grad():
        return m(*ii)


def ll(p, t):
    p = np.clip(p, 1e-6, 1 - 1e-6)
    return float(-(t * np.log(p) + (1 - t) * np.log(1 - p)).mean())


def main(a):
    def opt(name, default):
        return int(a[a.index(name) + 1]) if name in a else default
    yield_guard.set_priority(0x4000)
    torch.set_num_threads(2)
    src = a[0]
    if not HIST_S:
        raise SystemExit("BARAI_HIST=1 is not set")
    m = ArmyNet(*arch_of(src))
    m.load_state_dict(torch.load(src, map_location="cpu"))   # HT checkpoints need BARAI_HIST_TOK=1 as well
    m.eval()
    pool = [p for p in find_games(ROOTS) if held_out(p) and cache_path(p).exists()]

    st = states(pool[:opt("--games", 4)], opt("--frames", 5))
    sh = shuffled(st)
    d_act, d_cell, d_att = [], [], []
    for (gi, b), h in zip(st, sh):
        o, s = run(m, b), run(m, b, h)
        msk = b["mask"][0].numpy().astype(bool)
        pa, sa = torch.sigmoid(o["act"][0]).numpy()[msk], torch.sigmoid(s["act"][0]).numpy()[msk]
        d_act.append(np.abs(pa - sa))
        pc = torch.softmax(o["cells"][0].float(), -1).numpy()[msk]
        sc = torch.softmax(s["cells"][0].float(), -1).numpy()[msk]
        d_cell.append(0.5 * np.abs(pc - sc).sum(-1))
        d_att.append(np.abs(torch.sigmoid(o["att"][0]).numpy() - torch.sigmoid(s["att"][0]).numpy()))
    da, dc, dt = np.concatenate(d_act), np.concatenate(d_cell), np.stack(d_att)
    print("set A: %d held-out states from %d games, %d units; the %s block from another game's state" % (
        len(st), len(set(g for g, _ in st)), len(da), "base-scalar" if SL.start == 0 else "history"))
    print("| output | mean change | max change |")
    print("|---|---|---|")
    print("| act probability (per unit) | %.4f | %.4f |" % (da.mean(), da.max()))
    print("| cell distribution, total variation (per unit) | %.4f | %.4f |" % (dc.mean(), dc.max()))
    print("| att60 probability (per state) | %.4f | %.4f |" % (dt[:, 0].mean(), dt[:, 0].max()))
    print("| att120 probability (per state) | %.4f | %.4f |" % (dt[:, 1].mean(), dt[:, 1].max()), flush=True)

    st = states(pool[:opt("--ll-games", 40)], opt("--ll-frames", 10))
    sh = shuffled(st)
    real, shuf, lab = [], [], []
    for (gi, b), h in zip(st, sh):
        real.append(run(m, b)["att"][0].float().numpy())
        shuf.append(run(m, b, h)["att"][0].float().numpy())
        lab.append(b["att"][0].numpy())
    real, shuf, lab = np.stack(real), np.stack(shuf), np.stack(lab)
    sig = lambda x: 1 / (1 + np.exp(-x))  # noqa: E731
    print("set B: %d held-out states from %d games" % (len(st), len(set(g for g, _ in st))))
    print("| head | labelled | rate | base ll | real ll | shuffled ll |")
    print("|---|---|---|---|---|---|")
    for j, w in ((0, 60), (1, 120)):
        ok = ~np.isnan(lab[:, j])
        t = lab[ok, j]
        r = t.mean()
        print("| att%d | %d | %.3f | %.4f | %.4f | %.4f |" % (w, ok.sum(), r, ll(np.full_like(t, r), t),
                                                          ll(sig(real[ok, j]), t), ll(sig(shuf[ok, j]), t)))
    if lab.shape[1] > 2:
        # HT's contact share and losses over 120 s (regression heads): R2 with real and shuffled history
        print("| head | labelled | mean | | real R2 | shuffled R2 |")
        for j, name in ((2, "contact120"), (3, "lost120")):
            ok = ~np.isnan(lab[:, j])
            t = lab[ok, j]
            r2 = lambda q: 1 - ((t - q) ** 2).sum() / max(((t - t.mean()) ** 2).sum(), 1e-9)  # noqa: E731
            print("| %s | %d | %.3f | | %.4f | %.4f |" % (name, ok.sum(), t.mean(), r2(real[ok, j]), r2(shuf[ok, j])))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
