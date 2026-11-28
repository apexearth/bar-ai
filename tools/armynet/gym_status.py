#!/usr/bin/env python3
"""The scenario gym at a glance: tries per scenario and weights version, their mean score and results, and the
published version.

    python tools/armynet/gym_status.py [--tries runtime/armynet/gym/tries] [--weights runtime/armynet/gym/weights]
"""
import sys
import zipfile
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]


def main(a):
    tries = Path(a[a.index("--tries") + 1]) if "--tries" in a else REPO / "runtime" / "armynet" / "gym" / "tries"
    wdir = Path(a[a.index("--weights") + 1]) if "--weights" in a else REPO / "runtime" / "armynet" / "gym" / "weights"
    v = (wdir / "VERSION").read_text().strip() if (wdir / "VERSION").exists() else "none (the init weights)"
    print("published: %s" % v)
    by = defaultdict(list)
    for p in sorted(tries.glob("*/try-*.npz")):
        try:
            with np.load(p, allow_pickle=False) as z:
                by[(str(z["scenario"]), int(z["version"]))].append((float(z["score"]), str(z["result"]),
                                                                    int(z["grid"].shape[0])))
        except (OSError, ValueError, KeyError, zipfile.BadZipFile):
            continue
    for (s, ver), rows in sorted(by.items()):
        res = Counter(r[1] for r in rows)
        print("%-14s v%-4d %4d tries  score mean %7.1f  median %7.1f  %s  steps/try %.0f" % (
            s, ver, len(rows), np.mean([r[0] for r in rows]), np.median([r[0] for r in rows]),
            " ".join("%s %d" % kv for kv in sorted(res.items())), np.mean([r[2] for r in rows])))


if __name__ == "__main__":
    main(sys.argv[1:])
