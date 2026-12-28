#!/usr/bin/env python3
"""Do nano turrets stand where they can help? (12-23)

    python tools/nano_reach.py <list of paths or view names>:<n>[:<team>] ...

Per nano turret finished by minute 14, a minute after it is done (its last sight if it died sooner): is a finished lab of its side within its
build range, and how far is the nearest; how many own building sites came within its range over the next 3 minutes; and energy at the moment
it was ordered up (share of storage)."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index


def one(p, team=None):
    g = ex.Game(p)
    c = lambda n: g.raw[:, I(n)]      # noqa: E731
    fac = c("factory") > 0
    nano = (c("buildpower") > 0) & (c("speed") <= 0) & ~fac
    end, out = int(g.ufr.max()), []
    u = g.units[nano[g.units[:, 2].astype(int)]]
    for uid in np.unique(u[:, 1]):
        r = u[u[:, 1] == uid]
        d = r[r[:, 9] >= 1]
        if not len(d) or d[0, 0] > 25200 or (team is not None and int(d[0, 3]) != team):
            continue
        f0, t, x, z, rng = int(d[0, 0]), int(d[0, 3]), d[0, 4], d[0, 5], g.raw[int(d[0, 2]), I("build_range")]
        s = g.snapshot(min(f0 + 1800, end))
        labs = s[(s[:, 3] == t) & fac[s[:, 2].astype(int)] & (s[:, 9] >= 1)]
        near = np.hypot(labs[:, 4] - x, labs[:, 5] - z).min() if len(labs) else np.nan
        w = g.units[(g.units[:, 3] == t) & (g.units[:, 0] > f0) & (g.units[:, 0] <= f0 + 5400) & (g.units[:, 9] < 1)]
        w = w[c("speed")[w[:, 2].astype(int)] <= 0]
        sites = len(np.unique(w[np.hypot(w[:, 4] - x, w[:, 5] - z) <= rng, 1]))
        e = g.econ[g.econ[:, 1] == t]
        i = max(np.searchsorted(e[:, 0], r[0, 0]) - 1, 0)
        out.append((near / rng, sites, e[i, 7] / max(e[i, 8], 1)))
    return out


if __name__ == "__main__":
    for a in sys.argv[1:]:
        z = a.rsplit(".txt:", 1)
        k = z[1].split(":")
        L = [x.strip() for x in open(z[0] + ".txt") if x.strip()][:int(k[0])]
        with ProcessPoolExecutor(4) as p:
            v = np.array([r for x in p.map(one, [x if "/" in x or "\\" in x else str(ex.VIEWS / x) for x in L], [int(k[1]) if len(k) > 1 else None] * len(L)) for r in x])
        if not len(v):
            print(Path(z[0]).stem, "no nano turrets")
            continue
        ok = v[:, 0] <= 1.0
        print("%s, %d games, %d nano turrets: a lab in reach %.0f%%; nearest lab in reaches, 50 / 90%%: %s; no lab and no site in reach %.0f%%; placed with energy empty %.0f%%" % (
            Path(z[0]).stem, len(L), len(v), 100 * ok.mean(), np.nanpercentile(v[:, 0], (50, 90)).round(1), 100 * (~ok & (v[:, 1] == 0)).mean(), 100 * (v[:, 2] < 0.05).mean()))
