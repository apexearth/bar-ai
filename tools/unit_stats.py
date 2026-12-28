#!/usr/bin/env python3
"""Unit stats per game version, for the games recorded before the recorder wrote them all (stats v5, 12-21;
docs/unit-stats.md).

A recording's D lines hold the stats of every unit type as that game had them. Views made before stats v5 have the
first 33. This plays the first seconds of one demo of each game version with today's recorder and keeps its D lines:
G:/bar-ai-archive/unit-stats/<version>.npz (names, stat_names, stats). examples.Game takes a view's missing stats
from its version's table, by unit name (a lookup key for data; the model never sees names), and only where the
view's own stats agree with the table (games with randomized or modded stats keep zeros: see `match`).

    python tools/unit_stats.py [--workers 3]       every version in views-full that has no table yet
    python tools/unit_stats.py coverage             add types a version's games have and its table lacks
    python tools/unit_stats.py show <version>       the table's stats for a few units
"""
import gzip
import json
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import openings  # noqa: E402
import replay_orders  # noqa: E402

OUT = Path("G:/bar-ai-archive/unit-stats")
VIEWS = Path("G:/bar-ai-archive/views-full")
DEMOS = Path("G:/bar-ai-archive/public-replays/demos")
WORK = Path("G:/bar-ai-archive/unit-stats/work")


def key(version):
    """A file name for a game version."""
    return re.sub(r"[^A-Za-z0-9._-]+", "_", version or "unknown")


def version_of():
    """view stem -> game version (the replay manifest)."""
    return {stem: r.get("game") for stem, r in openings.manifest().items()}


def parse(gz):
    """(names, stat_names, stats [n, k]) from a recording's DH and D lines."""
    head, names, rows = None, [], []
    with gzip.open(gz, "rt", errors="replace") as f:
        for ln in f:
            if ln.startswith("DH "):
                head = ln.split()[4:]
            elif ln.startswith("D "):
                p = ln.split()
                names.append(p[2])
                rows.append([float(x) for x in p[4:]])
            elif names and not ln.startswith(("B ", "D", "O ", "V ", "M ")):
                break
    return names, head, np.array(rows, np.float32)


def one(version, demo):
    out = WORK / key(version)
    wall, size = replay_orders.run(str(demo), str(out), max_min=0.1, timeout=900)
    gz = out / "orders.txt.gz"
    if not gz.exists():
        return version, "no recording (%s)" % size
    names, head, st = parse(gz)
    if not names:
        return version, "no D lines"
    OUT.mkdir(parents=True, exist_ok=True)
    np.savez_compressed(OUT / (key(version) + ".npz"), names=np.array(names), stat_names=np.array(head), stats=st,
                        version=np.array(version or ""), demo=np.array(demo.name))
    return version, "%d types, %d stats, %.0f s" % (len(names), len(head), wall)


def merge(version, demo):
    """Add the unit types of another demo of this version that the table lacks (a game option can add types, as
    the Legion faction does)."""
    p = OUT / (key(version) + ".npz")
    z = dict(np.load(p))
    out = WORK / (key(version) + "-more")
    replay_orders.run(str(demo), str(out), max_min=0.1, timeout=900)
    gz = out / "orders.txt.gz"
    if not gz.exists():
        return version, "no recording"
    names, head, st = parse(gz)
    have = set(z["names"].tolist())
    add = [i for i, n in enumerate(names) if n not in have]
    if list(head) != list(z["stat_names"]):
        return version, "different stats"
    z["names"] = np.concatenate([z["names"], np.array([names[i] for i in add])])
    z["stats"] = np.concatenate([z["stats"], st[add]])
    np.savez_compressed(p, **z)
    return version, "added %d types from %s" % (len(add), demo.name)


def coverage(workers):
    """Each version's views against its table: a view with unit types the table lacks gives its demo to `merge`."""
    ver = version_of()
    todo = {}
    for p in sorted(VIEWS.glob("*.npz")):
        v = ver.get(p.stem)
        t = OUT / (key(v) + ".npz") if v else None
        demo = DEMOS / (p.stem + ".sdfz")
        if not t or not t.exists() or v in todo or not demo.exists():
            continue
        have = set(np.load(t)["names"].tolist())
        names = set(json.loads(str(np.load(p)["meta"]))["names"].values())
        if names - have:
            todo[v] = demo
    print("versions with types missing: %d" % len(todo), flush=True)
    with ThreadPoolExecutor(workers) as pool:
        for v, msg in pool.map(lambda kv: merge(*kv), todo.items()):
            print(v, msg, flush=True)


def main(workers):
    ver = version_of()
    todo = {}
    for p in sorted(VIEWS.glob("*.npz")):
        v = ver.get(p.stem)
        demo = DEMOS / (p.stem + ".sdfz")
        if v and v not in todo and demo.exists() and not (OUT / (key(v) + ".npz")).exists():
            todo[v] = demo
    print("versions to read: %d" % len(todo), flush=True)
    with ThreadPoolExecutor(workers) as pool:
        for v, msg in pool.map(lambda kv: one(*kv), todo.items()):
            print(v, msg, flush=True)


def show(version, units=("armdl", "armflak", "armcom", "armamb", "armamd", "armsilo", "armmex", "armmoho")):
    z = np.load(OUT / (key(version) + ".npz"))
    names, head, st = list(z["names"]), list(z["stat_names"]), z["stats"]
    for u in units:
        if u in names:
            r = st[names.index(u)]
            print(u, {h: float(x) for h, x in zip(head, r) if x})


if __name__ == "__main__":
    a = sys.argv[1:]
    if a and a[0] == "coverage":
        coverage(int(a[a.index("--workers") + 1]) if "--workers" in a else 3)
    elif a and a[0] == "show":
        show(a[1])
    else:
        main(int(a[a.index("--workers") + 1]) if "--workers" in a else 3)
