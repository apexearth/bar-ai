#!/usr/bin/env python3
"""The recorded public games of one preset that have a dataset, strongest median player first, as a comma list of
file stems for objectives_army.py --match.

    python tools/armynet/team_list.py [--preset team] [--limit 100] [--sizes 2v2,3v3]
"""
import json
import sys
from pathlib import Path

ROOT = Path("G:/bar-ai-archive/public-replays")


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    preset, limit, sizes = opt("--preset", "team"), int(opt("--limit", "100")), opt("--sizes", "")
    rows = [json.loads(ln) for ln in open(ROOT / "manifest.jsonl", encoding="utf-8") if ln.strip()]
    out = []
    for r in rows:
        if not r.get("keep") or r.get("preset") != preset:
            continue
        n = sorted(len(t.get("players", [])) for t in r.get("teams", []))
        if sizes and "v".join(map(str, n)) not in sizes.split(","):
            continue
        stem = Path(r["file"]).stem
        if list((ROOT / "recordings" / stem).glob("*.npz")):
            os_ = sorted(p.get("os") or 0 for t in r["teams"] for p in t["players"])
            out.append((os_[len(os_) // 2], stem))
    out.sort(reverse=True)
    print(",".join(s for _, s in out[:limit]))


if __name__ == "__main__":
    main(sys.argv[1:])
