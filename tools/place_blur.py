#!/usr/bin/env python3
"""Does the model draw places farther off than the player did, at the player's own moments? (12-23: ours line builds up 1.5-2x as far apart)

    python tools/place_blur.py <model.pt> <label> <max per group a side> heldout [n] | <view.npz> ...

For build orders to commanders and constructors (what and how given as they were): the distance from the end of the builder's queue (shift) or
from the builder (now), of the real place and of places drawn from the model (cell, then 64-square, then 16-square; 4 draws).
heldout: n Isidis 1v1s the model was not trained on (10)."""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

I = ex.STAT_NAMES.index
DRAWS = 4
KEEP = (1.0, .98, .95, .9, .8)      # drawn from the likeliest places that together hold this share of the chance


def heldout(n):
    names = [ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if ln.strip()]
    return [str(ex.VIEWS / x) for x in names if on.held_out(ex.VIEWS / x, "game")][:n]


def moments(g, t, com_or_con, mex):
    """{(how, what): [(frame asked, group, n, base place)]} of side t's build orders to builders."""
    dec, todo = g.decisions(t, min(int(g.ufr.max()), 18000)), {}
    for f, (nf, grp, n) in zip(on.Stream.asked(dec), dec):
        r = grp[0]
        if r[4] >= 0 or r[16] < 3 or not com_or_con[int(r[3])]:
            continue
        u = g.units[(g.units[:, 1] == r[2]) & (g.units[:, 0] <= nf) & (g.units[:, 0] > nf - 330)]
        if not len(u):
            continue
        j = g.queue_at(int(r[2]), nf)
        it = g.qitems[int(g.queues[j, 3]):int(g.queues[j, 3]) + int(g.queues[j, 4])] if j is not None else np.zeros((0, 4))
        pl = it[(it[:, 0] < 0) & (it[:, 1] != 0)][:, 1:3]
        shift = int(r[5]) & 1
        base = pl[-1] if shift and len(pl) else u[-1, 4:6]
        todo.setdefault(("shift" if shift else "now", "extractor" if mex[int(-r[4])] else "other"), []).append((f, grp, n, base))
    return todo


def top(p, keep):
    """p with the least likely choices beyond `keep` of the chance left out."""
    if keep >= 1:
        return p
    v, i = p.sort(1, descending=True)
    v = v * (v.cumsum(1) - v < keep)
    return torch.zeros_like(p).scatter(1, i, v)


def draw(net, b, keep=1.0, first=None):
    """One place per example of batch b, drawn as play does (keep = 1)."""
    o = len(ex.KINDS) + ex.NSTAT
    q = dict(b)
    c = q["cell"] = torch.multinomial(top(torch.softmax(first["cell"], 1), keep), 1)[:, 0]
    fi = q["fine"] = torch.multinomial(top(torch.softmax(net(q)["fine"], 1), keep), 1)[:, 0]
    fr = torch.multinomial(top(torch.softmax(net(q)["finer"], 1), keep), 1)[:, 0]
    xy = b["tok"][torch.arange(len(c)), c, o:o + 2] * 8192 - ex.CELL / 2
    return xy + torch.stack([fi % 8, fi // 8], 1) * 64 + torch.stack([fr % 4, fr // 4], 1) * 16 + 8


def main(model, label, most, views):
    torch.set_num_threads(6)
    torch.manual_seed(1)
    net = on.load_net(model, "cpu")
    rng, res = np.random.default_rng(1), {}
    for p in views:
        g = ex.Game(p)
        raw = g.raw
        bld = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0)
        for t in g.players():
            for k, L in moments(g, t, bld, raw[:, I("metal_extract")] > 0).items():
                L = [L[i] for i in rng.permutation(len(L))[:most]]
                for a in range(0, len(L), 8):
                    part = L[a:a + 8]
                    b = on.collate([g.example(t, f, grp, n) for f, grp, n, _ in part], ctx=False)
                    real = torch.tensor(np.array([[x[1][0][8], x[1][0][10]] for x in part]), dtype=torch.float32)
                    base = torch.tensor(np.array([x[3] for x in part]), dtype=torch.float32)
                    with torch.no_grad():
                        first = net(b)
                        for keep in [x for x in KEEP for _ in range(DRAWS)]:
                            xy = draw(net, b, keep, first)
                            res.setdefault((*k, keep), []).extend(zip((real - base).norm(dim=1).tolist(), (xy - base).norm(dim=1).tolist(),
                                                             (xy - real).norm(dim=1).tolist()))
    for k, v in sorted(res.items()):
        v = np.array(v)
        print("%-8s %-5s %-9s keep %.2f n %4d | real: half within %4.0f, 75%% %4.0f, 90%% %4.0f | drawn: %4.0f, %4.0f, %4.0f | drawn within 100 of the real one %2.0f%%" % (
            label, *k, len(v) // DRAWS, *np.percentile(v[:, 0], (50, 75, 90)), *np.percentile(v[:, 1], (50, 75, 90)), 100 * (v[:, 2] < 100).mean()))


if __name__ == "__main__":
    if len(sys.argv) < 5:
        print(__doc__)
        raise SystemExit
    V = heldout(int(sys.argv[5]) if len(sys.argv) > 5 else 10) if sys.argv[4] == "heldout" else sys.argv[4:]
    main(sys.argv[1], sys.argv[2], int(sys.argv[3]), V)
