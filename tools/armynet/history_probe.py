#!/usr/bin/env python3
"""Step 1's check of the history inputs (todo/armynet-objectives.md 'History inputs'): do they predict risk better than
what the model sees now? Direction, not a gate.

Player seats of sidecar games, every 30 s from minute 3 to 2 minutes before the end. Feature sets:
  S  now: history.py's fifteen levels at this second, the last 10 s of each running total (the model sees losses and
     hits 10 s back today), minute
  H  S + the whole history block (Series.inputs(): windows, the last attacks and retreats, game so far)
Targets, from the same series 60 / 120 s on: an attack begins within 60 s and within 120 s; mean share of our army in
contact over the next 120 s; our metal lost (army and buildings) in the next 120 s over our army now; the move of our
army centre on the axis in 120 s. Gradient boosting, 5 folds split by GAME (600-s windows make neighbouring states of
one game near-duplicates); R2, logloss for the attack targets; H - S per fold.

    BARAI_ECO=1 BARAI_ABSENT=1 python tools/armynet/history_probe.py [--games 400] [--workers 2] [--refit]
        [--collect-only]
The fit reports, per target, snapshot only, then each part of the history block alone and added to the snapshot.
"""
import sys
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import Game, find_games  # noqa: E402
from history import LEVELS, TOTALS, series_replay  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
CACHE = REPO / "runtime" / "armynet" / "history-probe.npz"
OUT = REPO / "runtime" / "armynet" / "history-probe.txt"
BIN = ("attack_60", "attack_120")
REG = ("contact_120", "lost_120", "forward_120")
NT = len(TOTALS)


def side_rows(p):
    try:
        g = Game(p)
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return None
    S, H, Y = [], [], []
    for t in [t for t in g.ally_of if t >= 0 and g.ally_of[t] in g.allies and not g.is_ai.get(t, False)]:
        rows, starts, snaps = {}, [], {}
        n_closed = 0
        try:
            for s, ser in series_replay(g, t):
                rows[s] = ser.rows[-1].copy()
                if len(ser.attacks) and (len(ser.attacks) > n_closed or ser.attacks[-1][1] == s):
                    # a target counts an attack of weight 0.5 or more (a rise of 20% of the army, the old bar)
                    e = ser.attacks[-1]
                    if e[0] >= 0.5:
                        starts.append(e[1] - e[7])
                    n_closed = len(ser.attacks)
                if s >= 180 and s % 30 == 0:
                    snaps[s] = ser.inputs()
        except Exception as e:  # noqa: BLE001
            print("skip side", p, t, e, file=sys.stderr, flush=True)
            continue
        if ser._att is not None and ser._weight(ser._att) >= 0.5:
            starts.append(ser._att["start"])
        end = max(rows) if rows else 0
        starts = np.array(sorted(starts))
        for s, h in snaps.items():
            if s > end - 120 or s - 10 not in rows:
                continue
            now, ago = rows[s], rows[s - 10]
            army = max(now[NT], 100.0)
            S.append(np.concatenate([now[NT:], now[:NT] - ago[:NT], [s / 1800.0]]))
            H.append(np.concatenate([S[-1], h]))
            a60 = float(((starts > s) & (starts <= s + 60)).any())
            a120 = float(((starts > s) & (starts <= s + 120)).any())
            cont = float(np.mean([rows[s + k][NT + 6] for k in range(1, 121) if s + k in rows]))
            lost = float((rows[s + 120][0] + rows[s + 120][1] - now[0] - now[1]) / army)
            fwd = float(rows[s + 120][NT + 2] - now[NT + 2])
            Y.append([a60, a120, cont, min(lost, 3.0), fwd])
    if not S:
        return None
    return np.array(S, np.float32), np.array(H, np.float32), np.array(Y, np.float32)


def collect(ps, workers):
    import yield_guard
    yield_guard.start()
    S, H, Y, gid = [], [], [], []
    with Pool(workers) as pool:
        yield_guard.track(pool)
        for i, res in enumerate(pool.imap(side_rows, ps, chunksize=1)):
            if res is not None:
                S.append(res[0])
                H.append(res[1])
                Y.append(res[2])
                gid.append(np.full(len(res[0]), i))
            if (i + 1) % 25 == 0:
                print("games %d of %d, states %d" % (i + 1, len(ps), sum(len(x) for x in S)), flush=True)
    np.savez_compressed(CACHE, S=np.concatenate(S), H=np.concatenate(H), Y=np.concatenate(Y), gid=np.concatenate(gid))


def groups():
    """The history block's columns by part: each window of the ladder (its quantities and their changes), the episode
    blocks, the game-so-far terms, and the whole block."""
    import re
    from history import WINDOWS, input_names
    names = input_names()
    out = []
    for w in WINDOWS:
        out.append(("%ds" % w, [i for i, n in enumerate(names) if re.fullmatch(r"[a-z_]+@%ds(:chg)?" % w, n)]))
    out.append(("episodes", [i for i, n in enumerate(names) if n.startswith(("attack", "retreat"))]))
    out.append(("so far", [i for i, n in enumerate(names) if n.startswith("sofar.")]))
    out.append(("all", list(range(len(names)))))
    return out


def fit():
    from sklearn.ensemble import HistGradientBoostingClassifier, HistGradientBoostingRegressor
    from sklearn.metrics import log_loss, r2_score
    from sklearn.model_selection import GroupKFold
    import yield_guard
    yield_guard.start(priority=0x40)  # beside a judge: idle, and it stops for his game
    z = np.load(CACHE)
    S, H, Y, gid = z["S"], z["H"], z["Y"], z["gid"]
    h = H[:, S.shape[1]:]
    folds = list(GroupKFold(5).split(S, groups=gid))

    def score(name, X, y):
        per = []
        for tr, te in folds:
            if name in BIN:
                m = HistGradientBoostingClassifier(max_iter=300, learning_rate=0.05, random_state=0)
                m.fit(X[tr], y[tr].astype(int))
                per.append(log_loss(y[te].astype(int), np.clip(m.predict_proba(X[te])[:, 1], 1e-6, 1 - 1e-6),
                                    labels=[0, 1]))
            else:
                m = HistGradientBoostingRegressor(max_iter=300, learning_rate=0.05, random_state=0)
                m.fit(X[tr], y[tr])
                per.append(r2_score(y[te], m.predict(X[te])))
        return np.array(per)

    out = ["history probe: %d states, %d games (player seats, every 30 s from minute 3); 5 folds split by game" % (
        len(S), len(np.unique(gid))),
        "snapshot S: levels now, the last 10 s of the totals, minute (%d). History: the block the model gets (%d), by "
        "part. Attacks: logloss, lower is better (both-S negative is a gain); others R2, higher is better." % (
            S.shape[1], h.shape[1])]
    for j, name in enumerate(BIN + REG):
        y = Y[:, j]
        s = score(name, S, y)
        base = ("rate %.3f, base logloss %.4f; " % (y.mean(), log_loss(y.astype(int), np.full(len(y), y.mean()))))\
            if name in BIN else ""
        out += ["", "%s (%ssnapshot only %.4f)" % (name, base, s.mean()),
                "| history part | cols | history only | snapshot + part | (snapshot + part) - snapshot (fold sd) |",
                "|---|---|---|---|---|"]
        for g, cols in groups():
            ho = score(name, h[:, cols], y)
            b = score(name, np.concatenate([S, h[:, cols]], 1), y)
            out.append("| %s | %d | %.4f | %.4f | %+.4f (%.4f) |" % (g, len(cols), ho.mean(), b.mean(),
                                                                    (b - s).mean(), (b - s).std()))
            print(name, out[-1], flush=True)
        OUT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


def main(a):
    if "--refit" not in a or not CACHE.exists():
        ps = eco_games(find_games(ROOTS))
        rng = np.random.default_rng(0)
        ps = [ps[i] for i in rng.permutation(len(ps))]
        ps = ps[:int(a[a.index("--games") + 1]) if "--games" in a else 400]
        print("sidecar games %d" % len(ps), flush=True)
        collect(ps, int(a[a.index("--workers") + 1]) if "--workers" in a else 2)
    if "--collect-only" not in a:
        fit()


if __name__ == "__main__":
    main(sys.argv[1:])
