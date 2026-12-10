"""Results by which team our seat held, from h2h lists: python tools/armynet/seat_split.py <h2h.log>... [--ours rc5,rc6,v0.5.24]"""
import json
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]


def main():
    args = sys.argv[1:]
    ours = {"rc5", "rc6", "v0.5.24", "model"}
    if "--ours" in args:
        i = args.index("--ours")
        ours = set(args[i + 1].split(","))
        del args[i:i + 2]
    for lst in args:
        tally = {0: [0, 0, 0], 1: [0, 0, 0]}
        for line in Path(lst).read_text().splitlines():
            p = line.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            us = 0 if p[3] in ours else 1
            rj = REPO / p[6] / "result.json"
            if not rj.exists():
                continue
            r = json.loads(rj.read_text())["result"]
            win = r.get("winners") or []
            if not win:
                tally[us][2] += 1
            elif us not in win:
                tally[us][1] += 1
            else:
                tally[us][0] += 1
        print("%-45s ours t0 %d-%d-%d   ours t1 %d-%d-%d" % (Path(lst).name, *tally[0], *tally[1]))


if __name__ == "__main__":
    main()
