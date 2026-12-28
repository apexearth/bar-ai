#!/usr/bin/env python3
"""The last lab is gone while its side plays on: how soon is a new one ordered, and begun? (12-25)
    python tools/last_lab.py players=<list of view names>[:n] ours=<glob of views> ...
A moment: a side's last finished lab dies (shot or reclaimed) after minute 3. Ordered / begun within 30, 60, 120, 240 s, of the moments whose side
still has a builder and plays on for as long (so each column has its own count). BARb's side is left out."""
import glob
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402

I, T = ex.STAT_NAMES.index, (30, 60, 120, 240)


def one(v):
    try:
        g, out = ex.Game(v), []
        raw, end0 = g.raw, int(g.ufr.max())
        fac = raw[:, I("factory")] > 0
        mob = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0)
        for t in g.players():
            if t in barb(v):
                continue
            U = g.units[g.units[:, 3] == t]
            d = U[:, 2].astype(int)
            L, end = U[fac[d]], min(end0, g.gave_up.get(t, 10 ** 9))
            o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 4] < 0)]
            o = o[fac[np.clip(-o[:, 4], 0, len(fac) - 1).astype(int)], 0]
            for r in g.dead[(g.dead[:, 3] == t) & fac[g.dead[:, 2].astype(int)] & (g.dead[:, 0] > 5400)]:
                was = L[(L[:, 1] == r[1])]
                f = r[0]
                left = L[(L[:, 0] > f) & (L[:, 0] <= f + 60) & (L[:, 9] >= 1)]
                if not len(was) or was[-1, 9] < 1 or len(left):
                    continue
                m = U[mob[d]]
                last = m[:, 0].max() if len(m) else 0
                new = L[(L[:, 0] > f) & ~np.isin(L[:, 1], L[L[:, 0] <= f][:, 1])]
                e = g.econ[(g.econ[:, 1] == t) & (g.econ[:, 0] <= f)]
                q = o[o > f - 300]
                out.append((f / 1800, (min(end, last) - f) / 30, (q[0] - f) / 30 if len(q) else 1e9, (new[0, 0] - f) / 30 if len(new) else 1e9, e[-1, 2] if len(e) else 0))
        return out
    except (KeyError, ValueError, IndexError) as err:
        return repr(err)


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        sys.exit(__doc__)
    for spec in sys.argv[1:]:
        name, p = spec.split("=", 1)
        if ".txt" in p:
            p, n = p.rsplit(".txt", 1)
            V = [x.strip() for x in open(p + ".txt", encoding="utf-8") if x.strip()]
            V = [str(ex.VIEWS / x) for x in V[::max(1, len(V) // int(n.strip(":") or 9999))] if (ex.VIEWS / x).exists()]
        else:
            V = glob.glob(p)
        with ProcessPoolExecutor(4) as pool:
            got = list(pool.map(one, V))
        R = np.array([x for g in got if not isinstance(g, str) for x in g], float).reshape(-1, 5)
        print("%s: %d games (%d failed), last lab gone %d times" % (name, len(V), sum(isinstance(g, str) for g in got), len(R)))
        for what, q in (("any", R), ("1,000 metal or more in the bank", R[R[:, 4] >= 1000])):
            print("  %-32s" % what + " | ".join("%3d s: ordered %3.0f%% begun %3.0f%% (%d)" % (s, 100 * (q[q[:, 1] >= s, 2] <= s).mean(), 100 * (q[q[:, 1] >= s, 3] <= s).mean(), (q[:, 1] >= s).sum())
                  for s in T if (q[:, 1] >= s).any()))
