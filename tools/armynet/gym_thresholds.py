#!/usr/bin/env python3
"""A scenario's learner threshold from its floor and ceiling on the held-out seeds (the Fable session 11-28: the
midpoint between them), and the gate before any try counts: the floor and ceiling must be apart by more than seed
noise (their 95% intervals must not overlap; s1 failed this at a gap of 75).
    python tools/armynet/gym_thresholds.py <scenario> <floor arm> <ceiling arm>[,<arm>...] [--write]
Several ceiling arms: the ceiling is the best of them by mean (the best known play is the ceiling).
Reads runtime/armynet/gym/eval/runs.txt as tools/armynet/gym_eval.py does; --write puts the midpoint into
runtime/armynet/gym/thresholds.json, only when the gate passes."""
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gym_eval import REPO, ci, tries_of  # noqa: E402


def arm_scores(scenario, arm):
    out = []
    for ln in open(REPO / "runtime" / "armynet" / "gym" / "eval" / "runs.txt"):
        p = ln.split()
        if len(p) >= 4 and p[0] == arm and p[1] == scenario:
            out += [r[0] for r in tries_of(p[3]).values()]
    return out


def main(a):
    sc, floor = a[0], a[1]
    rng = np.random.default_rng(5)
    f = arm_scores(sc, floor)
    cands = [(arm, arm_scores(sc, arm)) for arm in a[2].split(",")]
    for arm, s in cands:
        if len(cands) > 1:
            print("%s: ceiling candidate %s mean %s (%d tries)" % (sc, arm, "%.0f" % np.mean(s) if s else "-", len(s)))
    ceil, c = max(cands, key=lambda t: np.mean(t[1]) if t[1] else -np.inf)
    if len(f) < 4 or len(c) < 4:
        print("%s: too few tries (floor %s %d, ceiling %s %d)" % (sc, floor, len(f), ceil, len(c)))
        return 1
    fm, flo, fhi = ci(f, rng)
    cm, clo, chi = ci(c, rng)
    ok = clo > fhi
    mid = (fm + cm) / 2
    print("%s: floor %s %.0f [%.0f, %.0f] (%d tries), ceiling %s %.0f [%.0f, %.0f] (%d), gap %.0f, %s; midpoint %.0f" % (
        sc, floor, fm, flo, fhi, len(f), ceil, cm, clo, chi, len(c), cm - fm,
        "apart beyond seed noise" if ok else "NOT apart: no try counts on this scenario", mid))
    if "--write" in a and ok:
        p = REPO / "runtime" / "armynet" / "gym" / "thresholds.json"
        t = json.loads(p.read_text())
        t[sc] = round(mid)
        p.write_text(json.dumps(t, indent=1) + "\n")
        print("thresholds.json: %s %d" % (sc, round(mid)))
    return 0 if ok else 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
