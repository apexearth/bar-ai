#!/usr/bin/env python3
"""One row per objectives_army.py output file (one seat each): the headline numbers side by side.

    python tools/armynet/seat_table.py <file> [...]
"""
import re
import sys
from pathlib import Path

PATS = [
    ("samples", r"army samples (\d+)"),
    ("their half", r"all units [\d.]+ metal ([\d.]+)"),
    ("idle home", r"commitment all .*?idle:home ([\d.]+)"),
    ("kill/1k", r"building metal killed there (\d+) per 1,000"),
    ("lost/killed", r"per building metal killed there \d+: ([\d.]+)"),
    ("in contact", r"in contact \(an armed enemy within reach\) ([\d.]+)"),
    ("outgunned", r"within 1000: outgunned ([\d.]+)"),
    ("lost outg", r"by its odds: outgunned ([\d.]+)"),
    ("at contact", r"there at contact ([\d.]+)"),
    ("lost fights", r"lost \(ours lost over theirs\) ([\d.]+)"),
    ("outranged/g", r"inside its range \(correction: stop at our own range\): ([\d.]+) per game"),
    ("outr share", r"per game, ([\d.]+) of our army metal lost"),
]


def row(path):
    t = Path(path).read_text(encoding="utf-8", errors="replace")
    out = []
    for _, p in PATS:
        m = re.search(p, t)
        out.append(m.group(1) if m else "-")
    return out


def main(a):
    print("| seat | " + " | ".join(k for k, _ in PATS) + " |")
    print("|---" * (len(PATS) + 1) + "|")
    for p in a:
        print("| %s | %s |" % (Path(p).stem, " | ".join(row(p))))


if __name__ == "__main__":
    main(sys.argv[1:])
