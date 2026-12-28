#!/usr/bin/env python3
"""How commanders die (12-23): python tools/com_deaths.py <name>=<views.txt or folder glob> ...

Per death by an enemy: seconds from the first of the hits that led to it (no gap over 5 s) to the end; whether in that time it
got an order to a place further from the enemies hitting it; what it was doing; how far from its start; own armed units within 800.
And the whole fall (12-24): from the last second it had over 90% health to its death: how far it walked, orders to it. STOOD: 5 s or more of that and under
60 elmos walked. FROZEN: stood, and not one order to it. --each prints every death; --keep adds a line per name to KEEP, so versions can be compared."""
import glob
import json
import sys
import time
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

KEEP = Path("G:/bar-ai-archive/com-deaths.jsonl")


def one(p):
    g, out = ex.Game(p), []
    c = lambda n: g.raw[:, ex.STAT_NAMES.index(n)]      # noqa: E731
    com, armed = c("commander") > 0, (c("speed") > 0) & (c("ground_dps") > 0) & (c("buildpower") <= 0)
    sides = g.players()
    for d in g.dead:
        uid, t, f = int(d[1]), int(d[3]), int(d[0])
        if not com[int(d[2])] or t not in sides or int(d[6]) in (t, -1):
            continue
        h = g.hits[(g.hits[:, 2] == uid) & (g.hits[:, 0] <= f + 10) & (g.hits[:, 0] > f - 3600)]
        if not len(h):
            continue
        i = len(h) - 1
        while i > 0 and h[i, 0] - h[i - 1, 0] <= 150:
            i -= 1
        f0, by = int(h[i, 0]), np.unique(h[i:, 1])
        u = g.units[(g.units[:, 1] == uid) & (g.units[:, 0] <= f)]
        a = u[u[:, 0] <= f0][-1:] if (u[:, 0] <= f0).any() else u[:1]
        e = g.units[np.isin(g.units[:, 1], by) & (np.abs(g.units[:, 0] - f0) < 300)]
        at = a[0, 4:6]
        o = g.orders[(g.orders[:, 2] == uid) & (g.orders[:, 0] >= f0) & (g.orders[:, 0] <= f)]
        away = False
        if len(e):
            foe = e[:, 4:6].mean(0)
            for q in o[(o[:, 16] >= 3) & (o[:, 4] >= 0)]:
                away |= np.hypot(*(q[[8, 10]] - foe)) > np.hypot(*(at - foe)) + 100
        s = g.snapshot(f0)
        near = s[(s[:, 3] == t) & armed[s[:, 2].astype(int)]]
        cmd = int(a[0, 11])
        hp = u[:, 8] / (c("health")[int(d[2])] if u[:, 8].max() > 1.5 else 1)
        w = u[np.nonzero(hp > .9)[0][-1]:] if (hp > .9).any() else u[-1:]
        fall, walk = (f - w[0, 0]) / 30, float(np.hypot(*np.diff(w[:, 4:6], axis=0).T).sum())
        told = len(np.unique(g.orders[(g.orders[:, 2] == uid) & (g.orders[:, 0] >= w[0, 0]) & (g.orders[:, 0] <= f), 0]))
        out.append(((f - f0) / 30, away, len(np.unique(o[:, 0])), "nothing" if cmd in (0, -1) else "building" if cmd < 0 else "walking" if cmd in (10, 16, 15) else "other",
                    float(np.hypot(*(at - np.array(g.start.get(t, at))))), int((np.hypot(*(near[:, 4:6] - at).T) < 800).sum()) if len(near) else 0, a[0, 8], f / 1800, fall, walk, told, t, Path(p).parent.parent.name if "views" not in str(p) else Path(p).stem))
    return len(sides), out


if __name__ == "__main__":
    with ProcessPoolExecutor(3) as pool:
        for a in [x for x in sys.argv[1:] if x[:2] != "--"]:
            name, src = a.split("=", 1)
            files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
            r = list(pool.map(one, files))
            D, n = [x for _, v in r for x in v], sum(s for s, _ in r)
            if not D:
                print(name, n, "sides, none")
                continue
            q = lambda i: np.median([x[i] for x in D])      # noqa: E731
            print("%-15s %3d sides, %d commanders lost, minute %.0f: from the first hit to the end %.0f s; told to get away %.0f%%, orders in that time %.0f; was %s; %.0f from its start; own army near %.0f; health at the first hit %.0f%%" % (
                name, n, len(D), q(7), q(0), 100 * np.mean([x[1] for x in D]), q(2), dict(Counter(x[3] for x in D).most_common()), q(4), q(5), 100 * q(6)), flush=True)
            stood = [x for x in D if x[8] >= 5 and x[9] < 60]
            frozen = [x for x in stood if not x[10]]
            print("    from 90%% health to dead: %.0f s, walked %.0f, %.0f orders | STOOD %d of %d (%.0f%%), FROZEN %d" % (q(8), q(9), q(10), len(stood), len(D), 100 * len(stood) / len(D), len(frozen)))
            for x in D if "--each" in sys.argv else stood if len(stood) < 12 else []:
                print("      %s side %d min %.1f: %.0f s, walked %.0f, %d orders, was %s%s" % (x[12][:60], x[11], x[7], x[8], x[9], x[10], x[3], "  FROZEN" if x in frozen else "  STOOD" if x in stood else ""))
            if "--keep" in sys.argv:
                with open(KEEP, "a") as fh:
                    fh.write(json.dumps({"when": time.strftime("%m-%d %H:%M"), "name": name, "sides": n, "deaths": len(D), "stood": len(stood), "frozen": len(frozen), "fall_s": round(float(q(8)), 1), "walked": round(float(q(9)))}) + "\n")
