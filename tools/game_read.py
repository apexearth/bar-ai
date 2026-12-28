#!/usr/bin/env python3
"""What each side did in one recorded game, for a person reading it: orders by kind, the build orders in time,
what got finished, what died. Names are for people reading; the model never sees them.

    python tools/game_read.py <orders.txt.gz> [--minutes 10]
"""
import gzip
import sys
from collections import Counter, defaultdict

KIND = {10: "move", 2: "remove", 40: "repair", 25: "guard", 1: "insert", 90: "reclaim", 50: "movestate",
        45: "firestate", 0: "stop", 5: "wait", 15: "patrol", 16: "fight", 20: "attack", 115: "repeat"}


def mmss(f):
    s = int(f) // 30
    return "%d:%02d" % (s // 60, s % 60)


PHASES = ((0, 5), (5, 10), (10, 20), (20, 40), (40, 90))
# players' actions per minute by phase, median of 150 recorded games (12-21; scratchpad apm.py): one action is one
# gesture, the orders given in one frame
PLAYER_APM = {(0, 5): 47, (5, 10): 76, (10, 20): 67, (20, 40): 46, (40, 90): 41}


def apm(path):
    """{team: {"lo-hi": actions per minute}}: frames in which the team gave an order, per minute of each phase it
    lived through a whole minute of. Fire and move state orders are left out (the engine gives one to every new
    unit, and the recording does not mark them; players give 0.3% of their orders as these)."""
    acts, end = defaultdict(set), 0
    with gzip.open(path, "rt", errors="replace") as fh:
        for ln in fh:
            if ln.startswith("C "):
                p = ln.split()
                f = int(p[1])
                end = max(end, f)
                if int(p[5]) not in (45, 50):
                    acts[int(p[2])].add(f)
    out = {}
    for team, fr in acts.items():
        fr = sorted(fr)
        last = min(end, fr[-1] + 1800)
        out[team] = {}
        for lo, hi in PHASES:
            a, b = lo * 1800, min(hi * 1800, last)
            if b - a >= 1800:
                out[team]["%d-%d" % (lo, hi)] = round(sum(a <= f < b for f in fr) / ((b - a) / 1800), 1)
    return out


def read(path, minutes):
    end = minutes * 1800
    name, ai = {}, {}
    orders, done, died, builds = defaultdict(Counter), defaultdict(list), defaultdict(Counter), defaultdict(list)
    frames = defaultdict(Counter)   # unfinished buildings that went away (decayed when left, or reclaimed): not combat
    finished, team_ally = set(), {}
    with gzip.open(path, "rt", errors="replace") as fh:
        for ln in fh:
            p = ln.split()
            if not p:
                continue
            t = p[0]
            if t == "D":
                name[int(p[1])] = p[2]
            elif t == "T":
                team_ally[int(p[1])] = int(p[2])
                ai[int(p[1])] = p[3] == "1"
            elif t == "C" and int(p[1]) <= end:
                team, cmd = int(p[2]), int(p[5])
                if cmd < 0:
                    orders[team]["build"] += 1
                    builds[team].append((int(p[1]), name.get(-cmd, str(-cmd)), name.get(int(p[4]), "?")))
                else:
                    orders[team][KIND.get(cmd, "cmd%d" % cmd)] += 1
            elif t == "F" and int(p[1]) <= end:
                done[int(p[4])].append((int(p[1]), name.get(int(p[3]), p[3])))
                finished.add(int(p[2]))
            elif t == "K" and int(p[1]) <= end:
                team, by = int(p[4]), int(p[9]) if len(p) > 9 else -1
                enemy = by >= 0 and team_ally.get(by, -2) != team_ally.get(team, -3)
                if enemy:
                    died[team][name.get(int(p[3]), p[3])] += 1
                elif int(p[2]) not in finished:
                    frames[team][name.get(int(p[3]), p[3])] += 1
                else:
                    died[team][name.get(int(p[3]), p[3]) + " (not by an enemy)"] += 1
    for team in sorted(set(orders) | set(done)):
        print("== team %d %s" % (team, "(AI)" if ai.get(team) else ""))
        print("orders:", ", ".join("%s %d" % kv for kv in orders[team].most_common()))
        print("build orders, in time (what, by whom):")
        print("  " + "; ".join("%s %s<%s" % (mmss(f), w, b) for f, w, b in builds[team][:60]))
        fin = Counter(n for _, n in done[team])
        print("finished:", ", ".join("%s %d" % kv for kv in fin.most_common()))
        print("first finished:", "; ".join("%s %s" % (mmss(f), n) for f, n in done[team][:20]))
        print("killed:", ", ".join("%s %d" % kv for kv in died[team].most_common()) or "nothing")
        print("unfinished frames gone (left to decay or taken back):",
              ", ".join("%s %d" % kv for kv in frames[team].most_common()) or "none")


if __name__ == "__main__":
    a = sys.argv[1:]
    read(a[0], int(a[a.index("--minutes") + 1]) if "--minutes" in a else 10)
