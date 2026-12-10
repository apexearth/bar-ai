#!/usr/bin/env python3
"""HT's standardisation table (the Fable session 12-01): each history input's mean and sd over random training states
(held-out games excluded), from the history cache as training reads it (history.inputs_at). model.py loads it into
buffers when BARAI_HIST_TOK is on, so the checkpoint carries the numbers it was trained with.

    python tools/armynet/hist_norm.py [--states 20000]     -> runtime/armynet/hist-norm.json
"""
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import find_games  # noqa: E402
from history import cache_path, input_names, inputs_at  # noqa: E402
from train import ROOTS, held_out  # noqa: E402

OUT = Path(__file__).resolve().parents[2] / "runtime" / "armynet" / "hist-norm.json"


def main(a):
    n = int(a[a.index("--states") + 1]) if "--states" in a else 20000
    yield_guard.set_priority(0x40)
    rng = np.random.default_rng(0)
    pool = [p for p in find_games(ROOTS) if not held_out(p) and cache_path(p).exists()]
    per = max(1, n // len(pool) + 1)
    xs = []
    for i in rng.permutation(len(pool)):
        z = np.load(cache_path(pool[i]))
        for t in sorted(int(k.split("_")[1]) for k in z.files if k.startswith("rows_")):
            rows, tails = z["rows_%d" % t], z["tail_%d" % t]
            for s in rng.integers(1, len(rows) + 1, per):
                xs.append(inputs_at(rows, tails, int(s) * 30))
        if len(xs) >= n:
            break
    x = np.array(xs[:n], np.float64)
    m, sd = x.mean(0), x.std(0)
    OUT.write_text(json.dumps({"states": len(x), "games": len(pool), "names": input_names(),
                               "mean": [round(float(v), 6) for v in m], "sd": [round(float(v), 6) for v in sd]}))
    print("%s: %d states; sd range %.4f-%.3f, %d under 0.01" % (OUT, len(x), sd.min(), sd.max(), int((sd < 0.01).sum())))


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
