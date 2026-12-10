#!/usr/bin/env python3
"""What sending everything instead of the matching amount gains on a real attack and costs on a feint, per attacker
size over the building's cost (the Fable session 11-30), from the defend scenario's paired tries: G = net(sent) -
net(matched) on real attacks (s6_corners), C = net(matched) - net(sent) on feints with a task left behind (s6_task).
defend.py --defend-grow sends everything only when P(real) x G >= (1 - P(real)) x C. Writes runtime/armynet/defend-gain.json.

    python tools/armynet/defend_gain.py
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from defend_table import load, net  # noqa: E402
from feint_rate import S_BANDS, band  # noqa: E402

REPO = Path(__file__).resolve().parents[2]


def paired(scen, feint):
    rec = load(scen)
    by = defaultdict(dict)
    for (s, t, arm), r in rec.items():
        by[(s, t)][arm] = r
    out = defaultdict(list)
    for p in by.values():
        if "sent" in p and "matched" in p and p["sent"]["feint"] == feint:
            out[band(p["sent"]["size"], S_BANDS)].append(net(p["sent"]) - net(p["matched"]))
    return out


def main():
    real, fake = paired("s6_corners", 0), paired("s6_task", 1)
    g = {str(b): float(np.mean(v)) for b, v in real.items()}
    c = {str(b): float(-np.mean(v)) for b, v in fake.items()}
    res = {"G": g, "C": c, "n_real": {str(b): len(v) for b, v in real.items()},
           "n_feint": {str(b): len(v) for b, v in fake.items()}}
    (REPO / "runtime" / "armynet" / "defend-gain.json").write_text(json.dumps(res))
    print(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()
