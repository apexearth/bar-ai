#!/usr/bin/env python3
"""Check 5 of the gym design (try-file parity) without an engine: fake decision steps through TryLog, the file back
through gym_learner.try_batch, and train.losses on it with a real model, labelled and unlabelled tokens as intended.

    python tools/armynet/trylog_check.py [--model runtime/armynet/contact3m/model.pt]
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import CHANNELS, E_TOKEN_F, G, SCALARS, TOKEN_F  # noqa: E402
from gym_learner import try_batch  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import losses  # noqa: E402
from trylog import TryLog  # noqa: E402

REPO = Path(__file__).resolve().parents[2]


def main(a):
    torch.set_num_threads(1)
    model_p = a[a.index("--model") + 1] if "--model" in a else str(REPO / "runtime" / "armynet" / "contact3m" / "model.pt")
    rng = np.random.default_rng(3)
    with tempfile.TemporaryDirectory() as td:
        bridge, out = Path(td) / "bridge", Path(td) / "tries"
        bridge.mkdir()
        tl = TryLog(out, bridge, "s1_standoff", 4)
        (bridge / "armynet_try.txt").write_text("start 1\n")
        assert tl.poll() == "start" and tl.poll() is None
        steps = 0
        for s in range(12):
            n, ne = int(rng.integers(3, 9)), int(rng.integers(0, 5))
            ex = {"grid": rng.random((CHANNELS, G, G), dtype=np.float32), "scal": rng.random(SCALARS, dtype=np.float32),
                  "tok": rng.random((n, TOKEN_F), dtype=np.float32), "etok": rng.random((ne, E_TOKEN_F), dtype=np.float32),
                  "uid": np.arange(n)}
            decided = np.zeros(n, bool) if s == 5 else rng.random(n) < 0.5
            act = rng.random(n) < 0.6
            kind = rng.integers(1, 4, n)
            cell = rng.integers(0, G * G, n)
            off = rng.random((n, 2)).astype(np.float32)
            ttgt = rng.integers(-1, max(ne, 1), n) if ne else np.full(n, -1)
            tl.record(ex, act, kind, cell, off, ttgt, decided)
            steps += int(decided.any())
        (bridge / "armynet_try.txt").write_text("end 1 objective 412.5\n")
        assert tl.poll() == "end"
        p = out / "try-1.npz"
        z = dict(np.load(p, allow_pickle=False))
        z["files"] = sorted(z)
        assert str(z["scenario"]) == "s1_standoff" and int(z["version"]) == 4 and float(z["score"]) == 412.5
        assert z["grid"].shape[0] == steps, (z["grid"].shape, steps)
        lm, mk, act_ = z["lossmask"], z["mask"], z["act"]
        assert not (act_[~lm] > 0).any(), "a label on a token the unit heads did not decide"
        assert (z["kind"][act_ > 0] >= 0).all() and (z["kind"][act_ == 0] == -1).all()
        print("file: %d steps (skipped %d without a decided unit), %d tokens, %d decided, %d orders; keys %s" % (
            steps, 12 - steps, int(mk.sum()), int((mk & lm).sum()), int((act_ > 0).sum()), z["files"]))
        b = try_batch(p, 8, __import__("random").Random(1))
        net = ArmyNet(*arch_of(model_p))
        load_widened(net, model_p, "cpu", log=lambda s_: None)
        net.train()
        loss, parts = losses(net, b, "cpu")
        loss.backward()
        assert torch.isfinite(loss), parts
        print("losses on a try batch: %s" % " ".join("%s %.3f" % kv for kv in sorted(parts.items())))
    print("try-file parity: PASS")


if __name__ == "__main__":
    main(sys.argv[1:])
