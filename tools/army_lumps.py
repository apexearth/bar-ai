#!/usr/bin/env python3
"""How big is the standing army and how much of it stands together: players (the pointer network's lessons) against our trial games (12-27).

    python tools/army_lumps.py <set folder> [...]

A lump: the most of a side's own moving army within 1.5 cells (770 elmos) of one place. Medians by five minutes. Trial games: from the BARAI_ARMY lines, unit costs
from the deaths and builds of the same games. 'sent': the biggest lump on his side of the middle, when anything of 100 metal or more is there."""
import json, re, sys     # noqa: E401
from collections import defaultdict
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pointer_data import CHANNELS, N, OUT, SCALARS      # noqa: E402
C = {k: i for i, k in enumerate(CHANNELS)}; K = [(a, b) for a in (-1, 0, 1) for b in (-1, 0, 1)]      # 3x3 cells: 1.5 cells round


def lump(g):      # g [n, N, N] metal
    p = np.pad(g, ((0, 0), (1, 1), (1, 1))); return sum(p[:, 1 + a:N + 1 + a, 1 + b:N + 1 + b] for a, b in K)


def show(name, T):
    for b in sorted(T):
        a = np.array(T[b], float); s = a[a[:, 2] > 100]
        if len(a) >= 20: print("%-34s min %2d-%2d | standing army %6.0f | together %5.0f (%2.0f%%) | sent over the middle in %2.0f%% of looks, biggest group %5.0f | (%d looks)" % (name, 5 * b, 5 * b + 5, np.median(a[:, 0]), np.median(a[:, 1]), 100 * np.median(a[:, 1] / np.maximum(a[:, 0], 1)), 100 * len(s) / len(a), np.median(s[:, 2]) if len(s) else 0, len(a)))


def players():
    z = np.load(OUT / "side.npz"); s = z["s"]; n = len(s); X = np.memmap(OUT / "x.u8", np.uint8, "r").reshape(n, len(CHANNELS), N, N); ix = np.sort(np.random.default_rng(1).choice(n, 16000, replace=False)); r = np.arange(N)
    mi, pl = SCALARS.index("minute"), SCALARS.index("players"); print("scalars seen: minute %.2f..%.2f, players %s" % (s[:, mi].min(), s[:, mi].max(), np.unique(s[:, pl].round(3))[:12])); T = defaultdict(lambda: defaultdict(list))
    for a in range(0, len(ix), 1000):
        j = ix[a:a + 1000]; x = np.asarray(X[j]); g = np.exp2(x[:, C["army"]] / 255 * 12.) - 1; L = lump(g)
        st, es = x[:, C["start"]] > 0, x[:, C["e_start"]] > 0
        mid = lambda q: ((q.sum(1) * r).sum(1) / np.maximum(q.sum((1, 2)), 1), (q.sum(2) * r).sum(1) / np.maximum(q.sum((1, 2)), 1))      # noqa: E731
        (sx, sz), (ex, ez) = mid(st), mid(es); zz, xx = np.meshgrid(r, r, indexing="ij")
        far = ((zz[None] - ez[:, None, None]) ** 2 + (xx[None] - ex[:, None, None]) ** 2) < ((zz[None] - sz[:, None, None]) ** 2 + (xx[None] - sx[:, None, None]) ** 2)
        for i in range(len(j)): T[round(float(s[j[i], pl]), 3)][float(s[j[i], mi])].append((g[i].sum(), L[i].max(), (L[i] * far[i]).max()))
    return T


def ours(folder):
    T = {"trial": defaultdict(list), "plain 0.5.29": defaultdict(list)}
    for r in map(json.loads, (folder / "games.jsonl").read_text().splitlines()):
        t = (folder / ("g%02d" % r["game"]) / "wd/barai-gadgets.log").read_text("utf-8", errors="replace"); e = r.get("each", 1)
        cost = {m[1]: int(m[2]) for m in re.finditer(r"unit=(\w+) cost=(\d+)", t)}; st = {int(m[1]): (float(m[2]), float(m[3])) for m in re.finditer(r"BARAI_START\] team=(\d+) x=(-?\d+) z=(-?\d+)", t)}
        side = {a: np.mean([st[k] for k in st if k // e == a], 0) for a in (0, 1)}; look = defaultdict(list)
        for m in re.finditer(r"BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\S+ ([^\n]*)", t):
            if int(m[1]) % 900 == 0: look[int(m[1]), int(m[2])] += [u.split(":") for u in m[3].strip().split(",")]
        for (f, k), U in look.items():
            g = np.zeros((1, N, N))
            for u in U:
                if len(u) >= 4 and not u[1].endswith("com") and u[1] in cost: g[0, min(int(float(u[3])) // 512, N - 1), min(int(float(u[2])) // 512, N - 1)] += cost[u[1]]
            L = lump(g)[0]; c = (np.arange(N) + .5) * 512; zz, xx = np.meshgrid(c, c, indexing="ij"); a, b = side[k // e], side[1 - k // e]
            far = np.hypot(xx - b[0], zz - b[1]) < np.hypot(xx - a[0], zz - a[1]); T["trial" if k // e == r["seat"] else "plain 0.5.29"][f // 9000].append((g.sum(), L.max(), (L * far).max()))
    return T


if __name__ == "__main__":
    P = players(); keys = sorted(P); print("player keys", keys[:10])
    for k in keys:
        D = defaultdict(list)
        for mi, v in P[k].items(): D[int(mi * 30 // 5)] += v
        show("players, %d in the game" % round(k * 16), {b: v for b, v in D.items() if b < 7})
    for f in map(Path, sys.argv[1:]):
        for n, T in ours(f).items(): show("%s %s" % (f.name, n), T)
