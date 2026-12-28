#!/usr/bin/env python3
"""What does the choice to build energy hang on: need, or the time of the game? (12-23)

    python tools/why_energy.py <model.pt> <games per list> <list of view names> ...

At players' building orders by commanders and constructors, minutes 2-14, as many with energy empty (under 5% of storage) as with it over 30%.
1) One kind of scene input at a time taken from another moment: how much worse the model tells an energy building from the rest (loss; 0 = not used).
2) The energy numbers of a moment with energy empty given to one with plenty within 90 s on the clock, and the other way round; and the clock moved."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

O, R = 25, 55       # where Game.owned and Game.record start in the scene
ENERGY = [*range(6, 11), O + 23, O + 25, O + 27, O + 29, *range(R + 8, R + 16)]
METAL = [*range(1, 6), O + 22, O + 24, O + 26, O + 28, *range(R, R + 8)]
KINDS = {"clock": [0], "energy: bank, income, use, shortage": ENERGY, "metal, the same": METAL, "how many energy buildings": [O + 7, O + 15, O + 19],
         "all counts of what it owns": list(range(O, O + 22)), "fights, army, enemy, map share": list(range(R + 16, R + 63))}


def moments(p):
    g, I, rng = ex.Game(p), ex.STAT_NAMES.index, np.random.default_rng(6)
    c = lambda n: g.raw[:, I(n)]      # noqa: E731
    en = (c("speed") <= 0) & (c("metal_extract") <= 0) & (c("factory") <= 0) & ((c("energy_make") > 0) | (c("wind") > 0) | (c("tidal") > 0) | (c("energy_upkeep") < 0))
    bld, out = (c("buildpower") > 0) & (c("speed") > 0), []
    for t in g.players():
        e, dec, G = g.econ[g.econ[:, 1] == t], g.decisions(t, 25200), {0: [], 1: []}
        last = 0        # what the side's builders were last told to build
        for q, (nf, grp, n) in zip(on.Stream.asked(dec), dec):
            r, i = grp[0], max(np.searchsorted(e[:, 0], q) - 1, 0)
            s = e[i, 7] / max(e[i, 8], 1)
            if nf >= 3600 and r[4] < 0 and bld[int(r[3])] and (s < 0.05 or s > 0.3):
                G[int(s < 0.05)].append((q, grp, n, bool(en[int(-last)]) == bool(en[int(-r[4])]) if last else False, bool(en[int(-last)]) if last else False))
            if r[4] < 0 and bld[int(r[3])]:
                last = r[4]
        k = min(4, len(G[0]), len(G[1]))
        for empty in (0, 1):
            for i in rng.permutation(len(G[empty]))[:k]:
                x = G[empty][i]
                o = g.opts[int(x[1][0][3])][:ex.MAX_OPT]
                out.append((g.example(t, *x[:3]), en[o], bool(en[int(-x[1][0][4])]), empty, x[0] / 1800, x[3], g.example(t, *x[:3], (0, 0.0)), x[4]))
    return out


if __name__ == "__main__":
    torch.set_num_threads(6)
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    models = sys.argv[1].split(",")       # several, earliest first: only the parts that show learning, for each
    net, rng = on.load_net(models[0], dev), np.random.default_rng(7)
    P = [ex.VIEWS / x.strip() for f in sys.argv[3:] for x in open(f).read().split("\n")[:int(sys.argv[2])] if x.strip()]
    with ProcessPoolExecutor(2) as pool:
        X = [m for v in pool.map(moments, P) for m in v]
    order = np.argsort([len(x[0][0]) for x in X])
    X = [X[i] for i in order]
    B = [(X[i:i + 12], on.collate([x[0] for x in X[i:i + 12]], ctx=False)) for i in range(0, len(X), 12)]
    S = np.stack([x[0][2] for x in X]).astype(np.float32)
    y, empty, mins = np.array([x[2] for x in X]), np.array([x[3] for x in X], bool), np.array([x[4] for x in X])

    def ask(s):
        out, i = [], 0
        for xs, b in B:
            b = dict(b, glob=torch.from_numpy(s[i:i + len(xs)]))
            i += len(xs)
            with torch.no_grad():
                w = torch.softmax(net(on.to_dev(b, dev))["what"], 1).cpu().numpy()
            out += [w[j][:len(x[1])][x[1]].sum() for j, x in enumerate(xs)]
        return np.clip(np.array(out), 1e-4, 1 - 1e-4)
    loss = lambda p: float(-(np.where(y, np.log(p), np.log(1 - p))).mean())      # noqa: E731
    base = ask(S)
    print("%d moments of %d games | players built energy %.0f%% when empty, %.0f%% with plenty | the model %.0f%% and %.0f%% | loss %.3f, always the average %.3f" % (
        len(X), len(P), 100 * y[empty].mean(), 100 * y[~empty].mean(), 100 * base[empty].mean(), 100 * base[~empty].mean(), loss(base), loss(np.full(len(y), y.mean()))))
    same, was = np.array([x[5] for x in X]), np.array([x[7] for x in X])
    HB = [(X[i:i + 12], on.collate([x[6] for x in X[i:i + 12]], ctx=False)) for i in range(0, len(X), 12)]
    keep, B[:] = list(B), HB
    hid = ask(np.stack([x[6][2] for x in X]).astype(np.float32))
    B[:] = keep
    part = lambda p, m: float(-(np.where(y, np.log(p), np.log(1 - p)))[m].mean())      # noqa: E731
    print("  energy or not, as in the build order before it: %.0f%% of the moments" % (100 * same.mean()))
    for n_, m in (("goes on as before", same), ("changes over", ~same)):
        print("    %-18s n %3d: loss %.3f, own recent orders hidden %.3f" % (n_, m.sum(), part(base, m), part(hid, m)))
    for n_, m in (("to energy", ~same & ~was), ("away from energy", ~same & was)):
        print("    changes %-16s n %3d: the model gives energy %.0f%% (hidden %.0f%%); empty then %.0f%%" % (n_, m.sum(), 100 * base[m].mean(), 100 * hid[m].mean(), 100 * empty[m].mean()))
    for path in models[1:]:
        net = on.load_net(path, dev)
        p1, B[:] = ask(S), HB
        p2 = ask(np.stack([x[6][2] for x in X]).astype(np.float32))
        B[:] = keep
        print("  %-28s carries on %.3f (hidden %.3f) | changes over %.3f (hidden %.3f) | all %.3f" % ("/".join(Path(path).parts[-2:]), part(p1, same), part(p2, same), part(p1, ~same), part(p2, ~same), loss(p1)), flush=True)
    if len(models) > 1:
        raise SystemExit
    perm = rng.permutation(len(X))
    for k, cols in KINDS.items():
        s = S.copy()
        s[:, cols] = S[perm][:, cols]
        q = ask(s)
        print("  %-38s from another moment: loss %+.3f, chance moves by %.0f points" % (k, loss(q) - loss(base), 100 * np.abs(q - base).mean()), flush=True)
    for name, a, b in (("plenty, shown empty", ~empty, empty), ("empty, shown plenty", empty, ~empty)):
        s, use = S.copy(), np.zeros(len(X), bool)
        for i in np.nonzero(a)[0]:
            j = np.nonzero(b & (np.abs(mins - mins[i]) < 1.5))[0]
            if len(j):
                use[i] = True
                s[i, ENERGY] = S[rng.choice(j), ENERGY]
        print("  %s (n %d): %.0f%% -> %.0f%%" % (name, use.sum(), 100 * base[use].mean(), 100 * ask(s)[use].mean()))
    for d in (-4, 4):
        s = S.copy()
        s[:, 0] = np.maximum(s[:, 0] + d / 10, 0.1)
        print("  clock moved %+d minutes: %.0f%% -> %.0f%%" % (d, 100 * base.mean(), 100 * ask(s).mean()))
