#!/usr/bin/env python3
"""Metal built and lost by one team, ground army apart from aircraft (Fable 12-06): built = every unit of the class
that reached full build, lost = those of them that died (the recording's kills, any cause). Ground army: class 3 with
a ground weapon; aircraft: class 4 (defs rows).

    python tools/armynet/metal_split.py <npz> [--team N]
"""
import sys

import numpy as np


def main(a):
    team = int(a[a.index("--team") + 1]) if "--team" in a else 0
    z = np.load(a[0], allow_pickle=True)
    defs = {int(r[0]): r[1:] for r in z["defs"]}
    u = z["units"]
    sel = (u[:, 3].astype(np.int64) == team) & (u[:, 9] >= 1.0)
    first = {}
    for uid, d in zip(u[sel, 1].astype(np.int64), u[sel, 2].astype(np.int64)):
        first.setdefault(int(uid), int(d))
    dead = {int(r[1]) for r in z["kills"]}
    print("%s, team %d" % (a[0].replace("\\", "/").split("/")[-1], team))
    for name, test in (("ground army", lambda v: int(v[0]) == 3 and float(v[5]) > 0), ("aircraft", lambda v: int(v[0]) == 4)):
        ids = [i for i, d in first.items() if d in defs and test(defs[d])]
        built = sum(float(defs[first[i]][1]) for i in ids)
        lost_ids = [i for i in ids if i in dead]
        lost = sum(float(defs[first[i]][1]) for i in lost_ids)
        print("  %-12s built %5d units %8.0f metal; lost %5d units %8.0f metal" % (name, len(ids), built, len(lost_ids), lost))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
