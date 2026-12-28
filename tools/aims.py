#!/usr/bin/env python3
"""The aims (12-24, a plan as an input): what a side begins in the next AIM_SPAN seconds, cut into AIM_K typical courses by k-means over players' games.

    python tools/aims.py part <i>/<n> [--games 240]      reads that share of the games into G:/bar-ai-archive/aims/<i>.npy (run the parts side by side)
    python tools/aims.py        writes tools/aims.json (centres, scales) and prints what each course is, how often, and how it goes on
"""
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SPAN, K = 240, 64
KEPT = Path("G:/bar-ai-archive/aims")
NAMES = ("lab", "T2 lab", "extractor", "T2 extractor", "converter", "energy", "constructor", "T2 constructor", "nano", "army", "turret", "other", "army lost")
BY_METAL = (9, 10, 12)      # counted in 100 metal, the rest in pieces
LOUD = np.array([2, 2.5, 1, 1.5, 1.2, 1, 1, 1.5, 1.2, 1, 1, .5, .7])       # how much each tells two courses apart


def classes(g):
    """Per type its place in NAMES, by its stats."""
    c, R = ex.STAT_NAMES.index, g.raw
    k, mx, fac = np.array([g.sort_of(d) for d in range(len(R))]), R[:, c("metal_extract")], R[:, c("factory")] > 0
    top = mx[mx > 0].min() * 1.5 if (mx > 0).any() else np.inf
    con2 = {int(d) for d, op in g.opts.items() if R[int(d), c("speed")] > 0 and any(mx[int(x)] > top for x in op)}
    adv = np.array([fac[d] and bool(con2 & {int(x) for x in g.opts.get(d, [])}) for d in range(len(R))])
    out = np.select([adv, k == 0, mx > top, mx > 0, k == 1, k == 2, np.isin(np.arange(len(R)), list(con2)), k == 3, k == 4, k == 5, k == 6], [1, 0, 3, 2, 4, 5, 7, 6, 8, 9, 10], 11)
    out[R[:, c("commander")] > 0] = 11
    return out


def begun(g, team):
    """(frames, running sums with a row of 0 first) of what the side began, by NAMES; the army it lost last."""
    k, u = classes(g), g.units[g.units[:, 3] == team]
    o = np.lexsort((u[:, 0], u[:, 1]))
    first = np.r_[True, u[o[1:], 1] != u[o[:-1], 1]] if len(o) else np.zeros(0, bool)
    b, d = u[o[first]], g.dead[g.dead[:, 3] == team]
    b, d = b[b[:, 0] > 30], d[k[d[:, 2].astype(int)] == 9] if len(d) else d
    f = np.r_[b[:, 0], d[:, 0]]
    v = np.zeros((len(f) + 1, len(NAMES)))
    kb, metal = k[b[:, 2].astype(int)], g.raw[:, 0]
    v[1 + np.arange(len(b)), kb] = np.where(np.isin(kb, BY_METAL), metal[b[:, 2].astype(int)] / 100, 1)
    v[1 + len(b) + np.arange(len(d)), 12] = metal[d[:, 2].astype(int)] / 100 if len(d) else 0
    o = np.argsort(f, kind="stable")
    return f[o], np.cumsum(np.r_[v[:1], v[1:][o]], 0)


def one(p):
    g, out = ex.Game(p), []
    end = int(g.ufr[-1])
    for t in g.players():
        f, c = begun(g, t)
        last = min(end, g.gave_up.get(t, end)) - SPAN * 30
        for a in range(300, last, 900):
            i, j, q = np.searchsorted(f, (a, a + SPAN * 30, a + 2 * SPAN * 30))
            out.append([a / 1800, g.teams[int(t)].get("won") is True, *(c[j] - c[i])])
    return out


_KEPT = None


def course(v):
    """The nearest course to what was begun (a row of NAMES)."""
    global _KEPT
    if _KEPT is None:
        q = json.loads(Path(__file__).with_name("aims.json").read_text())
        _KEPT = np.array(q["scale"]), np.array(q["centres"])
        assert q["span"] == ex.AIM_SPAN and len(q["centres"]) == ex.AIM_K
    return int(((np.log1p(np.maximum(v, 0)) / _KEPT[0] - _KEPT[1]) ** 2).sum(1).argmin())


def near(x, C):
    return np.concatenate([((x[i:i + 20000, None] - C[None]) ** 2).sum(2).argmin(1) for i in range(0, len(x), 20000)])


if __name__ == "__main__":
    a = sys.argv[1:]
    L = [ex.VIEWS / x.strip() for x in open("G:/bar-ai-archive/models/isidis33/games.txt", encoding="utf-8") if x.strip()]
    rng = np.random.default_rng(3)
    L = [L[i] for i in rng.permutation(len(L))[:int(a[a.index("--games") + 1]) if "--games" in a else 240]]
    if a[:1] == ["part"]:
        i, n = map(int, a[1].split("/"))
        KEPT.mkdir(exist_ok=True)
        np.save(KEPT / ("%d.npy" % i), np.array([r for p in L[i::n] for r in one(p)]))
        sys.exit()
    X = np.concatenate([np.load(p) for p in sorted(KEPT.glob("*.npy"))])
    y = np.log1p(X[:, 2:])
    sd = y.std(0) / LOUD
    z = y / sd
    C = z[rng.integers(len(z))][None]
    while len(C) < K:       # k-means++
        d = ((z[:, None] - C[None]) ** 2).sum(2).min(1) if len(C) < 8 else np.minimum(d, ((z - C[-1]) ** 2).sum(1))
        C = np.r_[C, z[rng.choice(len(z), p=d / d.sum())][None]]
    for _ in range(40):
        w = near(z, C)
        C = np.array([z[w == i].mean(0) if (w == i).any() else z[rng.integers(len(z))] for i in range(K)])
    w = near(z, C)
    Path(__file__).with_name("aims.json").write_text(json.dumps({"span": SPAN, "names": NAMES, "scale": sd.round(5).tolist(), "centres": C.round(4).tolist()}))
    n = np.bincount(w, minlength=K)
    print("%d moments of %d games; the courses keep %.0f%% of what differs" % (len(X), len(L), 100 * (1 - ((z - C[w]) ** 2).sum() / ((z - z.mean(0)) ** 2).sum())))
    t2 = X[:, 3] > 0
    share = np.array([t2[w == i].mean() if n[i] else 0 for i in range(K)])
    print("a T2 lab is begun in %.0f%% of the moments; %d courses have it in over 90%% (they hold %.0f%% of them), %d in under 3%%" % (100 * t2.mean(), (share > .9).sum(), 100 * t2[share[w] > .9].sum() / t2.sum(), (share < .03).sum()))
    for i in np.argsort(-n)[:64:5]:
        q = X[w == i]
        print("%5.1f%% minute %4.1f won %2.0f%%: %s" % (100 * n[i] / len(X), np.median(q[:, 0]), 100 * q[:, 1].mean(), ", ".join("%s %.1f" % (NAMES[j], q[:, 2 + j].mean()) for j in range(len(NAMES)) if q[:, 2 + j].mean() >= .3)))
