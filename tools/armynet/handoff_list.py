#!/usr/bin/env python3
"""The files a batch of newly recorded public games adds to the army model's set, for the Mac (Fable 12-02: hand the
66 Ditched_V1 and the 167 zero-game-map games to Workhorse for the first coverage arm): per game the .npz (share :8765,
root recordings), its economy sidecar (:8768 eco-rec), its history cache (:8768 hist) and whether train.held_out
holds it out (md5 of the .npz name % 10 == 0). Writes a TSV and prints the totals.

    python tools/armynet/handoff_list.py <list.jsonl> [...] --out runtime/armynet/handoff-<name>.tsv
"""
import hashlib
import json
import sys
from pathlib import Path

REC = Path("G:/bar-ai-archive/public-replays/recordings")
HIST = Path("G:/bar-ai-archive/history-cache")


def main(a):
    out = Path(a[a.index("--out") + 1])
    lists = [x for i, x in enumerate(a) if x != "--out" and (i == 0 or a[i - 1] != "--out")]
    rows, seen = [], set()
    for lst in lists:
        for ln in open(lst, encoding="utf-8"):
            if not ln.strip():
                continue
            r = json.loads(ln)
            stem = Path(r["file"]).stem
            if stem in seen:
                continue
            seen.add(stem)
            npz = REC / stem / (stem + ".npz")
            held = int(hashlib.md5(npz.name.encode()).hexdigest(), 16) % 10 == 0
            rows.append((stem, r.get("map_script"), int(npz.exists()), int((REC / stem / "eco.txt.gz").exists()),
                         int((HIST / npz.name).exists()), int(held), Path(lst).name))
    out.write_text("stem\tmap\tnpz\teco\thist\theld_out\tlist\n" + "".join("\t".join(map(str, r)) + "\n" for r in rows))
    n = len(rows)
    print("%d games: npz %d, eco %d, hist %d; held out %d (%d built)" % (
        n, sum(r[2] for r in rows), sum(r[3] for r in rows), sum(r[4] for r in rows), sum(r[5] for r in rows),
        sum(r[5] and r[2] for r in rows)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
