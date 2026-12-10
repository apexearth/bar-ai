#!/usr/bin/env python3
"""Per map, the public games that would bring it to N games in the army model's set (Fable 12-01: 10): from
map_coverage.py's table (the set's count and the kept-unrecorded count per map) and map_avail.py's --keep-list (games
passing the pick's rules on installed engines). A passing game already in the pick's manifest is not new (it is in the
set or queued). Pull = min(new passing, N - set - queued). --queue writes the chosen pulls as manifest lines.

    python tools/armynet/map_need.py runtime/armynet/map-coverage.txt <passing.jsonl> [--to 10] [--queue out.jsonl]
"""
import collections
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import public_replays as pr  # noqa: E402


def main(a):
    cov, passing = Path(a[0]), [json.loads(x) for x in open(a[1], encoding="utf-8") if x.strip()]
    to = int(a[a.index("--to") + 1]) if "--to" in a else 10
    have, queued = {}, {}
    for ln in cov.read_text(encoding="utf-8").splitlines():
        c = [x.strip() for x in ln.split("|")]
        if len(c) >= 9 and "/" in c[4] and c[1] != "map":
            tr, ho = (int(v) for v in c[4].split("/"))
            have[c[1]] = tr + ho
            queued[c[1]] = int(c[6])
    known = {r["id"] for r in pr.load()}
    new = collections.defaultdict(list)
    for r in passing:
        if r["id"] not in known:
            new[r["map_script"]].append(r)
    rows, picks = [], []
    for mp in sorted(set(new) | {m for m in have if 1 <= have[m] <= 5}, key=lambda m: (have.get(m, 0), m)):
        if mp not in have:
            continue
        need = max(0, to - have[mp] - queued.get(mp, 0))
        take = sorted(new[mp], key=lambda r: -(r.get("minutes") or 0))[:need]
        picks += take
        rows.append((mp, have[mp], queued.get(mp, 0), len(new[mp]), len(take), have[mp] + queued.get(mp, 0) + len(take)))
    print("| map | set games | queued (kept, unrecorded) | new passing on the service | pull to %d | after |" % to)
    print("|---|---|---|---|---|---|")
    for r in rows:
        print("| %s | %d | %d | %d | %d | %d |" % r)
    reach = sum(1 for r in rows if r[5] >= to)
    print()
    print("maps %d; pull %d games; reaching %d: %d; still under %d: %s" % (
        len(rows), len(picks), to, reach, to, ", ".join("%s (%d)" % (r[0], r[5]) for r in rows if r[5] < to) or "-"))
    if "--queue" in a:
        Path(a[a.index("--queue") + 1]).write_text("".join(json.dumps(r) + "\n" for r in picks))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
