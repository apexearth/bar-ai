#!/usr/bin/env python3
"""Does the model know where nano turrets and guns belong? (12-23)

    python tools/place_sense.py <model.pt> <list of paths or view names>:<n>[:<team>] ...

At build orders for a nano turret or a ground turret to builders, minutes 2-16 (what is built given as it was): the place really ordered and
places drawn from the model as in play, as it is and with its own recent orders hidden. Nano turret: a finished own lab in its reach. Turret: turrets of
its side already within 500, how far the nearest own building that is no turret."""
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402
import place_blur  # noqa: E402

I = ex.STAT_NAMES.index


def gather(p, team):
    g, rng, out = ex.Game(p if "/" in p or "\\" in p else ex.VIEWS / p), np.random.default_rng(8), []
    c = lambda n: g.raw[:, I(n)]      # noqa: E731
    fac, bld = c("factory") > 0, (c("buildpower") > 0) & (c("speed") > 0)
    nano, gun = (c("buildpower") > 0) & (c("speed") <= 0) & ~fac, (c("speed") <= 0) & (c("ground_dps") > 0)
    for t in g.players() if team is None else [team]:
        dec, T = g.decisions(t, 28800), {"nano": [], "gun": []}
        for f, (nf, grp, n) in zip(on.Stream.asked(dec), dec):
            r = grp[0]
            if nf < 3600 or r[4] >= 0 or r[16] < 3 or not bld[int(r[3])]:
                continue
            d = int(-r[4])
            if nano[d] or gun[d]:
                T["nano" if nano[d] else "gun"].append((f, grp, n))
        for k, L in T.items():
            for i in rng.permutation(len(L))[:4 if team is None else 24]:
                f, grp, n = L[i]
                s = g.snapshot(f)
                s = s[s[:, 3] == t]
                d = s[:, 2].astype(int)
                still = c("speed")[d] <= 0
                labs, guns, rest = s[fac[d] & (s[:, 9] >= 1), 4:6], s[gun[d], 4:6], s[still & ~gun[d], 4:6]
                out.append((k, g.example(t, f, grp, n), g.example(t, f, grp, n, (0, 0.0)), np.array([grp[0][8], grp[0][10]]), labs, guns, rest, float(g.raw[int(-grp[0][4]), I("build_range")])))
    return out


def judge(m, xy):
    d = lambda q: np.hypot(*(q - xy).T) if len(q) else np.array([1e4])      # noqa: E731
    return (d(m[4]).min() <= m[7], 0) if m[0] == "nano" else ((d(m[5]) < 500).sum() if len(m[5]) else 0, d(m[6]).min())


if __name__ == "__main__":
    torch.manual_seed(1)
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    net = on.load_net(sys.argv[1], dev)
    for a in sys.argv[2:]:
        z = a.rsplit(".txt:", 1)
        k = z[1].split(":")
        L = [x.strip() for x in open(z[0] + ".txt") if x.strip()][:int(k[0])]
        with ProcessPoolExecutor(2) as pool:
            X = [m for v in pool.map(gather, L, [int(k[1]) if len(k) > 1 else None] * len(L)) for m in v]
        X.sort(key=lambda m: len(m[1][0]))
        res = {}
        for m in X:
            res.setdefault((m[0], "really ordered"), []).append(judge(m, m[3]))
        for which, name in ((1, "the model"), (2, "recent orders hidden")):
            for i in range(0, len(X), 12):
                b = on.to_dev(on.collate([m[which] for m in X[i:i + 12]], ctx=False), dev)
                with torch.no_grad():
                    first = net(b)
                    for _ in range(4):
                        for m, xy in zip(X[i:i + 12], place_blur.draw(net, b, 0.95, first).cpu().numpy()):
                            res.setdefault((m[0], name), []).append(judge(m, xy))
        print("%s, %d games" % (Path(z[0]).stem, len(L)))
        for (kind, name), v in sorted(res.items()):
            v = np.array(v, float)
            print("  %-5s %-21s n %4d: %s" % (kind, name, len(v), "a lab in reach %.0f%%" % (100 * v[:, 0].mean()) if kind == "nano" else
                  "turrets already within 500: mean %.1f, 4 or more %.0f%%; nearest other own building, 50 / 90%%: %s" % (v[:, 0].mean(), 100 * (v[:, 0] >= 4).mean(), np.percentile(v[:, 1], (50, 90)).round())))
