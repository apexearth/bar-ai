#!/usr/bin/env python3
"""Every hit of a recording: the X lines (replay_orders.py), one file per view in G:/bar-ai-archive/hits (12-23).

    python tools/hits.py <list of view names> [--redo]

hits [frame, attacker uid (-1 unknown), victim uid, damage], summed over the 10 frames before frame, in frame order.
game_view.py puts the same table into views made from 12-23 on; examples.Game reads either."""
import gzip
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

OUT, RECS = Path("G:/bar-ai-archive/hits"), Path("G:/bar-ai-archive/public-replays/recordings")


def parse(path):
    with gzip.open(path, "rb") as f:
        rows = [ln[2:].split() for ln in f if ln[:2] == b"X "]
    h = np.array(rows, np.float32).reshape(-1, 4)
    return h[np.argsort(h[:, 0], kind="stable")]


def one(name):
    try:
        h = parse(RECS / Path(name).stem / "orders.txt.gz")
    except (OSError, EOFError, ValueError) as e:
        return name, "%s: %s" % (type(e).__name__, e)
    tmp = OUT / (Path(name).stem + ".tmp.npz")
    np.savez_compressed(tmp, hits=h)
    tmp.replace(OUT / name)
    return name, len(h)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    todo = [x.strip() for x in open(sys.argv[1]) if x.strip()]
    todo = [x for x in todo if "--redo" in sys.argv or not (OUT / x).exists()]
    with ProcessPoolExecutor(5) as p:
        got = list(p.map(one, todo, chunksize=4))
    print(len(got), "games,", sum(n for _, n in got if isinstance(n, int)), "hits; failed", [g for g in got if not isinstance(g[1], int)][:5])
