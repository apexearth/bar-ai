#!/usr/bin/env python3
"""Does the model react to what players react to? (12-22: it gave a busy commander orders as readily as an idle one,
and no count of buildings or loss showed it.)

    python tools/reacts.py <model.pt> <held-out set .pkl from G:/bar-ai-archive/val-cache> [--part i/n --save file]
    python tools/reacts.py show <file> ...

On held-out player moments, cut by one thing about the scene at a time: how often players gave an order in the next
10 frames against the model's chance; and, when they gave one, how often it was to the commander, another builder, a
factory or the rest, against the model's share. A line is marked where the two are apart by more than chance allows
(3 standard errors) and by a quarter.
"""
import pickle
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
K = len(ex.KINDS)
GROUPS = ("commander", "builder", "factory", "other")


def scene(tok, gl):
    """What the cuts are made on, from what the model itself is shown."""
    own = tok[:, 0] > 0
    st = tok[:, K:K + ex.NSTAT]
    raw = {n: st[:, I(n)] > 0 for n in ("commander", "factory", "buildpower", "speed")}
    last = tok[:, -ex.NEW:]
    idle = tok[:, -ex.NEW - 1] > 0       # seconds idle (examples.idle_cols)
    com = own & raw["commander"]
    bld = own & raw["buildpower"] & ~raw["commander"] & ~raw["factory"] & raw["speed"]
    fac = own & raw["factory"]
    return {"own": own, "group": np.select([com, fac, bld], [0, 2, 1], 3), "com_queue": last[com, 7], "idle": idle & own,
            "n": [int((own & (idle)).sum()), int((bld & idle).sum()), int((fac & idle).sum()), int((com & idle).sum())],
            "size": int(own.sum())}


def run(model, val, part, save):
    import torch
    import opening_net as on
    torch.set_num_threads(3)
    net = on.load_net(model, "cpu")
    i, n = part
    E = pickle.load(open(val, "rb"))[i::n]
    E = sorted((e for e in E if len(e[0]) < 3000), key=lambda e: len(e[0]))
    out = []
    for a in range(0, len(E), 12):
        b = E[a:a + 12]
        b = [(e[0].astype(np.float32),) + tuple(e[1:]) for e in b]
        with torch.no_grad():
            r = net(on.collate(b, ctx=False))
        p, sel = torch.sigmoid(r["act"].float()).numpy(), torch.softmax(r["sel"].float(), 1).numpy()
        for j, e in enumerate(b):
            s, y = scene(e[0], e[2]), e[3][0]
            t = len(e[0])
            grp = [float(sel[j, :t][s["own"] & (s["group"] == g)].sum()) for g in range(4)]
            idle = float(sel[j, :t][s["own"] & s["idle"]].sum())
            hit = np.flatnonzero(np.asarray(y["sel"])) if y["has_sel"] else []
            did = [float(np.mean(s["group"][hit] == g)) for g in range(4)] if len(hit) else [np.nan] * 4
            out.append([y["act"], p[j], *grp, *did, idle, float(np.mean(s["idle"][hit])) if len(hit) else np.nan,
                        *s["n"], s["size"], float(s["com_queue"].max()) if len(s["com_queue"]) else -1, *e[2]])
    np.save(save, np.array(out, float))


def show(files):
    A = np.concatenate([np.load(f) for f in files])
    act, p, n_idle, b_idle, f_idle, c_idle, size, cq = A[:, 0], A[:, 1], *A[:, 12:16].T, A[:, 16], A[:, 17]
    gl = A[:, 18:]
    cuts = {"all": np.zeros(len(A)), "commander's queue": np.digitize(np.expm1(np.maximum(cq, 0) * 5), [.5, 2.5, 5.5, 10.5]),
            "idle builders": np.minimum(b_idle, 3), "idle factories": np.minimum(f_idle, 2), "commander idle": c_idle,
            "own units": np.digitize(size, [5, 15, 40, 100])}
    for k in range(gl.shape[1]):          # the scene numbers, each cut in four
        q = np.unique(np.quantile(gl[:, k], [.25, .5, .75]))
        if len(q) and gl[:, k].std() > 0:
            cuts["scene number %d" % k] = np.digitize(gl[:, k], q)
    flag = lambda h, m, n: "  <<<" if n > 9 and abs(h - m) > 3 * np.sqrt(max(m * (1 - m), .001) / n) and abs(h - m) > .25 * max(h, m) else ""  # noqa: E731
    asked, gave = act >= 0, ~np.isnan(A[:, 6])
    print("%d moments, %d asked whether an order came, %d with an order" % (len(A), asked.sum(), gave.sum()))
    for name, c in cuts.items():
        print(name)
        for v in np.unique(c):
            m, w = asked & (c == v), gave & (c == v)
            h, q = act[m].mean() if m.any() else 0, p[m].mean() if m.any() else 0
            print("  %-3g order came %5.1f%% model %5.1f%% (%d)%s" % (v, 100 * h, 100 * q, m.sum(), flag(h, q, m.sum())) + " | to " + ", ".join(
                "%s %.0f%% model %.0f%%%s" % (g, 100 * A[w, 6 + i].mean(), 100 * A[w, 2 + i].mean(), flag(A[w, 6 + i].mean(), A[w, 2 + i].mean(), w.sum()))
                for i, g in enumerate(GROUPS)) + " | idle units %.0f%% model %.0f%%" % (100 * A[w, 11].mean(), 100 * A[w, 10].mean()) if w.any() else "")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["show"]:
        show(a[1:])
    elif len(a) > 1:
        p = a[a.index("--part") + 1].split("/") if "--part" in a else ("0", "1")
        f = a[a.index("--save") + 1] if "--save" in a else "reacts.npy"
        run(a[0], a[1], (int(p[0]), int(p[1])), f)
        if "--part" not in a:
            show([f])
    else:
        print(__doc__)
