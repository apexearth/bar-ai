#!/usr/bin/env python3
"""Large team games for the army model (Fable 12-02: more team games, 8v8 first), as a recording list; the manifest is
not written (map_pull.py add does that when the list's turn comes).

    python tools/armynet/team_pick.py pending <out.jsonl>          kept-unrecorded 5v5+ games already in the manifest
    python tools/armynet/team_pick.py service <out.jsonl> [--pages 100]

service pages the replay service's team listing (newest first, no bots; it serves 100 pages of 100) and judges every
5v5+ game with two sides and 6-60 minutes that the manifest lacks by the pick's rules (public_replays.judge at OS 30,
the long-game median rule and an installed engine). Both write 8v8 first, then longest first.
"""
import json
import sys
import time
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import public_replays as pr  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
CACHE = REPO / "runtime" / "armynet" / "team-pick-details.json"


def side(r):
    return max((len(t.get("players") or []) for t in r.get("teams") or []), default=0)


def order(rows):
    return sorted(rows, key=lambda r: (side(r) != 8, -(r.get("minutes") or 0)))


def write(rows, out):
    Path(out).write_text("".join(json.dumps(r) + "\n" for r in order(rows)))
    print("%s: %d games, 8v8 %d" % (out, len(rows), sum(side(r) == 8 for r in rows)))


def pending(out):
    rec = pr.ROOT / "recordings"
    rows = [r for r in pr.load() if r["keep"] and side(r) >= 5
            and not (rec / Path(r["file"]).stem / (Path(r["file"]).stem + ".npz")).exists()]
    write(rows, out)


def service(out, pages):
    ids = {r["id"] for r in pr.load()}
    cache = json.loads(CACHE.read_text()) if CACHE.exists() else {}
    keep, judged = [], 0
    for page in range(1, pages + 1):
        try:
            data = pr.get(pr.API + "?" + urllib.parse.urlencode({"page": page, "limit": 100, "preset": "team",
                                                                 "hasBots": "false"})).get("data") or []
        except Exception as e:  # noqa: BLE001  (the service refuses pages past its cap)
            print("page", page, e)
            break
        if not data:
            break
        for r in data:
            a = r.get("AllyTeams") or []
            if r["id"] in ids or len(a) != 2 or any(t.get("AIs") for t in a):
                continue
            if max(len(t.get("Players") or []) for t in a) < 5 or not 6 <= (r.get("durationMs") or 0) / 60000 <= 60:
                continue
            if r["id"] not in cache:
                try:
                    cache[r["id"]] = pr.get(pr.API + "/" + r["id"])
                except Exception as e:  # noqa: BLE001
                    print("detail", r["id"], e)
                    continue
                time.sleep(0.3)
            d = cache[r["id"]]
            judged += 1
            if pr.judge(d, 30.0, 6.0, 60.0) is None:
                keep.append(pr.line_of(d, None))
                ids.add(r["id"])
        if page % 5 == 0:
            CACHE.write_text(json.dumps(cache))
            print("page %d (%s): %d judged, %d pass" % (page, data[-1].get("startTime"), judged, len(keep)), flush=True)
    CACHE.write_text(json.dumps(cache))
    write(keep, out)


def main(a):
    if a[0] == "pending":
        pending(a[1])
    else:
        service(a[1], int(a[a.index("--pages") + 1]) if "--pages" in a else 100)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
