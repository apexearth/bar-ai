#!/usr/bin/env python3
"""Score gym arms on held-out seeds (the Fable session 11-28: no version is called better until it is scored against
version 0 on fixed held-out seeds per scenario, with the scripted floor and ceiling on the same seeds). Reads
runtime/armynet/gym/eval/runs.txt (written by gym_actor.py --label) and each run's [BARAI_SCENARIO_END] lines.

    python tools/armynet/gym_eval.py [--scenario s1_standoff] [--md]

Per arm: tries, mean score (95% interval, bootstrap over tries), wins, lost; and each arm against v0, paired by
seed and try number where both have it (the same spawn), else unpaired.
"""
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]


def tries_of(run_dir):
    out = {}
    p = REPO / "matches" / run_dir / "infolog.txt"
    if not p.exists():
        return out
    for ln in open(p, encoding="utf-8", errors="replace"):
        if "[BARAI_SCENARIO_END]" not in ln:
            continue
        kv = dict(t.split("=", 1) for t in ln.split("[BARAI_SCENARIO_END]")[1].split() if "=" in t)
        out[int(kv["try"])] = (float(kv["score"]), kv["result"], float(kv["lost"]), float(kv.get("killed", "nan")),
                               float(kv.get("left_m", "nan")), float(kv.get("arrive600_m", "nan")))
    return out


def ci(v, rng):
    v = np.asarray(v, float)
    b = v[rng.integers(0, len(v), (4000, len(v)))].mean(1)
    return v.mean(), np.percentile(b, 2.5), np.percentile(b, 97.5)


def main(a):
    want = a[a.index("--scenario") + 1] if "--scenario" in a else None
    runs = REPO / "runtime" / "armynet" / "gym" / "eval" / "runs.txt"
    by = defaultdict(dict)   # (scenario, arm) -> {(seed, try): (score, result, lost)}
    for ln in open(runs):
        p = ln.split()
        if len(p) < 4 or (want and p[1] != want):
            continue
        arm, sc, seed, run = p[0], p[1], int(p[2]), p[3]
        for t, r in tries_of(run).items():
            by[(sc, arm)][(seed, t)] = r
    rng = np.random.default_rng(5)
    md = "--md" in a
    for sc in sorted({k[0] for k in by}):
        arms = sorted(a_ for s_, a_ in by if s_ == sc)
        if md:
            print("\n%s\n\n| arm | tries | mean score | 95%% interval | wins | killed per try | lost per try | left per try "
                  "| arrive600 share | vs v0, paired (n) |" % sc)
            print("|---|---|---|---|---|---|---|---|---|---|")
        else:
            print("\n== %s" % sc)
        base = by.get((sc, "v0"), {})
        for arm in arms:
            d = by[(sc, arm)]
            sc_ = [r[0] for r in d.values()]
            m, lo, hi = ci(sc_, rng)
            wins = sum(1 for r in d.values() if r[1] == "win")
            lost = np.mean([r[2] for r in d.values()])
            killed, left, arr = (np.nanmean([r[k] for r in d.values()]) for k in (3, 4, 5))
            both = sorted(set(d) & set(base))
            if arm != "v0" and both:
                diff = np.array([d[k][0] - base[k][0] for k in both])
                dm, dlo, dhi = ci(diff, rng)
                vs = "%+.0f [%+.0f, %+.0f] (%d)" % (dm, dlo, dhi, len(both))
            else:
                vs = "-"
            if md:
                print("| %s | %d | %.0f | %.0f to %.0f | %d | %.0f | %.0f | %.0f | %.2f | %s |" % (
                    arm, len(d), m, lo, hi, wins, killed, lost, left, arr, vs))
            else:
                print("  %-12s tries %3d  mean %7.1f [%7.1f, %7.1f]  wins %3d  killed/try %6.1f  lost/try %6.1f  "
                      "left/try %6.1f  arrive600 %.2f  vs v0 %s" % (
                    arm, len(d), m, lo, hi, wins, killed, lost, left, arr, vs))


if __name__ == "__main__":
    main(sys.argv[1:])
