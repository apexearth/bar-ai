"""The lag ladder's floor and behind readings per seat, from apex LAG lines in h2h lists or match dirs.

python tools/armynet/lag_floor.py <h2h.log | match dir>... [--ours rc5,rc6,v0.5.24]

BehindS fires when the order-lag median exceeds twice the game's lowest median plus 1 s, so a low floor read once
early makes ordinary 1.7-1.9 s medians count as behind for the rest of the game.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
LAG = re.compile(r"\[f=(\d+)\] Skirmish AI <ApexUnstable-([^>]*)>: apex: LAG speed=([0-9.]+) set=[0-9.]+ severity=([0-9.]+) "
                 r"behind=([0-9.]+) orderLag=([0-9.]+) floor=([0-9.]+)")


def main():
    args = sys.argv[1:]
    ours = {"rc5", "rc6", "v0.5.24"}
    if "--ours" in args:
        i = args.index("--ours")
        ours = set(args[i + 1].split(","))
        del args[i:i + 2]
    seats = defaultdict(lambda: {"games": 0, "lag": 0, "behind": 0, "floors": defaultdict(int), "games_with": 0})
    for lst in args:
        for line in Path(lst).read_text().splitlines():
            p = line.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            us = 0 if p[3] in ours else 1
            t = (REPO / p[6] / "infolog.txt").read_text(encoding="utf-8", errors="replace")
            seen = defaultdict(list)
            for fr, name, sp, sev, beh, ol, fl in LAG.findall(t):
                tm = (1 - us) if name == "v0.5.23" else us
                seen[tm].append((float(sp), float(sev), float(beh), float(ol), float(fl)))
            for tm in (0, 1):
                k = "t%d" % tm
                s = seats[k]
                s["games"] += 1
                rows = seen[tm]
                if rows:
                    s["games_with"] += 1
                s["lag"] += len(rows)
                s["behind"] += sum(1 for r in rows if r[2] > 0)
                for r in rows:
                    s["floors"][r[4]] += 1
    for k in sorted(seats):
        s = seats[k]
        print("%s games=%d with LAG=%d lines=%d behind>0=%d floors %s" % (
            k, s["games"], s["games_with"], s["lag"], s["behind"],
            " ".join("%.1f:%d" % (f, n) for f, n in sorted(s["floors"].items()))))


if __name__ == "__main__":
    main()
