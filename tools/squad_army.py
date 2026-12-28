#!/usr/bin/env python3
"""The squad trial (12-27): the standing army by job, a seat, by five minutes, ours and plain 0.5.29 (its own fight census), and what was built for it.

    python tools/squad_army.py <set folder> [...]"""
import re, sys     # noqa: E401
from collections import defaultdict
from pathlib import Path
L = re.compile(r"\[(\d+)\.\d+m t(\d+)\] apex: fightcensus tasks/units/metal ([^|]*)")
ST = re.compile(r"BARAI_STATS\] team=(\d+) .*?frame=(\d+) ([^\n]*)")
for g in map(Path, sys.argv[1:]):
    T = {n: defaultdict(lambda: defaultdict(float)) for n in ("ours", "plain")}; B = {n: defaultdict(lambda: [0, 0., 0., 0.]) for n in T}
    for d in sorted(g.glob("g[0-9]*")):
        who = {}
        for n, pat in (("ours", "Apexsquad"), ("plain", "Skirmish/Apex/")):
            for p in d.rglob("apex-t*.log"):
                if pat not in p.as_posix(): continue
                who[re.search(r"t(\d+)", p.stem)[1]] = n; last = -1
                for m in L.finditer(p.read_text("utf-8", errors="replace")):
                    if int(m[1]) == last: continue
                    last = int(m[1]); c = T[n][last // 5]; c["n"] += 1
                    for k, a, b, w in re.findall(r"(\w+)=(\d+)/(\d+)/(\d+)", m[3]): c[k] += float(w); c["all"] += float(w); c["units"] += int(b); c["squads"] += int(a) * (k == "attack"); c["inatt"] += int(b) * (k == "attack")
        last = {}
        for m in ST.finditer((d / "wd/barai-gadgets.log").read_text("utf-8", errors="replace")):
            v = {k: float(x) for k, x in re.findall(r"(\w+)=(-?[\d.]+)", m[3])}; b = int(m[2]) // 9000; last[m[1], b] = v
        for (t, b), v in last.items():
            if t in who: c = B[who[t]][b]; c[0] += 1; c[1] += v["mArmy"]; c[2] += v["mLostMobile"]; c[3] += v["mBuiltReal"]
    print("== %s: standing army a seat (metal by job)" % g.name)
    for n in T:
        for k, c in sorted(T[n].items()):
            q = c["n"]; b = B[n].get(k + 1) or B[n].get(k) or [1, 0, 0, 0]; print("%-5s min %2d-%2d  units %5.1f metal %6.0f | attack %5.0f defend %5.0f raid %5.0f guard %4.0f aa %4.0f other %5.0f | attack squads %.1f of %.1f units | so far: army built %6.0f, moving lost %6.0f, all built %6.0f" % (
                n, 5 * k, 5 * k + 5, c["units"] / q, c["all"] / q, c["attack"] / q, c["defend"] / q, c["raid"] / q, c["guard"] / q, c["aa"] / q, (c["all"] - sum(c[x] for x in ("attack", "defend", "raid", "guard", "aa"))) / q, c["squads"] / q, c["inatt"] / max(c["squads"], 1), b[1] / b[0], b[2] / b[0], b[3] / b[0]))
