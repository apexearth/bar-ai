#!/usr/bin/env python3
"""The blocked model (BARAI_BLOCKS) loaded from a played checkpoint, before any training, against that checkpoint on
states of 160 units or fewer (Fable 12-04):

1. one block (the whole army, as tasks.blocks_at makes it at 160 or fewer): every force output must equal the
   unblocked model's bit for bit;
2. blocks of a smaller limit (48, 96): how far the force decisions move (click, kind and place argmax, member), the
   gap that training on sampled limits is to close.

    python tools/armynet/blocks_repro.py <checkpoint.pt> <game .npz> [--n 200]
"""
import os
import sys

os.environ["BARAI_BLOCKS"] = "1"
os.environ.setdefault("BARAI_ABSENT", "1")

import numpy as np  # noqa: E402
import torch  # noqa: E402

from data import Game, collate, pack_blocks  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from tasks import blocks_at  # noqa: E402

KEYS = ("act", "kind", "cells", "goal", "judge", "member", "spread", "shape", "alive")


def outputs(net, b, pack):
    with torch.no_grad():
        o = net(b["grid"], b["scal"], b["tok"], b["mask"], b["etok"], b["emask"], pack=pack)
        fo = net.forces(o["h"], o["u64"], b["force"])
    return fo


def main(a):
    ck, game = a[0], a[1]
    n_ex = int(a[a.index("--n") + 1]) if "--n" in a else 200
    d, c, layers = arch_of(ck)
    net = load_widened(ArmyNet(d, c, layers), ck, "cpu", log=lambda *_: None).eval()
    g = Game(game, neg_share=0.0)
    picks = g.examples[:: max(1, len(g.examples) // n_ex)][:n_ex]
    exact, worst, n = 0, 0.0, 0
    agree = {lim: np.zeros(4) for lim in (48, 96)}
    tot = {lim: np.zeros(4) for lim in (48, 96)}
    split = {lim: 0 for lim in (48, 96)}
    for team, f in picks:
        ex = g.example(team, f)
        if ex is None or "force" not in ex or not len(ex["tok"]) or len(ex["tok"]) > 160:
            continue
        b = collate([ex])
        m = len(ex["tok"])
        ref = outputs(net, b, None)
        joint = np.asarray(ex["force"])
        x, z = ex["tok"][:, 10].astype(np.float64), ex["tok"][:, 11].astype(np.float64)
        uid = np.arange(m)
        blk = blocks_at(joint, x, z, uid)[None]
        idx, pb = pack_blocks(blk, width=b["tok"].shape[1])
        one = outputs(net, b, (torch.as_tensor(idx), torch.as_tensor(pb)))
        same = all(torch.equal(ref[k], one[k]) for k in KEYS)
        exact += same
        worst = max(worst, max(float((ref[k] - one[k]).abs().max()) for k in KEYS))
        n += 1
        for lim in (48, 96):
            blk = blocks_at(joint, x, z, uid, limit=lim)[None]
            if blk.max() == 0:
                continue
            split[lim] += 1
            idx, pb = pack_blocks(blk, width=b["tok"].shape[1])
            o = outputs(net, b, (torch.as_tensor(idx), torch.as_tensor(pb)))
            nf = ref["act"].shape[1]
            agree[lim] += [((ref["act"] > 0) == (o["act"] > 0)).sum().item(),
                           (ref["kind"].argmax(-1) == o["kind"].argmax(-1)).sum().item(),
                           (ref["cells"].argmax(-1) == o["cells"].argmax(-1)).sum().item(),
                           ((ref["member"] > 0) == (o["member"] > 0))[b["mask"]].sum().item()]
            tot[lim] += [nf, nf, nf, m]
    print("%d states of 160 units or fewer: one block equals the unblocked model bit for bit in %d (largest "
          "difference %.3g)" % (n, exact, worst))
    for lim in (48, 96):
        r = agree[lim] / np.maximum(tot[lim], 1)
        print("  blocks of %d (%d states split), before training: forces agree on click %.3f, kind %.3f, place %.3f; units on "
              "member %.3f" % (lim, split[lim], *r))
    return 0 if exact == n else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
