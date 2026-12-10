#!/usr/bin/env python3
"""tasks.groups_at against the helper's C++ port (cpp/armynet/groups.cpp) on made-up armies, value for value: the
group of every unit, the joint id and class of every group.

    python tools/armynet/groups_parity.py <groups_parity.exe> [--cases 40]
"""
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np

from tasks import blocks_at, groups_at


def armies(cases):
    rng = np.random.default_rng(7)
    for k in range(cases):
        n = int(rng.choice([5, 40, 160, 600, 2000]))
        spread = float(rng.choice([2000, 8000, 16000]))
        x = rng.uniform(0, spread, n)
        z = rng.uniform(0, spread, n)
        if k % 3 == 0:   # rounded positions: equal distances, so the tie rules run
            x, z = x.round(-2), z.round(-2)
        mc = rng.integers(0, 7, n) if k % 2 else rng.integers(0, 2, n)
        uid = rng.permutation(200000)[:n]
        task = np.where(rng.random(n) < rng.uniform(0, 0.8), rng.integers(0, max(1, n // 20), n), -1)
        cap = int(rng.choice([8, 32, 96]))
        limit = int(rng.choice([48, 96, 160]))
        yield task, x, z, mc, uid, cap, limit


def main(a):
    exe = a[0]
    cases = int(a[a.index("--cases") + 1]) if "--cases" in a else 40
    data = list(armies(cases))
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "armies.txt"
        with open(p, "w") as f:
            f.write("%d\n" % len(data))
            for task, x, z, mc, uid, cap, limit in data:
                f.write("%d %d %d\n" % (len(task), cap, limit))
                for i in range(len(task)):
                    f.write("%d %.17g %.17g %d %d\n" % (task[i], x[i], z[i], mc[i], uid[i]))
        out = subprocess.run([exe, str(p)], capture_output=True, text=True, check=True).stdout.split("\n")
    bad = 0
    for k, (task, x, z, mc, uid, cap, limit) in enumerate(data):
        g, joint, cls = groups_at(task, x, z, mc, uid, cap=cap)
        cg = [int(v) for v in out[4 * k].split()[1:]]
        cj = [int(v) for v in out[4 * k + 1].split()[1:]]
        cc = [int(v) for v in out[4 * k + 2].split()[1:]]
        cb = [int(v) for v in out[4 * k + 3].split()[1:]]
        pb = blocks_at(joint[g], x, z, uid, limit=limit)
        same = cg == g.tolist() and cj == joint.tolist() and cc == cls.tolist() and cb == pb.tolist()
        bad += not same
        if not same:
            print("DIFF case %d: n %d cap %d, groups %d (python) vs %d (c++)" % (k, len(task), cap, len(joint), len(cj)))
    print("%s  groups_at and blocks_at: C++ equals Python on %d of %d armies" % ("PASS" if not bad else "FAIL", len(data) - bad,
                                                                 len(data)))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
