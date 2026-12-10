#!/usr/bin/env python3
"""How many public replays of a map could enter the army model's game set (Fable 12-01, first for Ditched_V1): from
BAR's replay service (the source of public_replays.py), every game on the map since a date (the installed engines are
2026.06.12 and later), human-only, two teams, 6-60 minutes, split 1v1 / small team (2v2-6v6) / 8v8 (7v7+), each
game's detail judged as the pick judges (public_replays.judge, OS 30) and with a median-OS-20 floor. Details are
cached in runtime/armynet/map-avail-details.json.

    python tools/armynet/map_avail.py "<map script name>" [...] [--since 2026-06-01] [--out runtime/armynet/map-avail.txt]
        [--keep-list passing.jsonl] [--json counts.json]
--keep-list writes the games passing the pick's rules as manifest lines (public_replays.line_of), longest first, for
map_pull.py; --json the per-map totals {map: {"pick": n, "med20": n, "listed": n, "engine": n}}.
"""
import collections
import json
import statistics
import sys
import time
import urllib.parse
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import public_replays as pr  # noqa: E402

CACHE = REPO / "runtime" / "armynet" / "map-avail-details.json"


def size(r):
    a = r.get("AllyTeams") or []
    if len(a) != 2 or any(t.get("AIs") for t in a):
        return None
    if not 6 <= (r.get("durationMs") or 0) / 60000 <= 60:
        return None
    tot = sum(len(t.get("Players") or []) for t in a)
    return "1v1" if tot == 2 else ("8v8" if tot >= 13 else "small")


def loose(d):
    if pr.judge(d, 0.0, 6.0, 60.0) is not None:
        return False
    rated = [pr.os_of(p) or 0 for a in d.get("AllyTeams") or [] for p in a.get("Players") or []]
    return bool(rated) and statistics.median(rated) >= 20


def listing(mp, since):
    out, page, total = [], 1, 0
    while True:
        d = pr.get(pr.API + "?" + urllib.parse.urlencode({"page": page, "limit": 100, "maps": mp}))
        data = d.get("data") or []
        if not data:
            break
        total += len(data)
        out += [r for r in data if (r.get("Map") or {}).get("scriptName") == mp and (r.get("startTime") or "") >= since]
        if (data[-1].get("startTime") or "") < since:
            break
        page += 1
    return out


def main(a):
    since = a[a.index("--since") + 1] if "--since" in a else "2026-06-01"
    out_p = Path(a[a.index("--out") + 1]) if "--out" in a else None
    opts = ("--since", "--out", "--keep-list", "--json")
    maps = [x for i, x in enumerate(a) if not x.startswith("--") and (i == 0 or a[i - 1] not in opts)]
    cache = json.loads(CACHE.read_text()) if CACHE.exists() else {}
    inst = pr.installed_engines()
    passing, totals = [], {}
    lines = ["| map | size | listed since %s (human, 6-60 min) | on an installed engine | pick's rules | median OS 20 |" % since,
             "|---|---|---|---|---|---|"]
    for mp in maps:
        rows = listing(mp, since)
        tab = collections.defaultdict(collections.Counter)
        for r in rows:
            b = size(r)
            if not b:
                continue
            if r["id"] not in cache:
                cache[r["id"]] = pr.get(pr.API + "/" + r["id"])
                time.sleep(0.3)
            d = cache[r["id"]]
            tab[b]["listed"] += 1
            tab[b]["engine"] += d.get("engineVersion") in inst
            ok = pr.judge(d, 30.0, 6.0, 60.0) is None
            tab[b]["pick"] += ok
            tab[b]["med20"] += loose(d)
            if ok:
                passing.append(pr.line_of(d, None))
        CACHE.write_text(json.dumps(cache))
        totals[mp] = {k: sum(t[k] for t in tab.values()) for k in ("listed", "engine", "pick", "med20")}
        for b in ("1v1", "small", "8v8"):
            t = tab[b]
            lines.append("| %s | %s | %d | %d | %d | %d |" % (mp, b, t["listed"], t["engine"], t["pick"], t["med20"]))
        print("\n".join(lines[-3:]), flush=True)
    if out_p:
        out_p.write_text("\n".join(lines) + "\n")
    if "--keep-list" in a:
        passing.sort(key=lambda r: -(r.get("minutes") or 0))
        Path(a[a.index("--keep-list") + 1]).write_text("".join(json.dumps(r) + "\n" for r in passing))
    if "--json" in a:
        Path(a[a.index("--json") + 1]).write_text(json.dumps(totals, indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
