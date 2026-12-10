#!/usr/bin/env python3
"""Clicks per arm of a commit cell, from the order trace: model orders to held units given in the same frame whose
points lie within 600 of each other count as one click (the trace has no force id, so this stands in for one force's
click). Per click: its size (units), and where its point lies against the clicked units along our start -> their
start: forward (> +0.05 of the start-to-start distance ahead of the units' mean), back (< -0.05), else level.
Also the size of each seat's whole held army at the click (units with a model order in the last 60 s).

    python tools/armynet/click_shape.py <mvr log> [...] [--from 15 --to 25]
"""
import collections
import re
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) \S+ f=(\d+) src=(\S+) kind=\S+ to=(-?\d+),(-?\d+) tgt=-?\d+ "
                 r"jump=\S+ gap=\S+ task=1/\S+ dup=0 q=0 at=(-?\d+),(-?\d+)")
START = re.compile(r"\[BARAI_START\] team=(\d+) x=(-?\d+) z=(-?\d+)")


def main(a):
    lo, hi = 15.0, 25.0
    if "--from" in a:
        lo = float(a[a.index("--from") + 1])
    if "--to" in a:
        hi = float(a[a.index("--to") + 1])
    logs = [x for x in a if x.endswith(".log")]
    size = collections.defaultdict(list)
    region = collections.defaultdict(collections.Counter)
    army = collections.defaultdict(list)
    for log in logs:
        for ln in Path(log).read_text().splitlines():
            p = ln.split()
            if not p or p[0] != "seed":
                continue
            mt, d = int(p[3][1:]), ROOT / p[-1]
            starts, frames = {}, collections.defaultdict(list)
            seen = collections.defaultdict(dict)
            for row in (d / "infolog.txt").open(errors="replace"):
                m = START.search(row)
                if m:
                    starts[int(m.group(1))] = (float(m.group(2)), float(m.group(3)))
                    continue
                m = ORD.search(row)
                if not m or m.group(4) not in ("other", "attack", "patrol"):
                    continue
                t, u, f = int(m.group(1)), int(m.group(2)), int(m.group(3))
                seen[t][u] = f
                if lo * 1800 <= f < hi * 1800:
                    frames[(t, f)].append((float(m.group(5)), float(m.group(6)), float(m.group(7)), float(m.group(8))))
                    if len(frames[(t, f)]) == 1:
                        army["commit" if t == mt else "off"].append(sum(1 for g in seen[t].values() if f - g < 1800))
            if len(starts) < 2:
                continue
            for (t, f), rows in frames.items():
                arm = "commit" if t == mt else "off"
                (ox, oz), (ex, ez) = starts[t], starts[1 - t]
                vx, vz = ex - ox, ez - oz
                L = vx * vx + vz * vz
                rows = sorted(rows)
                clicks = []
                for r in rows:
                    for c in clicks:
                        if abs(c[0][0] - r[0]) < 600 and abs(c[0][1] - r[1]) < 600:
                            c.append(r)
                            break
                    else:
                        clicks.append([r])
                for c in clicks:
                    size[arm].append(len(c))
                    tx = statistics.mean(r[0] for r in c)
                    tz = statistics.mean(r[1] for r in c)
                    ux = statistics.mean(r[2] for r in c)
                    uz = statistics.mean(r[3] for r in c)
                    dd = ((tx - ux) * vx + (tz - uz) * vz) / L
                    region[arm]["forward" if dd > 0.05 else "back" if dd < -0.05 else "level"] += 1
    for arm in ("commit", "off"):
        s, r = size[arm], region[arm]
        n = max(sum(r.values()), 1)
        print("%-6s %g-%g min: %d clicks, size median %.0f mean %.1f; forward %.0f%%, level %.0f%%, back %.0f%%; "
              "held army at a click median %.0f" % (
                  arm, lo, hi, len(s), statistics.median(s) if s else 0, statistics.mean(s) if s else 0,
                  100 * r["forward"] / n, 100 * r["level"] / n, 100 * r["back"] / n,
                  statistics.median(army[arm]) if army[arm] else 0))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
