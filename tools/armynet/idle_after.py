#!/usr/bin/env python3
"""After a hold ends, how long until the unit's next order (Fable 12-03: idle or pinned?). From the order trace
(apex_order_trace=1 with at=) of commit games: each model order to a held unit gets the hold the helper derives,
min(cap, max(1 s, distance / speed)) with speed from the live E lines; the wait is the next model order's frame
minus the hold's end. Split by whether the unit had reached the order's point (within 200) when the next order came.
The off seat is read the same way, as if it held, for comparison.

    python tools/armynet/idle_after.py <cap s> <static file> <mvr log> [...]
"""
import collections
import math
import re
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) (\S+) f=(\d+) src=(\S+) kind=\S+ to=(-?\d+),(-?\d+) tgt=-?\d+ "
                 r"jump=\S+ gap=\S+ task=(-?\d+)/\S+ dup=(\d) q=(\d) at=(-?\d+),(-?\d+)")
MODEL = {"other", "attack", "patrol"}


def main(a):
    cap = float(a[0])
    names, speed = {}, {}
    for ln in Path(a[1]).read_text(errors="replace").splitlines():
        p = ln.split()
        if len(p) >= 3 and p[0] == "D":
            names[p[2]] = int(p[1])
        elif len(p) >= 5 and p[0] == "E":
            speed[int(p[1])] = float(p[4])
    waits = {"commit": collections.defaultdict(list), "off": collections.defaultdict(list)}
    tail = collections.Counter()
    for log in a[2:]:
        for ln in Path(log).read_text().splitlines():
            p = ln.split()
            if not p or p[0] != "seed":
                continue
            mt, d = int(p[3][1:]), ROOT / p[-1]
            seq = collections.defaultdict(list)
            for row in (d / "infolog.txt").open(errors="replace"):
                m = ORD.search(row)
                if not m:
                    continue
                t, u, nm, f, src, x, z, task, dup, q, ax, az = m.groups()
                if src in MODEL and task == "1" and dup == "0" and q == "0":
                    seq[(int(t), int(u))].append((int(f), nm, float(x), float(z), float(ax), float(az)))
            for (t, _), s in seq.items():
                arm = "commit" if t == mt else "off"
                s.sort()
                tail[arm] += 1
                for o, nx in zip(s, s[1:]):
                    sp = speed.get(names.get(o[1], -1), 0.0)
                    dist = math.hypot(o[2] - o[4], o[3] - o[5])
                    hold = min(cap, max(1.0, dist / sp)) if sp > 0 else cap
                    wait = (nx[0] - (o[0] + hold * 30)) / 30.0
                    if wait < 0:
                        waits[arm]["early"].append(wait)
                        continue
                    arrived = math.hypot(nx[4] - o[2], nx[5] - o[3]) <= 200
                    waits[arm]["arrived" if arrived else "short"].append(wait)
    for arm, w in waits.items():
        done = w["arrived"] + w["short"]
        n = max(len(done) + len(w["early"]), 1)
        print("%s: %d order pairs; next order before the hold's end %d (%.0f%%); after it %d: wait median %.1f s, "
              "90th %.1f s, over 10 s %.1f%%" % (
                  arm, n, len(w["early"]), 100 * len(w["early"]) / n, len(done),
                  statistics.median(done) if done else 0, sorted(done)[int(0.9 * len(done))] if done else 0,
                  100 * sum(x > 10 for x in done) / max(len(done), 1)))
        for k in ("arrived", "short"):
            v = w[k]
            if v:
                print("    %-8s %6d: wait median %.1f s, over 10 s %.1f%%, over 30 s %.1f%%" % (
                    "at point" if k == "arrived" else "not there", len(v), statistics.median(v),
                    100 * sum(x > 10 for x in v) / len(v), 100 * sum(x > 30 for x in v) / len(v)))
        print("    units with model orders: %d" % tail[arm])
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
