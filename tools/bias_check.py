#!/usr/bin/env python3
"""Does the network lean? At players' own moments in held-out games: how often they chose each kind of thing, against the mean chance it gives it.

    python tools/bias_check.py <run folder> <checkpoint name> [--part i/n] [--n 160] [--seconds 60] [--cpu]

Who gets the order (commander, constructor, lab, nano turret, army, tower), what a builder is told to build and what a lab is told to make, minutes 0-4
and 4-14. A lean here is practice shown in the wrong mix (opening_net.payoff), not something a longer run mends (12-24: constructors from labs 58% against 41%)."""
import sys
import time
from collections import defaultdict
from pathlib import Path

import numpy as np
import torch

a = sys.argv[1:]
RUN = Path(a[0])
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

T0 = time.time()
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
N = {0: "lab", 1: "extractor", 2: "energy", 3: "constructor", 4: "nano", 5: "army", 6: "tower", -1: "other"}


def main():
    dev = "cpu" if "--cpu" in a else "cuda"
    torch.set_num_threads(4)
    on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
    i, n = (int(x) for x in opt("--part", "0/1").split("/"))
    paths, net = on.views("game", True)[i::n], on.load_net(RUN / (a[1] + ".pt"), dev).eval()
    I = ex.STAT_NAMES.index
    T, rng, left = defaultdict(list), np.random.default_rng(3 + i), opt("--n", 160)
    for p in [paths[k] for k in rng.permutation(len(paths))]:
        g = ex.Game(p)
        fac, com = g.raw[:, I("factory")] > 0, g.raw[:, I("commander")] > 0
        who = lambda d: "commander" if com[d] else N[int(g.sort_of(int(d)))]        # noqa: E731
        D = [(t, *d) for t in g.players() for d in g.decisions(t, 1800 * 14) if d[1] is not None]
        for t, f, grp, nprev in [D[k] for k in rng.permutation(len(D))[:8]]:
            r, when = grp[0], "0-4" if f < 7200 else "4-14"
            e = g.example(t, f, grp, nprev)
            b = on.collate([e], ctx=False)
            b = {k: (v.float() if v.dtype == torch.float16 else v).to(dev) if torch.is_tensor(v) else v for k, v in b.items()}
            with torch.no_grad():
                o = net(b)
            kind = {int(q[1]): who(int(q[2])) for q in g.snapshot(int(f))}
            q = torch.softmax(o["sel"][0].float(), 0).cpu().numpy()
            c = defaultdict(float)
            for u, x in zip(e[1], q):
                if x > 1e-7:
                    c[kind.get(int(u), "?")] += float(x)
            T[(when, "who")].append((who(int(r[3])), c))
            if r[4] < 0 and not int(r[5]) & 16:
                op = g.opts.get(int(r[3]), [])[:ex.MAX_OPT]
                w = torch.softmax(o["what"][0, :len(op)].float(), 0).cpu().numpy()
                c = defaultdict(float)
                for d, x in zip(op, w):
                    c[N[int(g.sort_of(int(d)))]] += float(x)
                T[(when, "lab makes" if fac[int(r[3])] else "built")].append((N[int(g.sort_of(int(-r[4])))], c))
            left -= 1
        if left <= 0 or time.time() - T0 > opt("--seconds", 60):
            break
    for k in sorted(T):
        v = T[k]
        print("minute %-5s %-10s %4d: " % (*k, len(v)) + ", ".join("%s %.0f>%.0f" % (s, 100 * np.mean([x == s for x, _ in v]), 100 * np.mean([c.get(s, 0) for _, c in v]))
              for s in sorted({x for x, _ in v}, key=lambda s: -sum(x == s for x, _ in v))))


if __name__ == "__main__":
    main()
