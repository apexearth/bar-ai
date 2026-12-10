#!/usr/bin/env python3
"""The army-cell measure (Fable 12-03), per game and side: strikes by the cell kind they went to (the `air strike --`
line's cell=army|eco), the contract's air idle stretch per seat (contract.air_idle_late_minutes), and the result.
Aircraft built, lost and enemy metal killed by aircraft come from air_arm_read.py.

    python tools/armynet/armycells_read.py <match dir> --on <ally with apex_air_army_cells=1> [...]
"""
import collections
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import contract  # noqa: E402

STRIKE = re.compile(r"\[[\d.]+m t(\d+)\] apex: air strike -- .*?cell=(army|eco)")
PROD = re.compile(r"\[BARAI_PROD\] team=(\d+) ally=(\d+)")


def main(a):
    i = 0
    while i < len(a):
        m, on = Path(a[i]), int(a[i + 2])
        i += 3
        ally, k = {}, collections.Counter()
        for ln in (m / "infolog.txt").open(errors="replace"):
            p = PROD.search(ln)
            if p:
                ally[int(p.group(1))] = int(p.group(2))
                continue
            s = STRIKE.search(ln)
            if s:
                k[(int(s.group(1)), s.group(2))] += 1
        r = json.loads((m / "result.json").read_text())["result"]
        idle = collections.defaultdict(list)
        for seat in contract.load(m):
            v = contract.air_idle_late_minutes(seat)
            idle[ally.get(seat.team, -1)].append("-" if v is None else "%.1f" % v)
        print("%s: %s %s %.1f min" % (m.name, r["winners"] or "no winner", r["reason"], r["game_minutes"]))
        for al in sorted(set(ally.values())):
            ts = [t for t in ally if ally[t] == al]
            print("  ally %d (%s): strikes army %d, eco %d; idle stretch after min 15 per seat %s" % (
                al, "cells on" if al == on else "cells off", sum(k[(t, "army")] for t in ts),
                sum(k[(t, "eco")] for t in ts), " ".join(idle[al])))


if __name__ == "__main__":
    main(sys.argv[1:])
