#!/usr/bin/env python3
"""Does the model build energy when energy runs out? (12-23, after a game with energy empty from minute 3 to 14)

    python tools/wants_energy.py <model.pt> <list of paths or view names>:<n>[:<team>] ...

At building orders of commanders and constructors in minutes 3-14: the chance the model gives an energy building, and how often it was
one, with energy empty (under 5% of storage), low (to 30%) and fine. In our own games "really" is what the model ordered there."""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

if __name__ == "__main__":
    torch.set_num_threads(6)
    net, I, rng = on.load_net(sys.argv[1], "cpu"), ex.STAT_NAMES.index, np.random.default_rng(4)
    for a in sys.argv[2:]:
        z = a.rsplit(".txt:", 1)
        f, k = z[0] + ".txt", z[1].split(":")
        L, R = [x.strip() for x in open(f) if x.strip()][:int(k[0])], {}
        for p in L:
            g = ex.Game(p if "/" in p or "\\" in p else ex.VIEWS / p)
            c = lambda n: g.raw[:, I(n)]      # noqa: E731
            en = (c("speed") <= 0) & (c("metal_extract") <= 0) & (c("factory") <= 0) & ((c("energy_make") > 0) | (c("wind") > 0) | (c("tidal") > 0) | (c("energy_upkeep") < 0))
            bld = (c("buildpower") > 0) & (c("speed") > 0)
            for t in ([int(k[1])] if len(k) > 1 else g.players()):
                e = g.econ[g.econ[:, 1] == t]
                dec, G = g.decisions(t, 14 * 1800), {}
                for q, (nf, grp, n) in zip(on.Stream.asked(dec), dec):
                    r = grp[0]
                    if nf < 5400 or r[4] >= 0 or not bld[int(r[3])]:
                        continue
                    i = max(np.searchsorted(e[:, 0], q) - 1, 0)
                    s = e[i, 7] / max(e[i, 8], 1)
                    G.setdefault("empty" if s < 0.05 else "low" if s < 0.3 else "fine", []).append((q, grp, n))
                for name, X in G.items():
                    X = [X[i] for i in rng.permutation(len(X))[:30 if len(k) > 1 else 6]]
                    b = on.collate([g.example(t, *x) for x in X], ctx=False)
                    with torch.no_grad():
                        w = torch.softmax(net(b)["what"], 1).numpy()
                    for i, x in enumerate(X):
                        o = np.array([en[d] for d in g.opts[int(x[1][0][3])][:ex.MAX_OPT]])
                        R.setdefault(name, []).append((w[i][:len(o)][o].sum(), en[int(-x[1][0][4])]))
        print(Path(f).stem, len(L), "games: " + " | ".join("energy %s n %d: chance %.0f%%, really %.0f%%" % (n, len(R[n]), *(100 * np.mean(R[n], 0))) for n in ("empty", "low", "fine") if n in R), flush=True)
