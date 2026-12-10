#!/usr/bin/env python3
"""What do players' armies do around their first higher-tier factory under construction, and when poor vs rich?
(the Fable session 11-29: decides whether imitation has anything bigger to teach the economy inputs than eco1 learned)

Held-out games with an eco.txt.gz v2, player seats only. Every building sample (10 s). The axis: 0 at the side's
ally team's building centre, 1 at the enemy's (metal-weighted, ground truth). Army: armed mobile units built
(the bridge's army-spend set), metal-weighted.

1. First higher-tier factory: the side's first factory under construction (N lines) costing at least HT_X times the
   game's cheapest factory. Windows: the PRE_S seconds before it starts, and while it builds. Each moment against
   matched moments (same game minute, same army-metal band) of player sides with no factory of any kind in flight:
   army centre on the axis (fraction and elmos), distance to own building centre, share in the enemy half. Also the
   army's distance to the factory site before vs during.
2. Share of army metal in the enemy half, and the centre, by stored metal and by spend over income (R lines), each
   also split by game minute.

    BARAI_ECO=1 python tools/armynet/eco_players.py [--games N] [--any]
"""
import math
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO, Game, find_games  # noqa: E402
from train import ROOTS, eco_games, held_out  # noqa: E402

HT_X = 2.5
PRE_S = 120
SITE_R = 96.0
MIN_CTRL = 5


def sign_p(d):
    d = [x for x in d if x != 0]
    n, k = len(d), sum(1 for x in d if x > 0)
    if n == 0:
        return 1.0
    k = min(k, n - k)
    return min(1.0, 2 * sum(math.comb(n, i) for i in range(k + 1)) / 2 ** n)


def centre(x, z, w):
    s = w.sum()
    return (float((x * w).sum() / s), float((z * w).sum() / s)) if s > 0 else None


def moments(g):
    """Per (team, sample frame): army metal, centre axis, axis length, enemy-half share, distance to own building
    centre, army positions/weights, any factory in flight, R row."""
    u = g.units
    built = u[:, 9] >= 1.0
    static = (g.ucls == 0) & built
    armed = np.isin(g.ucls, (3, 4)) & ((g.d_g[g.udef] + g.d_a[g.udef]) > 0) & built
    cost = g.d_metal[g.udef].astype(np.float64)
    sframes = np.unique(g.frames[static])
    players = [t for t, a in g.ally_of.items() if t >= 0 and not g.is_ai.get(t, False)]
    out = []
    for f in sframes:
        lo, hi = np.searchsorted(g.frames, f, "left"), np.searchsorted(g.frames, f, "right")
        sl = slice(lo, hi)
        st, ar = static[sl], armed[sl]
        x, z, w, team, ally = u[sl, 4], u[sl, 5], cost[sl], g.uteam[sl], g.ually[sl]
        cen = {}
        for a in set(g.ally_of.values()):
            c = centre(x[st & (ally == a)], z[st & (ally == a)], w[st & (ally == a)])
            if c:
                cen[a] = c
        for t in players:
            a = g.ally_of[t]
            if a not in cen:
                continue
            foes = [b for b in cen if b != a]
            if not foes:
                continue
            sel = st & (ally != a)
            foe = centre(x[sel], z[sel], w[sel])
            own = cen[a]
            m = ar & (team == t)
            M = float(w[m].sum())
            if M <= 0:
                continue
            ax, az = foe[0] - own[0], foe[1] - own[1]
            L = max(math.hypot(ax, az), 1.0)
            av = ((x[m] - own[0]) * ax + (z[m] - own[1]) * az) / (L * L)
            out.append(dict(team=t, f=int(f), M=M, axis=float((av * w[m]).sum() / M), L=L,
                            half=float(w[m][av > 0.5].sum() / M),
                            dhome=float((np.hypot(x[m] - own[0], z[m] - own[1]) * w[m]).sum() / M),
                            px=x[m].copy(), pz=z[m].copy(), pw=w[m].copy()))
    return out


def fac_rows(g, team):
    n = g.eco_n.get(team)
    if n is None or not len(n):
        return None, None
    d = np.clip(n[:, 1].astype(np.int64), 0, len(g.eco_fac) - 1)
    fac = g.eco_fac[d] & (n[:, 4] < 1.0)
    ht = fac & (g.d_metal[d] >= HT_X * max(g.eco_min_lab, 1.0))
    return n[fac], n[ht]


def r_at(g, team, f):
    r = g.eco_r.get(team)
    if r is None or not len(r):
        return None
    i = np.searchsorted(r[:, 0], f, "right") - 1
    return r[i] if i >= 0 and f - r[i, 0] <= 60 else None


def band(M):
    return int(np.clip(math.floor(math.log2(M / 250.0)), -1, 8))


def main(a):
    if not ECO:
        raise SystemExit("run with BARAI_ECO=1")
    ng = int(a[a.index("--games") + 1]) if "--games" in a else 10 ** 6
    games = [p for p in eco_games(find_games(ROOTS)) if held_out(p) or "--any" in a][:ng]
    ctrl = defaultdict(list)
    cases = []
    econ = []
    for p in games:
        try:
            g = Game(p, rng=np.random.default_rng(0))
        except Exception as e:  # noqa: BLE001
            print("skip", p, e, file=sys.stderr)
            continue
        ms = moments(g)
        by_team = defaultdict(list)
        for mo in ms:
            by_team[mo["team"]].append(mo)
        for t, lst in by_team.items():
            won = g.side_result.get(g.ally_of[t])
            won = None if won is None else int(won == 1)
            fac, ht = fac_rows(g, t)
            fac_f = set() if fac is None else set((fac[:, 0] // 30 * 30).astype(np.int64).tolist())
            for mo in lst:
                r = r_at(g, t, mo["f"])
                if r is not None:
                    econ.append((mo["f"], mo["half"], mo["axis"], r[1], r[2], r[3], r[4], r[5],
                                 -1 if won is None else won))
                if mo["f"] not in fac_f:
                    ctrl[(mo["f"] // 1800, band(mo["M"]))].append(mo)
            if ht is None or not len(ht):
                continue
            f0, d0, x0, z0 = ht[0, 0], ht[0, 1], ht[0, 2], ht[0, 3]
            same = ht[(ht[:, 1] == d0) & (np.hypot(ht[:, 2] - x0, ht[:, 3] - z0) <= SITE_R)]
            f1 = same[:, 0].max()
            if f0 < PRE_S * 30:
                continue
            pre = [mo for mo in lst if f0 - PRE_S * 30 <= mo["f"] < f0]
            dur = [mo for mo in lst if f0 <= mo["f"] <= f1]
            if pre and dur:
                cases.append(dict(game=p, team=t, won=won, f0=f0, f1=f1, cost=float(g.d_metal[int(d0)]),
                                  name=g.d_names.get(int(d0), str(int(d0))), site=(x0, z0), pre=pre, dur=dur))
    print("games %d, cases (first higher-tier factory, both windows) %d, control moments %d"
          % (len(games), len(cases), sum(len(v) for v in ctrl.values())))
    cm = {k: (np.mean([m["axis"] for m in v]), np.mean([m["axis"] * m["L"] for m in v]),
              np.mean([m["dhome"] for m in v]), np.mean([m["half"] for m in v]))
          for k, v in ctrl.items() if len(v) >= MIN_CTRL}

    def diffs(win, res=None):
        rows = []
        for c in cases:
            if res is not None and c["won"] != res:
                continue
            ds = []
            for mo in c[win]:
                k = (mo["f"] // 1800, band(mo["M"]))
                if k in cm:
                    ds.append((mo["axis"] - cm[k][0], mo["axis"] * mo["L"] - cm[k][1], mo["dhome"] - cm[k][2],
                               mo["half"] - cm[k][3]))
            if ds:
                rows.append(np.mean(ds, 0))
        return np.array(rows)

    print("\n1. army vs matched moments with no factory in flight (case minus control, per side, then mean):")
    print("   %-8s %4s %10s %12s %14s %12s" % ("window", "n", "axis", "axis elmos", "dist home", "enemy half"))
    for (win, lab), (res, rl) in [(w_, r_) for r_ in ((None, ""), (1, " won"), (0, " lost"))
                                  for w_ in (("pre", "2 min pre"), ("dur", "building"))]:
        d = diffs(win, res)
        lab += rl
        if not len(d):
            continue
        se = d.std(0, ddof=1) / math.sqrt(len(d)) if len(d) > 1 else np.zeros(4)
        print("   %-8s %4d %+6.3f±%.3f %+7.0f±%-4.0f %+8.0f±%-5.0f %+6.3f±%.3f   (sign p axis %.2g)"
              % (lab, len(d), d[:, 0].mean(), se[0], d[:, 1].mean(), se[1], d[:, 2].mean(), se[2],
                 d[:, 3].mean(), se[3], sign_p(list(d[:, 0]))))
    dd = []
    for c in cases:
        sx, sz = c["site"]

        def dsite(lst):
            return np.mean([float((np.hypot(m["px"] - sx, m["pz"] - sz) * m["pw"]).sum() / m["pw"].sum())
                            for m in lst])
        dd.append((dsite(c["pre"]), dsite(c["dur"]),
                   np.mean([m["axis"] for m in c["pre"]]), np.mean([m["axis"] for m in c["dur"]]),
                   np.mean([m["axis"] * m["L"] for m in c["pre"]]), np.mean([m["axis"] * m["L"] for m in c["dur"]])))
    dd = np.array(dd)
    if len(dd):
        ch = dd[:, 1] - dd[:, 0]
        print("\n   distance to the factory site: before %.0f, during %.0f, change %+.0f elmos (median %+.0f, sign p %.2g, n %d)"
              % (dd[:, 0].mean(), dd[:, 1].mean(), ch.mean(), np.median(ch), sign_p(list(ch)), len(ch)))
        print("   centre on the axis: before %.3f (%.0f elmos), during %.3f (%.0f elmos), change %+.0f elmos (sign p %.2g)"
              % (dd[:, 2].mean(), dd[:, 4].mean(), dd[:, 3].mean(), dd[:, 5].mean(),
                 (dd[:, 5] - dd[:, 4]).mean(), sign_p(list(dd[:, 5] - dd[:, 4]))))
        for res, rl in ((1, "won"), (0, "lost")):
            k = np.array([c["won"] == res for c in cases])
            if k.any():
                print("   %-4s n %2d: site distance change %+.0f elmos, axis change %+.0f elmos"
                      % (rl, k.sum(), ch[k].mean(), (dd[k, 5] - dd[k, 4]).mean()))
        dur_s = np.array([(c["f1"] - c["f0"]) / 30.0 for c in cases])
        print("   build time median %.0f s; start minute median %.1f; cost median %.0f; defs: %s"
              % (np.median(dur_s), np.median([c["f0"] / 1800.0 for c in cases]),
                 np.median([c["cost"] for c in cases]),
                 ", ".join("%s %d" % kv for kv in sorted(
                     {n: sum(1 for c in cases if c["name"] == n) for n in {c["name"] for c in cases}}.items(),
                     key=lambda kv: -kv[1])[:8])))

    e = np.array(econ)
    if not len(e):
        return
    f, half, axis, mc, ms, mp, mi, me, wn = e.T
    mins = f / 1800.0
    print("\n2. share of army metal in the enemy half (and centre on the axis), all player moments, n %d"
          " (won %d, lost %d)" % (len(e), (wn == 1).sum(), (wn == 0).sum()))

    def table(name, v, edges):
        print("   %-18s %-14s %18s %18s %18s %18s %18s" % (name, "", "all", "<12 won", "<12 lost", "12-20 won",
                                                          "12-20 lost"))
        early, mid = mins < 12, (mins >= 12) & (mins < 20)
        for lo, hi in zip(edges[:-1], edges[1:]):
            s = (v >= lo) & (v < hi)
            cells = []
            for tm in (np.ones_like(s), early & (wn == 1), early & (wn == 0), mid & (wn == 1), mid & (wn == 0)):
                q = s & tm.astype(bool)
                cells.append("%.3f %.2f n%-5d" % (half[q].mean(), axis[q].mean(), q.sum()) if q.sum() >= 20 else "-")
            print("   %-18s [%g, %g)     %s" % ("", lo, hi, " ".join("%18s" % c for c in cells)))

    table("stored metal", mc, [0, 50, 200, 500, 1500, 1e9])
    table("stored/storage", mc / np.maximum(ms, 1), [0, .05, .2, .5, .9, 1.01])
    table("expense/income", me / np.maximum(mi, 1e-3), [0, .6, .8, .95, 1.05, 1e9])
    table("pull/income", mp / np.maximum(mi, 1e-3), [0, .8, 1.0, 1.5, 3, 1e9])
    print("   cells: enemy-half share, centre axis, moments (20+ moments shown)")


if __name__ == "__main__":
    main(sys.argv[1:])
