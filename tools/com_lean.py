#!/usr/bin/env python3
"""Does the network send the commander out? At players' own orders to him with a place in it, held-out games: where they sent him against the
chances the network gives the map's 512 squares. (12-25)

    python tools/com_lean.py <run folder> <checkpoint name> [--n 600] [--seconds 60] [--views <glob>]      (--views: our own games, our seats)

Out: over OUT from his start. Further / homeward: the place is STEP farther from his start / nearer to it than he stands. By minutes and by where he
stands. The real order's own square is used on both sides, so rounding to squares is the same for both."""
import glob
import sys
import time
from collections import defaultdict
from pathlib import Path

import numpy as np
import torch

a = sys.argv[1:]
if len(a) < 2:
    sys.exit(__doc__)
RUN = Path(a[0])
sys.path.insert(0, str(Path(__file__).resolve().parent))
from approach import barb  # noqa: E402
for m in ("examples", "ground"):
    sys.modules.pop(m, None)
sys.path.insert(0, str(RUN / "frozen/tools"))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

T0, OUT, STEP = time.time(), 2000, 400
opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731


NAMES = {0: "lab", 1: "extractor", 2: "energy", 3: "constructor", 4: "nano", 5: "army", 6: "tower", -1: "other"}


def main():
    W = []
    on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
    net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval()
    paths = [Path(p) for p in glob.glob(opt("--views", ""))] if "--views" in a else on.views("game", True)
    i_, n_ = (int(x) for x in opt("--part", "0/1").split("/"))
    paths = sorted(paths)[i_::n_]
    com, rng, T, left = ex.STAT_NAMES.index("commander"), np.random.default_rng(5), defaultdict(list), opt("--n", 600)
    o = len(ex.KINDS) + ex.NSTAT
    for p in [paths[k] for k in rng.permutation(len(paths))]:
        g = ex.Game(p)
        T_ = [t for t in g.players() if t not in barb(p)]
        D = [(t, *d) for t in T_ for d in g.decisions(t, 1800 * 15) if d[1] is not None and d[0] > 5400
             and g.raw[int(d[1][0][3]), com] > 0 and (d[1][0][4] < 0 or d[1][0][4] == 10) and d[1][0][16] >= 2]
        for t, f, grp, nprev in [D[k] for k in rng.permutation(len(D))[:opt("--each", 12)]]:
            e = g.example(t, f, grp, nprev)
            if e[3][0]["cell"] < 0:
                continue
            b = on.to_dev(on.collate([e], ctx=net.ctx), "cuda")
            with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
                y = net(b)
            q = torch.softmax(y["cell"][0].float(), 0).cpu().numpy()
            if grp[0, 4] < 0:
                op = g.opts.get(int(grp[0, 3]), [])[:ex.MAX_OPT]
                c = defaultdict(float)
                for d, x in zip(op, torch.softmax(y["what"][0, :len(op)].float(), 0).cpu().numpy()):
                    c[NAMES[int(g.sort_of(int(d)))]] += float(x)
                W.append((NAMES[int(g.sort_of(int(-grp[0, 4])))], c))
            xz = b["tok"][0, :, o:o + 2].float().cpu().numpy() * 8192
            h = np.hypot(xz[:, 0] - g.start[t][0], xz[:, 1] - g.start[t][1])
            r, i = grp[0], e[3][0]["cell"]
            now = np.hypot(r[6] - g.start[t][0], r[7] - g.start[t][1])
            row = lambda w: (float(w[h > OUT].sum()), float(w[h > now + STEP].sum()), float(w[h < now - STEP].sum()), float((w * h).sum()))       # noqa: E731
            one = np.zeros(len(q))
            one[i] = 1
            for k in ("minutes %s" % ("3-8" if f < 14400 else "8-15"), "he stands %s" % ("out" if now > OUT else "at home"), "move" if r[4] == 10 else "build"):
                T[k].append(row(one) + row(q) + (hash(str(p)) % 10 ** 6,))
            left -= 1
        if left <= 0 or time.time() - T0 > opt("--seconds", 60):
            break
    print("he builds %d: " % len(W) + ", ".join("%s %.0f > %.0f%%" % (k, 100 * np.mean([x == k for x, _ in W]), 100 * np.mean([c.get(k, 0) for _, c in W]))
          for k in sorted({x for x, _ in W}, key=lambda k: -sum(x == k for x, _ in W))))
    for k in sorted(T):
        v = np.array(T[k])
        se = (v[:, 0] - v[:, 4]).std() / len(v) ** .5 * 100
        m = v.mean(0)
        by = np.array([(v[v[:, 8] == x, 5] - v[v[:, 8] == x, 1]).sum() for x in np.unique(v[:, 8])])       # errors by game: orders of one game go together
        sf = np.sqrt((by ** 2).sum()) / len(v) * 100
        print("%-18s %4d | chosen > network: out %3.0f > %3.0f%% (+-%.0f) | further out %4.1f > %4.1f%% (+-%.1f, %d games) | homeward %3.0f > %3.0f%% | from home %5.0f > %5.0f" % (
            k, len(v), 100 * m[0], 100 * m[4], se, 100 * m[1], 100 * m[5], sf, len(by), 100 * m[2], 100 * m[6], m[3], m[7]))


if __name__ == "__main__":
    main()
