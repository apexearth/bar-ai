#!/usr/bin/env python3
"""BARAI_GROUPS in data.py: the same examples with tasks.forces_at's forces and with tasks.groups_at's groups. Every
example's groups must split no force across two movement classes... (a force splits; a group never mixes classes)
and groups must never mix a movement class; prints how many forces and groups the examples hold.

    python tools/armynet/groups_data_check.py <game .npz> [--n 200]
"""
import importlib
import os
import sys

import numpy as np


def run(path, n, groups):
    os.environ["BARAI_GROUPS"] = "1" if groups else ""
    import data
    importlib.reload(data)
    g = data.Game(path, neg_share=0.0)
    out = []
    for team, f in [(int(e[0]), int(e[1])) for e in g.examples[:n]]:
        ex = g.example(team, f)
        if ex is None or "force" not in ex:
            continue
        out.append((ex["force"], ex.get("uids"), ex))
    return g, out


def main(a):
    path = a[0]
    n = int(a[a.index("--n") + 1]) if "--n" in a else 200
    g0, off = run(path, n, False)
    g1, on = run(path, n, True)
    gc = g1.group_classes()
    nf0 = [int(f.max()) + 1 if len(f) else 0 for f, _, _ in off]
    nf1 = [int(f.max()) + 1 if len(f) else 0 for f, _, _ in on]
    print("examples %d / %d; forces per example mean %.3f max %d; groups mean %.3f max %d" % (
        len(off), len(on), np.mean(nf0), max(nf0), np.mean(nf1), max(nf1)))
    print("def classes:", {k: int((gc == k).sum()) for k in range(-1, 7)})
    same = sum(np.array_equal(a[0], b[0]) for a, b in zip(off, on))
    print("examples whose grouping is identical: %d of %d; groups.GROUPS=%s" % (same, len(on), sys.modules["data"].GROUPS))


if __name__ == "__main__":
    main(sys.argv[1:])
