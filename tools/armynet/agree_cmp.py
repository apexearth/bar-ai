#!/usr/bin/env python3
"""Agreement between two models dumped by agree.py --dump in separate processes (each under its own switches), matched
on (game, example, force) and (game, example, unit): the anchor check of an arm's init checkpoint through the arm's
path against the played model through its own.

    python tools/armynet/agree_cmp.py <dumpA.npz> <name A> <dumpB.npz> <name B>
"""
import sys

import numpy as np


def load(p, n):
    z = np.load(p)
    return {k.split("|", 1)[1]: z[k] for k in z.files if k.split("|", 1)[0] == n}


def index(keys):
    return {tuple(k): i for i, k in enumerate(keys)}


def main(a):
    x, y = load(a[0], a[1]), load(a[2], a[3])
    fx, fy = index(x["fkey"]), index(y["fkey"])
    common = [k for k in fx if k in fy]
    ix = np.array([fx[k] for k in common], np.int64)
    iy = np.array([fy[k] for k in common], np.int64)
    out = ["forces %d of %d / %d" % (len(common), len(fx), len(fy))]
    for k in ("act", "kind", "cell"):
        out.append("%s %.4f" % ({"act": "click", "cell": "place"}.get(k, k), float((x[k][ix] == y[k][iy]).mean())))
    cx, cy = x["cell"][ix], y["cell"][iy]
    d = np.maximum(np.abs(cx // 64 - cy // 64), np.abs(cx % 64 - cy % 64))
    out.append("cells apart %.3f, within 2 %.4f" % (d.mean(), (d <= 2).mean()))
    t5 = (x["top5"][ix][:, :, None] == y["top5"][iy][:, None, :]).any(-1).mean(-1)
    out.append("top-5 overlap %.4f" % t5.mean())
    ux, uy = index(x["ukey"]), index(y["ukey"])
    uc = [k for k in ux if k in uy]
    out.append("member %.4f (units %d)" % (float((x["mem"][[ux[k] for k in uc]] == y["mem"][[uy[k] for k in uc]]).mean()),
                                           len(uc)))
    print("%s vs %s: %s" % (a[1], a[3], ", ".join(out)))


if __name__ == "__main__":
    main(sys.argv[1:])
