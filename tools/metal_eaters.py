"""Where the metal goes, minutes 3-10, and what takes it while the bank is empty (12-23).  metal_eaters.py <label> <views>
Every unit's growth in its construction between two of its rows, times its metal cost, by kind; and sites open at once."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
C = ("con", "nano", "lab", "extractor", "turret", "army", "energy", "other")


def one(v):
    g = ex.Game(v)
    raw = g.raw
    bp, sp, fac = raw[:, I("buildpower")] > 0, raw[:, I("speed")] > 0, raw[:, I("factory")] > 0
    en = raw[:, I("energy_make")] + raw[:, I("wind")] + raw[:, I("tidal")] - np.minimum(raw[:, I("energy_upkeep")], 0) > 0
    gd = raw[:, I("ground_dps")] > 0
    cl = np.select([bp & sp, bp & ~sp & ~fac, fac, raw[:, I("metal_extract")] > 0, gd & ~sp, gd & sp, en], range(7), 7)
    cost = raw[:, I("metal")]
    out = []
    for t in g.players():
        end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
        T = g.units[(g.units[:, 3] == t) & (g.units[:, 0] <= end) & (g.units[:, 0] < 18300)]
        T = T[np.lexsort((T[:, 0], T[:, 1]))]
        a, b = T[:-1], T[1:]
        m = (a[:, 1] == b[:, 1]) & (a[:, 2] == b[:, 2]) & (a[:, 9] < 1) & (b[:, 0] - a[:, 0] <= 330)
        a, b = a[m], b[m]
        ec = g.econ[g.econ[:, 1] == t]
        for lo, hi in ((3, 6), (6, 10)):
            if end < hi * 1800 - 900:
                continue
            s = (b[:, 0] >= lo * 1800) & (b[:, 0] < hi * 1800)
            e = ec[(ec[:, 0] >= lo * 1800) & (ec[:, 0] < hi * 1800)]
            j = np.clip(np.searchsorted(ec[:, 0], b[s, 0]) - 1, 0, len(ec) - 1)
            dry = ec[j, 2] < 10
            d = b[s, 2].astype(int)
            w = np.maximum(b[s, 9] - a[s, 9], 0) * cost[d]
            grows = b[s, 9] - a[s, 9] > 0.002
            k = max(1, (hi - lo) * 6)
            out.append((lo, np.bincount(cl[d], w, 8), np.bincount(cl[d], w * dry, 8), np.bincount(cl[d][grows], minlength=8) / k,
                        np.bincount(cl[d][~grows], minlength=8) / k, e[:, 5].mean(), (e[:, 2] < 10).mean(), e[:, 4].sum() / e[:, 5].sum()))
    return out


if __name__ == "__main__":
    with ProcessPoolExecutor(4) as p:
        R = [s for r in p.map(one, sys.argv[2:]) for s in r]
    for lo in (3, 6):
        r = [x for x in R if x[0] == lo]
        f = lambda i, sc=1.0: "  ".join("%s %.3g" % (c, x) for c, x in zip(C, sc * np.mean([y[i] for y in r], 0)))  # noqa: E731
        s, y = np.sum([x[1] for x in r], 0), np.sum([x[2] for x in r], 0)
        print("%s from %d, %d sides: earns %.1f metal/s, bank empty %.0f%% of the time, wants/earns %.2f" % (
            sys.argv[1], lo, len(r), np.mean([x[5] for x in r]), 100 * np.mean([x[6] for x in r]), np.mean([x[7] for x in r])))
        print("   metal spent on, a side:   ", f(1))
        print("   share of it:              ", "  ".join("%s %.0f%%" % (c, x) for c, x in zip(C, 100 * s / s.sum())))
        print("   share while bank is empty:", "  ".join("%s %.0f%%" % (c, x) for c, x in zip(C, 100 * y / max(1, y.sum()))))
        print("   growing at once:          ", f(3))
        print("   begun, not growing:       ", f(4))
