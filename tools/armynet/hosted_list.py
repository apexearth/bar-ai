#!/usr/bin/env python3
"""The one list of his hosted games for recording (Fable 12-04): demo_census.py's rows, with whether the PC holds a
recording of each and the priority (1 standard with Apex seats, 2 other people-vs-AI games, 3 the rest).
Workhorse adds what it has recorded.

    python tools/armynet/hosted_list.py <census.tsv> <recordings dir> <out.tsv>
"""
import csv
import sys
from pathlib import Path


def main(a):
    rows = list(csv.DictReader(open(a[0], encoding="utf-8"), delimiter="\t"))
    rec = {p.name for p in Path(a[1]).iterdir() if (p / "orders.txt.gz").exists()}
    with open(a[2], "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["file", "game", "engine", "minutes", "humans", "ais", "ai_kinds", "settings", "priority",
                    "pc_recorded"])
        n = {1: 0, 2: 0, 3: 0}
        done = {1: 0, 2: 0, 3: 0}
        for r in rows:
            std, apex = r["settings"] == "standard", "Apex" in r["ai_kinds"]
            pri = 1 if std and apex else 2 if int(r["humans"]) and int(r["ais"]) else 3
            stem = r["file"][:-5] if r["file"].endswith(".sdfz") else r["file"]
            got = stem in rec
            n[pri] += 1
            done[pri] += got
            w.writerow([r["file"], r["game"], r["engine"], r["minutes"], r["humans"], r["ais"], r["ai_kinds"],
                        r["settings"], pri, int(got)])
    print("priority 1 (standard, Apex seats): %d, recorded on the PC %d" % (n[1], done[1]))
    print("priority 2 (other people-vs-AI): %d, recorded on the PC %d" % (n[2], done[2]))
    print("priority 3 (rest): %d, recorded on the PC %d" % (n[3], done[3]))


if __name__ == "__main__":
    main(sys.argv[1:])
