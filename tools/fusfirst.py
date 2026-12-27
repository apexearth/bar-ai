#!/usr/bin/env python3
"""Fusion or extractor upgrade first? Per AI version, over finished matches with several AIs.

    python tools/fusfirst.py matches/val543/* [--seats]

Per version: seats that ordered a fusion before any upgrade, median minute of each first order, orders of both before
minute 15, how often a fusion was taken over a waiting upgrade, and mean metal income at minutes 10, 15 and 20.
"""
import re
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from statistics import median

DEC = re.compile(r"\[f=0*(\d+)\].*apex: decide t=(\d+) \w+ #\d+ -> (\w+)/(\w+):(\w+) .*?why=(\w+) over (\S+)")
FUS = re.compile(r"^(arm|cor|leg)(fus|afus|ckfus)$")
STATS = re.compile(r"BARAI_STATS\] team=(\d+) .*?frame=(\d+) .*?\bmInc=([0-9.]+)")
MIN = 1800.0
LATE = 15 * 1800


def seats_of(folder):
    out, cur = {}, None
    for line in (folder / "script.txt").read_text(encoding="utf-8", errors="replace").splitlines():
        s = line.strip().rstrip(";")
        if s.startswith("[AI"):
            cur = {}
        elif s.startswith("[") and not s.startswith("[OPTIONS"):
            cur = None
        elif cur is not None and "=" in s:
            k, v = s.split("=", 1)
            cur[k.lower()] = v
            if "team" in cur and "shortname" in cur and "version" in cur:
                out[int(cur["team"])] = cur["shortname"] + ":" + cur["version"]
    return out


def one(folder):
    folder = Path(folder)
    if not (folder / "infolog.txt").exists() or not (folder / "script.txt").exists():
        return []
    seats = {t: dict(match=folder.name, ai=a, team=t, fus=None, up=None, nf=0, nu=0, over=0, estall=0, inc={})
             for t, a in seats_of(folder).items() if a.startswith("Apex")}
    with open(folder / "infolog.txt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            if "apex: decide t=" in line:
                m = DEC.search(line)
                s = seats.get(int(m[2])) if m else None
                if s is None:
                    continue
                f = int(m[1])
                if m[3] == "energy" and FUS.match(m[5]):
                    s["fus"] = s["fus"] or f
                    if f < LATE:
                        s["nf"] += 1
                        s["over"] += m[7] == "metal/mexup"
                        s["estall"] += m[6] == "estall"
                elif m[3] == "metal" and (m[4] == "mexup" or "moho" in m[5]):
                    s["up"] = s["up"] or f
                    s["nu"] += f < LATE
            elif "BARAI_STATS]" in line:
                m = STATS.search(line)
                s = seats.get(int(m[1])) if m else None
                if s is not None and int(m[2]) in (18000, 27000, 36000):
                    s["inc"][int(m[2]) // 1800] = float(m[3])
    return list(seats.values())


def main():
    show = "--seats" in sys.argv
    folders = [a for a in sys.argv[1:] if not a.startswith("--")]
    with ProcessPoolExecutor(8) as ex:
        rows = [s for r in ex.map(one, folders) for s in r]
    mn = lambda f: f"{f / MIN:.1f}" if f else "-"
    if show:
        for s in rows:
            print(f"{s['match'][:40]:40s} {s['ai']:22s} t{s['team']:<2d} fusion {mn(s['fus']):>5} upgrade {mn(s['up']):>5}"
                  f" | before 15: fusions {s['nf']:3d} upgrades {s['nu']:3d} over-upgrade {s['over']:3d} | {s['inc']}")
    for ai in sorted({s["ai"] for s in rows}):
        g = [s for s in rows if s["ai"] == ai]
        first = sum(1 for s in g if s["fus"] and (not s["up"] or s["fus"] < s["up"]))
        med = lambda k: mn(median([s[k] for s in g if s[k]] or [0]))
        inc = " ".join(f"m{q}={sum(v) / len(v):.0f}" for q in (10, 15, 20)
                       if (v := [s["inc"][q] for s in g if q in s["inc"]]))
        print(f"{ai:24s} seats {len(g):3d} | fusion first {first:3d} | first fusion {med('fus')} upgrade {med('up')}"
              f" | orders before 15: fusion {sum(s['nf'] for s in g)} (over an upgrade {sum(s['over'] for s in g)},"
              f" estall {sum(s['estall'] for s in g)}) upgrade {sum(s['nu'] for s in g)} | income {inc}")


if __name__ == "__main__":
    main()
