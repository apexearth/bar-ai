#!/usr/bin/env python3
"""E0 again, about risk and with time in the economy (the Fable session 11-30, his point: going up a tier he does not
risk the army, and the inputs are a snapshot). Every 30 s from minute 3, player seats, sidecar games (eco.txt.gz v2).

Features (ground truth for army and map, so the economy's gain is a conservative ceiling):
  A  army and map: minute, our / their armed mobile metal, our / their building metal, our army's and theirs' centre on
     the axis (0 our buildings, 1 theirs), our army's share in their half, their armed metal within 1,500 of our
     buildings, ours within 1,500 of theirs, map size
  B  A + the economy snapshot: 10-s means of income, pull, stored share, storage, expense, energy income / pull /
     stored; army spend over the last 10 s; the costliest build in progress over 60 s of income; a factory in progress
  C  B + time: income, pull, stored share, expense and army spend as trailing means over 30 / 60 / 180 / 300 s and their
     changes (now minus 60 s and 180 s ago); army spend share now against its 3-minute mean; seconds since the costliest
     build in progress started and its cost over 3 minutes of income; seconds since our last higher-tier factory
     finished (a factory costing 2.5x our cheapest kind or more)
Targets (risk, not place): an attack launched in the next 60 / 120 s (our army metal in their half or within 1,500 of
their buildings up by 20%+ of our army); share of our army metal in contact (an enemy armed unit within its range +150)
over the next 120 s; our army metal lost in the next 120 s over our army now; the army centre's move on the axis in
120 s. Gradient boosting, 5-fold by game; R2, or logloss for the attack targets; C - B per fold; all states and those
with a costly build in progress (60 s of income or more).

    python tools/armynet/eco_ceiling2.py [--games N] [--workers 2] [--refit]
"""
import gzip
import sys
from collections import defaultdict
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import find_games  # noqa: E402
from lab_exposure import Rec  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
CACHE = REPO / "runtime" / "armynet" / "e0c-states.npz"
OUT = REPO / "runtime" / "armynet" / "e0c-risk.txt"
NEAR = 1500.0
REG = ("contact_120", "lost_120", "forward_120")
BIN = ("attack_60", "attack_120")


def eco_lines(p):
    rows, nrows = defaultdict(list), defaultdict(list)
    with gzip.open(Path(p).parent / "eco.txt.gz", "rt", errors="replace") as fh:
        for ln in fh:
            if ln[0] == "R":
                v = ln.split()
                rows[int(v[2])].append([float(v[1])] + [float(x) for x in v[3:13]])
            elif ln[0] == "N":
                v = ln.split()
                nrows[int(v[4])].append((float(v[1]), float(v[3]), float(v[5]), float(v[6]), float(v[7])))
    return {t: np.array(v) for t, v in rows.items()}, {t: np.array(v) for t, v in nrows.items()}


def side_rows(p):
    try:
        r = Rec(p)
        R, N = eco_lines(p)
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return None
    u, f = r.u, r.f
    if not len(f):
        return None
    mapx, mapz = float(u[:, 4].max()), float(u[:, 5].max())
    ally = np.array([r.ally_of.get(int(t), -9) for t in r.team])
    sframes = np.unique(f[r.static_row])
    rng_d = r.rng
    fac_cost = r.metal[r.fac & (r.metal > 0)]
    ht_bar = 2.5 * (fac_cost.min() if len(fac_cost) else 1e9)
    out = []

    def at(fr):
        i = np.searchsorted(sframes, fr, "right") - 1
        return int(sframes[max(i, 0)])

    def snap(fr):
        lo, hi = np.searchsorted(f, fr, "left"), np.searchsorted(f, fr, "right")
        return lo, hi

    for t in [t for t in r.ally_of if t >= 0 and not r.is_ai.get(t, False)]:
        if t not in R:
            continue
        a = r.ally_of[t]
        Rt = R[t]
        Nt = N.get(t, np.zeros((0, 5)))
        deaths = r.deaths.get(t, np.zeros((0, 2)))
        # our army metal invested by frame (standing at cost x progress, plus what died), for spend rates
        inv_cache = {}

        def invested(fr):
            fr = at(fr)
            if fr in inv_cache:
                return inv_cache[fr]
            lo, hi = snap(fr)
            m = (r.team[lo:hi] == t) & np.isin(r.cls[r.d[lo:hi]], (3, 4)) & (r.arm[r.d[lo:hi]] > 0)
            v = float((r.metal[r.d[lo:hi]][m] * np.minimum(u[lo:hi, 9][m], 1.0)).sum())
            if len(deaths):
                v += float(deaths[deaths[:, 0] <= fr, 1].sum())
            inv_cache[fr] = v
            return v

        def view(fr):
            lo, hi = snap(fr)
            uu, dd, tm, al = u[lo:hi], r.d[lo:hi], r.team[lo:hi], ally[lo:hi]
            st = r.static_row[lo:hi] & (uu[:, 9] >= 1.0)
            arm = r.army_row[lo:hi]
            own_b, foe_b = st & (al == a), st & (al != a) & (al >= 0)
            own_a, foe_a = arm & (tm == t), arm & (al != a) & (al >= 0)
            if not own_b.any() or not foe_b.any():
                return None
            w = r.metal[dd]
            ox, oz = (uu[own_b, 4] * w[own_b]).sum() / w[own_b].sum(), (uu[own_b, 5] * w[own_b]).sum() / w[own_b].sum()
            fx, fz = (uu[foe_b, 4] * w[foe_b]).sum() / w[foe_b].sum(), (uu[foe_b, 5] * w[foe_b]).sum() / w[foe_b].sum()
            ax_, az_ = fx - ox, fz - oz
            L2 = max(ax_ * ax_ + az_ * az_, 1.0)
            axis = ((uu[:, 4] - ox) * ax_ + (uu[:, 5] - oz) * az_) / L2
            return dict(uu=uu, dd=dd, w=w, own_b=own_b, foe_b=foe_b, own_a=own_a, foe_a=foe_a, axis=axis)

        def near_metal(v, sel, tgt):
            if not sel.any() or not tgt.any():
                return 0.0, np.zeros(sel.sum(), bool)
            px, pz = v["uu"][sel, 4], v["uu"][sel, 5]
            tx, tz = v["uu"][tgt, 4], v["uu"][tgt, 5]
            nb = np.zeros(len(px), bool)
            for j in range(0, len(tx), 256):
                nb |= ((px[:, None] - tx[None, j:j + 256]) ** 2 + (pz[:, None] - tz[None, j:j + 256]) ** 2
                       <= NEAR ** 2).any(1)
            return float(v["w"][sel][nb].sum()), nb

        def pressure(v):
            """our army metal in their half or within 1,500 of their buildings"""
            own = v["own_a"]
            if not own.any():
                return 0.0
            _, nb = near_metal(v, own, v["foe_b"])
            half = v["axis"][own] > 0.5
            return float(v["w"][own][half | nb].sum())

        def contact_share(v):
            own, foe = v["own_a"], v["foe_a"]
            if not own.any():
                return np.nan
            if not foe.any():
                return 0.0
            px, pz = v["uu"][own, 4], v["uu"][own, 5]
            rr = rng_d[v["dd"][own]] + 150.0
            tx, tz = v["uu"][foe, 4], v["uu"][foe, 5]
            c = np.zeros(len(px), bool)
            for j in range(0, len(tx), 256):
                c |= ((px[:, None] - tx[None, j:j + 256]) ** 2 + (pz[:, None] - tz[None, j:j + 256]) ** 2
                      <= (rr[:, None]) ** 2).any(1)
            return float(v["w"][own][c].sum() / v["w"][own].sum())

        def rmean(fr, span, col):
            w_ = Rt[(Rt[:, 0] > fr - span * 30) & (Rt[:, 0] <= fr)]
            return float(w_[:, col].mean()) if len(w_) else np.nan

        last_r = float(Rt[-1, 0]) if len(Rt) else 0.0
        for fr in sframes[(sframes >= 5400) & (sframes <= min(r.end, last_r) - 3600)]:
            fr = int(fr)
            v = view(fr)
            if v is None or not v["own_a"].any():
                continue
            M = float(v["w"][v["own_a"]].sum())
            Mf = float(v["w"][v["foe_a"]].sum())
            foe_near, _ = near_metal(v, v["foe_a"], v["own_b"])
            own_near, _ = near_metal(v, v["own_a"], v["foe_b"])
            ax_own = float((v["axis"][v["own_a"]] * v["w"][v["own_a"]]).sum() / M)
            ax_foe = float((v["axis"][v["foe_a"]] * v["w"][v["foe_a"]]).sum() / Mf) if Mf > 0 else np.nan
            A = [fr / 1800.0, np.log1p(M), np.log1p(Mf), np.log1p(v["w"][v["own_b"]].sum()),
                 np.log1p(v["w"][v["foe_b"]].sum()), ax_own, ax_foe,
                 float(v["w"][v["own_a"]][v["axis"][v["own_a"]] > 0.5].sum() / M), np.log1p(foe_near),
                 np.log1p(own_near), mapx / 1000.0, mapz / 1000.0]
            # R columns after the frame: 1 stored, 2 storage, 3 pull, 4 income, 5 expense, 6 e stored, 7 e storage,
            # 8 e pull, 9 e income
            inc = max(rmean(fr, 10, 4), 1.0)
            spend10 = (invested(fr) - invested(fr - 300)) / 10.0
            nw = Nt[Nt[:, 0] == fr // 30 * 30] if len(Nt) else Nt
            cost_ip = np.array([r.metal[int(x)] for x in nw[:, 1] if 0 <= int(x) < len(r.metal)]) if len(nw) else np.zeros(0)
            fac_ip = float(any(r.fac[int(x)] for x in nw[:, 1] if 0 <= int(x) < len(r.fac))) if len(nw) else 0.0
            big = float(cost_ip.max()) if len(cost_ip) else 0.0
            B = [np.log1p(inc), rmean(fr, 10, 3) / inc, rmean(fr, 10, 1) / max(rmean(fr, 10, 2), 1.0),
                 np.log1p(rmean(fr, 10, 2)), rmean(fr, 10, 5) / inc, np.log1p(rmean(fr, 10, 9)),
                 rmean(fr, 10, 8) / max(rmean(fr, 10, 9), 1.0), rmean(fr, 10, 6) / max(rmean(fr, 10, 9), 1.0),
                 spend10 / inc, big / (60.0 * inc), fac_ip]
            C = []
            for col in (4, 3, 5):
                for span in (30, 60, 180, 300):
                    C.append(rmean(fr, span, col) / inc)
                C.append((rmean(fr, 10, col) - rmean(fr - 1800, 10, col)) / inc)
                C.append((rmean(fr, 10, col) - rmean(fr - 5400, 10, col)) / inc)
            for span in (30, 60, 180, 300):
                C.append(rmean(fr, span, 1) / max(rmean(fr, span, 2), 1.0))
            for span in (30, 60, 180, 300):
                C.append((invested(fr) - invested(fr - span * 30)) / span / inc)
            C.append((invested(fr) - invested(fr - 1800)) / 60.0 / inc - (invested(fr - 1800) - invested(fr - 3600)) / 60.0 / inc)
            share_now = spend10 / max(rmean(fr, 10, 5), 1.0)
            share_3m = (invested(fr) - invested(fr - 5400)) / 180.0 / max(rmean(fr, 180, 5), 1.0)
            C += [share_now - share_3m]
            # the costliest build in progress: since when, and its cost over 3 minutes of income
            since = 0.0
            if big > 0 and len(Nt):
                bi = int(np.argmax(cost_ip))
                key = tuple(nw[bi, 1:4])
                seen = Nt[(Nt[:, 1] == key[0]) & (Nt[:, 2] == key[1]) & (Nt[:, 3] == key[2]) & (Nt[:, 0] <= fr)]
                since = (fr - float(seen[:, 0].min())) / 30.0 if len(seen) else 0.0
            C += [since, big / (180.0 * inc)]
            # seconds since our last higher-tier factory finished
            lo, hi = snap(fr)
            ht = (r.team[lo:hi] == t) & r.fac[r.d[lo:hi]] & (r.metal[r.d[lo:hi]] >= ht_bar) & (u[lo:hi, 9] >= 1.0)
            ht_since = 1e4
            if ht.any():
                for uid_ in r.uid[lo:hi][ht]:
                    rows_ = np.flatnonzero((r.uid == uid_) & (u[:, 9] >= 1.0))
                    if len(rows_):
                        ht_since = min(ht_since, (fr - float(f[rows_[0]])) / 30.0)
            C.append(min(ht_since, 1e4))
            # targets
            p0 = pressure(v)
            ys = []
            for h in (60, 120):
                v2 = view(at(fr + h * 30))
                ys.append(float(v2 is not None and pressure(v2) - p0 >= 0.2 * M))
            cs = []
            for k in range(1, 13):
                v2 = view(at(fr + k * 300))
                if v2 is not None:
                    cs.append(contact_share(v2))
            contact = float(np.nanmean(cs)) if cs else np.nan
            lost = float(deaths[(deaths[:, 0] > fr) & (deaths[:, 0] <= fr + 3600), 1].sum()) / M if len(deaths) else 0.0
            v2 = view(at(fr + 3600))
            fwd = np.nan
            if v2 is not None and v2["own_a"].any():
                fwd = float((v2["axis"][v2["own_a"]] * v2["w"][v2["own_a"]]).sum() / v2["w"][v2["own_a"]].sum()) - ax_own
            out.append((A, B, C, ys + [contact, min(lost, 3.0), fwd], float(big >= 60.0 * inc)))
    if not out:
        return None
    return (np.array([o[0] for o in out], np.float32), np.array([o[1] for o in out], np.float32),
            np.array([o[2] for o in out], np.float32), np.array([o[3] for o in out], np.float32),
            np.array([o[4] for o in out], np.float32))


def collect(ps, workers):
    import yield_guard
    yield_guard.start()
    A, B, C, Y, K, gid = [], [], [], [], [], []
    with Pool(workers) as pool:
        yield_guard.track(pool)
        for i, res in enumerate(pool.imap(side_rows, ps, chunksize=1)):
            if res is not None:
                for lst, x in zip((A, B, C, Y, K), res):
                    lst.append(x)
                gid.append(np.full(len(res[0]), i))
            if (i + 1) % 100 == 0:
                print("games %d of %d, states %d" % (i + 1, len(ps), sum(len(x) for x in A)), flush=True)
    np.savez_compressed(CACHE, A=np.concatenate(A), B=np.concatenate(B), C=np.concatenate(C), Y=np.concatenate(Y),
                        K=np.concatenate(K), gid=np.concatenate(gid))


def fit():
    from sklearn.ensemble import HistGradientBoostingClassifier, HistGradientBoostingRegressor
    from sklearn.metrics import log_loss, r2_score
    from sklearn.model_selection import GroupKFold
    z = np.load(CACHE)
    A, B, C, Y, K, gid = z["A"], z["B"], z["C"], z["Y"], z["K"], z["gid"]
    sets = {"A": A, "B": np.hstack([A, B]), "C": np.hstack([A, B, C])}
    out = ["E0 risk ceiling: %d states, %d games (player seats, every 30 s from minute 3); a costly build in progress in "
           "%.1f%%" % (len(A), len(np.unique(gid)), 100 * K.mean()),
           "A army+map (truth); B + economy snapshot; C + economy over time. 5-fold by game. R2 (logloss for attacks: "
           "lower is better, C-B negative is a gain)."]
    for scope, mask in (("all states", np.ones(len(A), bool)), ("costly build in progress", K > 0)):
        idx = np.flatnonzero(mask)
        if len(np.unique(gid[idx])) < 5:
            out.append("\n%s: fewer than 5 games, not fitted" % scope)
            continue
        folds = list(GroupKFold(5).split(idx, groups=gid[idx]))
        out.append("\n%s (n %d)" % (scope, len(idx)))
        out.append("%-14s %8s %8s %8s %18s" % ("target", "A", "B", "C", "C-B (fold sd)"))
        for j, name in enumerate(BIN + REG):
            y = Y[idx, j]
            ok = ~np.isnan(y)
            sc = {}
            for k_, X in sets.items():
                Xs = X[idx]
                per = []
                for tr, te in folds:
                    tr, te = tr[ok[tr]], te[ok[te]]
                    if name in BIN:
                        if len(np.unique(y[tr])) < 2:
                            continue
                        m = HistGradientBoostingClassifier(max_iter=300, learning_rate=0.05, random_state=0)
                        m.fit(Xs[tr], y[tr].astype(int))
                        per.append(log_loss(y[te].astype(int), np.clip(m.predict_proba(Xs[te])[:, 1], 1e-6, 1 - 1e-6),
                                            labels=[0, 1]))
                    else:
                        m = HistGradientBoostingRegressor(max_iter=300, learning_rate=0.05, random_state=0)
                        m.fit(Xs[tr], y[tr])
                        per.append(r2_score(y[te], m.predict(Xs[te])))
                sc[k_] = np.array(per)
            d = sc["C"] - sc["B"]
            base = (" (rate %.3f)" % np.nanmean(y)) if name in BIN else ""
            out.append("%-14s %8.4f %8.4f %8.4f %+9.4f (%.4f)%s" % (name, sc["A"].mean(), sc["B"].mean(), sc["C"].mean(),
                                                                  d.mean(), d.std(), base))
            print(out[-1], flush=True)
    OUT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


def main(a):
    if "--refit" not in a or not CACHE.exists():
        ps = eco_games(find_games(ROOTS))
        if "--games" in a:
            ps = ps[:int(a[a.index("--games") + 1])]
        print("sidecar games %d" % len(ps), flush=True)
        collect(ps, int(a[a.index("--workers") + 1]) if "--workers" in a else 2)
    fit()


if __name__ == "__main__":
    main(sys.argv[1:])
