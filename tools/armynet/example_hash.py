#!/usr/bin/env python3
"""Hash Game.example's arrays on one game, to prove a data.py change leaves the default inputs unchanged.

    python tools/armynet/example_hash.py <game.npz> [--n 40] [--prefix]   (--prefix: hash only the first 31 planes and
                                                                         the first 18 enemy-token extras)
"""
import hashlib
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import STAT_F, Game  # noqa: E402


def main(a):
    n = int(a[a.index("--n") + 1]) if "--n" in a else 40
    g = Game(a[0], rng=np.random.default_rng(0))
    h = hashlib.md5()
    ex_ = g.examples[:: max(1, len(g.examples) // n)][:n]
    for t, f in ex_:
        ex = g.example(t, f)
        grid, et = ex["grid"], ex["etok"]
        if "--prefix" in a:
            grid, et = grid[:31], et[:, :STAT_F + 18]
        for v in (grid, ex["tok"], np.ascontiguousarray(et), ex["scal"]):
            h.update(np.ascontiguousarray(v).tobytes())
    print("%d examples, grid %s etok width %d: %s" % (len(ex_), ex["grid"].shape, ex["etok"].shape[1], h.hexdigest()))


if __name__ == "__main__":
    main(sys.argv[1:])
