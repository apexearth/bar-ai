#!/usr/bin/env python3
"""Pull a chosen list of public replays into the army model's game set (Fable 12-01: the 66 Ditched_V1 games that
pass the pick's rules), touching only those games: public_replays.py's fetch / record work on every kept game.

    python tools/armynet/map_pull.py add <list.jsonl>       manifest lines (public_replays.line_of) into the manifest
    python tools/armynet/map_pull.py fetch <list.jsonl>     their demos, then any map or game version they lack
    python tools/armynet/map_pull.py record <list.jsonl> [--workers 3]
        orders (replay_orders, full), the training .npz (replay_dataset), the economy sidecar (replay_orders eco),
        the history cache (history_cache.py, which builds only what is missing), one stage after the other
    python tools/armynet/map_pull.py status <list.jsonl>

Recordings land in public-replays/recordings/<demo stem>/ like every other public game, so train.ROOTS reads them and
train.held_out splits them by name.
"""
import json
import os
import subprocess
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import public_replays as pr  # noqa: E402

REC = pr.ROOT / "recordings"


def lines(p):
    return [json.loads(x) for x in open(p, encoding="utf-8") if x.strip()]


def add(rows):
    have = pr.load()
    ids = {r["id"] for r in rows}
    kept = [r for r in have if r["id"] not in ids] + rows
    pr.save(kept)
    print("manifest: %d lines, %d of them from this list (%d replaced)" % (
        len(kept), len(rows), len(have) + len(rows) - len(kept)))


def fetch(rows):
    (pr.ROOT / "demos").mkdir(parents=True, exist_ok=True)
    n = 0
    for r in rows:
        path = pr.ROOT / "demos" / r["file"]
        if path.exists() and path.stat().st_size > 0:
            continue
        url = pr.DEMO_URL + urllib.parse.quote(r["file"])
        with urllib.request.urlopen(urllib.request.Request(url, headers=pr.UA), timeout=180) as src:
            data = src.read()
        path.with_suffix(".part").write_bytes(data)
        os.replace(path.with_suffix(".part"), path)
        n += 1
        time.sleep(0.3)
    print("%d demos fetched" % n, flush=True)
    have = pr.installed_maps()
    for script, fname in sorted({(r["map_script"], r["map_file"]) for r in rows}):
        if (fname or "").lower() not in have:
            pr.prd(["--download-map", script])
    for v in sorted({r["game"] for r in rows} - pr.installed_versions()):
        if "$VERSION" not in v:
            pr.prd(["--download-game", v])
    print("game versions still missing:", sorted({r["game"] for r in rows} - pr.installed_versions()) or "none")


def record(rows, workers):
    import replay_orders
    demos = [pr.ROOT / "demos" / r["file"] for r in rows if (pr.ROOT / "demos" / r["file"]).exists()]
    todo = [d for d in demos if not (REC / d.stem / "orders.txt.gz").exists()]
    replay_orders.batch_list(todo, workers, REC, extra_data=pr.ROOT / "data")
    for d in demos:
        o = REC / d.stem / "orders.txt.gz"
        if o.exists() and not (REC / d.stem / (d.stem + ".npz")).exists():
            subprocess.call([sys.executable, "-u", str(REPO / "tools" / "replay_dataset.py"), str(o)])
    eco = [(d, REC / d.stem) for d in demos if (REC / d.stem / (d.stem + ".npz")).exists()
           and replay_orders.eco_version(REC / d.stem / "eco.txt.gz") < replay_orders.ECO_VERSION]
    replay_orders.batch_list(eco, workers, REC, extra_data=replay_orders.ECO_DATA, mode="eco")
    env = dict(os.environ, BARAI_ECO="1", BARAI_ABSENT="1")
    subprocess.call([sys.executable, "-u", str(REPO / "tools" / "armynet" / "history_cache.py"), "--workers",
                     str(workers)], env=env)
    status(rows)


def status(rows):
    import numpy as np
    sys.path.insert(0, str(REPO / "tools" / "armynet"))
    import history
    from train import held_out
    n = {"demo": 0, "orders": 0, "npz": 0, "eco": 0, "hist": 0, "held": 0}
    orders = []
    for r in rows:
        stem = Path(r["file"]).stem
        d = REC / stem
        n["demo"] += (pr.ROOT / "demos" / r["file"]).exists()
        n["orders"] += (d / "orders.txt.gz").exists()
        npz = d / (stem + ".npz")
        if npz.exists():
            n["npz"] += 1
            n["held"] += held_out(npz)
            orders.append(len(np.load(npz)["decisions"]))
            n["hist"] += history.cache_path(npz).exists()
        n["eco"] += (d / "eco.txt.gz").exists()
    print("of %d: %s" % (len(rows), n))
    if orders:
        print("decisions per game: median %d, mean %d, min %d, max %d, total %d" % (
            np.median(orders), np.mean(orders), min(orders), max(orders), sum(orders)))


def main(a):
    rows = lines(a[1])
    if a[0] == "add":
        add(rows)
    elif a[0] == "fetch":
        fetch(rows)
    elif a[0] == "record":
        record(rows, int(a[a.index("--workers") + 1]) if "--workers" in a else 3)
    elif a[0] == "status":
        status(rows)
    else:
        print(__doc__)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
