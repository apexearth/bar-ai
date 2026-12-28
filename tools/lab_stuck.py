#!/usr/bin/env python3
"""Labs left on repeat, ours against players (12-25): how long until the next order to the lab, and how much of the army metal is ground units that can only
hit aircraft while the enemy has not finished one aircraft.

    python tools/lab_stuck.py [--players 200] [--ours 100] [--from 8] [--each]      1v1s on Isidis for players; ours: newest games against BARb"""
import glob
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import approach  # noqa: E402

LO = 1800 * (int(sys.argv[sys.argv.index("--from") + 1]) if "--from" in sys.argv else 8)


def one(a):
    p, ours = a
    try:
        g = ex.Game(p)
    except Exception:
        return []
    T = [int(t) for t in g.players()]
    if len(g.start) != 2:
        return []
    out_seats = set(approach.barb(p)) if ours else set()
    c, R = ex.STAT_NAMES.index, g.raw
    k = np.array([g.sort_of(d) for d in range(len(R))])
    fly = R[:, c("fly")] > 0
    aa = (k == 5) & ~fly & (R[:, c("aa_dps")] > 0) & (R[:, c("ground_dps")] <= 0)
    end, out = int(g.econ[-1, 0]), []
    for t in g.start:
        if t in out_seats or (not ours and t not in T):
            continue
        last = min(end, int(g.gave_up.get(t, end)))
        ef = g.fin[(g.fin[:, 3] != t) & fly[g.fin[:, 2].astype(int)], 0]
        first = int(ef.min()) if len(ef) else end + 1          # the enemy's first aircraft finished
        f = g.fin[(g.fin[:, 3] == t) & (g.fin[:, 0] > LO) & (g.fin[:, 0] <= min(last, first))]
        d = f[:, 2].astype(int)
        army = R[d[k[d] == 5], 0].sum()
        o = g.orders[g.orders[:, 1] == t]
        o = o[(k[o[:, 3].astype(int)] == 0) & (o[:, 0] <= last)]
        gaps = []
        for u in np.unique(o[:, 2]):
            x = o[o[:, 2] == u]
            on = False
            fr = x[:, 0]
            dead = g.dead[g.dead[:, 1] == u, 0]
            stop = min(last, int(dead[0])) if len(dead) else last
            for i in range(len(x)):
                if x[i, 4] == 115:
                    on = x[i, 8] > 0
                nxt = fr[i + 1] if i + 1 < len(x) else stop
                if on and fr[i] > LO and nxt > fr[i] + 30:
                    gaps.append((nxt - fr[i], i + 1 < len(x)))
        out.append((Path(p).stem, t, army, R[d[aa[d]], 0].sum(), (min(last, first) - LO) / 1800, gaps))
    return out


def show(n, r, each):
    r = [x for x in r if x[4] > 2]
    if each:
        for x in sorted(r, key=lambda x: -x[3])[:12]:
            print("   %s seat %d: army %d, anti-air only %d (%.0f%%), %.0f min" % (x[0][:24], x[1], x[2], x[3], 100 * x[3] / max(x[2], 1), x[4]))
    A, B = np.array([x[2] for x in r], float), np.array([x[3] for x in r], float)
    print("%s: %d sides | army metal while the enemy has no aircraft %.0fk, anti-air only %.1f%% | sides over 20%%: %.0f%%" % (n, len(r), A.sum() / 1e3, 100 * B.sum() / A.sum(), 100 * (B > .2 * A).mean()))
    G = np.array([q for x in r for q in x[5]], float).reshape(-1, 2)
    m = G[:, 0] / 1800
    print("   labs on repeat, minutes from one order to the lab to its next (or its end): %d, middle %.2f | lab time inside a stretch of 3 min or more %.0f%%, 5 or more %.0f%%, 10 or more %.0f%%"
          % (len(m), np.median(m), *(100 * m[m >= q].sum() / m.sum() for q in (3, 5, 10))))


if __name__ == "__main__":
    opt = lambda n, d: int(sys.argv[sys.argv.index(n) + 1]) if n in sys.argv else d      # noqa: E731
    P = sorted(glob.glob("G:/bar-ai-archive/views-full/*Isidis*.npz"))
    random.Random(3).shuffle(P)
    O = sorted(glob.glob("G:/bar-ai-archive/native-smoke/202612*/view*/*.npz"), reverse=True)
    O = [p for p in O if approach.barb(p)][:opt("--ours", 100)]
    jobs = [(p, False) for p in P[:opt("--players", 200)]] + [(p, True) for p in O]
    with ProcessPoolExecutor(6) as e:
        res = list(e.map(one, jobs, chunksize=2))
    show("players", [x for j, r in zip(jobs, res) if not j[1] for x in r], "--each" in sys.argv)
    show("ours", [x for j, r in zip(jobs, res) if j[1] for x in r], "--each" in sys.argv)
