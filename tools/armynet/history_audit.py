#!/usr/bin/env python3
"""Feature audit of the history inputs (Fable 11-30, todo/armynet-objectives.md 'Feature audit before training'): is
each input alive, in range, and not a copy of another. On the history cache, the sides training learns from, every
30 s: per input and per game-minute band (0-5, 5-15, 15+) the mean, sd, 1st / 50th / 99th percentile, share exactly
zero and share at the clip. With --base, the model's existing scalars too (from Game.example on a smaller set).
Flags: constant; over 95% zero (episode slots are zero until an episode exists: their natural empty state, flagged
only past minute 15); over 5% at the clip; sd under 0.02 or over 3; pairs correlated above 0.98 (all minutes).

    python tools/armynet/history_audit.py [--games 300] [--base 60]   -> runtime/armynet/history-audit.txt
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import history  # noqa: E402
from data import find_games  # noqa: E402
from train import ROOTS  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "runtime" / "armynet" / "history-audit.txt"
BANDS = ((0, 5), (5, 15), (15, 999))


def states(ps):
    X, M = [], []
    for p in ps:
        c = history.cache_path(p)
        if not c.exists():
            continue
        z = np.load(c)
        for key in [k for k in z.files if k.startswith("rows_")]:
            t = key[5:]
            rows, tails = z["rows_" + t], z["tail_" + t]
            for s in range(30, len(rows) + 1, 30):
                X.append(history.inputs_at(rows, tails, s * 30))
                M.append(s / 60.0)
    return np.array(X, np.float32), np.array(M, np.float32)


def base_scalars(ps, n):
    from data import BASE_SCALARS, Game
    X, M = [], []
    for p in ps[:n]:
        try:
            g = Game(p)
        except Exception:  # noqa: BLE001
            continue
        fr = sorted({f for _t, f in g.examples})[::300]
        for t, f in [(t, f) for t, f in g.examples if f in set(fr)][:40]:
            X.append(g.example(t, f)["scal"][:BASE_SCALARS])
            M.append(f / 1800.0)
    names = ["base.minute", "base.army", "base.foe_seen", "base.mapx", "base.mapz", "base.n_units", "base.income",
             "base.foe_income", "base.skill_known", "base.skill"]
    return np.array(X, np.float32), np.array(M, np.float32), names


def table(X, M, names, out, episode_like):
    flags = []
    out.append("%-34s %-6s %8s %8s %8s %8s %8s %6s %6s" % ("input", "band", "mean", "sd", "p1", "p50", "p99", "zero",
                                                          "clip"))
    for j, nm in enumerate(names):
        allv = X[:, j]
        if np.ptp(allv) < 1e-9:
            flags.append("%s: constant (%.4g)" % (nm, allv[0]))
        for lo, hi in BANDS:
            sel = (M >= lo) & (M < hi)
            if sel.sum() < 20:
                continue
            v = X[sel, j]
            zero, clip = float((v == 0).mean()), float((np.abs(v) >= history.CLIP - 1e-6).mean())
            sd = float(v.std())
            out.append("%-34s %-6s %8.3f %8.3f %8.3f %8.3f %8.3f %5.0f%% %5.1f%%" % (
                nm, "%d-%s" % (lo, hi if hi < 999 else "+"), v.mean(), sd, np.percentile(v, 1), np.percentile(v, 50),
                np.percentile(v, 99), 100 * zero, 100 * clip))
            band = "%d-%s" % (lo, hi if hi < 999 else "+")
            if zero > 0.95 and (not episode_like(nm) or lo >= 15):
                flags.append("%s [%s]: %.0f%% zero" % (nm, band, 100 * zero))
            if clip > 0.05:
                flags.append("%s [%s]: %.1f%% at the clip" % (nm, band, 100 * clip))
            if zero < 0.95 and (sd < 0.02 or sd > 3):
                flags.append("%s [%s]: sd %.3g" % (nm, band, sd))
    return flags


def main(a):
    n = int(a[a.index("--games") + 1]) if "--games" in a else 300
    ps = [p for p in find_games(ROOTS) if history.cache_path(p).exists()]
    rng = np.random.default_rng(0)
    ps = [ps[i] for i in rng.permutation(len(ps))[:n]]
    X, M = states(ps)
    names = history.input_names()
    out = ["history audit: %d states from %d cached games (sides training learns from, every 30 s); clip %.0f" % (
        len(X), len(ps), history.CLIP)]
    flags = table(X, M, names, out, lambda nm: nm.startswith(("attack", "retreat")))
    # pairs correlated above 0.98 (inputs with some spread only)
    live = [j for j in range(X.shape[1]) if X[:, j].std() > 1e-6]
    C = np.corrcoef(X[:, live].T)
    pairs = [(names[live[i]], names[live[k]], C[i, k]) for i in range(len(live)) for k in range(i + 1, len(live))
             if abs(C[i, k]) > 0.98]
    if "--base" in a:
        Xb, Mb, nb = base_scalars(ps, int(a[a.index("--base") + 1]))
        out.append("\nthe model's existing scalars (%d states from Game.example)" % len(Xb))
        flags += table(Xb, Mb, nb, out, lambda nm: False)
    head = ["FLAGS (%d)" % len(flags)] + ["  " + f for f in flags] + \
           ["PAIRS correlated above 0.98 (%d)" % len(pairs)] + ["  %s ~ %s %.3f" % p for p in pairs[:200]] + [""]
    OUT.write_text("\n".join(out[:1] + head + out[1:]) + "\n")
    print("\n".join(out[:1] + head[:60]))


if __name__ == "__main__":
    main(sys.argv[1:])
