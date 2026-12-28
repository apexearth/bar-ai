#!/usr/bin/env python3
"""How near our games are to players', five minutes at a time (12-24, apexearth's idea): the share of readings inside players' middle 80%.

    python tools/play_by_time.py players <view> ... [--out <json>]       the players' ranges, kept
    python tools/play_by_time.py <name>=<view>[@seat] ...                our sides against them

Per period: metal earned, share of time metal is full, army / tower / constructor / nano turret metal made, extractors and labs held at its
end, share of labs with an empty list, the commander's place between the starts (0 own, 1 theirs), orders given. 1v1 games."""
import glob
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

REF = Path("G:/bar-ai-archive/play-by-time.json")
BANDS = [(0, 5), (5, 10), (10, 15), (15, 20), (20, 25)]
WHAT = ["metal earned", "metal full %", "army made", "towers made", "constructors made", "nanos made", "extractors", "labs", "labs empty %",
        "commander forward", "orders"]


def sides(a):
    path, seat = a
    g = ex.Game(path)
    T, cost, out = g.players(), g.raw[:, 0], []
    so = np.array([g.sort_of(d) for d in range(len(cost))])
    com = g.raw[:, ex.STAT_NAMES.index("commander")] > 0
    if len(T) != 2:
        return out
    for t in T if seat is None else [seat]:
        A, B = (np.array(g.start[x][:2], float) for x in (t, [x for x in T if x != t][0]))
        ax = (B - A) / ((B - A) ** 2).sum()
        E, rows = g.econ[g.econ[:, 1] == t], []
        for lo, hi in BANDS:
            lo, hi = lo * 1800, hi * 1800
            if min(E[-1, 0], g.econ[-1, 0]) < hi - 900:
                break
            e = E[(E[:, 0] >= lo) & (E[:, 0] < hi)]
            f = g.fin[(g.fin[:, 3] == t) & (g.fin[:, 0] >= lo) & (g.fin[:, 0] < hi)][:, 2].astype(int)
            made = lambda k: float(cost[f[(so[f] == k) & ~com[f]]].sum())        # noqa: E731
            place, empty, n = [], 0, 0
            for q in range(lo + 600, hi, 1200):
                s = g.snapshot(q)
                s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
                k = s[:, 2].astype(int)
                place += [float((x - A) @ ax) for x in s[com[k]][:1, 4:6]]
                for u in s[so[k] == 0]:
                    i = g.queue_at(int(u[1]), q)
                    n, empty = n + 1, empty + (i is None or g.queues[i, 2] == 0)
            s = g.snapshot(hi - 30)
            k = so[s[(s[:, 3] == t) & (s[:, 9] >= 1)][:, 2].astype(int)]
            o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] >= lo) & (g.orders[:, 0] < hi)]
            rows.append([float(e[:, 5].sum()), 100 * float((e[:, 2] > .8 * e[:, 3]).mean()), made(5), made(6), made(3), made(4), int((k == 1).sum()), int((k == 0).sum()),
                         100 * empty / n if n else None, float(np.mean(place)) if place else None, len(np.unique(o[:, 0]))])
        out.append(rows)
    return out


if __name__ == "__main__":
    a = sys.argv[1:]
    groups = {"players": [(p, None) for p in a[1:]]} if a[0] == "players" else {}
    for x in a if a[0] != "players" else []:
        n, p = x.split("=", 1)
        p, seat = p.split("@") if "@" in p else (p, None)
        groups.setdefault(n, []).extend((q, None if seat is None else int(seat)) for q in glob.glob(p))
    with ProcessPoolExecutor(4) as pool:
        for name, files in groups.items():
            S = [r for q in pool.map(sides, files) for r in q]
            V = [[[r[b][w] for r in S if len(r) > b and r[b][w] is not None] for w in range(len(WHAT))] for b in range(len(BANDS))]
            if name == "players":
                REF.write_text(json.dumps([[np.percentile(v, (10, 50, 90)).tolist() if len(v) > 7 else None for v in b] for b in V]))
                print("players: %d sides; reaching each period: %s" % (len(S), [len(b[0]) for b in V]))
                R = json.loads(REF.read_text())
                inside = [np.mean([lo <= x <= hi for v, r in zip(b, q) if r for lo, _, hi in [r] for x in v]) for b, q in zip(V, R)]
                print("  a player's own score by period: " + ", ".join("%.0f%%" % (100 * x) for x in inside))
                continue
            R = json.loads(REF.read_text())
            for (lo, hi), b, q in zip(BANDS, V, R):
                if not b[0]:
                    continue
                ok = [x >= r[0] and x <= r[2] for v, r in zip(b, q) if r for x in v]
                off = sorted(((np.mean([r[0] <= x <= r[2] for x in v]), w, np.median(v), r) for v, w, r in zip(b, WHAT, q) if r and v), key=lambda x: x[0])[:5]
                print("%s minutes %2d-%2d, %2d sides: like a player %.0f%% | furthest off: %s" % (name, lo, hi, len(b[0]), 100 * np.mean(ok),
                      ", ".join("%s %.0f%% (%.3g, players %.3g to %.3g)" % (w, 100 * s, m, r[0], r[2]) for s, w, m, r in off)))
