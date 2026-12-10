#!/usr/bin/env python3
"""Two reads beside death_read.py for one seat of one game (Fable 12-06, the death trace's extra lines):

  long-range units killed by shorter-ranged killers per 10 min: from death_read's lines, deaths whose victim's ground
  range is over the killer's (a building killer counts), by 10-min bucket, count and metal
  army standing over army built at 5/10/15/20 min: our team's finished armed ground mobile metal alive at the minute
  over that of every such unit finished by then (from the recording's unit samples; defs rows: class 3, ground dps > 0)

    python tools/armynet/trace_extras.py <death_read output .txt> <recording .npz> [--team N]
"""
import re
import sys

import numpy as np

LINE = re.compile(r"^\s*(\d+\.\d+)\s+(\S+)\s+\((\d+)\)\s+(\S+)\s+(\d+)/(\d+)\s+vs\s+(\d+)/(\d+)")


def deaths(path):
    out = []
    for s in open(path, encoding="utf-8"):
        m = LINE.match(s)
        if m:
            out.append((float(m.group(1)), m.group(2), int(m.group(3)), m.group(4), int(m.group(5)), int(m.group(7))))
    return out


def standing(npz, team):
    z = np.load(npz, allow_pickle=True)
    defs = {int(r[0]): r[1:] for r in z["defs"]}
    u = z["units"]
    fr, uid, d, t, bp = u[:, 0].astype(np.int64), u[:, 1].astype(np.int64), u[:, 2].astype(np.int64), u[:, 3].astype(
        np.int64), u[:, 9]
    army = np.array([int(defs[int(x)][0]) == 3 and float(defs[int(x)][5]) > 0 if int(x) in defs else False for x in d])
    metal = np.array([float(defs[int(x)][1]) if int(x) in defs else 0.0 for x in d])
    sel = (t == team) & army & (bp >= 1.0)
    first = {}
    last = {}
    for f, i, m in zip(fr[sel], uid[sel], metal[sel]):
        first.setdefault(int(i), (int(f), m))
        last[int(i)] = int(f)
    out = []
    end = int(fr.max())
    for mn in (5, 10, 15, 20):
        f = mn * 1800
        if f > end:
            break
        built = sum(m for i, (f0, m) in first.items() if f0 <= f)
        alive = sum(m for i, (f0, m) in first.items() if f0 <= f and last[i] >= f - 30)
        out.append((mn, alive, built))
    return out


def main(a):
    team = int(a[a.index("--team") + 1]) if "--team" in a else 0
    ds = deaths(a[0])
    print("long-range units killed by shorter-ranged killers (victim ground range over the killer's), per 10 min:")
    for b in range(0, 60, 10):
        sel = [x for x in ds if b <= x[0] < b + 10 and x[4] > x[5]]
        allb = [x for x in ds if b <= x[0] < b + 10]
        if allb:
            print("  %2d-%2d min: %3d of %3d deaths, %6d of %6d metal" % (
                b, b + 10, len(sel), len(allb), sum(x[2] for x in sel), sum(x[2] for x in allb)))
    print("army standing over army built (finished armed ground mobile metal):")
    for mn, alive, built in standing(a[1], team):
        print("  %2d min: %6.0f / %6.0f = %.2f" % (mn, alive, built, alive / max(built, 1.0)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
