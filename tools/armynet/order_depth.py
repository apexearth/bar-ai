#!/usr/bin/env python3
"""Where the army model sends its units, per arm of a commit cell: each model order's point projected on our start ->
their start (0 = our start, 1 = theirs), at 5-15 and 15-25 min, and the share past the middle. Tells a pinned army
(points near home) from an idle one.

    python tools/armynet/order_depth.py <mvr log> [...]
"""
import collections
import re
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ORD = re.compile(r"apex: ord t=(\d+) u=\d+ \S+ f=(\d+) src=(\S+) kind=\S+ to=(-?\d+),(-?\d+) tgt=-?\d+ "
                 r"jump=\S+ gap=\S+ task=1/\S+ dup=0 q=0")
START = re.compile(r"\[BARAI_START\] team=(\d+) x=(-?\d+) z=(-?\d+)")


def main(a):
    depth = collections.defaultdict(list)
    for log in a:
        for ln in Path(log).read_text().splitlines():
            p = ln.split()
            if not p or p[0] != "seed":
                continue
            mt, d = int(p[3][1:]), ROOT / p[-1]
            starts = {}
            for row in (d / "infolog.txt").open(errors="replace"):
                m = START.search(row)
                if m:
                    starts[int(m.group(1))] = (float(m.group(2)), float(m.group(3)))
                    continue
                m = ORD.search(row)
                if not m or m.group(3) not in ("other", "attack", "patrol") or len(starts) < 2:
                    continue
                t, f = int(m.group(1)), int(m.group(2))
                (ox, oz), (ex, ez) = starts[t], starts[1 - t]
                vx, vz = ex - ox, ez - oz
                s = ((float(m.group(4)) - ox) * vx + (float(m.group(5)) - oz) * vz) / (vx * vx + vz * vz)
                win = "5-15" if 9000 <= f < 27000 else "15-25" if 27000 <= f < 45000 else None
                if win:
                    depth[("commit" if t == mt else "off", win)].append(s)
    for (arm, win), v in sorted(depth.items()):
        print("%-6s %5s min: %6d orders, depth median %.2f, past the middle %.0f%%" % (
            arm, win, len(v), statistics.median(v), 100 * sum(x > 0.5 for x in v) / len(v)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
