#!/usr/bin/env python3
"""How builders help the labs, and what ends it (12-22: players' commanders assist the lab a third of the early game, ours do not).

    python tools/assist_check.py players [n] | <view.npz>[|team] ...

A guard on a lab shows as "repair" of the unit it makes while there is one. Per side, first 10 minutes: share of the time the commander and
the constructors help a lab (repair or guard at a finished lab of the side); guards given on labs; what the next order to that builder is: how long
after, queued with shift or in place of the guard, and of what kind."""
import glob
import sys
from collections import Counter
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index


def look(name, views):
    share, after, how, kinds, guards, sides, long_ = Counter(), [], Counter(), Counter(), Counter(), 0, []
    for v in views:
        v, only = (str(v).rsplit("|", 1) + [None])[:2] if "|" in str(v) else (str(v), None)
        g = ex.Game(v)
        raw = g.raw
        com = raw[:, I("commander")] > 0
        lab = raw[:, I("factory")] > 0
        con = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0) & ~com
        for t in g.players():
            if only is not None and t != int(only):
                continue
            sides += 1
            end = min(18000, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
            u = g.units[(g.units[:, 3] == t) & (g.units[:, 0] < end)]
            d = u[:, 2].astype(int)
            L = u[lab[d] & (u[:, 9] >= 1)]
            L = L[np.unique(L[:, 1], return_index=True)[1]] if len(L) else L
            for n, m in (("com", com), ("con", con)):
                x = u[m[d]]
                helps = np.zeros(len(x), bool)
                for y in L:
                    helps |= np.isin(x[:, 11], (25, 40)) & (x[:, 0] >= y[0]) & (np.hypot(x[:, 12] - y[4], x[:, 13] - y[5]) < 130)
                for a, b in ((1, 3), (3, 6), (6, 10)):
                    w = (x[:, 0] >= a * 1800) & (x[:, 0] < b * 1800)
                    share[n, a, b, "n"] += int(w.sum())
                    share[n, a, b, "y"] += int((helps & w).sum())
            labs = set(L[:, 1].astype(int))
            o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < end)]
            for n, m in (("com", com), ("con", con)):
                q = o[m[o[:, 3].astype(int)]]
                for i in np.flatnonzero((q[:, 4] == 25) & np.isin(q[:, 8], list(labs))):
                    guards[n] += 1
                    nx = q[i + 1:][q[i + 1:, 2] == q[i, 2]]
                    if len(nx):
                        after.append((n, (nx[0, 0] - q[i, 0]) / 30))
                        how[n, "shift" if int(nx[0, 5]) & 1 else "front" if int(nx[0, 5]) & 8 else "instead"] += 1
                        kinds[n, "build" if nx[0, 4] < 0 else {10: "move", 25: "guard", 40: "repair", 90: "reclaim"}.get(int(nx[0, 4]), "other")] += 1
    print("== %s, %d sides" % (name, sides))
    for n in ("com", "con"):
        s = "  ".join("%d-%d min %2.0f%%" % (a, b, 100 * share[n, a, b, "y"] / max(share[n, a, b, "n"], 1)) for a, b in ((1, 3), (3, 6), (6, 10)))
        a = [x for k, x in after if k == n]
        k = max(sum(v for q, v in how.items() if q[0] == n), 1)
        print("%s helps a lab: %s | guards on labs %.1f a side, next order after %.0f s (median): %s | %s" % (
            n, s, guards[n] / max(sides, 1), np.median(a) if a else -1, "  ".join("%s %.0f%%" % (q[1], 100 * v / k) for q, v in how.items() if q[0] == n),
            "  ".join("%s %.0f%%" % (q[1], 100 * v / k) for q, v in kinds.most_common() if q[0] == n)))


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        print(__doc__)
    elif a[0] == "players":
        import opening_net as on
        on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
        look("players", on.views("game", True)[:int(a[1]) if len(a) > 1 else 25])
    else:
        look("ours", a)
