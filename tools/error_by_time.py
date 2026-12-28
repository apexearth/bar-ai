#!/usr/bin/env python3
"""The held-out error by when in the game: minutes 0-5, 5-10, 10-15, 15-20, 20-30 (12-24, apexearth's idea).

    python tools/error_by_time.py make <run folder> <part i/n>      the examples, kept in <run>/by-time-<i>.pkl
    python tools/error_by_time.py <run folder> <checkpoint> ...     each checkpoint's error per period, whole and by part

Players' moments of held-out games, the same for every checkpoint. The error grows with the number of units to choose among, so periods
are compared by how a checkpoint gains on an older one, and by part; how we PLAY per period is tools/play_by_time.py."""
import pickle
import random
import sys
import time
from pathlib import Path

import numpy as np
import torch

a = sys.argv[1:]
make = a[0] == "make"
RUN = Path(a[1] if make else a[0])
sys.path.insert(0, str(RUN / "frozen/tools"))
import opening_net as on  # noqa: E402

BANDS = [(0, 5), (5, 10), (10, 15), (15, 20), (20, 30)]
PER = 3         # moments a period from each game
SECONDS = 85
if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
    if make:
        t0, (i, n) = time.time(), (int(x) for x in a[2].split("/"))
        paths = on.views("game", True)
        random.Random(5).shuffle(paths)
        out = [[] for _ in BANDS]
        s = on.Stream(paths, 0, shuffle=True, seed=12345, emphasis=False)
        for k, p in enumerate(paths[i::n]):
            if time.time() - t0 > SECONDS:
                break
            o = s.open(p, np.random.default_rng([5, i, k]))
            if not o:
                continue
            g, ms = o
            for j, (lo, hi) in enumerate(BANDS):
                out[j] += [g.example(*m) for m in [m for m in ms if lo * 1800 <= m[1] < hi * 1800][:PER]]
        out = [[(e[0].astype(np.float16),) + tuple(e[1:]) for e in q] for q in out]
        pickle.dump(out, open(RUN / ("by-time-%d.pkl" % i), "wb"))
        print("part %d: %s examples from %d games" % (i, [len(q) for q in out], k))
    else:
        parts = [pickle.load(open(p, "rb")) for p in sorted(RUN.glob("by-time-*.pkl"))]
        ex_ = [[e for q in parts for e in q[j]] for j in range(len(BANDS))]
        for ck in a[1:]:
            net = on.load_net(Path(ck) if ":" in ck else RUN / (ck + ".pt"), "cuda").eval()
            for (lo, hi), E in zip(BANDS, ex_):
                E = sorted(E, key=lambda e: len(e[0]))
                total, per = on.val_loss(net, [(lambda q=E[k:k + 16]: on.collate(q)) for k in range(0, len(E), 16)], "cuda")
                print("%-14s minutes %2d-%2d, %4d moments: error %.3f | %s" % (Path(ck).stem, lo, hi, len(E), total,
                      "  ".join("%s %.3f" % (k, per[k]) for k in ("act", "sel", "kind", "what", "cell", "tgt") if k in per)), flush=True)
            del net
            torch.cuda.empty_cache()
