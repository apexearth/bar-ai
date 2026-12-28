#!/usr/bin/env python3
"""The squad trial (12-27): what each side lost and where, ours beside plain 0.5.29 in the same games (metal a game).

    python tools/squad_losses.py <set folder> [...]

Where: by the share of the way from the side's own start to the enemy's (home under 0.25, own half, his half, his home over 0.75)."""
import json, math, re, sys   # noqa: E401
from collections import defaultdict
from pathlib import Path
Q = re.compile(r"BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\S+) cost=(\d+) x=(-?\d+) z=(-?\d+).*?mob=(\d) atkteam=(-?\d+)")
S = re.compile(r"BARAI_START\] team=(\d+) x=(-?\d+) z=(-?\d+)")
mean = lambda v: tuple(sum(x) / len(v) for x in zip(*v))      # noqa: E731
for g in map(Path, sys.argv[1:]):
    T, games = defaultdict(lambda: [0., 0.]), 0
    for r in map(json.loads, (g / "games.jsonl").read_text().splitlines()):
        log = (g / ("g%02d" % r["game"]) / "wd/barai-gadgets.log").read_text("utf-8", errors="replace"); games += 1; e = r.get("each", 1)
        st = {int(m[1]): (float(m[2]), float(m[3])) for m in S.finditer(log)}; end = r["minutes"] * 1800 - 300
        for m in Q.finditer(log):
            f, t, u, c, x, z, mob, a = int(m[1]), int(m[2]), m[3], int(m[4]), int(m[5]), int(m[6]), m[7] == "1", int(m[8])
            if a < 0 or a // e == t // e or f > end or t not in st: continue
            p, q = (mean([v for k, v in st.items() if k // e == s]) for s in (t // e, 1 - t // e)); w = math.dist((x, z), p); w = w / (w + math.dist((x, z), q))
            kind = "commander" if u.endswith("com") else "builders" if mob and re.search(r"c[kvas]$|ch$", u) else "army" if mob else "buildings"
            where = "home" if w < .25 else "own half" if w < .5 else "his half" if w < .75 else "his home"
            for k in ((kind, where), (kind, "all"), ("everything", where), ("everything", "all"), ("everything", "minute %02d-%02d" % (f // 9000 * 5, f // 9000 * 5 + 5))): T[k][t // e != r["seat"]] += c
    print("== %s, %d games: metal a game lost by   ours | plain 0.5.29" % (g.name, games))
    for k, (a, b) in sorted(T.items()): print("%-12s %-14s %6.0f | %6.0f   %s" % (*k, a / games, b / games, "%+4.0f%%" % (100 * (a - b) / max(b, 1))))
