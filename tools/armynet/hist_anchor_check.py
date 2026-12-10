#!/usr/bin/env python3
"""An anchor for hist_shuffle_check.py's cell change: on the same held-out states, the cell distribution's total
variation and the act probability change between two checkpoints (e.g. H against G2, each with its own real inputs).

    BARAI_HIST=1 BARAI_ABSENT=1 python tools/armynet/hist_anchor_check.py <a.pt> <b.pt> [--games 4] [--frames 5] [--reveal]
"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from hist_shuffle_check import run, states  # noqa: E402
from history import cache_path  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, held_out  # noqa: E402
from data import find_games  # noqa: E402


def main(a):
    def opt(name, default):
        return int(a[a.index(name) + 1]) if name in a else default
    yield_guard.set_priority(0x4000)
    torch.set_num_threads(2)
    ms = []
    for src in a[:2]:
        m = ArmyNet(*arch_of(src))
        load_widened(m, src, "cpu", log=lambda *_: None)
        m.eval()
        ms.append(m)
    pool = [p for p in find_games(ROOTS) if held_out(p) and cache_path(p).exists()]
    # --reveal: also the same states as serve's rounds show them (a random share marked decided, one draw for both
    # models), scored on the units still to decide
    for rs in (None, 0) if "--reveal" in a else (None,):
        st = states(pool[:opt("--games", 4)], opt("--frames", 5), reveal_seed=rs)
        da, dc = [], []
        for _g, b in st:
            o, s = run(ms[0], b), run(ms[1], b)
            msk = (b["mask"] & b["lossmask"])[0].numpy().astype(bool)
            da.append(np.abs(torch.sigmoid(o["act"][0]).numpy() - torch.sigmoid(s["act"][0]).numpy())[msk])
            pc = torch.softmax(o["cells"][0].float(), -1).numpy()[msk]
            sc = torch.softmax(s["cells"][0].float(), -1).numpy()[msk]
            dc.append(0.5 * np.abs(pc - sc).sum(-1))
        da, dc = np.concatenate(da), np.concatenate(dc)
        print("%s%d states, %d units: act probability mean %.4f max %.4f; cell TV mean %.4f max %.4f" % (
            "revealed: " if rs is not None else "", len(st), len(da), da.mean(), da.max(), dc.mean(), dc.max()))


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
