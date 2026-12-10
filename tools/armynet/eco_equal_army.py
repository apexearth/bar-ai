#!/usr/bin/env python3
"""Does the poor/rich gradient in players' army placement survive at equal army size? (the Fable session 11-29)

Without it the eco-only run may only learn 'stalled means the army is at home being built'. All sidecar games, player
seats, every 10-s building sample with an R line. Axis 0 at the ally team's building centre, 1 at the enemy's
(metal-weighted, ground truth); army = armed mobile units built (commanders out). Contrasts (rich minus poor) of
the army's enemy-half share and centre on the axis, stratified step by step: none; game minute (3-min bins); + army
metal band (log2 of metal/250); + army band and won/lost. Each stratum weighs its two cells' harmonic mean count. SE:
200 bootstrap draws over games.

    BARAI_ECO=1 python tools/armynet/eco_equal_army.py [--games N]
"""
import gzip
import math
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import find_games  # noqa: E402
from lab_exposure import Rec  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

CONTRASTS = (
    ("pull/income <0.8 vs 1.5-3", lambda r: r["mp"] / max(r["mi"], 1e-3), (0, 0.8), (1.5, 3.0)),
    ("expense/income <0.6 vs >1.05", lambda r: r["me"] / max(r["mi"], 1e-3), (0, 0.6), (1.05, 1e9)),
    ("stored/storage >=0.5 vs <0.05", lambda r: r["mc"] / max(r["ms"], 1.0), (0.5, 1.01), (0, 0.05)),
)


def r_lines(p):
    rows = defaultdict(list)
    with gzip.open(Path(p).parent / "eco.txt.gz", "rt", errors="replace") as fh:
        for ln in fh:
            if ln[0] == "R":
                v = ln.split()
                rows[int(v[2])].append([float(v[1])] + [float(x) for x in v[3:8]])
    return {t: np.array(v) for t, v in rows.items()}


def moments(rec, R):
    u, f = rec.u, rec.f
    out = []
    sframes = np.unique(f[rec.static_row])
    players = [t for t in rec.ally_of if t >= 0 and not rec.is_ai.get(t, False)]
    for fr in sframes:
        lo, hi = np.searchsorted(f, fr, "left"), np.searchsorted(f, fr, "right")
        x, z, d, team, bp = u[lo:hi, 4], u[lo:hi, 5], rec.d[lo:hi], rec.team[lo:hi], u[lo:hi, 9]
        st = rec.static_row[lo:hi] & (bp >= 1.0)
        ar = rec.army_row[lo:hi]
        w = rec.metal[d]
        ally = np.array([rec.ally_of.get(int(t_), -9) for t_ in team])
        for t in players:
            a = rec.ally_of[t]
            own, foe = st & (ally == a), st & (ally != a) & (ally >= 0)
            m = ar & (team == t)
            if not own.any() or not foe.any() or not m.any() or t not in R:
                continue
            ox, oz = (x[own] * w[own]).sum() / w[own].sum(), (z[own] * w[own]).sum() / w[own].sum()
            fx, fz = (x[foe] * w[foe]).sum() / w[foe].sum(), (z[foe] * w[foe]).sum() / w[foe].sum()
            ax, az = fx - ox, fz - oz
            L2 = max(ax * ax + az * az, 1.0)
            av = ((x[m] - ox) * ax + (z[m] - oz) * az) / L2
            M = float(w[m].sum())
            r = R[t]
            i = np.searchsorted(r[:, 0], fr, "right") - 1
            if i < 0 or fr - r[i, 0] > 60:
                continue
            mc, ms, mp, mi, me = r[i, 1:6]
            out.append(dict(minute=fr / 1800.0, M=M, half=float(w[m][av > 0.5].sum() / M),
                            axis=float((av * w[m]).sum() / M), won=rec.won.get(t, -1),
                            mc=mc, ms=ms, mp=mp, mi=mi, me=me))
    return out


def cell_sums(games, fn, rich, poor, keyf, field):
    """Per game and stratum: (rich sum, rich n, poor sum, poor n) as a games x strata x 4 array."""
    ids = {}
    rows = []
    for ms in games:
        c = defaultdict(lambda: [0.0, 0.0, 0.0, 0.0])
        for m in ms:
            v = fn(m)
            if rich[0] <= v < rich[1]:
                e = c[ids.setdefault(keyf(m), len(ids))]; e[0] += m[field]; e[1] += 1
            elif poor[0] <= v < poor[1]:
                e = c[ids.setdefault(keyf(m), len(ids))]; e[2] += m[field]; e[3] += 1
        rows.append(c)
    a = np.zeros((len(games), max(len(ids), 1), 4))
    for i, c in enumerate(rows):
        for k, e in c.items():
            a[i, k] = e
    return a


def strat_diff(a, gw=None):
    """Stratified mean (rich minus poor) from cell sums, games weighted by gw (bootstrap counts)."""
    s = a.sum(0) if gw is None else np.tensordot(gw, a, axes=(0, 0))
    ok = (s[:, 1] > 0) & (s[:, 3] > 0)
    if not ok.any():
        return float("nan"), 0.0
    s = s[ok]
    w = 2.0 / (1.0 / s[:, 1] + 1.0 / s[:, 3])
    return float((w * (s[:, 0] / s[:, 1] - s[:, 2] / s[:, 3])).sum() / w.sum()), float(w.sum())


def main(a):
    ps = eco_games(find_games(ROOTS))
    if "--games" in a:
        ps = ps[:int(a[a.index("--games") + 1])]
    games = []
    for p in ps:
        try:
            games.append(moments(Rec(p), r_lines(p)))
        except Exception as e:  # noqa: BLE001
            print("skip", p, e, file=sys.stderr)
    games = [g for g in games if g]
    n = sum(len(g) for g in games)
    print("player moments %d from %d games" % (n, len(games)))
    keys = (
        ("none", lambda m: 0),
        ("minute", lambda m: int(m["minute"] // 3)),
        ("minute + army", lambda m: (int(m["minute"] // 3), int(math.floor(math.log2(max(m["M"], 1) / 250.0))))),
        ("minute + army + won", lambda m: (int(m["minute"] // 3), int(math.floor(math.log2(max(m["M"], 1) / 250.0))),
                                           m["won"])),
    )
    rng = np.random.default_rng(0)
    boots = [np.bincount(rng.integers(0, len(games), len(games)), minlength=len(games)) for _ in range(200)]
    for name, fn, rich, poor in CONTRASTS:
        print("\n%s (rich minus poor)" % name)
        for kn, kf in keys:
            out = []
            for field in ("half", "axis"):
                cs = cell_sums(games, fn, rich, poor, kf, field)
                d, wgt = strat_diff(cs)
                bs = [strat_diff(cs, b.astype(float))[0] for b in boots]
                out.append("%s %+.4f ± %.4f" % (field, d, float(np.nanstd(bs))))
            print("  stratified by %-22s %s   (weight %.0f)" % (kn, "   ".join(out), wgt))


if __name__ == "__main__":
    main(sys.argv[1:])
