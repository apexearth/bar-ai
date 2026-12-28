#!/usr/bin/env python3
"""An enemy force comes into sight near a commander, before it can shoot: what does he do in the seconds he has? (12-25)

    python tools/approach.py players=<list of view names>[:n] ours=<glob of views> ...

A moment: enemies in the side's sight that could kill him in under 20 s at his health now stand within their range + COMING, and none of that
force reaches him yet; again only after 20 s without one. Counted in the next 8 s: any order to him, an order away from them (a move or a build
farther from them by 100), a d-gun, a build order; 8 s later farther from them than he would be standing still, dead within 30 and 60 s.
Alone: own army near (900) worth under half the force. BARb's side is left out."""
import glob
import re
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

I = ex.STAT_NAMES.index
COMING, SECONDS, WAIT = 500, 20, 240


def side(g, t):
    raw, out, U, a = g.raw, [], g.units, g.ally_of(t)
    d = U[:, 2].astype(int)
    own = {int(x): g.ally_of(int(x)) == a for x in np.unique(U[:, 3])}
    mine = np.array([own[int(x)] for x in U[:, 3]])
    seen = ((U[:, 10].astype(int) >> (2 * a)) & 1) > 0
    gun = (raw[d, I("ground_dps")] > 0) & (raw[d, I("speed")] > 0) & (U[:, 9] >= 1)
    E, A = U[~mine & seen & gun], U[mine & gun & ~(raw[d, I("commander")] > 0)]
    dead = {int(r[1]): int(r[0]) for r in g.dead[g.dead[:, 3] == t]}
    end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
    M = U[(U[:, 3] == t) & (raw[d, I("commander")] > 0) & (U[:, 0] < end)]
    cut = lambda B, f: B[np.searchsorted(B[:, 0], f):np.searchsorted(B[:, 0], f, "right")]
    for u in np.unique(M[:, 1]):
        x, o, last = M[M[:, 1] == u], g.orders[g.orders[:, 2] == u], -10 ** 9
        for r in x:
            e = cut(E, r[0])
            if not len(e):
                continue
            s = raw[e[:, 2].astype(int)]
            q = np.hypot(e[:, 4] - r[4], e[:, 5] - r[5])
            near = q <= s[:, I("range")] + COMING
            dps = s[near, I("ground_dps")].sum()
            if dps <= 0 or r[8] * raw[int(r[2]), I("health")] / dps > SECONDS:
                continue
            new, last = r[0] - last > 600, r[0]
            if not new or (q <= s[:, I("range")] + 40).any():
                continue
            c = e[near, 4:6].mean(0)
            d0 = np.hypot(*(r[4:6] - c))
            w = o[(o[:, 0] >= r[0]) & (o[:, 0] <= r[0] + WAIT)]
            far = [z for z in w if (z[4] == 10 or z[4] < 0) and np.hypot(z[8] - c[0], z[10] - c[1]) > d0 + 100]
            y = x[(x[:, 0] > r[0]) & (x[:, 0] <= r[0] + WAIT)]
            d1 = np.hypot(*(y[-1, 4:6] - c)) if len(y) else d0
            b = cut(A, r[0])
            b = b[np.hypot(b[:, 4] - r[4], b[:, 5] - r[5]) < 900]
            cost = lambda v: raw[v[:, 2].astype(int), I("metal")].sum()
            dt = dead.get(int(u), 10 ** 9) - r[0]
            home = np.hypot(r[4] - g.start[t][0], r[5] - g.start[t][1])
            out.append((r[0] / 1800, home, cost(b) < cost(e[near]) / 2, bool(len(w)), bool(far), bool((w[:, 4] == 105).any()),
                        bool((w[:, 4] < 0).any()), d1 > d0 + 60, 0 <= dt <= 900, 0 <= dt <= 1800))
    return out


def barb(v):
    """The seats BARb plays in a game of ours, from the start script beside the views."""
    f = Path(v).parent.parent / "script.txt"
    if not f.exists():
        return set()
    return {int(re.search(r"team\s*=\s*(\d+)", b, re.I)[1]) for b in re.findall(r"\[ai\d+\]\s*\{(.*?)\}", f.read_text(errors="replace"), re.I | re.S) if "barb" in b.lower() and "barlearned" not in b.lower()}


def one(v):
    try:
        g = ex.Game(v)
        T = [t for t in g.players() if t not in barb(v)]
        return [x for t in T for x in side(g, t)], len(T)
    except (KeyError, ValueError, IndexError) as err:
        return repr(err), 0


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        sys.exit(__doc__)
    for spec in sys.argv[1:]:
        name, p = spec.split("=", 1)
        if p.endswith(".txt") or ".txt:" in p:
            p, n = (p.rsplit(".txt:", 1) + ["9999"])[:2] if ".txt:" in p else (p[:-4], 9999)
            V = [x.strip() for x in open(p + ".txt", encoding="utf-8") if x.strip()]
            V = [str(ex.VIEWS / x) for x in V[::max(1, len(V) // int(n))] if (ex.VIEWS / x).exists()]
        else:
            V = sorted(glob.glob(p))
        with ProcessPoolExecutor(4) as pool:
            got = list(pool.map(one, V))
        bad = [x[0] for x in got if isinstance(x[0], str)]
        R = np.array([x for g in got if not isinstance(g[0], str) for x in g[0]], float)
        print("%s: %d games, %d sides, %d moments%s" % (name, len(V), sum(g[1] for g in got), len(R), "; failed %d %s" % (len(bad), bad[:2]) if bad else ""))
        for what, m in (("all", lambda r: r[:, 0] > 0), ("alone", lambda r: r[:, 2] > 0), ("alone, over 2,000 from home", lambda r: (r[:, 2] > 0) & (r[:, 1] > 2000))):
            q = R[m(R)] if len(R) else R
            if len(q):
                b = q[:, 3:].mean(0) * 100
                print("  %-28s %4d (%.2f a side) | in 8 s: any order %3.0f%%, away %3.0f%%, d-gun %3.0f%%, build %3.0f%%; farther off %3.0f%% | dead in 30 s %3.0f%%, 60 s %3.0f%%" % (
                    (what, len(q), len(q) / max(1, sum(g[1] for g in got))) + tuple(b)))
