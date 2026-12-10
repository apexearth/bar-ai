#!/usr/bin/env python3
"""The order census of a game's seats (apex: order-src lines, one a minute): orders sent per call site, how many were
re-sent within 3 s with the same kind, and how many of those went more than 16 squares (128 elmos) from the last.
The army model's orders come from the bridge, which names no call site: they are the `other` column.

    python tools/armynet/order_census.py <dir with apex-t*.log or an infolog> [...]
"""
import collections
import re
import sys
from pathlib import Path

LINE = re.compile(r"\[f=(\d+)\].*apex: order-src t=(\d+) \(sent/rep/far\) \S+ \S+(.*)")


def main(a):
    for d in a:
        p = Path(d)
        logs = sorted(p.glob("apex-t*.log")) if p.is_dir() else [p]
        tot = collections.defaultdict(lambda: collections.Counter())
        for log in logs:
            for ln in log.read_text(errors="replace").splitlines():
                m = LINE.search(ln)
                if not m:
                    continue
                t = int(m.group(2))
                for item in m.group(3).split():
                    k, v = item.split("=")
                    s, r, f = (int(x) for x in v.split("/"))
                    c = tot[(t, k)]
                    c["sent"] += s
                    c["rep"] += r
                    c["far"] += f
        print("== %s" % d)
        seats = sorted({t for t, _ in tot})
        for t in seats:
            parts = []
            for (tt, k), c in sorted(tot.items(), key=lambda kv: -kv[1]["sent"]):
                if tt != t or c["sent"] == 0:
                    continue
                parts.append("%s %d (rep %.0f%%, far %.0f%%)" % (k, c["sent"], 100.0 * c["rep"] / c["sent"],
                                                                 100.0 * c["far"] / c["sent"]))
            print("  t%d: %s" % (t, "; ".join(parts[:6])))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
