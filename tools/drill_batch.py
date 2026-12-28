#!/usr/bin/env python3
"""The same mix of commander drills (tools/drill.py) for a version, so versions compare: enemy groups of 8, 15 and 25, without and with 12 of ours, --seeds each.

    python tools/drill_batch.py <version> [--seeds 4] [--lanes 2] [--listed] [--from 1]     plays them, two engines at a time, about 95 s each
    python tools/drill_batch.py show                                  a table per version

One line a drill in G:/bar-ai-archive/drill-batches.jsonl. Nothing is judged by rule in the game; the table is for people and for training."""
import json
import subprocess
import sys
import time
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

LOG = Path("G:/bar-ai-archive/drill-batches.jsonl")
MIX = [(f, a) for f in (8, 15, 25) for a in (0, 12)]
LISTED = [("tanks", 8), ("tanks", 14), ("shells", 6), ("shells", 9), ("both", 12), ("both", 18)]      # 12-25: on a build list, a base to run elsewhere (--listed)


def one(job):
    i, version, seed, foes, army, *more = job
    time.sleep(9 * i if i < 4 else 0)      # not all loading at once
    r = subprocess.run([sys.executable, str(Path(__file__).with_name("drill.py")), "--seed", str(seed), "--foes", str(foes), "--army", str(army), "--version", version, *more],
                       capture_output=True, text=True)
    last = [x for x in r.stdout.splitlines() if x.startswith("{")]
    if not last:
        print("drill failed:", (r.stdout + r.stderr)[-300:], flush=True)
        return
    with open(LOG, "a", encoding="utf-8") as fh:
        fh.write(json.dumps({"version": version, **json.loads(last[-1])}) + "\n")
    print(version, seed, foes, army, last[-1][:260], flush=True)


def show():
    t = defaultdict(list)
    for x in LOG.read_text(encoding="utf-8").splitlines():
        r = json.loads(x)
        if r["ended"] and not r["errors"]:
            t[r["version"], r["army"] > 0, r.get("kind", "bots") + (" busy" if r.get("busy") else ""), r["foes"]].append(r)
    for k, v in sorted(t.items()):
        m = lambda f: sum(f(r) for r in v) / len(v)         # noqa: E731
        print("%-22s army %-3s %-12s %2d: %2d drills, commander alive %3.0f%%, theirs lost %5.0f, ours %5.0f, d-guns %.1f, orders %.0f" % (
            k[0], "yes" if k[1] else "no", k[2], k[3], len(v), 100 * m(lambda r: r["com_alive"]), m(lambda r: r["theirs_lost"]), m(lambda r: r["ours_lost"]),
            m(lambda r: r.get("dguns", 0)), m(lambda r: r["orders"])))


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda k, v: type(v)(a[a.index(k) + 1]) if k in a else v        # noqa: E731
    if a[:1] == ["show"]:
        show()
    elif a:
        S = range(opt("--from", 1), opt("--from", 1) + opt("--seeds", 4))
        jobs = [(a[0], s, f, n) for s in S for f, n in MIX] if "--listed" not in a else [(a[0], s, f, 0, "--kind", k, "--list", "1", "--busy", "1") for s in S for k, f in LISTED]
        with ThreadPoolExecutor(opt("--lanes", 2)) as pool:
            list(pool.map(one, [(i, *j) for i, j in enumerate(jobs)]))
        show()
    else:
        print(__doc__)
