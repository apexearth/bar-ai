#!/usr/bin/env python3
"""A team game's standing by side at the end, from BARAI_PROD / BARAI_DEATH: metal built, metal lost, enemy metal
killed, buildings lost, and units alive at the end (built minus died), per ally team.

    python tools/armynet/side_tally.py <match dir> [...]
"""
import collections
import re
import sys
from pathlib import Path

PROD = re.compile(r"\[BARAI_PROD\] team=(\d+) ally=(\d+) .*cost=([\d.]+)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=\d+ team=(\d+) .*cost=([\d.]+) .*built=(\d) mob=(\d) atkteam=(-?\d+)")


def main(a):
    for m in a:
        ally = {}
        c = collections.defaultdict(collections.Counter)
        for ln in (Path(m) / "infolog.txt").open(errors="replace"):
            p = PROD.search(ln)
            if p:
                ally[int(p.group(1))] = int(p.group(2))
                c[int(p.group(2))]["built_m"] += float(p.group(3))
                continue
            d = DEATH.search(ln)
            if d and int(d.group(1)) in ally:
                t, cost, built, mob, at = int(d.group(1)), float(d.group(2)), d.group(3), d.group(4), int(d.group(5))
                c[ally[t]]["lost_m"] += cost
                if mob == "0" and built == "1":
                    c[ally[t]]["bld_lost"] += 1
                    c[ally[t]]["bld_lost_m"] += cost
                if at in ally and ally[at] != ally[t]:
                    c[ally[at]]["kill_m"] += cost
        print(Path(m).name + ": " + "; ".join(
            "ally %d built %.0f, lost %.0f, killed %.0f, buildings lost %d (%.0f m)" % (
                al, v["built_m"], v["lost_m"], v["kill_m"], v["bld_lost"], v["bld_lost_m"]) for al, v in sorted(c.items())))


if __name__ == "__main__":
    main(sys.argv[1:])
