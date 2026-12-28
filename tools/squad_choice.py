#!/usr/bin/env python3
"""The squad trial (12-27): where the network overrules BARb's own choice of target, and how those fights end.

    python tools/squad_choice.py <set folder> [...]

One choice a squad per 45 s. Same: the target is within 1000 of BARb's own pick. A fight: metal that died within 900 of the target in the 45 s after; ours the
trial's seat (seat from games.jsonl). Also the share of all metal killed and lost in the game that fell near a squad's target within its 45 s: how much of the
war these choices reach at all."""
import json, math, re, sys   # noqa: E401
from collections import defaultdict
from pathlib import Path
P = re.compile(r"squad-net t=(\d+) f=(\d+) seen=\d+ lead=(\S+) id=(\d+) n=(\d+) pow=(\S+) at=(\S+) own=(\S+) net=(\S+) how=fight rank=\S+ p=(\S+) pgo=\S+ takeable=(\d+)")
Q = re.compile(r"BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\S+) cost=(\d+) x=(-?\d+) z=(-?\d+).*?mob=(\d) atkteam=(-?\d+)")
S = re.compile(r"BARAI_START\] team=(\d+) x=(-?\d+) z=(-?\d+)")
xy = lambda s: tuple(map(float, s.split(",")))      # noqa: E731
T = defaultdict(lambda: defaultdict(float)); reach = defaultdict(float)
for g in map(Path, sys.argv[1:]):
    for r in map(json.loads, (g / "games.jsonl").read_text().splitlines()):
        d = g / ("g%02d" % r["game"]) / "wd"; seat, e = r["seat"], r.get("each", 1); side = lambda t: t // e      # noqa: E731
        text = "".join(p.read_text("utf-8", errors="replace") for p in [d / "infolog.txt", *d.rglob("apex-t*.log")]); log = (d / "barai-gadgets.log").read_text("utf-8", errors="replace")
        dead = [tuple(map(int, m.group(1, 2, 4, 5, 6, 8))) for m in Q.finditer(log)]; dead = [x for x in dead if x[5] >= 0 and side(x[5]) != side(x[1])]
        st = {int(m[1]): (float(m[2]), float(m[3])) for m in S.finditer(log)}; me, he = (tuple(sum(st[t][j] for t in st if side(t) == a) / e for j in (0, 1)) for a in (seat, 1 - seat))
        last, hit = {}, set()
        for m in sorted({m.group(0): m for m in P.finditer(text)}.values(), key=lambda m: int(m[2])):
            f = int(m[2])
            if side(int(m[1])) != seat or f - last.get(m[4], -9999) < 1350: continue
            last[m[4]] = f; at, own, net = xy(m[7]), xy(m[8]), xy(m[9]); near = [i for i, x in enumerate(dead) if f <= x[0] < f + 1350 and math.dist((x[3], x[4]), net) < 900]
            k, l = (sum(dead[i][2] for i in near if (side(dead[i][1]) != seat) == w) for w in (True, False)); hit.update(near)
            home = math.dist(net, me) < math.dist(net, he)
            for key in ("all", "same" if math.dist(own, net) < 1000 else "overruled", ("same" if math.dist(own, net) < 1000 else "overruled") + (", our half" if home else ", his half"), "one unit" if int(m[5]) == 1 else "2-4 units" if int(m[5]) < 5 else "5 and more",
                        "one target to choose" if int(m[11]) == 1 else "more targets"):
                c = T[key]; c["n"] += 1; c["k"] += k; c["l"] += l; c["fights"] += k + l > 0; c["units"] += int(m[5]); c["walk"] += math.dist(at, net); c["walkown"] += math.dist(at, own); c["good"] += k > l
        for i, x in enumerate(dead):
            w = "killed" if side(x[1]) != seat else "lost"; reach[w] += x[2]; reach[w + " near"] += x[2] * (i in hit)
for k, c in sorted(T.items()):
    n = c["n"]; print("%-24s %5d choices, %4.1f units, walk %5.0f (BARb's %5.0f) | a fight in %2.0f%%, won %2.0f%% of them | killed %4.0f lost %4.0f a choice, killed %2.0f%% of all" % (k, n, c["units"] / n, c["walk"] / n, c["walkown"] / n, 100 * c["fights"] / n, 100 * c["good"] / max(c["fights"], 1), c["k"] / n, c["l"] / n, 100 * c["k"] / max(c["k"] + c["l"], 1)))
print("near a squad's target in its 45 s: %.0f%% of all we killed, %.0f%% of all we lost" % tuple(100 * reach[w + " near"] / reach[w] for w in ("killed", "lost")))
