#!/usr/bin/env python3
"""Does the model wake up after a silence as players do, and give an idle or a busy commander orders as they do?
Each moment counts for the time it stands for: the same number from every side whatever its length favours the
sides whose silence was about to end (12-22: that made an even model look half as likely as players).

    python tools/quiet_moments.py <model.pt> <part> <parts> <file to save>    held-out Isidis 1v1s, first 8 minutes
    python tools/quiet_moments.py <model that played> game <view.npz> <file to save>    a game of ours: "players" is what the game did
    python tools/quiet_moments.py show <file> ...
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

BINS = [0, .34, 1, 2, 3, 5, 8, 15, 30, 100]     # seconds since the team's last order


def run(model, part, parts, save, per=3, game=None):
    import torch
    import opening_net as on
    torch.set_num_threads(3)
    net, rng, R, TRUE = on.load_net(model, "cpu"), np.random.default_rng(part), [], []
    on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    for p in ([game] if game else on.views("game", True)[part::parts]):
        g = ex.Game(p)
        for t in g.players():
            o = np.sort(g.orders[g.orders[:, 1] == t, 0])
            end = min(14400, int(g.units[g.units[:, 3] == t][-1, 0]), int(o[-1]) if len(o) else 0)
            f = np.arange(150, end, 7)
            n = np.searchsorted(o, f)
            ok = n > 0
            f, n = f[ok], n[ok]
            q = (f - o[n - 1]) / 30
            E, K = [], []
            u = g.units[g.units[:, 3] == t]
            com, alive = int(u[0, 1]), int(u[u[:, 1] == u[0, 1]][-1, 0])
            co = np.sort(g.orders[(g.orders[:, 1] == t) & (g.orders[:, 2] == com), 0])
            cn = np.searchsorted(co, f)
            chit = (cn < len(co)) & (co[np.minimum(cn, len(co) - 1)] < f + 10) if len(co) else np.zeros(len(f), bool)
            ql = np.array([(lambda k: 0 if k is None else int(g.queues[k, 2]))(g.queue_at(com, int(x))) if x < alive else -1 for x in f])
            hit = (n < len(o)) & (o[np.minimum(n, len(o) - 1)] < f + 10)
            TRUE.append(np.column_stack([q, hit, f / 1800, ql, chit]))
            for lo, hi in zip(BINS[:-1], BINS[1:]):
                w = np.flatnonzero((q >= lo) & (q < hi))
                k = min(len(w), per)
                for i in rng.choice(w, k, replace=False):
                    E.append(g.example(t, int(f[i]), None, int(n[i])))
                    K.append([q[i], hit[i], f[i] / 1800, ql[i], chit[i], len(w) / k, com])
            for a in range(0, len(E), 12):
                with torch.no_grad():
                    r = net(on.collate(E[a:a + 12], ctx=False))
                x, s = torch.sigmoid(r["act"].float()).numpy(), torch.softmax(r["sel"].float(), 1).numpy()
                for j, k in enumerate(K[a:a + 12]):
                    me = np.flatnonzero(E[a + j][1] == k[6])
                    R.append(k[:6] + [float(x[j]), float(x[j] * s[j, me[0]]) if len(me) else 0.0])
    np.savez(save, model=np.array(R, float), true=np.concatenate(TRUE))


def show(files):
    Z = [np.load(f) for f in files]
    T, A = np.concatenate([z["true"] for z in Z]), np.concatenate([z["model"] for z in Z])

    def line(name, t, a, h, m):
        if t.sum() > 200 and a.sum() > 9:
            w = A[a, 5]
            print("  %-22s players %5.1f%% (%d orders in %.0f min) model %5.1f%% (%d moments)" % (
                name, 100 * T[t, h].mean(), round(T[t, h].sum() * 7 / 10), t.sum() * 7 / 1800, 100 * (A[a, m] * w).sum() / w.sum(), a.sum()))
    for part, t0, a0 in (("first 2 minutes", T[:, 2] < 2, A[:, 2] < 2), ("2 to 8 minutes", T[:, 2] >= 2, A[:, 2] >= 2)):
        print(part + ": any order in the next third of a second, by seconds of silence")
        for lo, hi in zip(BINS[:-1], BINS[1:]):
            line("%g to %g s" % (lo, hi), t0 & (T[:, 0] >= lo) & (T[:, 0] < hi), a0 & (A[:, 0] >= lo) & (A[:, 0] < hi), 1, 6)
        print(part + ": an order to the commander, by orders it has queued")
        for lo, hi in ((0, 0), (1, 2), (3, 5), (6, 10), (11, 999)):
            line("%d to %d" % (lo, hi), t0 & (T[:, 3] >= lo) & (T[:, 3] <= hi), a0 & (A[:, 3] >= lo) & (A[:, 3] <= hi), 4, 7)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["show"]:
        show(a[1:])
    elif a[1:2] == ["game"]:      # <model that played it> game <view.npz> <save>: did the game give orders as the model would?
        run(a[0], 0, 1, a[3], 28, a[2])
    elif len(a) == 4:
        run(a[0], int(a[1]), int(a[2]), a[3])
    else:
        print(__doc__)
