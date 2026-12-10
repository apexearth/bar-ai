#!/usr/bin/env python3
"""Recording order for a team-game list (Fable 12-02): 8v8 first, then games on maps he hosted in the last 30 days
(map_coverage.his_games), then longest first. Rewrites the list in place (temp-then-rename).

    python tools/armynet/team_order.py <list.jsonl> [--days 30]
"""
import collections
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import map_coverage  # noqa: E402


def main(a):
    p = Path(a[0])
    days = int(a[a.index("--days") + 1]) if "--days" in a else 30
    his = collections.Counter(mp for _, mp in map_coverage.his_games(days))
    rows = [json.loads(x) for x in open(p, encoding="utf-8") if x.strip()]

    def side(r):
        return max((len(t.get("players") or []) for t in r.get("teams") or []), default=0)

    rows.sort(key=lambda r: (side(r) != 8, r.get("map_script") not in his, -(r.get("minutes") or 0)))
    tmp = p.with_suffix(".tmp")
    tmp.write_text("".join(json.dumps(r) + "\n" for r in rows), encoding="utf-8")
    os.replace(tmp, p)
    print("%s: %d games, 8v8 %d, on his maps %d, 8v8 on his maps %d" % (
        p, len(rows), sum(side(r) == 8 for r in rows), sum(r.get("map_script") in his for r in rows),
        sum(side(r) == 8 and r.get("map_script") in his for r in rows)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
