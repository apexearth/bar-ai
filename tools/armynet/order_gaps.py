#!/usr/bin/env python3
"""How long a unit keeps an order before its next one, in the training recordings (players) and in our games (the
army model, from the DLL's order trace). Gaps between successive decisions of one unit, in seconds: quartiles, the
share under 1 s, and the same for gaps under 60 s (a unit left alone for minutes is not "keeping" an order).

    python tools/armynet/order_gaps.py --players [--games 300]
    python tools/armynet/order_gaps.py --ours <match dir> --team <t> [<match dir> --team <t> ...]
"""
import glob
import re
import sys
from pathlib import Path

import numpy as np

MOVE = 300.0
ROOTS = ["G:/bar-ai-archive/public-replays/recordings", "G:/bar-ai-archive/replay-orders"]


def report(name, gaps):
    g = np.asarray(gaps, dtype=np.float64)
    if g.size == 0:
        print("%s: no gaps" % name)
        return
    q = np.percentile(g, [25, 50, 75])
    s = g[g < 60.0]
    qs = np.percentile(s, [25, 50, 75]) if s.size else [0, 0, 0]
    print("%s: %d gaps; quartiles %.2f / %.2f / %.2f s; under 1 s %.0f%%, under 3 s %.0f%% | gaps under 60 s (%d): "
          "%.2f / %.2f / %.2f s" % (name, g.size, q[0], q[1], q[2], 100 * np.mean(g < 1.0), 100 * np.mean(g < 3.0),
                                     s.size, qs[0], qs[1], qs[2]))


def moved_gaps(rows):
    """rows: (unit, frame, x, z) in time order per unit; the time until the target moves more than MOVE elmos."""
    out, start = [], {}
    for u, f, x, z in rows:
        s = start.get(u)
        if s is None:
            start[u] = (f, x, z)
        elif (x - s[1]) ** 2 + (z - s[2]) ** 2 > MOVE * MOVE:
            out.append((f - s[0]) / 30.0)
            start[u] = (f, x, z)
    return out


def players(n):
    files = []
    for r in ROOTS:
        files += sorted(glob.glob(str(Path(r) / "*" / "*.npz")))
    rng = np.random.default_rng(1)
    if len(files) > n:
        files = list(rng.choice(files, n, replace=False))
    gaps, moved, games = [], [], 0
    for p in files:
        try:
            z = np.load(p)
            d = z["decisions"]
            teams = z["teams"]
        except Exception:
            continue
        if d.size == 0:
            continue
        games += 1
        human = {int(t[0]) for t in teams if len(t) > 2 and int(t[2]) == 0} if teams.ndim == 2 else None
        order = np.lexsort((d[:, 0], d[:, 3]))
        d = d[order]
        same = (d[1:, 3] == d[:-1, 3]) & (d[1:, 2] == d[:-1, 2])
        if human:
            same &= np.isin(d[1:, 2], list(human))
        gaps.extend(((d[1:, 0] - d[:-1, 0])[same] / 30.0).tolist())
        keep = np.isin(d[:, 2], list(human)) if human else np.ones(len(d), bool)
        moved.extend(moved_gaps((int(r[3]) * 100 + int(r[2]), r[0], r[5], r[6]) for r in d[keep]))
    report("players (%d games)" % games, gaps)
    report("players, until the target moves > %.0f" % MOVE, moved)


def ours(pairs):
    gaps, moved = [], []
    for match, team in pairs:
        last, rows = {}, []
        for ln in (Path(match) / "infolog.txt").open(errors="replace"):
            m = re.search(r"apex: ord t=(\d+) u=(\d+) \S+ f=(\d+) src=(other|attack|patrol) kind=\S+ to=(-?\d+),(-?\d+)", ln)
            if not m or int(m.group(1)) != team:
                continue
            u, f = int(m.group(2)), int(m.group(3))
            if u in last and f > last[u]:
                gaps.append((f - last[u]) / 30.0)
            last[u] = f
            rows.append((u, f, float(m.group(5)), float(m.group(6))))
        moved.extend(moved_gaps(rows))
    report("ours (%d games)" % len(pairs), gaps)
    report("ours, until the target moves > %.0f" % MOVE, moved)


def main(a):
    if "--players" in a:
        players(int(a[a.index("--games") + 1]) if "--games" in a else 300)
    if "--ours" in a:
        rest = a[a.index("--ours") + 1:]
        pairs = []
        i = 0
        while i + 2 < len(rest) + 1 and i < len(rest):
            pairs.append((rest[i], int(rest[i + 2])))
            i += 3
        ours(pairs)


if __name__ == "__main__":
    main(sys.argv[1:])
