"""Lag-ladder and order-lag lines per seat, split by team and by AI, from h2h lists.

python tools/armynet/seat_lag.py <h2h.log>... [--ours rc5,rc6,v0.5.24]
"""
import re
import statistics
import sys
from collections import defaultdict
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
LAG = re.compile(r"<ApexUnstable-([^>]*)>: apex: LAG speed=([0-9.]+) set=[0-9.]+ severity=([0-9.]+) behind=([0-9.]+) orderLag=([0-9.]+)")
OLAG = re.compile(r"apex: order-lag t=([01]) ")


def main():
    args = sys.argv[1:]
    ours = {"rc5", "rc6", "v0.5.24"}
    if "--ours" in args:
        i = args.index("--ours")
        ours = set(args[i + 1].split(","))
        del args[i:i + 2]
    agg = defaultdict(lambda: {"games": 0, "lag": [], "sev": [], "behind": [], "olag": [], "olines": []})
    for lst in args:
        for line in Path(lst).read_text().splitlines():
            p = line.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            us = 0 if p[3] in ours else 1
            t = (REPO / p[6] / "infolog.txt").read_text(encoding="utf-8", errors="replace")
            per = {0: [], 1: []}
            for tm, sp, sev, beh, ol in LAG.findall(t):
                per[(1 - us) if tm == "v0.5.23" else us].append((float(sev), float(beh), float(ol)))
            oc = {0: 0, 1: 0}
            for tm in OLAG.findall(t):
                oc[int(tm)] += 1
            for tm in (0, 1):
                who = "ours" if tm == us else "v0.5.23"
                k = "%s as t%d" % (who, tm)
                a = agg[k]
                a["games"] += 1
                a["lag"].append(len(per[tm]))
                a["sev"].append(statistics.mean([x[0] for x in per[tm]]) if per[tm] else 0.0)
                a["behind"].append(max([x[1] for x in per[tm]], default=0.0))
                a["olag"].append(max([x[2] for x in per[tm]], default=0.0))
                a["olines"].append(oc[tm])
    print("%-18s %5s %9s %9s %11s %11s %9s" % ("seat", "games", "LAG/game", "mean sev", "max behind", "max ordLag", "ordlag ln"))
    for k in sorted(agg):
        a = agg[k]
        print("%-18s %5d %9.1f %9.2f %11.1f %11.1f %9.1f" % (k, a["games"], statistics.mean(a["lag"]), statistics.mean(a["sev"]),
              statistics.mean(a["behind"]), statistics.mean(a["olag"]), statistics.mean(a["olines"])))


if __name__ == "__main__":
    main()
