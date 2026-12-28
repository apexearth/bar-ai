#!/usr/bin/env python3
"""Is it stuck repeating itself? (12-23, after a game with energy empty for ten minutes, 35 nano turrets and 11 energy buildings ordered)

    python tools/stuck_test.py <model.pt> <list of paths or view names>:<n>[:<team>] ...

At building orders of commanders and constructors with energy empty (under 5% of storage) and metal over half full, minutes 3-16: the chance of an
energy building and of a nano turret, as it is, with its own recent orders hidden (as in training, one time in some), and with energy shown full instead."""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

if __name__ == "__main__":
    torch.set_num_threads(6)
    net, I, rng = on.load_net(sys.argv[1], "cpu"), ex.STAT_NAMES.index, np.random.default_rng(5)
    for a in sys.argv[2:]:
        z = a.rsplit(".txt:", 1)
        k, R, G = z[1].split(":"), {}, set()
        for p in [x.strip() for x in open(z[0] + ".txt") if x.strip()][:int(k[0])]:
            g = ex.Game(p if "/" in p or "\\" in p else ex.VIEWS / p)
            c = lambda n: g.raw[:, I(n)]      # noqa: E731
            en = (c("speed") <= 0) & (c("metal_extract") <= 0) & (c("factory") <= 0) & ((c("energy_make") > 0) | (c("wind") > 0) | (c("tidal") > 0) | (c("energy_upkeep") < 0))
            nano = (c("buildpower") > 0) & (c("speed") <= 0) & (c("factory") <= 0)
            bld = (c("buildpower") > 0) & (c("speed") > 0)
            for t in ([int(k[1])] if len(k) > 1 else g.players()):
                e, X = g.econ[g.econ[:, 1] == t], []
                dec = g.decisions(t, 16 * 1800)
                for q, (nf, grp, n) in zip(on.Stream.asked(dec), dec):
                    r, i = grp[0], max(np.searchsorted(e[:, 0], q) - 1, 0)
                    if nf >= 5400 and r[4] < 0 and bld[int(r[3])] and e[i, 7] < 0.05 * max(e[i, 8], 1) and e[i, 2] > 0.5 * e[i, 3]:
                        X.append((q, grp, n))
                X = [X[i] for i in rng.permutation(len(X))[:40 if len(k) > 1 else 6]]
                if not X:
                    continue
                G.add(str(p))
                keep = g.econ.copy()
                for name in ("as it is", "own recent orders hidden", "energy shown full"):
                    if name == "energy shown full":
                        m = g.econ[:, 1] == t
                        g.econ[m, 7] = g.econ[m, 8] * 0.95
                    E = [g.example(t, *x, (0, 0.0)) if "hidden" in name else g.example(t, *x) for x in X]
                    with torch.no_grad():
                        w = torch.softmax(net(on.collate(E, ctx=False))["what"], 1).numpy()
                    for i, x in enumerate(X):
                        o = g.opts[int(x[1][0][3])][:ex.MAX_OPT]
                        R.setdefault(name, []).append((w[i][:len(o)][en[o]].sum(), w[i][:len(o)][nano[o]].sum()))
                        if name == "as it is":
                            d = int(-x[1][0][4])
                            R.setdefault("really ordered", []).append((en[d], nano[d]))
                    g.econ[:] = keep
        print("%s: %d games, %d moments" % (Path(z[0]).stem, len(G), len(R.get("as it is", []))))
        for name, v in R.items():
            print("   %-26s energy %3.0f%%  nano turret %3.0f%%" % (name, *(100 * np.mean(v, 0))))
