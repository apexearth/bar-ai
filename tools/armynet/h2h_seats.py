#!/usr/bin/env python3
"""Per game of a blitz_games.sh head-to-head (two serves, one per seat): the result from the candidate's side and
each seat's answer delay from its serve log (its "late orders" lines: decisions, share more than one step
behind from minute 1 on, and the time from reading a state to writing its orders, mean and worst minute, the first
minute dropped so a GPU seat's warm-up does not count; lag counts only whole 10-frame steps, the max is the whole
game's).

    python tools/armynet/h2h_seats.py <set> [<set> ...]      e.g. h2h-cpu h2h-cpuswap
"""
import json
import re
import sys
from pathlib import Path

LATE = re.compile(r"minute (\d+) late orders (\d+) of (\d+) decisions .*?all game (\d+) of (\d+), mean lag ([\d.]+), "
                  r"max (\d+)")
COMPUTE = re.compile(r"decisions (\d+), steps between them mean [\d.]+ max \d+, compute mean ([\d.]+) s")


def delay(log):
    """(decisions, late, mean lag) from minute 1 on (the all-game totals less minute 0's), and the game's max lag."""
    if not log.exists():
        return None
    first = last = None
    for ln in log.read_text(errors="replace").splitlines():
        m = LATE.search(ln)
        if m:
            first = first or m
            last = m
    if last is None:
        return None
    n1, l1, s1 = int(last.group(5)), int(last.group(4)), float(last.group(6)) * int(last.group(5))
    if int(first.group(1)) == 0 and first is not last:
        n0, l0, s0 = int(first.group(5)), int(first.group(4)), float(first.group(6)) * int(first.group(5))
        n1, l1, s1 = n1 - n0, l1 - l0, s1 - s0
    # the per-minute compute lines (seconds from reading a state to writing its orders), the first one dropped
    comp = [(int(m.group(1)), float(m.group(2))) for m in COMPUTE.finditer(log.read_text(errors="replace"))][1:]
    cn = sum(c[0] for c in comp)
    ms = 1000.0 * sum(c[0] * c[1] for c in comp) / max(cn, 1)
    worst = 1000.0 * max((c[1] for c in comp), default=0.0)
    return n1, l1, s1 / max(n1, 1), int(last.group(7)), ms, worst


def main(sets):
    root = Path(__file__).resolve().parents[2]
    rows = []
    for st in sets:
        log = root / "runtime/armynet" / ("mvr-%s.log" % st)
        if not log.exists():
            continue
        for ln in log.read_text().splitlines():
            m = re.match(r"seed (\d+) model t(\d) faction \S+ (\S+)", ln)
            if not m:
                continue
            s, mt, out = int(m.group(1)), int(m.group(2)), root / m.group(3)
            try:
                r = json.loads((out / "result.json").read_text())["result"]
            except (OSError, ValueError, KeyError):
                continue
            if not r.get("valid") or r.get("crashed"):
                res = "invalid"
            elif not r.get("winners"):
                res = "draw"
            else:
                res = "win" if mt in r["winners"] else "loss"
            a = delay(root / "runtime/armynet" / ("mvr-%s-s%d.log" % (st, s)))
            b = delay(root / "runtime/armynet" / ("mvr-%s-s%d-other.log" % (st, s)))
            rows.append((st, s, mt, res, r.get("game_minutes"), a, b))
    print("| set | seed | cand seat | cand result | minutes | cand: decisions, ms a decision (worst minute), late steps |"
          " other: decisions, ms a decision (worst minute), late steps |")
    print("|---|---|---|---|---|---|---|")
    fmt = lambda d: "-" if d is None else "%d, %.0f ms (%.0f), %.1f%% late, max lag %d fr" % (
        d[0], d[4], d[5], 100.0 * d[1] / max(d[0], 1), d[3])
    for st, s, mt, res, mins, a, b in rows:
        print("| %s | %d | t%d | %s | %s | %s | %s |" % (st, s, mt, res, mins, fmt(a), fmt(b)))
    w = sum(r[3] == "win" for r in rows)
    lo = sum(r[3] == "loss" for r in rows)
    d = sum(r[3] == "draw" for r in rows)
    print()
    print("candidate %d-%d-%d (win-loss-draw) over %d valid games" % (w, lo, d, w + lo + d))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
