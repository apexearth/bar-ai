#!/usr/bin/env python3
"""When each game turned, per game of a model-vs-rules (or model-vs-model) set: from the dev gadget's periodic
[BARAI_STATS] lines (every 2 min), the model team against the other team on standing army metal (armyReal), metal
income (mInc) and enemy building metal killed so far (finished buildings in [BARAI_DEATH] whose killer is the team;
mKillStatic is metal killed BY towers, zero in Battle Blitz). For each measure: the minute from which the model
side stayed behind to the end ("behind for good"; '-' if it never fell behind for good), and whether it was ever ahead.
His standing ask (11-27): every results page says when each loss turned, not only W-L.

    python tools/armynet/loss_turn.py runtime/armynet/mvr-mvr-u4.log [--md]
"""
import json
import re
import sys
from pathlib import Path

KEYS = (("army", "armyReal"), ("income", "mInc"), ("bldg killed", "bldgKilled"))
STAT = re.compile(r"\[BARAI_STATS\] team=(\d+) .*?frame=(\d+)")
ALLY = re.compile(r"\[BARAI_STATS\] team=(\d+) ally=(\d+) ")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=\S+ cost=([\d.]+) .*?built=1 mob=0 atkteam=(-?\d+)")


def series(infolog):
    s, at, kills = {}, {}, []
    for ln in open(infolog, encoding="utf-8", errors="replace"):
        d = DEATH.search(ln)
        if d:
            if int(d.group(4)) >= 0 and d.group(4) != d.group(2):
                kills.append((int(d.group(1)), int(d.group(4)), float(d.group(3))))
            continue
        m = STAT.search(ln)
        if not m or "reason=periodic" not in ln:
            continue
        t, f = int(m.group(1)), int(m.group(2))
        kv = dict(p.split("=", 1) for p in ln.split("[BARAI_STATS]", 1)[1].split() if "=" in p)
        s.setdefault(t, {})[f // 3600] = {k: float(kv.get(k, 0) or 0) for _, k in KEYS}
        at[(t, f // 3600)] = f
    for (t, b), f in at.items():
        s[t][b]["bldgKilled"] = sum(c for fr, kt, c in kills if kt == t and fr <= f)
    return s


def allies(infolog):
    out = {}
    for ln in open(infolog, encoding="utf-8", errors="replace"):
        m = ALLY.search(ln)
        if m:
            out.setdefault(int(m.group(1)), int(m.group(2)))
    return out


def side(s, teams, k):
    """{bucket: k summed over the teams}, over the buckets every one of them has"""
    bs = set.intersection(*(set(s[t]) for t in teams))
    return {b: sum(s[t][b][k] for t in teams) for b in bs}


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
            s = series(d / "infolog.txt")
            al = allies(d / "infolog.txt")   # team games: each side summed over its teams (winners are ally ids)
            w = r.get("winners") or []
            res = "W" if al.get(team, team) in w else ("L" if w else "cap")
            ours = [t for t in s if al.get(t, t) == al.get(team, team)]
            other = [t for t in s if al.get(t, t) != al.get(team, team)]
            if team not in s or not other:
                continue
            cells = []
            for name, k in KEYS:
                mine, theirs = side(s, ours, k), side(s, other, k)
                at, ever = turn(mine, theirs)
                size = " (%.0f/%.0f)" % (mine[at // 2], theirs[at // 2]) if at is not None else ""
                cells.append("%s%s%s" % ("%d" % at if at is not None else "-", size, "" if ever else " never ahead"))
            rows.append((int(seed), d.name, res, r.get("game_minutes", 0), cells))
    rows.sort()
    if md:
        print("| seed | game | result | min | army behind for good from min | income behind from | buildings killed behind from (each: ours/theirs at that minute) |")
        print("|---|---|---|---|---|---|---|")
        for seed, name, res, mins, c in rows:
            print("| %d | `%s` | %s | %.0f | %s | %s | %s |" % (seed, name, res, mins, c[0], c[1], c[2]))
    else:
        for seed, name, res, mins, c in rows:
            print("seed %2d %-24s %-3s %4.0f min | army %s | income %s | bldg killed %s" % (seed, name, res, mins, c[0], c[1], c[2]))


if __name__ == "__main__":
    main(sys.argv[1:])
