#!/usr/bin/env python3
"""How often a builder's queue is wiped by an order given without shift (12-23): python tools/wipes.py <minutes> <name>=<views.txt or folder glob> ...

Before each order moment of a builder (labs left out): the buildings it had queued (Game.queue_at) and not begun. Wiped: the order goes neither behind
(shift) nor in front (meta, alt), is no remove, state or wait. Given again: how many of the wiped it orders again, same type within 200 elmos,
within 60 s, by anyone of its side. BARb's side left out."""
import glob
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


def one(a):
    p, last = a[0], a[1] * 1800
    g, n = ex.Game(p), Counter()
    c = lambda k: g.raw[:, ex.STAT_NAMES.index(k)]      # noqa: E731
    con, com = (c("buildpower") > 0) & (c("speed") > 0), c("commander") > 0
    for t in g.players():
        if "BARb" in g.teams[t].get("name", ""):
            continue
        n["sides"] += 1
        o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] <= last)]
        b = o[(o[:, 4] < 0) & (o[:, 16] >= 3)]
        r = o[con[o[:, 3].astype(int)]]
        for uid in np.unique(r[:, 2]):
            m = r[r[:, 2] == uid]
            for f in np.unique(m[:, 0]):
                k = m[m[:, 0] == f]
                q0 = k[0]
                who = "com" if com[int(q0[3])] else "con"
                n[who, "orders"] += 1
                if int(q0[5]) & (1 | 4 | 8 | 16) or q0[4] in (0, 5, 2, 1, 45, 50, 115, 145):
                    continue
                i = g.queue_at(int(uid), max(int(f) - 1, 0))
                if i is None:
                    continue
                its = [g.qitems[w] for w, _ in g.queue_runs(i)]
                its = [x for x in its if x[0] < 0]
                n[who, "bare"] += 1
                if len(its) < 2:          # the one at hand is his to drop
                    continue
                n[who, "wipes"] += 1
                n[who, "lost"] += len(its) - 1
                n[who, "by build" if q0[4] < 0 else "by move"] += 1
                for x in its[1:]:
                    n[who, "again"] += bool(((b[:, 0] >= f) & (b[:, 0] <= f + 1800) & (b[:, 4] == x[0]) & (np.hypot(b[:, 8] - x[1], b[:, 10] - x[2]) < 200)).any())
    return n


if __name__ == "__main__":
    m = float(sys.argv[1])
    with ProcessPoolExecutor(2) as pool:
        for a in sys.argv[2:]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            n = sum(pool.map(one, [(f, m) for f in files]), Counter())
            s = max(n["sides"], 1)
            print("%-15s %3d sides |" % (name, n["sides"]), " | ".join("%s: %.1f wipes a side (%.0f%% of its orders; %.0f%% by a building), %.1f queued buildings lost, %.0f%% of them ordered again" % (
                "commander" if w == "com" else "constructors", n[w, "wipes"] / s, 100 * n[w, "wipes"] / max(n[w, "orders"], 1), 100 * n[w, "by build"] / max(n[w, "wipes"], 1),
                n[w, "lost"] / s, 100 * n[w, "again"] / max(n[w, "lost"], 1)) for w in ("com", "con")), flush=True)
