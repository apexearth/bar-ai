#!/usr/bin/env python3
"""Per recording (tools/replay_orders.py's orders.txt.gz): each team's AI flag, its orders (C lines) and the most
army units it had at once, and the seat-minutes over a size (army units sampled each minute; the U lines' mobile
non-builder classes). Shows whether AI seats were recorded and how much large-army play there is.

    python tools/armynet/recording_seats.py <recording dir or a folder of them> [--over 160] [--limit N]
"""
import gzip
import sys
from collections import defaultdict
from pathlib import Path

ARMY = {"army", "air"}


def one(path, over):
    teams, cls, orders = {}, {}, defaultdict(int)
    per_min = defaultdict(lambda: defaultdict(set))
    with gzip.open(path, "rt", errors="replace") as f:
        for ln in f:
            c = ln[:2]
            if c == "U ":
                p = ln.split()
                fr = int(p[1])
                if fr % 1800 < 30 and cls.get(int(p[3])) in ARMY:
                    per_min[fr // 1800][int(p[4])].add(int(p[2]))
            elif c == "C ":
                orders[int(ln.split()[2])] += 1
            elif c == "T ":
                p = ln.split()
                teams[int(p[1])] = p[3] == "true"
            elif c == "D ":
                p = ln.split()
                cls[int(p[1])] = p[3]
    peak = defaultdict(int)
    big = defaultdict(int)
    for m, by in per_min.items():
        for t, s in by.items():
            peak[t] = max(peak[t], len(s))
            big[t] += len(s) > over
    return teams, orders, peak, big, len(per_min)


def main(a):
    root = Path(a[0])
    over = int(a[a.index("--over") + 1]) if "--over" in a else 160
    lim = int(a[a.index("--limit") + 1]) if "--limit" in a else 10 ** 9
    files = [root / "orders.txt.gz"] if (root / "orders.txt.gz").exists() else sorted(root.glob("*/orders.txt.gz"))
    tot = defaultdict(int)
    for p in files[:lim]:
        teams, orders, peak, big, mins = one(p, over)
        ai = [t for t, v in teams.items() if v]
        print("%-70s %3d min  AI seats %s (orders %s)  human seats %d, peak army %d, minutes over %d: %d" % (
            p.parent.name[:70], mins, ai, [orders[t] for t in ai], len(teams) - len(ai),
            max([peak[t] for t in teams if not teams[t]] or [0]), over,
            sum(big[t] for t in teams if not teams[t])))
        tot["games"] += 1
        tot["human_big"] += sum(big[t] for t in teams if not teams[t])
        tot["ai_big"] += sum(big[t] for t in ai)
        tot["ai_orders"] += sum(orders[t] for t in ai)
        tot["ai_games"] += bool(ai)
    print("total:", dict(tot))


if __name__ == "__main__":
    main(sys.argv[1:])
