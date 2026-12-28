#!/usr/bin/env python3
"""The openings in the recorded replays: every build order of the first minutes, one small file per game.

    python tools/openings.py extract [--workers 6] [--minutes 10]   -> G:/bar-ai-archive/openings/<stem>.json.gz
    python tools/openings.py stats [--minutes 8]                     -> the numbers for results/data/

A recording is tools/replay_orders.py's orders.txt.gz. Per game the extract keeps:
    meta   map, size, engine, preset, metal spots, and per team: ally, AI or not, player name, skill, faction, won
    defs   defid -> [name, class, metal, speed]           (only the defs the game used)
    names  defid -> name, every unit type                 (to join old recordings to a version's stats)
    stat_names, stats   defid -> every stat (V 3 recordings; empty for V 2)
    options             builder defid -> the defids it can build (V 3)
    builds [frame, team, uid, builder defid, built defid, mods, x, z, facing]   every order with a negative cmdid;
           x z facing empty (None) for a factory's unit orders
    fin    [frame, team, uid, defid, x, z]                 every unit finished
    start  team -> [x, z]                                  the commander at frame 0
    seen   [frame, ally, uid, defid, team, x, z]           the first time each ally team saw (in sight, not radar)
                                                           each enemy unit
"""
import gzip
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

REC = Path("G:/bar-ai-archive/public-replays/recordings")
MANIFEST = Path("G:/bar-ai-archive/public-replays/manifest.jsonl")
OUT = Path("G:/bar-ai-archive/openings")
FPS = 30


def manifest():
    """file stem -> the last manifest row for it."""
    rows = {}
    with open(MANIFEST, encoding="utf-8") as f:
        for ln in f:
            try:
                r = json.loads(ln)
            except ValueError:
                continue
            if r.get("file"):
                rows[r["file"][:-5]] = r
    return rows


def extract_one(args):
    rec_dir, man, minutes = args
    stem = rec_dir.name
    dest = OUT / (stem + ".json.gz")
    if dest.exists():
        return stem, "done"
    last = int(minutes * 60 * FPS)
    defs, allies, teams, spots, start = {}, [], {}, 0, {}
    builds, fin, seen, seen_key = [], [], [], set()
    stat_names, stats, options = [], {}, {}
    size = None
    with gzip.open(rec_dir / "orders.txt.gz", "rt", encoding="utf-8", errors="replace") as f:
        for ln in f:
            k = ln[0]
            if k == "U":
                p = ln.split(" ")
                fr = int(p[1])
                if fr > last:
                    break
                team = int(p[4])
                d = int(p[3])
                if fr == 0 and defs.get(d, [None, None])[1] == "com":
                    start[team] = [int(p[5]), int(p[6])]
                mask = int(p[11])
                own = teams.get(team, {}).get("ally")
                for i, a in enumerate(allies):
                    if a != own and (mask >> (2 * i)) & 1:
                        key = (a, int(p[2]))
                        if key not in seen_key:
                            seen_key.add(key)
                            seen.append([fr, a, int(p[2]), d, team, int(p[5]), int(p[6])])
            elif k == "C":
                p = ln.rstrip("\n").split(" ")
                cmd = int(p[5])
                if cmd >= 0:
                    continue
                fr = int(p[1])
                if fr > last:
                    break
                ps = p[9].split(",") if len(p) > 9 and p[9] else []
                x, z, face = (int(ps[0]), int(ps[2]), int(ps[3]) if len(ps) > 3 else 0) if len(ps) >= 3 else (None, None, None)
                builds.append([fr, int(p[2]), int(p[3]), int(p[4]), -cmd, p[6], x, z, face])
            elif k == "F":
                p = ln.split(" ")
                fr = int(p[1])
                if fr > last:
                    break
                fin.append([fr, int(p[4]), int(p[2]), int(p[3]), int(p[5]), int(p[6])])
            elif k == "D":
                p = ln.split()
                if stat_names:     # V 3: every stat, named by the DH line
                    vals = [float(v) for v in p[4:]]
                    stats[int(p[1])] = vals
                    s = dict(zip(stat_names, vals))
                    defs[int(p[1])] = [p[2], p[3], s["metal"], s["speed"]]
                else:
                    defs[int(p[1])] = [p[2], p[3], float(p[4]), float(p[6])]
            elif k == "B" and ln[1] == " ":
                p = ln.split()
                options[int(p[1])] = [int(v) for v in p[2:]]
            elif ln.startswith("DH "):
                stat_names = ln.split()[4:]
            elif k == "A":
                allies = [int(a) for a in ln.split()[1:]]
            elif k == "T":
                p = ln.split()
                teams[int(p[1])] = {"ally": int(p[2]), "ai": p[3] == "true"}
            elif k == "S":
                spots += 1
            elif k == "V":
                p = ln.split()
                size = [int(p[2]), int(p[3])]
    for r in (man or {}).get("teams", []):
        for pl in r.get("players", []):
            t = teams.get(pl.get("team"))
            if t is not None:
                t.update(name=pl.get("name"), os=pl.get("os"), faction=pl.get("faction"), won=r.get("won"))
    used = {b[3] for b in builds} | {b[4] for b in builds} | {f[3] for f in fin} | {s[3] for s in seen}
    used |= {d for d, v in defs.items() if v[1] == "com"}
    game = {"stem": stem, "map": (man or {}).get("map_script"), "size": size, "engine": stem.rsplit("_", 1)[-1],
            "preset": (man or {}).get("preset"), "spots": spots, "minutes": minutes,
            "game_minutes": (man or {}).get("minutes"), "teams": teams,
            "defs": {d: defs[d] for d in used if d in defs}, "builds": builds, "fin": fin, "start": start,
            "seen": seen, "names": {d: v[0] for d, v in defs.items()}, "stat_names": stat_names, "stats": stats,
            "options": options}
    tmp = dest.with_suffix(".tmp")
    with gzip.open(tmp, "wt", encoding="utf-8") as fo:
        json.dump(game, fo, separators=(",", ":"))
    os.replace(tmp, dest)
    return stem, "ok %d builds" % len(builds)


def extract(workers, minutes):
    OUT.mkdir(parents=True, exist_ok=True)
    man = manifest()
    dirs = sorted(d for d in REC.iterdir() if (d / "orders.txt.gz").exists())
    print("%d recordings, %d in the manifest" % (len(dirs), sum(d.name in man for d in dirs)), flush=True)
    jobs = [(d, man.get(d.name), minutes) for d in dirs]
    with ProcessPoolExecutor(workers, initializer=_low_priority) as ex:
        for i, (stem, what) in enumerate(ex.map(extract_one, jobs, chunksize=1)):
            if i % 50 == 0 or not what.startswith(("ok", "done")):
                print(i, stem, what, flush=True)


def _low_priority():
    try:
        import ctypes
        ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)  # below normal
    except (AttributeError, OSError):
        pass


def load_all():
    for p in sorted(OUT.glob("*.json.gz")):
        with gzip.open(p, "rt", encoding="utf-8") as f:
            g = json.load(f)
        g["defs"] = {int(k): v for k, v in g["defs"].items()}
        g["teams"] = {int(k): v for k, v in g["teams"].items()}
        g["start"] = {int(k): v for k, v in g["start"].items()}
        yield g


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    if a[:1] == ["extract"]:
        extract(opt("--workers", 6), opt("--minutes", 10.0))
    elif a[:1] == ["stats"]:
        import opening_stats
        opening_stats.main(opt("--minutes", 8.0))
    else:
        print(__doc__)
        raise SystemExit(1)
