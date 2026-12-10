#!/usr/bin/env python3
"""Build the history-input cache for training (todo/armynet-objectives.md 'History inputs', step 1): per game, per
side training learns from, the per-second series and the episode / game-so-far block (history.cache_game), one
.npz per recording under CACHE_DIR named by the recording's stem. Skips games already cached. Low priority, stops
for his game (yield_guard).

    BARAI_ECO=1 BARAI_ABSENT=1 python tools/armynet/history_cache.py [--workers 2] [--games N] [--check]
        [--during-his-game]   keep building while he plays, at idle priority (his 11-30 allowance for dataset work)
--check: for 3 games, history.inputs_at from the cache against Series.inputs replayed live-style, max difference.
"""
import os
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import Game, find_games  # noqa: E402
from history import cache_game, inputs_at, series_replay  # noqa: E402
from train import ROOTS  # noqa: E402

CACHE_DIR = Path(os.environ.get("BARAI_HIST_CACHE", r"G:\bar-ai-archive\history-cache"))


def cache_path(p):
    return CACHE_DIR / (Path(p).stem + ".npz")


def build(p):
    out = cache_path(p)
    if out.exists():
        return "have"
    try:
        g = Game(p)
        arrays = cache_game(g)
    except Exception as e:  # noqa: BLE001
        return "skip %s: %s" % (Path(p).name, e)
    tmp = out.with_suffix(".tmp.npz")
    np.savez_compressed(tmp, **arrays)
    os.replace(tmp, out)
    return "built"


def check(ps):
    for p in ps[:3]:
        g = Game(p)
        z = np.load(cache_path(p))
        t = sorted({t for t, _f in g.examples})[0]
        worst = 0.0
        for s, ser in series_replay(g, t):
            if s % 97 == 0:
                a = ser.inputs()
                b = inputs_at(z["rows_%d" % t], z["tail_%d" % t], s * 30)
                worst = max(worst, float(np.abs(a - b).max()))
        print("%s t%d: max |live - cache| %.2e" % (Path(p).name, t, worst), flush=True)


def main(a):
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    ps = find_games(ROOTS)
    if "--games" in a:
        ps = ps[:int(a[a.index("--games") + 1])]
    if "--check" in a:
        return check(ps)
    import yield_guard
    if "--during-his-game" in a:
        # his 11-30 word (through Fable): the dataset processing may keep running while he plays. Then the build does
        # not stop for his game; it runs at idle priority, which its pool's workers inherit
        yield_guard.start(on_game=lambda: None, priority=0x40)
    else:
        yield_guard.start()
    n = {}
    with Pool(int(a[a.index("--workers") + 1]) if "--workers" in a else 2) as pool:
        yield_guard.track(pool)
        for i, r in enumerate(pool.imap_unordered(build, ps, chunksize=1)):
            k = r.split()[0]
            n[k] = n.get(k, 0) + 1
            if k == "skip":
                print(r, flush=True)
            if (i + 1) % 50 == 0:
                print("%d of %d: %s" % (i + 1, len(ps), n), flush=True)
    print("done: %s" % n)


if __name__ == "__main__":
    main(sys.argv[1:])
