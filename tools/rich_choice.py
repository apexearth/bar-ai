#!/usr/bin/env python3
"""What a side tells its builders to build with metal to spare: every single building press, by how full the metal bank was (12-26: ours sat on a full bank with one lab).
    python tools/rich_choice.py <name>=<view>[@seat][,<view>[@seat] ...] ... [--from 4] [--to 15]        no network, counts only
Also: of the seconds with the bank over 80% full, how long until the next lab was ordered, and how often any was within two minutes."""
import os, sys
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent)); import examples as ex
NAMES = ("lab", "energy", "extractor", "converter", "nano", "turret", "store", "other"); c = ex.STAT_NAMES.index; BANDS = ((0, .2), (.2, .8), (.8, 9))


def one(a):
    v, lo, hi = a; p, _, seat = v.partition("@"); g = ex.Game(p); R = g.raw; out = np.zeros((3, len(NAMES) + 2)); wait, held = [], []
    kind = lambda d: 2 if R[d, c("metal_extract")] > 0 else {0: 0, 1: 3, 2: 1, 4: 4, 6: 5}.get(int(g.sort_of(d)), 7)      # noqa: E731
    for t in ([int(seat)] if seat else g.players()):
        e = g.econ[g.econ[:, 1] == t]; full = lambda f: e[min(np.searchsorted(e[:, 0], f), len(e) - 1), 2] / max(e[min(np.searchsorted(e[:, 0], f), len(e) - 1), 3], 1)      # noqa: E731
        end = min(hi * 1800, e[-1, 0]); labs = []
        for f, grp, _ in g.decisions(t, 1 << 30):
            if grp is None: continue
            r = grp[0]
            if r[4] >= 0 or r[16] < 3 or R[int(r[3]), c("factory")] > 0: continue
            k = kind(int(-r[4]))
            if k == 0: labs.append(f)
            if lo * 1800 <= f < end: out[[i for i, (x, y) in enumerate(BANDS) if x <= full(f) < y][0], k] += 1
        q = e[(e[:, 0] >= lo * 1800) & (e[:, 0] < end)]; s = q[:, 2] / np.maximum(q[:, 3], 1)
        for i, (x, y) in enumerate(BANDS): out[i, -2] += ((s >= x) & (s < y)).sum() / 60
        out[0, -1] += 1
        fac = R[:, c("factory")] > 0; rich = q[s >= .8, 0]
        for h in range(int(lo * 1800), int(end), 450):
            if full(h) < .8: continue
            w = g.snapshot(h); n = (fac[w[:, 2].astype(int)] & (w[:, 3] == t) & (w[:, 9] >= 1)).sum(); m = sum(h <= x < h + 450 for x in labs)
            held.append((min(n, 3), m))
        for f in q[s >= .8, 0]:
            n = [x for x in labs if f <= x < f + 3600]; wait.append(len(n) > 0)
    return out, wait, held


if __name__ == "__main__":
    a = sys.argv[1:]; lo, hi = (float(a[a.index(k) + 1]) if k in a else d for k, d in (("--from", 4.), ("--to", 15.)))
    with ProcessPoolExecutor(4) as pool:
        for x in a:
            if "=" not in x: continue
            n, v = x.split("=", 1); V = open(v[1:], encoding="utf-8").read().split("\n") if v[:1] == "+" else v.split(","); V = [q for q in V if q]
            S = list(pool.map(one, [(q, lo, hi) for q in V])); m = sum(s[0] for s in S); w = [z for s in S for z in s[1]]
            print("%s: %d sides, minutes %g-%g" % (n, m[0, -1], lo, hi))
            for i, b in enumerate(("bank under 20%", "20 to 80%", "over 80%")):
                k = m[i, :len(NAMES)]; print("   %-15s %5.0f minutes, %5.0f presses (%.1f a minute): %s" % (b, m[i, -2], k.sum(), k.sum() / max(m[i, -2], .1), "  ".join("%s %.1f%%" % (z, 100 * y / max(k.sum(), 1)) for z, y in zip(NAMES, k))))
            H = np.array([z for s in S for z in s[2]] or [(0, 0)])
            print("   bank over 80%, by finished labs standing: " + "   ".join("%s: %.0f%% of the time, %.2f lab orders a minute" % (("none", "one", "two", "three or more")[i], 100 * np.mean(H[:, 0] == i), H[H[:, 0] == i, 1].mean() * 4) for i in range(4) if (H[:, 0] == i).any()))
            print("   with the bank over 80%%: a lab ordered within two minutes %.0f%% of the time (%d seconds)" % (100 * np.mean(w) if w else 0, len(w)))
