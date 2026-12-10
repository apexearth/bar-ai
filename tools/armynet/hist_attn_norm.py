#!/usr/bin/env python3
"""How much of a unit's state does HT's history account for? (the Fable session 12-01.) On the shuffle check's held-out
set B (40 games, 10 states each), per unit: the norm of the history cross-attention's output over the norm of the unit
embedding it is added to; the map cross-attention's the same way, for scale; and the part that depends on the history
(the output with real minus with shuffled history, hist_shuffle_check.py's other-game blocks). Mean and quartiles
over units.

    BARAI_HIST=1 BARAI_HIST_TOK=1 BARAI_ABSENT=1 python tools/armynet/hist_attn_norm.py <HT model.pt>
"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import find_games  # noqa: E402
from history import cache_path  # noqa: E402
from model import ArmyNet, arch_of  # noqa: E402
from train import ROOTS, held_out  # noqa: E402
import hist_shuffle_check as hs  # noqa: E402


def main(a):
    yield_guard.set_priority(0x4000)
    torch.set_num_threads(2)
    m = ArmyNet(*arch_of(a[0]))
    m.load_state_dict(torch.load(a[0], map_location="cpu"))
    m.eval()
    cap = {}

    def hook(name):
        def f(mod, args, out):
            cap[name] = (args[0].detach(), out[0].detach())
        return f
    m.cross_h.register_forward_hook(hook("history"))
    m.cross.register_forward_hook(hook("map"))
    pool = [p for p in find_games(ROOTS) if held_out(p) and cache_path(p).exists()]
    r = {"history": [], "map": [], "history, real minus shuffled": []}
    n = 0
    st = hs.states(pool[:40], 10)
    for (gi, b), sh in zip(st, hs.shuffled(st)):
        hs.run(m, b, sh)
        o_sh = cap["history"][1]
        hs.run(m, b)
        msk = b["mask"][0].numpy().astype(bool)
        for k in ("history", "map"):
            h, o = cap[k]
            r[k].append((o[0].norm(dim=-1) / h[0].norm(dim=-1).clamp(min=1e-6)).numpy()[msk])
        h, o = cap["history"]
        r["history, real minus shuffled"].append(
            ((o - o_sh)[0].norm(dim=-1) / h[0].norm(dim=-1).clamp(min=1e-6)).numpy()[msk])
        n += 1
    print("%s: %d held-out states, %d units" % (Path(a[0]).name, n, sum(len(x) for x in r["history"])))
    for k, v in r.items():
        v = np.concatenate(v)
        print("%s cross-attention output / unit embedding: mean %.4f, quartiles %.4f %.4f %.4f, max %.4f" % (
            k, v.mean(), *np.percentile(v, (25, 50, 75)), v.max()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
