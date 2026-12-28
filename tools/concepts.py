#!/usr/bin/env python3
"""The decisions in the lessons, sliced by what they are (from stats, never names): how many of each, and in how many games. For evening out what is practised (12-24).

    python tools/concepts.py [--games 150] [--save]"""
import collections
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SORT = {0: "lab", 1: "converter", 2: "energy", 3: "constructor", 4: "nano turret", 5: "army", 6: "turret", -1: "other building"}
CMD = {10: "move", 16: "fight-move", 20: "attack", 25: "guard", 40: "repair", 90: "reclaim", 105: "d-gun", 125: "resurrect", 5: "wait", 0: "stop", 50: "hold/roam", 45: "fire state", 115: "repeat", 145: "fly/land", 1: "queue insert", 2: "take out of queue"}


def slices(g):
    """fn(order row) -> its slice."""
    c, R = ex.STAT_NAMES.index, g.raw
    k = np.array([g.sort_of(d) for d in range(len(R))])
    mx, good = R[:, c("metal_extract")], R[:, 0]
    low = {s: np.median(good[(k == s) & (good > 0)]) if ((k == s) & (good > 0)).any() else 1 for s in range(-1, 7)}
    better = {d for d in range(len(R)) if mx[d] > mx[mx > 0].min() * 1.5}
    makes = {int(d): {int(x) for x in op} for d, op in g.opts.items()}
    con2 = {d for d, op in makes.items() if R[d, c("speed")] > 0 and op & better}

    def of(o):
        d, cmd = int(o[3]), int(o[4])
        who = "commander" if R[d, c("commander")] > 0 else {0: "lab", 3: "constructor", 4: "nano turret", 5: "army"}.get(int(k[d]), "other")
        if cmd >= 0:
            return "%s: %s" % (who, CMD.get(cmd, "area or other"))
        b = -cmd
        s = int(k[b])
        if s == 0:
            return "build: advanced lab" if con2 & makes.get(b, set()) else "build: lab"
        if mx[b] > 0:
            return "build: advanced extractor" if b in better else "build: extractor"
        if s == 3:
            return "lab makes: advanced constructor" if b in con2 else "lab makes: constructor"
        return "%s: %s%s" % ("lab makes" if who == "lab" else "build", "dear " if good[b] > 3 * low[s] else "", SORT[s])
    return of


def one(p):
    g, n = ex.Game(p), collections.Counter()
    of = slices(g)
    for t in g.players():
        n.update(of(d[1][0]) for d in g.decisions(t, 1 << 30) if d[1] is not None)
    return n


if __name__ == "__main__":
    a = sys.argv[1:]
    L = [ex.VIEWS / x for x in sorted({x.strip() for x in open("G:/bar-ai-archive/models/isidis32/games.txt", encoding="utf-8") if x.strip()})]
    L = [L[i] for i in np.random.default_rng(5).permutation(len(L))[:int(a[a.index("--games") + 1]) if "--games" in a else 150]]
    with ProcessPoolExecutor(4) as pool:
        R = list(pool.map(one, L, chunksize=4))
    n, tot = sum(R, collections.Counter()), sum(sum(r.values()) for r in R)
    if "--save" in a:       # what opening_net.py reads (RARE)
        Path(__file__).with_name("slices.json").write_text(json.dumps({s: round(v / tot, 6) for s, v in n.most_common()}, indent=0))
    print("%d games, %d decisions, %d slices" % (len(L), tot, len(n)))
    for s, v in n.most_common():
        print("%-34s %7d  %6.2f%%  1 in %-6d games with it %3.0f%%" % (s, v, 100 * v / tot, tot // v, 100 * np.mean([r[s] > 0 for r in R])))
