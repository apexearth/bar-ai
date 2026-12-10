#!/usr/bin/env python3
"""Where an arm keeps its army, by minute, from game recordings (Fable 11-30: G2's Red Comet losses against BARb
hard, off-axis parking or something map-specific?). Per game, our side: the metal-weighted centre of our armed mobile
units along the start axis (0 our start, 1 theirs) and across it (signed, in axis lengths), the spread across (metal-
weighted sd), and the share of our army metal more than 0.25 axis lengths off the axis. Start positions: each team's
first commander sample.

    python tools/armynet/army_axis.py --set <own-games set> --log runtime/armynet/mvr-<set>.log [--minutes 4,6,...]
"""
import argparse
import re
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from lab_exposure import Rec  # noqa: E402

REPO = Path(__file__).resolve().parents[2]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--set", required=True)
    ap.add_argument("--log", required=True)
    ap.add_argument("--minutes", default="4,6,8,10,12,14,16,18,20")
    a = ap.parse_args()
    mins = [int(x) for x in a.minutes.split(",")]
    seats = {}
    for ln in Path(a.log).read_text().splitlines():
        m = re.match(r"seed (\d+) model t(\d) \S+ \S+ (\S+)", ln)
        if m:
            seats[Path(m.group(3)).name] = (int(m.group(1)), int(m.group(2)))
    print("%s: per minute, along / across (sd across) / share off-axis (>0.25)" % a.set)
    for npz in sorted((REPO / "runtime" / "armynet" / "own-games" / a.set).glob("*/*.npz")):
        name = npz.parent.name
        if name not in seats:
            continue
        s, me = seats[name]
        r = Rec(npz)
        com = {}
        for i in np.argsort(r.f, kind="stable"):
            t = int(r.team[i])
            if t not in com and r.names.get(int(r.d[i]), "").endswith("com"):
                com[t] = np.array([r.u[i, 4], r.u[i, 5]])
            if len(com) >= 2:
                break
        if me not in com or (1 - me) not in com:
            print("  s%d: no start positions" % s)
            continue
        o = com[me]
        ax = com[1 - me] - o
        L = float(np.linalg.norm(ax))
        uax, nax = ax / L, np.array([-ax[1], ax[0]]) / L
        cells = []
        for mn in mins:
            f = mn * 1800
            fr = np.unique(r.f)
            fr = fr[np.searchsorted(fr, f, "right") - 1] if len(fr) else f
            sel = (r.f == fr) & r.army_row & (r.team == me)
            if sel.sum() < 2:
                cells.append("%2d: -" % mn)
                continue
            p = np.c_[r.u[sel, 4], r.u[sel, 5]] - o
            w = r.metal[r.d[sel]]
            al, ac = p @ uax / L, p @ nax / L
            mc = float(np.average(ac, weights=w))
            cells.append("%2d: %.2f / %+.2f (%.2f) / %.0f%%" % (
                mn, np.average(al, weights=w), mc, np.sqrt(np.average((ac - mc) ** 2, weights=w)),
                100 * w[np.abs(ac) > 0.25].sum() / w.sum()))
        print("  s%d t%d | %s" % (s, me, " | ".join(cells)))


if __name__ == "__main__":
    main()
