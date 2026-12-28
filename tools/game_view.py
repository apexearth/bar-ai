#!/usr/bin/env python3
"""A V 4 recording as arrays, one file per game (the first minutes, or the whole game): what training reads.

    python tools/game_view.py [--workers 6] [--minutes 10] [--redo] [--out G:/bar-ai-archive/views]  -> <out>/<stem>.npz

--minutes 0 is the whole game (12-21: training goes to whole games, into G:/bar-ai-archive/views-full).

Per game (rows sorted by frame; every number as recorded, nothing judged):
    meta      json: map, size, wind, tidal, max_units, stat_names, names (for reports only), teams {team: ally, name, skill, won}, preset
    stats     [defid, stat]   every unit type's stats (D lines; row 0 unused)
    opts      [builder defid, built defid]   what each builder can build (B lines)
    heights   [z, x] ground height at cell centres, cells `hstep` elmos wide;  spots [i, (x, z)]
    feats     [fid, x, z, metal, energy, born frame, gone frame]   trees, rocks, wrecks (gone = 1e9 while there)
    units     [frame, uid, defid, team, x, z, vx, vz, health, build, sight, cmd, tx, tz]   U lines, every second
              (every `ustep` frames); sight: 2 bits per ally team in A order, 1 in sight, 2 on radar
              (buildings come every 10 s in U; one going up comes every second from its N line, sight 0)
    econ      [frame, team, metal cur, storage, pull, income, expense, energy cur, storage, pull, income, expense]
    orders    [frame, team, uid, defid, cmd, mods, ux, uz, p0..p7, np]   (whole games: every order) every order to a unit that can
              build (commander, constructors, labs, nano turrets); mods bits s1 c2 a4 m8 r16; np = params given
    queues    [frame, uid, n, first item, item count]  + qitems [cmd, x, z, target uid]   (Q lines)
    removed   [frame, uid, first item, item count]     + ritems                            (QR lines)
    fin       [frame, uid, defid, team, x, z];  dead [frame, uid, defid, team, x, z, attacker team];
    hits [frame, attacker uid, victim uid, damage] (12-23; older views: tools/hits.py)
"""
import gzip
import json
import os
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine  # noqa: E402
from openings import REC, manifest, _low_priority  # noqa: E402

OUT = Path("G:/bar-ai-archive/views")
COMMIT_GB = 6.0      # memory commit left before a worker starts a recording (12-21: a run at 1.6 GB took training down)
FPS = 30
USTEP = 30
MODS = {"s": 1, "c": 2, "a": 4, "m": 8, "r": 16}


def item(s):
    """'cmd,x,z' / 'cmd,u<uid>' / 'cmd' -> [cmd, x, z, uid]."""
    p = s.split(",")
    if len(p) == 3:
        return [int(p[0]), float(p[1]), float(p[2]), -1]
    if len(p) == 2 and p[1].startswith("u"):
        return [int(p[0]), 0, 0, int(p[1][1:])]
    return [int(p[0]), 0, 0, -1]


def view_one(args):
    rec_dir, man, minutes, redo, out = args
    stem = rec_dir.name
    dest = Path(out) / (stem + ".npz")
    if dest.exists() and not redo:
        return stem, "done"
    while machine.memory_gb()[1] < COMMIT_GB:    # a big team game takes a few GB; training dies when commit runs out
        time.sleep(30)
    last = int(minutes * 60 * FPS) if minutes > 0 else 1 << 40
    meta = {"stem": stem, "map": (man or {}).get("map_script"), "preset": (man or {}).get("preset"),
            "minutes": minutes, "teams": {}}
    stats, opts, heights, spots, feats = {}, [], [], [], {}
    units, econ, orders, queues, qitems, removed, ritems, fin, dead, hits = [], [], [], [], [], [], [], [], [], []
    builders = set()
    hstep = 0
    with gzip.open(rec_dir / "orders.txt.gz", "rt", encoding="utf-8", errors="replace") as f:
        for ln in f:
            k = ln[0]
            if k in "UCNXRQKFOP" and ln[1] != "H":
                fr = int(ln.split(" ", 2)[1])
                if fr > last:
                    break
            if k == "U":
                if fr % USTEP == 0:
                    p = ln.split()
                    units.append([fr, int(p[2]), int(p[3]), int(p[4]), float(p[5]), float(p[6]), float(p[7]),
                                  float(p[8]), float(p[9]), float(p[10]), int(p[11]), int(p[12]),
                                  float(p[13]), float(p[14])])
            elif k == "N":   # a building going up, as a unit row (sight unknown: 0)
                if fr % USTEP == 0:
                    p = ln.split()
                    units.append([fr, int(p[2]), int(p[3]), int(p[4]), float(p[5]), float(p[6]), 0, 0,
                                  float(p[7]), float(p[7]), 0, -1, -1, -1])
            elif k == "C":
                p = ln.rstrip("\n").split(" ")
                if int(p[4]) not in builders and minutes > 0:    # whole games keep every order (12-21: the army too)
                    continue
                ps = [float(v) for v in p[9].split(",")] if len(p) > 9 and p[9] else []
                orders.append([fr, int(p[2]), int(p[3]), int(p[4]), int(p[5]), sum(MODS.get(c, 0) for c in p[6]),
                               float(p[7]), float(p[8])] + (ps + [0.0] * 8)[:8] + [len(ps)])
            elif k == "R":
                p = ln.split()
                econ.append([fr, int(p[2])] + [float(v) for v in p[3:13]])
            elif ln.startswith("QR "):
                p = ln.split()
                its = [item(s) for s in p[3:]]
                removed.append([fr, int(p[2]), len(ritems), len(its)])
                ritems += its
            elif k == "Q":
                p = ln.split()
                its = [item(s) for s in p[4:]]
                queues.append([fr, int(p[2]), int(p[3]), len(qitems), len(its)])
                qitems += its
            elif k == "F":
                p = ln.split()
                fin.append([fr, int(p[2]), int(p[3]), int(p[4]), float(p[5]), float(p[6])])
            elif k == "X":
                hits.append([float(q) for q in ln.split()[1:5]])
            elif k == "K":
                p = ln.split()
                dead.append([fr, int(p[2]), int(p[3]), int(p[4]), float(p[5]), float(p[6]), int(p[9])])
            elif k == "O":
                p = ln.split()
                feats[int(p[2])] = [int(p[2]), float(p[4]), float(p[5]), float(p[6]), float(p[7]), fr, 1e9]
            elif k == "P":
                p = ln.split()
                if int(p[2]) in feats:
                    feats[int(p[2])][6] = fr
            elif ln.startswith("DH "):
                meta["stat_names"] = ln.split()[4:]
            elif k == "D":
                p = ln.split()
                stats[int(p[1])] = [float(v) for v in p[4:]]
                meta.setdefault("names", {})[int(p[1])] = p[2]     # for people reading results; the model never sees it
            elif k == "B":
                p = ln.split()
                builders.add(int(p[1]))
                opts += [[int(p[1]), int(v)] for v in p[2:]]
            elif k == "A":
                meta["allies"] = [int(a) for a in ln.split()[1:]]
            elif k == "T":
                p = ln.split()
                meta["teams"][int(p[1])] = {"ally": int(p[2]), "ai": p[3] == "true"}
            elif k == "S":
                p = ln.split()
                spots.append([float(p[2]), float(p[3])])
            elif k == "H":
                p = ln.split()
                hstep = int(p[1])
                heights = [float(v) for v in p[2:]]
            elif k == "M":
                p = ln.split()
                meta.update(wind=[float(p[1]), float(p[2])], tidal=float(p[3]), max_units=int(p[6]))
            elif k == "V":
                p = ln.split()
                if int(p[1]) < 4:
                    return stem, "old format V %s" % p[1]
                meta["size"] = [int(p[2]), int(p[3])]
    if not stats or not orders:
        return stem, "empty"
    for r in (man or {}).get("teams", []):
        for pl in r.get("players", []):
            t = meta["teams"].get(pl.get("team"))
            if t is not None:
                t.update(name=pl.get("name"), skill=pl.get("os"), won=r.get("won"))
    st = np.zeros((max(stats) + 1, len(meta["stat_names"])), np.float32)
    for d, v in stats.items():
        st[d] = v
    nx = -(-(meta["size"][0] - hstep // 2) // hstep) if hstep else 0    # cell centres step/2, 3step/2, ... < size
    hz = np.array(heights, np.float32).reshape(-1, nx) if nx and len(heights) % nx == 0 else np.zeros((0, 0))
    arr = lambda rows, n, t=np.float32: np.array(rows, t).reshape(-1, n)  # noqa: E731
    Path(out).mkdir(parents=True, exist_ok=True)
    tmp = dest.with_suffix(".tmp.npz")
    np.savez_compressed(tmp, meta=np.array(json.dumps(meta)), stats=st, opts=arr(opts, 2, np.int32),
                        heights=hz, hstep=np.array(hstep), spots=arr(spots, 2), feats=arr(list(feats.values()), 7),
                        units=arr(units, 14), econ=arr(econ, 12), orders=arr(orders, 17),
                        queues=arr(queues, 5, np.int64), qitems=arr(qitems, 4), removed=arr(removed, 4, np.int64),
                        ritems=arr(ritems, 4), fin=arr(fin, 6), dead=arr(dead, 7), hits=arr(hits, 4))
    os.replace(tmp, dest)
    return stem, "ok %d orders %d unit rows" % (len(orders), len(units))


def run(workers, minutes, redo, out=OUT):
    Path(out).mkdir(parents=True, exist_ok=True)
    man = manifest()
    dirs = sorted(d for d in REC.iterdir() if (d / "orders.txt.gz").exists())
    jobs = [(d, man.get(d.name), minutes, redo, str(out)) for d in dirs]
    n = {"ok": 0, "done": 0}
    with ProcessPoolExecutor(workers, initializer=_low_priority) as ex:
        for stem, what in ex.map(view_one, jobs, chunksize=1):
            key = what.split()[0]
            n[key] = n.get(key, 0) + 1
            if key == "ok" and n["ok"] % 25 == 1:
                print(stem, what, flush=True)
    print(n)


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    run(opt("--workers", 6), opt("--minutes", 10.0), "--redo" in a, opt("--out", str(OUT)))
