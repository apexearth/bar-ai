#!/usr/bin/env python3
"""Buildings killed unanswered (tools/contract.py breach_unanswered, the Fable session 11-28) per game for the model
side and the rules side of a model_vs_rules / blitz_vs_rules set: the share of a side's buildings killed on its half
from minute 3 with none of its army within 1,000 elmos of the killer at the kill or in the 30 s after.

    python tools/armynet/blitz_front.py runtime/armynet/mvr-blitz-g2.log
"""
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import contract  # noqa: E402


def main(a):
    rows = []
    for ln in open(a[0]):
        m = re.match(r"seed (\d+) model t(\d+) .* (matches/\S+)", ln.strip())
        if not m:
            continue
        seed, mt, match = int(m.group(1)), int(m.group(2)), REPO / m.group(3)
        if not (match / "result.json").exists():
            continue
        per = {}
        for s in contract.load(match):
            per["model" if str(s.team) == str(mt) else "rules"] = contract.breach_unanswered(s)
        rows.append((seed, per.get("model"), per.get("rules")))
    print("| seed | model side | rules side |")
    print("|---|---|---|")
    for seed, m_, r_ in rows:
        print("| %d | %s | %s |" % (seed, "-" if m_ is None else "%.3f" % m_, "-" if r_ is None else "%.3f" % r_))
    for i, nm in ((1, "model side"), (2, "rules side")):
        v = [r[i] for r in rows if r[i] is not None]
        print("%s: mean %.3f over %d games with a reading" % (nm, sum(v) / len(v), len(v)) if v else "%s: no reading" % nm)


if __name__ == "__main__":
    main(sys.argv[1:])
