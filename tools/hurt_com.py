#!/usr/bin/env python3
"""What a side does with a badly hurt commander (12-23): python tools/hurt_com.py <minutes> <name>=<views.txt or glob> ...

A moment: a commander's health falls below LOW, 0.35 (again only after it was 0.2 over it). Then: how far it is on the way from its start to the enemy's (0..1);
orders to it in the next 10 s; where it is 15 s later, further back or further on by more than 100 elmos, or dead; dead within 60 s. One process: may run
beside his game. BARb's side left out."""
import glob
import os
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402


LOW = float(os.environ.get("LOW", "0.35"))      # health share


def one(p, last, ours):
    g, out, sides = ex.Game(p), [], 0
    com = g.raw[:, ex.STAT_NAMES.index("commander")] > 0
    T = g.players()
    for t in T:
        if ours and "BARb" in str(g.teams[t]):
            continue
        sides += 1
        foe = [np.array(g.start[x], float) for x in T if g.ally_of(x) != g.ally_of(t) and x in g.start]
        if not foe or t not in g.start:
            continue
        s, e = np.array(g.start[t], float), np.mean(foe, 0)
        u = g.units[(g.units[:, 3] == t) & com[g.units[:, 2].astype(int)] & (g.units[:, 0] <= last)]
        for uid in np.unique(u[:, 1]):
            r, armed = u[u[:, 1] == uid], True
            way = ((r[:, 4:6] - s) @ (e - s)) / ((e - s) ** 2).sum()
            home = np.hypot(*(r[:, 4:6] - s).T)
            for i in range(len(r)):
                armed |= r[i, 8] > min(LOW + 0.2, 0.95)
                if not armed or r[i, 8] >= LOW or r[i, 9] < 1:
                    continue
                armed, f = False, r[i, 0]
                dead = g.dead[(g.dead[:, 1] == uid) & (g.dead[:, 0] >= f)]
                d = dead[0, 0] - f if len(dead) else 1e9
                o = g.orders[(g.orders[:, 2] == uid) & (g.orders[:, 0] > f) & (g.orders[:, 0] <= f + 300) & (g.orders[:, 16] >= 1)]
                j = min(int(np.searchsorted(r[:, 0], f + 450)), len(r) - 1)
                moves = home[j] - home[i]
                out.append((way[i], len(np.unique(o[:, 0])), "dead" if d <= 450 else "back" if moves < -100 else "on" if moves > 100 else "stays", d <= 1800, r[i, 8]))
    return sides, out


if __name__ == "__main__":
    m = float(sys.argv[1])
    for a in sys.argv[2:]:
        name, src = a.split("=", 1)
        files = [ex.VIEWS / x.strip() for x in open(src) if x.strip()] if src.endswith(".txt") else sorted(glob.glob(src))
        R = [one(f, m * 1800, not src.endswith(".txt")) for f in files]
        A = [x for r in R for x in r[1]]
        for lab, q in (("all", A), ("past the middle", [x for x in A if x[0] > 0.5])):
            n = max(len(q), 1)
            print("%-15s %3d sides, %-15s: %3d times under %.0f%% | 15 s later: %s | dead within 60 s %.0f%% | orders to it in 10 s: %.1f (none in %.0f%%)" % (
                name, sum(r[0] for r in R), lab, len(q), 100 * LOW, ", ".join("%s %.0f%%" % (k, 100 * sum(x[2] == k for x in q) / n) for k in ("back", "stays", "on", "dead")),
                100 * sum(x[3] for x in q) / n, sum(x[1] for x in q) / n, 100 * sum(x[1] == 0 for x in q) / n), flush=True)
