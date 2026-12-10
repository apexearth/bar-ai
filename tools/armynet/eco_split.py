#!/usr/bin/env python3
"""Model seat against the other seat, from a file of story.py --bucket outputs (one block per game headed
'################ sN  model=tK'): per 2-minute bucket, army spend, eco spend, metal lost and metal killed.
    python tools/armynet/eco_split.py runtime/armynet/mac/eco4b-raw.txt [--to 10]
Tells "fields less army because it spends less on it" from "because it loses more of it"."""
import re
import sys

ROW = re.compile(r"^\s*([\d.]+) \| ([AB])\s+\|\s*(\S+)\s+(\S+).*?\|\s*(\d+)\s+([\d.]+) \| (\S+)\s*\|\s*(\d+) ")


def main():
    path = sys.argv[1]
    to = float(sys.argv[sys.argv.index("--to") + 1]) if "--to" in sys.argv else 10.0
    games, cur, story = {}, None, False
    for ln in open(path, encoding="utf-8", errors="replace"):
        m = re.match(r"#+ s(\d+)\s+model=t(\d)", ln)
        if m:
            cur = (int(m.group(1)), "A" if m.group(2) == "0" else "B")
            games[cur] = {}
            continue
        if ln.startswith("== "):
            story = ln.startswith("== story")
            continue
        r = ROW.match(ln) if story and cur else None
        if not r or float(r.group(1)) > to:
            continue
        sp = r.group(7).split("/")
        arm, eco = (float(sp[0]), float(sp[1])) if len(sp) == 4 else (0.0, 0.0)
        games[cur].setdefault(float(r.group(1)), {})[r.group(2)] = (int(r.group(5)), arm, eco, int(r.group(8)))
    print("per game to minute %g: model seat vs the other (army standing at the end | army spend | eco spend | "
          "lost | killed = the other's lost)" % to)
    tot = [0.0] * 8
    for (s, ms), bk in sorted(games.items()):
        os_ = "B" if ms == "A" else "A"
        last = max(bk)
        v = [bk[last][ms][0], bk[last][os_][0],
             sum(b[ms][1] for b in bk.values()), sum(b[os_][1] for b in bk.values()),
             sum(b[ms][2] for b in bk.values()), sum(b[os_][2] for b in bk.values()),
             sum(b[ms][3] for b in bk.values()), sum(b[os_][3] for b in bk.values())]
        tot = [a + b for a, b in zip(tot, v)]
        print("s%d  army %6.0f / %6.0f | arm spend %6.0f / %6.0f | eco spend %6.0f / %6.0f | lost %6.0f / %6.0f" % (
            s, *v))
    n = max(len(games), 1)
    print("mean army %6.0f / %6.0f | arm spend %6.0f / %6.0f | eco spend %6.0f / %6.0f | lost %6.0f / %6.0f" % tuple(
        t / n for t in tot))


if __name__ == "__main__":
    main()
