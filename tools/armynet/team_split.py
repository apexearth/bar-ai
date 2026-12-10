#!/usr/bin/env python3
"""Players per side in the army model's game set, in the games the pick kept but not yet recorded, and in the public
archive beyond the manifest (Fable 12-02: train on more team games). Classes: 1v1, 2v2-4v4, 5v5+ (the larger side).

    python tools/armynet/team_split.py [--service-pages N] [--json out.json]

The set is train.ROOTS (one .npz per game, matched to the public_replays manifest by stem). --service-pages pages the
replay service's team listing (newest first, no bots, 100 a page) and counts games by side size that are not in the
manifest, with the subset that would pass the pick's rules on length and side count (6-60 min, two ally teams).
"""
import collections
import json
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import public_replays as pr  # noqa: E402
from data import find_games  # noqa: E402
from train import ROOTS  # noqa: E402


def klass(n):
    if n is None:
        return "?"
    return "1v1" if n <= 1 else "2v2-4v4" if n <= 4 else "5v5+"


def side_of_row(r):
    sides = [len(t.get("players") or []) for t in r.get("teams") or []]
    return max(sides) if sides else None


def side_of_listing(r):
    a = r.get("AllyTeams") or []
    sides = [len(t.get("Players") or []) for t in a]
    return (max(sides) if sides else None), len(a)


def side_of_npz(p):
    import numpy as np
    al = np.load(p)["allies"].tolist()
    return max(collections.Counter(al).values()) if al else None


def main(a):
    rows = pr.load()
    by_stem = {Path(r["file"]).stem: r for r in rows}
    ids = {r["id"] for r in rows}
    out = {}
    s = collections.Counter()
    s8 = 0
    for p in find_games(ROOTS):
        r = by_stem.get(Path(p).stem)
        n = side_of_row(r) if r else side_of_npz(p)
        s[klass(n)] += 1
        s8 += n == 8
        if "Ditched_V1" in Path(p).stem:
            s["ditched_" + klass(n)] += 1
    out["set"] = dict(s, total=sum(s.values()) - sum(v for k, v in s.items() if k.startswith("ditched")), eight=s8)
    rec = pr.ROOT / "recordings"
    pend = collections.Counter()
    p8 = 0
    for r in rows:
        if r["keep"]:
            st = Path(r["file"]).stem
            if not (rec / st / (st + ".npz")).exists():
                n = side_of_row(r)
                pend[klass(n)] += 1
                p8 += n == 8
    out["pending"] = dict(pend, total=sum(pend.values()), eight=p8)
    kept_big = collections.Counter(klass(side_of_row(r)) for r in rows if r["keep"])
    out["manifest_kept"] = dict(kept_big)
    out["manifest_judged_5v5"] = sum(klass(side_of_row(r)) == "5v5+" for r in rows)
    if "--service-pages" in a:
        pages = int(a[a.index("--service-pages") + 1])
        svc, svc_ok, seen, oldest = collections.Counter(), collections.Counter(), 0, None
        for page in range(1, pages + 1):
            d = pr.get(pr.API + "?" + urllib.parse.urlencode({"page": page, "limit": 100, "preset": "team",
                                                             "hasBots": "false"}))
            if page == 1:
                out["service_keys"] = [k for k in d if k != "data"]
                out["service_meta"] = {k: d[k] for k in d if k != "data" and not isinstance(d[k], (list, dict))}
            data = d.get("data") or []
            if not data:
                break
            for r in data:
                seen += 1
                oldest = r.get("startTime") or oldest
                if r["id"] in ids:
                    continue
                n, allies = side_of_listing(r)
                k = klass(n)
                svc[k] += 1
                if allies == 2 and 6 <= (r.get("durationMs") or 0) / 60000 <= 60:
                    svc_ok[k] += 1
                    svc_ok["eight"] += n == 8
        out["service"] = {"listed": seen, "oldest": oldest, "not_in_manifest": dict(svc),
                          "two_sides_6_60_min": dict(svc_ok)}
    js = json.dumps(out, indent=1)
    print(js)
    if "--json" in a:
        Path(a[a.index("--json") + 1]).write_text(js)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
