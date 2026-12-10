#!/usr/bin/env python3
"""A hosted game's model-held aircraft from the bot logs alone (no order trace): per seat, per status minute, held
units and held aircraft, orders applied that minute, and orders per held unit; the final state's aircraft by type,
engine command and distance from the seat's start; what the air plants built.

    python tools/armynet/held_air_read.py <AI version folder> <team> [<team> ...]
"""
import collections
import math
import re
import sys
from pathlib import Path

ST = re.compile(r"\[f=(\d+)\].* apex: armynet t=(\d+) f=\d+ held=(\d+) applied=(\d+) .*heldAir=(\d+)/(\d+)")
CMD = {-1: "none", 0: "stop", 10: "move", 16: "fight", 20: "attack", 15: "patrol", 5: "wait"}


def main(a):
    root = Path(a[0])
    for t in map(int, a[1:]):
        rows = []
        for ln in (root / ("apex-t%d.log" % t)).open(errors="replace"):
            m = ST.search(ln)
            if m and int(m.group(2)) == t:
                rows.append(tuple(int(x) for x in (m.group(1), m.group(3), m.group(4), m.group(5), m.group(6))))
        print("== t%d: minute, held, held air, orders that minute, per held unit" % t)
        out = []
        for (f0, h0, a0, ha0, _), (f1, h1, a1, ha1, _) in zip(rows, rows[1:]):
            dm = (f1 - f0) / 1800.0
            if dm <= 0:
                continue
            held = (h0 + h1) / 2.0
            out.append("%d:%d/%d/%d/%.1f" % (f1 // 1800, h1, ha1, (a1 - a0) / dm, (a1 - a0) / dm / max(held, 1)))
        print("  " + " ".join(out))
        d = root / ("armynet-t%d" % t)
        names, ally, start = {}, {}, None
        for ln in (d / "armynet_static.txt").read_text(errors="replace").splitlines():
            v = ln.split()
            if v and v[0] == "D" and len(v) >= 4:
                names[int(v[1])] = (v[2], v[3])
        us = [ln.split() for ln in (d / "armynet_state.txt").read_text(errors="replace").splitlines()
              if ln.startswith("U ")]
        mine = [u for u in us if int(u[4]) == t]
        # the seat's base: the mean of its own static units
        st = [(float(u[5]), float(u[6])) for u in mine if names.get(int(u[3]), ("", ""))[1] == "static"]
        if st:
            start = (sum(p[0] for p in st) / len(st), sum(p[1] for p in st) / len(st))
        air = [u for u in mine if names.get(int(u[3]), ("", ""))[1] == "air"]
        by = collections.Counter(names[int(u[3])][0] for u in air)
        cmds = collections.Counter(CMD.get(int(float(u[12])), u[12]) for u in air)
        near = sum(1 for u in air if start and math.hypot(float(u[5]) - start[0], float(u[6]) - start[1]) <= 1500)
        print("  final state: %d aircraft (%s); engine command %s; within 1,500 of base %d" % (
            len(air), ", ".join("%s %d" % kv for kv in by.most_common(6)), dict(cmds), near))


if __name__ == "__main__":
    main(sys.argv[1:])
