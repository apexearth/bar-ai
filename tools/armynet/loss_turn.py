#!/usr/bin/env python3
"""When each game turned, per game of a model-vs-rules (or model-vs-model) set: from the dev gadget's periodic
[BARAI_STATS] lines (every 2 min), the model team against the other team on standing army metal (armyReal), metal
income (mInc) and enemy building metal killed so far (mKillStatic). For each measure: the minute from which the model
side stayed behind to the end ("behind for good"; '-' if it never fell behind for good), and whether it was ever ahead.
His standing ask (11-27): every results page says when each loss turned, not only W-L.

    python tools/armynet/loss_turn.py runtime/armynet/mvr-mvr-u4.log [--md]
"""
import json
import re
import sys
from pathlib import Path

KEYS = (("army", "armyReal"), ("income", "mInc"), ("bldg killed", "mKillStatic"))
STAT = re.compile(r"\[BARAI_STATS\] team=(\d+) .*?frame=(\d+)")


def series(infolog):
    s = {}
    for ln in open(infolog, encoding="utf-8", errors="replace"):
        m = STAT.search(ln)
        if not m or "reason=periodic" not in ln:
            continue
        t, f = int(m.group(1)), int(m.group(2))
        kv = dict(p.split("=", 1) for p in ln.split("[BARAI_STATS]", 1)[1].split() if "=" in p)
        s.setdefault(t, {})[f // 3600] = {k: float(kv.get(k, 0) or 0) for _, k in KEYS}
    return s


def turn(mine, theirs):
    """(minute behind for good or None, ever ahead) over the buckets both sides have."""
    ks = sorted(set(mine) & set(theirs))
    if not ks:
        return None, False
    ahead = any(mine[k] > theirs[k] for k in ks)
    start = None
    for k in reversed(ks):
        if mine[k] < theirs[k]:
            start = k
        else:
            break
    return (start * 2 if start is not None else None), ahead


def main(a):
    md = "--md" in a
    rows = []
    for lg in [x for x in a if not x.startswith("--")]:
        for ln in open(lg, encoding="utf-8"):
            p = ln.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            seed, team, d = p[1], int(p[3].lstrip("t")), Path(p[6])
            try:
                r = json.load(open(d / "result.json"))["result"]
            except (OSError, ValueError, KeyError):
                continue
            w = r.get("winners") or []
            res = "W" if team in w else ("L" if w else "cap")
            s = series(d / "infolog.txt")
            other = [t for t in s if t != team]
            if team not in s or not other:
                continue
            o = other[0]
            cells = []
            for name, k in KEYS:
                at, ever = turn({b: v[k] for b, v in s[team].items()}, {b: v[k] for b, v in s[o].items()})
                cells.append("%s%s" % ("%d" % at if at is not None else "-", "" if ever else " (never ahead)"))
            rows.append((int(seed), res, r.get("game_minutes", 0), cells))
    rows.sort()
    if md:
        print("| seed | result | min | army behind for good from min | income behind from | buildings killed behind from |")
        print("|---|---|---|---|---|---|")
        for seed, res, mins, c in rows:
            print("| %d | %s | %.0f | %s | %s | %s |" % (seed, res, mins, c[0], c[1], c[2]))
    else:
        for seed, res, mins, c in rows:
            print("seed %2d %-3s %4.0f min | army %s | income %s | bldg killed %s" % (seed, res, mins, c[0], c[1], c[2]))


if __name__ == "__main__":
    main(sys.argv[1:])
