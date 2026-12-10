#!/usr/bin/env python3
"""A history-input checkpoint against its ONNX export, on held-out games with the cached history inputs (the Fable
session 11-30: the H judge's preparation). CPU, 2 threads, below-normal priority.

    BARAI_HIST=1 BARAI_ABSENT=1 python tools/armynet/hist_export_check.py <model.pt> <onnx dir> [--games 4] [--frames 5]

Prints: whether the checkpoint's tensors match the model built under this environment one for one; per output of the
main graph, the largest difference ONNX vs PyTorch; act probability difference, kind and cell argmax agreement; and how
far the history inputs move act (the same states with the history block zeroed), so a dead projection shows.
Without BARAI_HIST it checks a checkpoint trained without history (H0) the same way, less the history lines.
"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import BASE_SCALARS, ECO_END, HIST_S, Game, collate, find_games  # noqa: E402
from export_onnx import MAIN_OUT  # noqa: E402
from history import cache_path  # noqa: E402
from model import ArmyNet, arch_of  # noqa: E402
from train import ROOTS, held_out  # noqa: E402

IN = ("grid", "scal", "tok", "mask", "etok", "emask")


def main(a):
    def opt(name, default):
        return a[a.index(name) + 1] if name in a else default
    yield_guard.set_priority(0x4000)
    torch.set_num_threads(2)
    src, folder = a[0], Path(a[1])
    m = ArmyNet(*arch_of(src))
    state = torch.load(src, map_location="cpu")
    mine = m.state_dict()
    missing = sorted(set(mine) - set(state))
    extra = sorted(set(state) - set(mine))
    shape = sorted(k for k in set(mine) & set(state) if tuple(mine[k].shape) != tuple(state[k].shape))
    print("tensors: checkpoint %d, model %d; missing %s, unexpected %s, shape %s" % (
        len(state), len(mine), missing or "none", extra or "none", shape or "none"))
    if missing or extra or shape:
        return 1
    m.load_state_dict(state)
    m.eval()
    print("scalars: base %d, economy %d, history %d" % (BASE_SCALARS, ECO_END - BASE_SCALARS, HIST_S))

    import onnxruntime as ort
    so = ort.SessionOptions()
    so.intra_op_num_threads = 2
    sess = ort.InferenceSession(str(folder / "main.onnx"), so, providers=["CPUExecutionProvider"])

    games = [p for p in find_games(ROOTS) if held_out(p) and cache_path(p).exists()][:int(opt("--games", "4"))]
    worst = {k: 0.0 for k in MAIN_OUT}
    d_act, kind_same, cell_same, n_tok, hist_move, known = [], 0, 0, 0, [], 0
    n = 0
    for p in games:
        g = Game(p)
        fs = sorted({f for t, f in g.examples if f % 300 == 0 and f > 3 * 1800})
        fs = fs[::max(1, len(fs) // int(opt("--frames", "5")))][:int(opt("--frames", "5"))]
        for f in fs:
            t = sorted({t for t, ff in g.examples if ff == f})[0]
            b = collate([g.example(t, f)])
            ii = tuple(b[k] for k in IN)
            known += int(HIST_S > 0 and float(ii[1][0, -1]) > 0.5)
            with torch.no_grad():
                o = m(*ii)
                z = list(ii)
                z[1] = ii[1].clone()
                z[1][..., ECO_END:] = 0
                o0 = m(*z) if HIST_S else o
            r = sess.run(None, {k: v.numpy() for k, v in zip(IN, ii)})
            for i, k in enumerate(MAIN_OUT):
                worst[k] = max(worst[k], float(np.abs(r[i] - o[k].numpy()).max()))
            pa = 1 / (1 + np.exp(-r[1][0]))
            pt = torch.sigmoid(o["act"][0]).numpy()
            live = np.ones(len(pa), bool)  # one state a batch: no padding
            d_act.append(float(np.abs(pa - pt)[live].max()))
            kind_same += int((r[2][0].argmax(-1) == o["kind"][0].numpy().argmax(-1))[live].sum())
            cell_same += int((r[3][0].argmax(-1) == o["cells"][0].numpy().argmax(-1))[live].sum())
            n_tok += int(live.sum())
            hist_move.append(float(np.abs(pt - torch.sigmoid(o0["act"][0]).numpy())[live].mean()))
            n += 1
        print("%s: %d states" % (Path(p).name, len(fs)), flush=True)
    print("held-out games %d, states %d (history known in %d), units %d" % (len(games), n, known, n_tok))
    print("onnx vs pytorch, largest difference: %s" % {k: round(v, 6) for k, v in worst.items()})
    print("act probability: largest difference %.2e; kind argmax same %d of %d; cell argmax same %d of %d" % (
        max(d_act), kind_same, n_tok, cell_same, n_tok))
    if HIST_S:
        print("history block zeroed: mean |change| in act probability %.4f (state mean), largest state %.4f" % (
            float(np.mean(hist_move)), max(hist_move)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
