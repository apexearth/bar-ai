#!/usr/bin/env python3
"""How far forward commanders stand, and what they are doing there (12-23).

    python tools/com_forward.py <list of paths or view names>:<n> | <view.npz> ...

Per minute 3 to 14, per side: the commander's place on the line from its start (0) to the enemy commander's start (1), 50 / 75 / 90%; the
share beyond 0.4; and of commanders beyond 0.4, how many have own army worth half a commander or more within 700. Then
the commanders lost, a side-hour, and where. 1v1 games only."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index


def one(p):
    g = ex.Game(p)
    raw = g.raw
    com, fight = raw[:, I("commander")] > 0, (raw[:, I("speed")] > 0) & (raw[:, I("ground_dps")] > 0) & (raw[:, I("buildpower")] <= 0)
    s = g.snapshot(300)
    st = {int(r[3]): r[4:6] for r in s if com[int(r[2])]}
    if len(st) != 2:
        return [], [], 0
    out, lost, end = [], [], int(g.ufr.max())
    foe = dict(zip(st, list(st)[::-1]))

    def place(t, xy):
        d = st[foe[t]] - st[t]
        return float((xy - st[t]) @ d / (d @ d))
    for m in range(3, min(end // 1800, 14) + 1):
        s = g.snapshot(m * 1800)
        for r in s[com[s[:, 2].astype(int)]]:
            t = int(r[3])
            a = s[(s[:, 3] == t) & fight[s[:, 2].astype(int)] & (np.hypot(s[:, 4] - r[4], s[:, 5] - r[5]) < 700)]
            out.append((m, place(t, r[4:6]), raw[a[:, 2].astype(int), 0].sum() / raw[int(r[2]), 0]))
    for r in g.dead[com[g.dead[:, 2].astype(int)]]:
        lost.append((r[0] / 1800, place(int(r[3]), r[4:6].astype(float))))
    return out, lost, 2 * end / 108000


if __name__ == "__main__":
    for a in sys.argv[1:]:
        f, k = (a, 1) if a.endswith(".npz") else a.rsplit(":", 1)
        L = [f] if a.endswith(".npz") else [x.strip() for x in open(f) if x.strip()][:int(k)]
        with ProcessPoolExecutor(4) as p:
            R = list(p.map(one, [x if "/" in x or "\\" in x else str(ex.VIEWS / x) for x in L]))
        v, lost = np.array([r for x in R for r in x[0]]), np.array([r for x in R for r in x[1]]).reshape(-1, 2)
        print("%s, %d games" % (Path(f).stem[:60], len(L)))
        for lo, hi in ((3, 5), (6, 8), (9, 11), (12, 14)):
            q = v[(v[:, 0] >= lo) & (v[:, 0] <= hi)]
            if len(q):
                far = q[q[:, 1] > 0.4]
                print("  minutes %2d-%2d n %3d | forward %s | beyond 0.4: %3.0f%%, of those with army by it %3.0f%%" % (lo, hi, len(q), np.percentile(q[:, 1], (50, 75, 90)).round(2), 100 * (q[:, 1] > 0.4).mean(), 100 * (far[:, 2] >= 0.5).mean() if len(far) else 0))
        print("  commanders lost %d, %.1f a side-hour, at %s forward" % (len(lost), len(lost) / max(sum(x[2] for x in R), 1e-9), np.percentile(lost[:, 1], (25, 50, 75)).round(2) if len(lost) else "-"))
