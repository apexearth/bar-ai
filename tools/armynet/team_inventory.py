#!/usr/bin/env python3
"""Team games we have or could record (the Fable session 11-27, roadmap 7): the public replay manifest's games by
size (players per side), kept or not, recorded or not, by skill; and the recording cost (wall seconds) by size from
each recording's stdout.log.

    python tools/armynet/team_inventory.py
"""
import json
import re
import statistics
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path("G:/bar-ai-archive/public-replays")


def size_of(r):
    n = sorted(len(t.get("players", [])) for t in r.get("teams", []))
    return "v".join(str(x) for x in n) if n else "?"


def median_os(r):
    os_ = sorted(p.get("os") or 0 for t in r.get("teams", []) for p in t.get("players", []))
    return os_[len(os_) // 2] if os_ else 0


def main():
    rows = [json.loads(ln) for ln in open(ROOT / "manifest.jsonl", encoding="utf-8") if ln.strip()]
    recd = {p.name: p for p in (ROOT / "recordings").iterdir() if p.is_dir()}
    wall_of = {}   # the recorder's log: "<stem> wall <s>s gz <bytes|None>"; the last good run of each game
    for ln in open(ROOT / "follow.log", encoding="utf-8", errors="replace"):
        m = re.match(r"(.+) wall (\d+)s gz (\d+)", ln.strip())
        if m:
            wall_of[m.group(1)] = (int(m.group(2)), int(m.group(3)))
    print("manifest %d games judged; presets %s" % (len(rows), Counter(r.get("preset") for r in rows).most_common()))
    by = defaultdict(lambda: [0, 0, 0, []])   # size -> judged, kept, recorded, [min OS of kept]
    why = defaultdict(Counter)
    walls = defaultdict(list)
    for r in rows:
        s = size_of(r)
        b = by[s]
        b[0] += 1
        if r.get("keep"):
            b[1] += 1
            os_ = [p.get("os") or 0 for t in r["teams"] for p in t["players"]]
            b[3].append(min(os_) if os_ else 0)
            stem = Path(r["file"]).stem
            if stem in recd:
                b[2] += 1
                if stem in wall_of:
                    w_, gz = wall_of[stem]
                    npz = sum(p.stat().st_size for p in recd[stem].glob("*.npz"))
                    walls[s].append((w_, r.get("minutes") or 0, gz + npz))
        else:
            why[s][str(r.get("why"))[:40]] += 1
    print("| size | judged | kept | recorded | kept min-OS median | recording: wall s, game min, GB on disk (medians, n) | top reasons not kept |")
    print("|---|---|---|---|---|---|---|")
    order = sorted(by, key=lambda s: (sum(int(x) for x in s.split("v")) if s != "?" else 99, s))
    team = [r for r in rows if r.get("keep") and r.get("preset") == "team"]
    med = sorted(median_os(r) for r in team)
    if med:
        q75 = med[int(len(med) * 0.75)]
        top = [r for r in team if median_os(r) >= q75]
        print("team kept %d: median-player OS quartiles %.1f / %.1f / %.1f; top quartile (>= %.1f) %d games: %s; "
              "recorded %d" % (len(team), med[len(med) // 4], med[len(med) // 2], q75, q75, len(top),
                               Counter(size_of(r) for r in top).most_common(),
                               sum(Path(r["file"]).stem in recd for r in top)))
    for s in order:
        j, k, rc, mo = by[s]
        w = walls.get(s, [])
        print("| %s | %d | %d | %d | %s | %s | %s |" % (s, j, k, rc, "%.1f" % statistics.median(mo) if mo else "-",
                                                    "%d s, %.0f min, %.2f GB (%d)" % (
                                                        statistics.median(x[0] for x in w),
                                                        statistics.median(x[1] for x in w),
                                                        statistics.median(x[2] for x in w) / 1e9, len(w)) if w else "-",
                                                    "; ".join("%s %d" % kv for kv in why[s].most_common(2))))


if __name__ == "__main__":
    main()
