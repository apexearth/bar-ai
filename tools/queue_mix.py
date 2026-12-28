#!/usr/bin/env python3
"""What a constructor's or commander's queue of buildings looks like, and how often it is changed (12-23).

    python tools/queue_mix.py <list of paths or view names>:<n> ...      one block per list

Every 10 s to minute 10, per commander / constructor with buildings queued: how many, how many different types, how far apart from
first to last. Changes, a minute per builder: build orders added behind (shift), given at once in place of a queue of
buildings (which drops it), put in front."""
import sys
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index


def one(p):
    g = ex.Game(p)
    raw, out, ch = g.raw, [], []
    com = raw[:, I("commander")] > 0
    b = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0)
    end = min(int(g.ufr.max()), 18000)

    def builds(uid, f):
        q = g.queue_at(uid, f)
        if q is None:
            return np.zeros((0, 4))
        it = g.qitems[int(g.queues[q, 3]):int(g.queues[q, 3] + g.queues[q, 4])]
        return it[it[:, 0] < 0]
    alive = defaultdict(int)
    for f in range(900, end, 300):
        s = g.snapshot(f)
        for r in s[b[s[:, 2].astype(int)] & (s[:, 9] >= 1)]:
            who = bool(com[int(r[2])])
            alive[who] += 1
            q = builds(int(r[1]), f)
            if len(q):
                out.append((who, len(q), len(np.unique(q[:, 0])), float(np.hypot(np.ptp(q[:, 1]), np.ptp(q[:, 2])))))
    n = defaultdict(int)
    o = g.orders[(g.orders[:, 0] < end) & b[g.orders[:, 3].astype(int)] & (g.orders[:, 4] < 0)]
    seen = set()
    for r in o:
        key = int(r[0]), int(r[2])
        if key in seen:
            continue
        seen.add(key)
        who, had = bool(com[int(r[3])]), len(builds(int(r[2]), int(r[0]))) > 0
        kind = "behind" if int(r[5]) & 1 else "dropped a queue" if had else "fresh"
        n[who, kind] += 1
    return out, dict(n), dict(alive)


if __name__ == "__main__":
    for a in sys.argv[1:]:
        f, k = a.rsplit(":", 1)
        L = [x.strip().replace("\\", "/") for x in open(f) if x.strip()][:int(k)]
        with ProcessPoolExecutor(4) as p:
            R = list(p.map(one, [x if "/" in x else str(ex.VIEWS / x) for x in L]))
        print(Path(f).stem, len(L), "games")
        for who, name in ((True, "commander"), (False, "constructors")):
            q = np.array([r[1:] for x in R for r in x[0] if r[0] == who], float)
            mins = sum(x[2].get(who, 0) for x in R) / 6
            if not len(q):
                continue
            print("  %-12s has builds queued %3.0f%% of the time | queued %s | different types %s (4 or more: %.0f%%) | spread %s  (50 / 90 / 99%%)" % (
                name, 100 * len(q) / max(mins * 6, 1), *(np.percentile(q[:, 0], (50, 90, 99)).round(),), np.percentile(q[:, 1], (50, 90, 99)).round(), 100 * (q[:, 1] >= 4).mean(), np.percentile(q[:, 2], (50, 90, 99)).round()))
            print("     orders a minute each: " + ", ".join("%s %.2f" % (w, sum(x[1].get((who, w), 0) for x in R) / max(mins, 1e-9)) for w in ("fresh", "behind", "dropped a queue")))
