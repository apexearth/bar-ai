#!/usr/bin/env python3
"""Is what comes in being spent, and if not, who stands still? (12-22: in his game the AI sat on full metal from minute 6)

    python tools/float_check.py <save.pkl> <view.npz> ... | <save.pkl> players <part> <parts>
    python tools/float_check.py show <save.pkl> ...

By stage of the game, per side: share of the time metal / energy is full (95% of storage) and empty, metal spent of what came
in; of labs, nano turrets, constructors and army units the share of the time with no order at all; labs with nothing queued.
Players: held-out Isidis 1v1s.
"""
import pickle
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SPANS = ((0, 3), (3, 6), (6, 10), (10, 15), (15, 25), (25, 45))
I = ex.STAT_NAMES.index


def side(g, t):
    raw = g.raw
    still, bp = raw[:, I("speed")] <= 0, raw[:, I("buildpower")] > 0
    fac, com = raw[:, I("factory")] > 0, raw[:, I("commander")] > 0
    arm = (raw[:, I("ground_dps")] > 0) & ~still & ~com & ~bp
    end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
    e = g.econ[g.econ[:, 1] == t]
    u = g.units[(g.units[:, 3] == t) & (g.units[:, 9] >= 1)]
    d = u[:, 2].astype(int)
    out = {}
    for a, b in SPANS:
        lo, hi = a * 1800, min(b * 1800, end)
        if hi - lo < 1800:
            continue
        s = e[(e[:, 0] >= lo) & (e[:, 0] < hi)]
        w = (u[:, 0] >= lo) & (u[:, 0] < hi)
        r = [(s[:, 2] >= .95 * s[:, 3]).mean(), (s[:, 2] < 5).mean(), (s[:, 7] >= .95 * s[:, 8]).mean(), (s[:, 7] < 5).mean(),
             s[:, 6].sum() / max(s[:, 5].sum(), 1), s[:, 5].mean()]
        nano = bp & still & ~fac
        for m in (fac, nano, bp & ~still & ~com, com, arm):
            k = w & m[d]
            r += [k.sum(), (k & (u[:, 11] == -1)).sum(), len(np.unique(u[k, 1])) if m is fac else k.sum() / max(len(np.unique(u[k, 0])), 1)]    # -1: no order; a build is below -1
        # labs: is anything queued (the queue rows; a lab's own current command is not in the unit rows of every engine)
        q = [(g.queue_at(int(x[1]), int(x[0]))) for x in u[w & fac[d]][::5]]
        r += [len(q), sum(1 for k in q if k is None or int(g.queues[k, 2]) == 0)]
        out[a, b] = r
    return out


def show(files):
    R = [x for f in files for x in pickle.load(open(f, "rb"))]
    print("minutes sides | metal full empty | energy full empty | spent  income | labs nanos | no order: cons (n)  commander  army (n) | labs with nothing queued")
    for sp in SPANS:
        A = np.array([x[sp] for x in R if sp in x], float)
        if not len(A):
            continue
        m, s = A.mean(0), A.sum(0)
        z = lambda i: "%3.0f%% (%4.1f)" % (100 * s[i + 1] / max(s[i], 1), m[i + 2])  # noqa: E731
        print("%2d-%-4d %5d | %8.0f%% %4.0f%% | %9.0f%% %4.0f%% | %4.0f%% %6.1f | %4.1f %4.1f | %s %3.0f%% %s | %3.0f%%" % (
            *sp, len(A), 100 * m[0], 100 * m[1], 100 * m[2], 100 * m[3], 100 * m[4], m[5], m[8], m[11], z(12), 100 * s[16] / max(s[15], 1), z(18), 100 * s[22] / max(s[21], 1)))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] != ["show"] and not (a and a[0].endswith(".pkl")):        # it writes to the first: a view given there was overwritten (12-24)
        raise SystemExit(__doc__)
    if not a or a[0] in ("-h", "--help"):
        print(__doc__)
    elif a[0] == "show":
        show(a[1:])
    else:
        only = None
        if a[1] == "players":
            import opening_net as on
            on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
            V = on.views("game", True)[int(a[2])::int(a[3])]
        else:
            V = a[1:]
        out = []
        for v in V:
            if ":" in str(v)[3:]:
                v, only = str(v).rsplit(":", 1)
            g = ex.Game(v)
            out += [side(g, t) for t in g.players() if only is None or t == int(only)]
        pickle.dump(out, open(a[0], "wb"))
