#!/usr/bin/env python3
"""E0, the ceiling check (the Fable session 11-29): how much of what players do next does the economy explain, beyond
the army and the map? Whatever a fitted model gains from the economy inputs is the most any training trick can draw.

States: every 30 s from minute 3 of every sidecar game (eco.txt.gz v2), player seats, as the net sees them
(Game.example). Pooled features, three sets:
  A  army and map: base scalars without the incomes, the base map layers' totals, army / enemy / buildings on the axis
  B  A + the two income scalars G2 already reads
  C  B + the economy inputs eco1 reads (13 scalars, the two build layers' totals)
Targets over the next 60 s (the next start: 120 s): where (mean axis of the side's order targets), act rate (orders
per unit), fight share (fight + attack), retreat share (target homeward of the army's centre by 0.1 axis), army
spend share (metal into armed mobile units / metal spent), what is started next (lab, energy, defence, metal, other).
Gradient boosting, 5-fold by game; R^2 (logloss and accuracy for the next start) per set, and C minus B per fold.
Also the economy inputs as the net sees them: range, zeros, share at the clip bound.

    BARAI_ECO=1 BARAI_ABSENT=1 python tools/armynet/eco_ceiling.py [--games N] [--workers 4] [--refit]
"""
import math
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import BASE_CHANNELS, BASE_SCALARS, CHANNELS, ECO, G, Game, base_axis, find_games  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
CACHE = REPO / "runtime" / "armynet" / "e0-states.npz"
OUT = REPO / "runtime" / "armynet" / "e0-ceiling.txt"
H = 1800  # 60 s
NEXT_H = 3600
REG = ("where", "act_rate", "fight_share", "retreat_share", "army_spend_share")
NEXT = ("lab", "energy", "defence", "metal", "other")


def game_states(p):
    try:
        g = Game(p, rng=np.random.default_rng(0))
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return None
    rows = []
    d = g.decisions
    sx, sz = g.mapx / G, g.mapz / G
    cz, cx = np.mgrid[0:G, 0:G]
    for team in g.eco_r:
        if team not in g.ally_of or g.is_ai.get(team, False):
            continue
        r = g.eco_r[team]
        last = int(r[:, 0].max()) if len(r) else 0
        mine_d = d[d[:, 2] == team] if len(d) else d
        n = g.eco_n.get(team)
        army = g.eco_army.get(team)
        for f in range(5400, last - NEXT_H, 900):
            if g.eco_b_at(team, f) is None:
                continue
            e = g.example(team, f)
            if not len(e["tok"]):
                continue
            grid, scal = e["grid"], e["scal"]
            ax = base_axis(grid, sx, sz, g.mapx, g.mapz)
            cell_axis = np.asarray(ax(((cx + .5) * sx).ravel(), ((cz + .5) * sz).ravel()), np.float64).reshape(G, G)

            def centre(c):
                w = np.expm1(np.clip(grid[c], 0, 20)).astype(np.float64)
                s = w.sum()
                return (float((w * cell_axis).sum() / s), float((w * (cell_axis > 0.5)).sum() / s)) if s > 0 else (np.nan, np.nan)
            own_c, own_h = centre(2)
            foe_c, _ = centre(7)
            mem_c, _ = centre(10)
            bld_c, _ = centre(3)
            feat_a = np.concatenate([scal[[0, 1, 2, 3, 4, 5, 8, 9]], grid[:BASE_CHANNELS].sum((1, 2)) / 100.0,
                                     [own_c, own_h, foe_c, mem_c, bld_c, len(e["tok"]) / 100.0]])
            feat_b = scal[[6, 7]]
            feat_c = np.concatenate([scal[BASE_SCALARS:], grid[BASE_CHANNELS:CHANNELS].sum((1, 2))])
            # targets
            w = mine_d[(mine_d[:, 1] > f) & (mine_d[:, 1] <= f + H)] if len(mine_d) else mine_d
            if len(w):
                ta = np.asarray(ax(w[:, 5], w[:, 6]), np.float64)
                where = float(np.mean(ta))
                fight = float(np.mean(np.isin(w[:, 4].astype(int), (2, 3))))
                retreat = float(np.mean(ta < own_c - 0.1)) if not math.isnan(own_c) else np.nan
            else:
                where = fight = retreat = np.nan
            act_rate = len(w) / max(len(e["tok"]), 1)
            spend = np.nan
            rr = r[(r[:, 0] > f) & (r[:, 0] <= f + H)]

            def inv(t):
                i = np.searchsorted(army[0], t, "right") - 1
                return float(army[1][i]) if i >= 0 else 0.0
            if army is not None and len(army[0]) and len(rr):
                tot = float(rr[:, 5].mean()) * 60.0
                if tot > 1.0:
                    spend = min(max((inv(f + H) - inv(f)) / tot, 0.0), 2.0)
            spend_h = []
            for hh in (5400, 9000):  # the spend check (the Fable session 11-29): 180 and 300 s
                v = np.nan
                rh = r[(r[:, 0] > f) & (r[:, 0] <= f + hh)]
                if army is not None and len(army[0]) and len(rh) and f + hh <= last:
                    tot_h = float(rh[:, 5].mean()) * hh / 30.0
                    if tot_h > 1.0:
                        v = min(max((inv(f + hh) - inv(f)) / tot_h, 0.0), 2.0)
                spend_h.append(v)
            nxt = -1
            if n is not None and len(n):
                now = n[n[:, 0] == f // 30 * 30]
                have = {(int(a), int(b), int(c)) for a, b, c in now[:, 1:4]}
                fut = n[(n[:, 0] > f) & (n[:, 0] <= f + NEXT_H) & (n[:, 4] < 0.1)]
                for row in fut[np.argsort(fut[:, 0], kind="stable")]:
                    k = (int(row[1]), int(row[2]), int(row[3]))
                    if k in have:
                        continue
                    dd = int(row[1])
                    if not 0 <= dd < len(g.d_metal):
                        continue
                    nxt = (0 if g.eco_fac[dd] else 1 if g.eco_en[dd] else 2 if (g.d_g[dd] > 0 or g.d_a[dd] > 0)
                           else 3 if g.d_income[dd] > 0 else 4)
                    break
            rows.append((feat_a, feat_b, feat_c, [where, act_rate, fight, retreat, spend] + spend_h, nxt))
    if not rows:
        return None
    return (np.array([x[0] for x in rows], np.float32), np.array([x[1] for x in rows], np.float32),
            np.array([x[2] for x in rows], np.float32), np.array([x[3] for x in rows], np.float64),
            np.array([x[4] for x in rows], np.int64))


def collect(ps, workers):
    A, B, C, Y, N, gid = [], [], [], [], [], []
    import yield_guard
    yield_guard.start()
    with Pool(workers) as pool:
        yield_guard.track(pool)
        for i, res in enumerate(pool.imap(game_states, ps, chunksize=1)):
            if res is not None:
                a, b, c, y, nx = res
                A.append(a); B.append(b); C.append(c); Y.append(y); N.append(nx); gid.append(np.full(len(a), i))
            if (i + 1) % 25 == 0:
                print("games %d of %d, states %d" % (i + 1, len(ps), sum(len(x) for x in A)), flush=True)
    np.savez_compressed(CACHE, A=np.concatenate(A), B=np.concatenate(B), C=np.concatenate(C), Y=np.concatenate(Y),
                        N=np.concatenate(N), gid=np.concatenate(gid))


def eco_check(C, out):
    names = ("known", "income", "pull/income", "stored share", "storage", "energy income", "energy pull",
             "energy stored", "army spend", "lab left", "gantry left", "energy left", "other left")
    out.append("\nThe economy inputs as the net sees them (%d states)" % len(C))
    out.append("  %-15s %8s %8s %8s %8s %8s %7s %7s" % ("input", "min", "p1", "median", "p99", "max", "zero", "at 1"))
    for j in range(C.shape[1]):
        v = C[:, j]
        nm = names[j] if j < len(names) else ("build layer %d (total)" % (j - len(names)))
        out.append("  %-15s %8.3f %8.3f %8.3f %8.3f %8.3f %6.1f%% %6.1f%%" % (
            nm, v.min(), np.percentile(v, 1), np.median(v), np.percentile(v, 99), v.max(), 100 * np.mean(v == 0),
            100 * np.mean(v >= 0.999)))


def fit(a):
    from sklearn.ensemble import HistGradientBoostingClassifier, HistGradientBoostingRegressor
    from sklearn.metrics import accuracy_score, log_loss, r2_score
    from sklearn.model_selection import GroupKFold
    z = np.load(CACHE)
    A, B, C, Y, N, gid = z["A"], z["B"], z["C"], z["Y"], z["N"], z["gid"]
    sets = {"A": A, "B": np.hstack([A, B]), "C": np.hstack([A, B, C])}
    out = ["E0 ceiling: %d states from %d games (player seats, every 30 s from minute 3)" % (len(A), len(np.unique(gid)))]
    out.append("A = army and map; B = A + the two incomes G2 reads; C = B + eco1's economy inputs. 5-fold by game.")
    folds = list(GroupKFold(5).split(A, groups=gid))
    out.append("\n%-18s %7s %8s %8s %8s %16s" % ("target", "states", "A", "B", "C", "C-B (fold sd)"))
    for j, name in enumerate(REG):
        y = Y[:, j]
        ok = ~np.isnan(y)
        sc = {}
        for k, X in sets.items():
            per = []
            for tr, te in folds:
                tr, te = tr[ok[tr]], te[ok[te]]
                m = HistGradientBoostingRegressor(max_iter=300, learning_rate=0.05, early_stopping=True,
                                                  random_state=0).fit(X[tr], y[tr])
                per.append(r2_score(y[te], m.predict(X[te])))
            sc[k] = np.array(per)
        d = sc["C"] - sc["B"]
        out.append("%-18s %7d %8.4f %8.4f %8.4f %+9.4f (%.4f)" % (name, ok.sum(), sc["A"].mean(), sc["B"].mean(),
                                                                sc["C"].mean(), d.mean(), d.std()))
        print(out[-1], flush=True)
    ok = N >= 0
    counts = np.bincount(N[ok], minlength=len(NEXT))
    out.append("\nnext start (120 s), %d states: %s" % (ok.sum(), ", ".join("%s %.1f%%" % (n, 100 * c / ok.sum())
                                                                         for n, c in zip(NEXT, counts))))
    sc = {}
    for k, X in sets.items():
        ll, acc = [], []
        for tr, te in folds:
            tr, te = tr[ok[tr]], te[ok[te]]
            m = HistGradientBoostingClassifier(max_iter=300, learning_rate=0.05, early_stopping=True,
                                               random_state=0).fit(X[tr], N[tr])
            pr = m.predict_proba(X[te])
            full = np.zeros((len(te), len(NEXT)))
            full[:, m.classes_] = pr
            ll.append(log_loss(N[te], np.clip(full, 1e-6, 1), labels=list(range(len(NEXT)))))
            acc.append(accuracy_score(N[te], full.argmax(1)))
        sc[k] = (np.array(ll), np.array(acc))
    prior = -np.sum((counts / counts.sum()) * np.log(np.maximum(counts / counts.sum(), 1e-9)))
    out.append("  logloss  prior %.4f  A %.4f  B %.4f  C %.4f  C-B %+.4f (%.4f)" % (
        prior, sc["A"][0].mean(), sc["B"][0].mean(), sc["C"][0].mean(), (sc["C"][0] - sc["B"][0]).mean(),
        (sc["C"][0] - sc["B"][0]).std()))
    out.append("  accuracy A %.4f  B %.4f  C %.4f  C-B %+.4f" % (
        sc["A"][1].mean(), sc["B"][1].mean(), sc["C"][1].mean(), (sc["C"][1] - sc["B"][1]).mean()))
    eco_check(C, out)
    OUT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


def spend_fit():
    """The spend check: army spend share over 60/180/300 s, B vs C vs C without the army-spend scalar (the input that
    carries the last 10 s forward)."""
    from sklearn.ensemble import HistGradientBoostingRegressor
    from sklearn.metrics import r2_score
    from sklearn.model_selection import GroupKFold
    z = np.load(CACHE)
    A, B, C, Y, gid = z["A"], z["B"], z["C"], z["Y"], z["gid"]
    keep = [j for j in range(C.shape[1]) if j != 8]
    sets = {"B": np.hstack([A, B]), "C": np.hstack([A, B, C]), "C-spend": np.hstack([A, B, C[:, keep]])}
    folds = list(GroupKFold(5).split(A, groups=gid))
    out = ["spend check: %d states, %d games; C-spend = C without the army-spend scalar (last 10 s)" % (
        len(A), len(np.unique(gid))),
        "%-10s %7s %8s %8s %9s %16s %16s" % ("horizon", "states", "B", "C", "C-spend", "C-B (sd)", "C-spend - B (sd)")]
    for j, name in ((4, "60 s"), (5, "180 s"), (6, "300 s")):
        y = Y[:, j]
        ok = ~np.isnan(y)
        sc = {}
        for k, X in sets.items():
            per = []
            for tr, te in folds:
                tr, te = tr[ok[tr]], te[ok[te]]
                m = HistGradientBoostingRegressor(max_iter=300, learning_rate=0.05, early_stopping=True,
                                                  random_state=0).fit(X[tr], y[tr])
                per.append(r2_score(y[te], m.predict(X[te])))
            sc[k] = np.array(per)
        d1, d2 = sc["C"] - sc["B"], sc["C-spend"] - sc["B"]
        out.append("%-10s %7d %8.4f %8.4f %9.4f %+9.4f (%.4f) %+9.4f (%.4f)" % (
            name, ok.sum(), sc["B"].mean(), sc["C"].mean(), sc["C-spend"].mean(), d1.mean(), d1.std(), d2.mean(), d2.std()))
        print(out[-1], flush=True)
    (REPO / "runtime" / "armynet" / "e0b-spend.txt").write_text("\n".join(out) + "\n")


def main(a):
    global CACHE
    if sys.platform == "win32":  # below normal, and its workers inherit it
        import ctypes
        ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)
    if not ECO:
        raise SystemExit("run with BARAI_ECO=1")
    if "--spend-check" in a:
        CACHE = REPO / "runtime" / "armynet" / "e0b-states.npz"
        if "--refit" not in a or not CACHE.exists():
            ps = eco_games(find_games(ROOTS))
            print("sidecar games %d" % len(ps), flush=True)
            collect(ps, int(a[a.index("--workers") + 1]) if "--workers" in a else 3)
        return spend_fit()
    if "--refit" not in a or not CACHE.exists():
        ps = eco_games(find_games(ROOTS))
        if "--games" in a:
            ps = ps[:int(a[a.index("--games") + 1])]
        print("sidecar games %d" % len(ps), flush=True)
        collect(ps, int(a[a.index("--workers") + 1]) if "--workers" in a else 4)
    fit(a)


if __name__ == "__main__":
    main(sys.argv[1:])
