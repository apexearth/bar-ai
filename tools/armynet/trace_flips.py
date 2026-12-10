#!/usr/bin/env python3
"""Flip counts in a played game, per seat, from the DLL's order trace (apex_order_trace=1, at= field from 12-03).
Only the army model's own orders to units it holds (task 1, src other/attack/patrol), queued (q=1) and suppressed
(dup=1) ones left out. Per seat:
  flips    an order replaced by the next model order within 1 s / 3 s that points elsewhere (> 200 apart) or is
           another kind
  reversed a march (point > 600 from the unit) followed, before the unit got within 200 of that point, by an order
           pointing more than 90 degrees away from the march's direction
  far-near a march replaced within 1 s by an order to within 150 of the unit (his far order, then stay)

    python tools/armynet/trace_flips.py <match dir or infolog> [...]
"""
import collections
import math
import re
import sys
from pathlib import Path

ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) \S+ f=(\d+) src=(\S+) kind=(\S+) to=(-?\d+),(-?\d+) tgt=-?\d+ "
                 r"jump=\S+ gap=\S+ task=(-?\d+)/\S+ dup=(\d) q=(\d) at=(-?\d+),(-?\d+)")
MODEL = {"other", "attack", "patrol"}


def read(path):
    p = Path(path)
    log = p / "infolog.txt" if p.is_dir() else p
    seq = collections.defaultdict(list)
    for ln in log.open(errors="replace"):
        m = ORD.search(ln)
        if not m:
            continue
        t, u, f, src, kind, x, z, task, dup, q, ax, az = m.groups()
        if src not in MODEL or task != "1" or dup == "1" or q == "1":
            continue
        seq[(int(t), int(u))].append((int(f), kind, float(x), float(z), float(ax), float(az)))
    return seq


def count(seq):
    c = collections.defaultdict(collections.Counter)
    for (t, _), s in seq.items():
        s.sort()
        for a, b in zip(s, s[1:]):
            c[t]["orders"] += 1
            df = b[0] - a[0]
            moved = b[1] != a[1] or math.hypot(b[2] - a[2], b[3] - a[3]) > 200
            if moved and df <= 30:
                c[t]["flip1"] += 1
            if moved and df <= 90:
                c[t]["flip3"] += 1
            ax, az = a[2] - a[4], a[3] - a[5]
            if math.hypot(ax, az) <= 600:
                continue
            c[t]["marches"] += 1
            if math.hypot(b[4] - a[2], b[5] - a[3]) > 200:
                bx, bz = b[2] - b[4], b[3] - b[5]
                if ax * bx + az * bz < 0:
                    c[t]["reversed"] += 1
            if df <= 30 and math.hypot(b[2] - b[4], b[3] - b[5]) <= 150:
                c[t]["farnear"] += 1
        if s:
            c[t]["orders"] += 1
    return c


def main(a):
    for path in a:
        c = count(read(path))
        for t in sorted(c):
            k = c[t]
            n, m = max(k["orders"], 1), max(k["marches"], 1)
            print("%s t%d: orders %d, flip 1 s %d (%.1f%%), 3 s %d (%.1f%%); marches %d, reversed %d (%.1f%%), "
                  "far-near %d (%.1f%%)" % (Path(path).name, t, k["orders"], k["flip1"], 100 * k["flip1"] / n,
                                             k["flip3"], 100 * k["flip3"] / n, k["marches"], k["reversed"],
                                             100 * k["reversed"] / m, k["farnear"], 100 * k["farnear"] / m))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
