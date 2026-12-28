#!/usr/bin/env python3
"""How good is a side's position, and did a stretch of play make it better? For practice in our own games (12-25).

A position's worth is the chance to win from there, learned from players' 1v1s by a small model from both sides' standing (all of it, seen or not: it marks
games after they are over, nothing in play reads it). A stretch scores the worth at its end minus at its start: good for the spot it was in, so holding on after a
loss counts and coasting while ahead does not.

    python tools/stretch_value.py read <out.pkl> [seconds] [--ours <list of views>]    positions every 30 s, from 1v1s in the run's list (or our games)
    python tools/stretch_value.py fit <positions.pkl> <model.pkl>                      learn it; how well it tells the winner in games kept apart, by time
    python tools/stretch_value.py show <model.pkl> <our positions.pkl>                 our games: the worth over time, best and worst stretches
"""
import hashlib
import os
import pickle
import sys
import time
from pathlib import Path

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

STEP, SPAN = 900, 4         # a position every 30 s; a stretch is SPAN of them
NAMES = ("minute", "metal a minute", "energy a minute", "army", "turrets", "economy", "labs", "build power", "extractors", "commander's health", "his commander's health", "metal lost, last 2 min", "metal spent a minute")
LIST = "G:/bar-ai-archive/models/isidis35/games.txt"


def one(a):
    v, ours = a
    try:
        g = ex.Game(v)
        T = g.players()
        if len(T) != 2:
            return []
        I = ex.STAT_NAMES.index
        R, metal = g.raw, g.raw[:, I("metal")]
        com, mex, bp = R[:, I("commander")] > 0, R[:, I("metal_extract")] > 0, R[:, I("buildpower")]
        k = np.array([g.sort_of(d) for d in range(len(R))])
        gun = R[:, I("ground_dps")] > 0
        if ours:
            from approach import barb
            foe = barb(v)
            me = [t for t in T if t not in foe]
        else:
            if any(g.teams[t].get("ai") for t in T) or {g.teams[t].get("won") for t in T} != {True, False}:
                return []
            me = list(T)
        end = int(g.ufr.max())
        stop = min([end] + [g.gave_up[t] for t in T if t in g.gave_up] + [int(r[0]) for r in g.dead if com[int(r[2])] and int(r[3]) in T])
        fell = [int(r[3]) for r in g.dead if com[int(r[2])] and int(r[3]) in T]
        F = np.arange(STEP * 2, stop, STEP)
        side = {}
        for t in T:
            rows = []
            D = g.dead[g.dead[:, 3] == t]
            E = g.econ[g.econ[:, 1] == t]
            for f in F:
                s = g.snapshot(int(f))
                s = s[(s[:, 3] == t)]
                d = s[:, 2].astype(int)
                w = metal[d] * np.clip(s[:, 9], 0, 1)
                q = s[:, 9] >= 1
                e = E[(E[:, 0] >= f - 900) & (E[:, 0] < f)]
                mm, em = (e[:, 5].mean(), e[:, 10].mean()) if len(e) else (0, 0)      # income (12-25 review: it was expense)
                c = s[com[d], 8]
                x = D[(D[:, 0] > f - 3600) & (D[:, 0] <= f), 2].astype(int)
                rows.append([mm, em, w[(k[d] == 5) & gun[d]].sum(), w[(k[d] == 6)].sum(), w[np.isin(k[d], (1, 2))].sum(), w[k[d] == 0].sum(), bp[d[q]].sum(), (mex[d] & q).sum(), c.max() if len(c) else 0, metal[x].sum(), e[:, 6].mean() if len(e) else 0])
            side[t] = np.array(rows, float).reshape(-1, 11)
        out = []
        for t in me:
            u = [x for x in T if x != t][0]
            a_, b_ = side[t], side[u]
            lg = lambda j, n: np.log((a_[:, j] + n) / (b_[:, j] + n))      # noqa: E731
            X = np.column_stack([F / 1800, lg(0, 1), lg(1, 20), lg(2, 200), lg(3, 200), lg(4, 300), lg(5, 500), lg(6, 200), lg(7, 1), a_[:, 8], b_[:, 8], lg(9, 200), lg(10, 1)])
            won = (None if not fell else t not in fell) if ours else bool(g.teams[t].get("won"))
            out.append((Path(v).name, t, F, X, won))
        return out
    except Exception as e:      # noqa: BLE001
        return [("error", repr(e)[:200], Path(v).name, None, None)]


def read(dest, seconds, ours):
    if ours:
        V = [(x.strip(), 1) for x in open(ours) if x.strip()]
    else:
        L = sorted({x.strip() for x in open(LIST, encoding="utf-8") if x.strip()})
        duel = {x.strip() for x in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
        L = [n for n in L if n in duel or (ex.VIEWS / n).stat().st_size < 4e6]
        V = [(str(ex.VIEWS / n), 0) for n in np.random.default_rng(2).permutation(L)]
    import machine
    T0, out, bad = time.time(), [], []
    for i, v in enumerate(V):       # one process, and none while memory is short: it runs beside his game and training
        while machine.memory_gb()[1] < 4 and time.time() - T0 < float(seconds):
            time.sleep(10)
        if time.time() - T0 > float(seconds):
            break
        for q in one(v):
            (bad if q[0] == "error" else out).append(q)
        if i % 20 == 19:
            pickle.dump(out, open(dest, "wb"))
    pickle.dump(out, open(dest, "wb"))
    print("%d sides of %d games, %d positions; errors %d %s" % (len(out), len({r[0] for r in out}), sum(len(r[2]) for r in out), len(bad), bad[:2]))


def widen(X):
    """The model's inputs: each standing, and each again by how late it is (what counts early is not what counts late)."""
    m = np.clip(X[:, :1] / 20, 0, 2)
    Z = np.clip(X[:, 1:], -3, 3)
    return np.column_stack([np.ones(len(X)), Z, Z * m])


def worth(M, X):
    return 1 / (1 + np.exp(-(((widen(X) - M["mu"]) / M["sd"]) @ M["w"])))


def solve(X, y, wt, ridge):
    Z = widen(X)
    mu, sd = Z.mean(0), Z.std(0) + 1e-6
    mu[0], sd[0] = 0, 1
    Z = (Z - mu) / sd
    w = np.zeros(Z.shape[1])
    for _ in range(30):
        p = 1 / (1 + np.exp(-Z @ w))
        H = (Z * (wt * p * (1 - p))[:, None]).T @ Z + ridge * np.eye(len(w))
        w += np.linalg.solve(H, Z.T @ (wt * (y - p)) - ridge * w)
    return {"w": w, "mu": mu, "sd": sd}


def auc(p, y):
    r = np.argsort(np.argsort(p)) + 1.0
    n1, n0 = y.sum(), (~y).sum()
    return (r[y].sum() - n1 * (n1 + 1) / 2) / max(n1 * n0, 1)


def stretches(M, r):
    """[(start frame, worth then, change over the stretch)] of one side; the last ends as the game did, if known."""
    p = worth(M, r[3])
    if r[4] is not None:
        p = np.append(p, float(r[4]))
    return [(int(r[2][i]), p[i], p[min(i + SPAN, len(p) - 1)] - p[i]) for i in range(0, len(r[2]), SPAN)]


def fit(src, dest):
    A = [r for r in pickle.load(open(src, "rb")) if len(r[2]) > 2]
    fold = lambda n: int(hashlib.md5(("v" + n).encode()).hexdigest(), 16) % 5      # noqa: E731
    P = {}
    for k in range(5):
        tr = [r for r in A if fold(r[0]) != k]
        X, y, w = np.concatenate([r[3] for r in tr]), np.concatenate([np.full(len(r[2]), float(r[4])) for r in tr]), np.concatenate([np.full(len(r[2]), 20 / len(r[2])) for r in tr])
        M = solve(X, y, w, 30.0)
        for i, r in enumerate(A):
            if fold(r[0]) == k:
                P[i] = worth(M, r[3])
    p, y, m = np.concatenate([P[i] for i in range(len(A))]), np.concatenate([np.full(len(r[2]), bool(r[4])) for r in A]), np.concatenate([r[3][:, 0] for r in A])
    print("games kept apart (%d sides). By time: how often the better position (of a winner's and a loser's) is the winner's; said against what came" % len(A))
    for lo, hi in ((1, 3), (3, 5), (5, 8), (8, 12), (12, 20), (20, 60)):
        q = (m >= lo) & (m < hi)
        if q.sum() > 50:
            print("  minutes %2d-%2d: %.2f (%d positions)" % (lo, hi, auc(p[q], y[q]), q.sum()))
    for lo, hi in ((0, .1), (.1, .3), (.3, .5), (.5, .7), (.7, .9), (.9, 1.01)):
        q = (p >= lo) & (p < hi)
        print("  said %.1f-%.1f: won %.0f%% (%d)" % (lo, hi, 100 * y[q].mean() if q.any() else 0, q.sum()))
    # does a stretch's score say more about the end than where it started?
    S = []
    for i, r in enumerate(A):
        q = P[i]
        for j in range(0, len(q) - 2 * SPAN, SPAN):
            S.append((q[j], q[j + SPAN] - q[j], bool(r[4])))
    S = np.array(S, float)
    print("  2-minute stretches: %d; won in the end, by the worth they began with and whether the stretch was good (top third) or bad (bottom third):" % len(S))
    for lo, hi in ((0, .3), (.3, .7), (.7, 1.01)):
        q = S[(S[:, 0] >= lo) & (S[:, 0] < hi)]
        a, b = np.percentile(q[:, 1], (33, 67))
        print("    began %.1f-%.1f: good %.0f%%, bad %.0f%% (%d); change middle %.2f, 5-95%% %.2f to %.2f" % (lo, hi, 100 * q[q[:, 1] >= b, 2].mean(), 100 * q[q[:, 1] <= a, 2].mean(), len(q), np.median(q[:, 1]), *np.percentile(q[:, 1], (5, 95))))
    X, y, w = np.concatenate([r[3] for r in A]), np.concatenate([np.full(len(r[2]), float(r[4])) for r in A]), np.concatenate([np.full(len(r[2]), 20 / len(r[2])) for r in A])
    M = solve(X, y, w, 30.0)
    pickle.dump(M, open(dest, "wb"))
    base = np.zeros((1, 13))
    for mm in (4, 10, 20):
        base[0] = [mm] + [0] * 8 + [1, 1, 0, 0]
        z = worth(M, base)[0]
        out = []
        for j, n in enumerate(NAMES[1:], 1):
            q = base.copy()
            q[0, j] = q[0, j] + np.log(2) if j not in (9, 10) else 0.3
            out.append("%s %+.0f" % (n, 100 * (worth(M, q)[0] - z)))
        print("  minute %d, even game %.0f%%; twice his (or the commander at 30%% health), in points: %s" % (mm, 100 * z, ", ".join(out)))


def show(model, src):
    M = pickle.load(open(model, "rb"))
    for r in pickle.load(open(src, "rb")):
        p, S = worth(M, r[3]), stretches(M, r)
        print("%s side %d %s | worth every 2 min: %s" % (r[0][:19], r[1], {None: "undecided", True: "WON", False: "lost"}[r[4]], " ".join("%2.0f" % (100 * x) for x in p[::SPAN])))
        S = sorted(S, key=lambda s: s[2])
        print("      worst from minute %s | best from %s" % (", ".join("%.0f (%+.0f)" % (f / 1800, 100 * d) for f, _, d in S[:3]), ", ".join("%.0f (%+.0f)" % (f / 1800, 100 * d) for f, _, d in S[::-1][:3])))


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] not in ("read", "fit", "show"):
        sys.exit(__doc__)
    if a[0] == "read":
        read(a[1], a[2] if len(a) > 2 and a[2][0] != "-" else 1e9, a[a.index("--ours") + 1] if "--ours" in a else None)
    else:
        {"fit": fit, "show": show}[a[0]](*a[1:3])
