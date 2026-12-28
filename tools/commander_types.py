#!/usr/bin/env python3
"""Which unit types are commanders (losing every one of a side's commanders loses it the game, BAR's default end) and
what each decoy imitates (an enemy sees a decoy as that), for the recordings made before the recorder wrote these
(stats v6, 12-21). A lookup by unit name for data only; the model never sees names, and the live AI and new
recordings read both from the game's unit definitions (customParams iscommander, decoyfor).

    python tools/commander_types.py [--games 400]   -> G:/bar-ai-archive/unit-stats/commanders.json

Commanders: the recorder's class column of the D lines ("com", from customParams.iscommander), over a spread of
recordings of every game version. Decoys: the game files' units with a decoyfor (the type they imitate).
"""
import gzip
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402

RECS = Path("G:/bar-ai-archive/public-replays/recordings")
OUT = Path("G:/bar-ai-archive/unit-stats/commanders.json")


def classes(path):
    """{name: class} from a recording's D lines (they come first)."""
    out = {}
    with gzip.open(path, "rt", errors="replace") as fh:
        for ln in fh:
            if ln.startswith("D "):
                p = ln.split(" ", 4)
                out[p[2]] = p[3]
            elif out and not ln.startswith("DH"):
                break
    return out


def main(n_games):
    dirs = sorted(d for d in RECS.iterdir() if (d / "orders.txt.gz").exists())
    by_version = {}
    for d in dirs:                       # every game version, then a spread of the rest
        by_version.setdefault(d.name.rsplit("_", 1)[-1], d)
    pick = list(by_version.values()) + dirs[::max(1, len(dirs) // n_games)]
    com, seen = set(), set()
    for d in pick:
        cl = classes(d / "orders.txt.gz")
        seen |= set(cl)
        com |= {n for n, c in cl.items() if c == "com"}
    decoy = {}                           # every decoy: the type it imitates
    units = bar_env.load().game_sdd / "units"
    for f in units.rglob("*.lua"):
        txt = f.read_text(errors="replace")
        # the unit's own decoyfor is the first; a later one is the customparams copy, which the engine does not use
        # (12-21 review: the Maw's says itself, its own says Dragon's Teeth)
        m = re.search(r"decoyfor\s*=\s*\"([^\"]+)\"", txt)
        if m:
            decoy[f.stem] = m.group(1)
        # level-up commanders' decoys are made in a loop: unitsTable["armdecomlvl" .. i].decoyfor = "armcomlvl" .. i
        loop = re.search(r"for\s+i\s*=\s*(\d+)\s*,\s*(\d+)\s+do", txt)
        gen = re.findall(r"unitsTable\[\"(\w+)\"\s*\.\.\s*i\]\.decoyfor\s*=\s*\"(\w+)\"\s*\.\.\s*i", txt)
        if gen:
            decoy.pop(f.stem, None)      # the file's own name is not a unit here
            lo, hi = (int(loop.group(1)), int(loop.group(2))) if loop else (2, 10)
            for d, t in gen:
                for i in range(lo, hi + 1):
                    decoy[d + str(i)] = t + str(i)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"commander": sorted(com), "decoy_for": dict(sorted(decoy.items()))}, indent=1))
    print("%d recordings, %d versions, %d unit types seen: %d commanders, %d decoys -> %s"
          % (len(pick), len(by_version), len(seen), len(com), len(decoy), OUT))


if __name__ == "__main__":
    a = sys.argv[1:]
    main(int(a[a.index("--games") + 1]) if "--games" in a else 400)
