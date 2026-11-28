#!/usr/bin/env python3
"""The seats of recorded games: team, allyteam, AI or human, and the winners, from each game's orders.txt.gz.

    python tools/armynet/game_seats.py <recording folder> [...]
"""
import gzip
import sys
from pathlib import Path


def seats(folder):
    teams, winners, last = [], None, 0
    with gzip.open(Path(folder) / "orders.txt.gz", "rt", encoding="utf-8", errors="replace") as f:
        for ln in f:
            if ln.startswith("T "):
                p = ln.split()
                teams.append((int(p[1]), int(p[2]), p[3] == "1"))
            elif ln.startswith("W "):
                winners = ln.split()[2:]
            elif ln[:2] in ("U ", "C ", "K "):
                last = max(last, int(ln.split()[1]))
    return teams, winners, last / 30 / 60


def main(a):
    for folder in a:
        teams, winners, mins = seats(folder)
        print("%s  %.1f min  winners %s" % (Path(folder).name[:60], mins, winners))
        for t, al, ai in teams:
            print("   team %2d ally %d %s" % (t, al, "AI" if ai else "human"))


if __name__ == "__main__":
    main(sys.argv[1:])
