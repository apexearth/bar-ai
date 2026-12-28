#!/usr/bin/env python3
"""How well does the model answer an attack, and how much of training is about it? (12-22)

    python tools/under_attack.py <part> <parts> <save.pkl> <model.pt> [<older model.pt>]    held-out Isidis 1v1s, first 20 minutes
    python tools/under_attack.py show <file> ...
    python tools/under_attack.py army <save> <part> <parts> | army <save> <view.npz> ... | army show <save> ...     whole games
    python tools/under_attack.py react [<view.npz of our game> ...]     is an enemy near unguarded buildings met?

Every moment of a side is one of: calm; raid: a building of its own was hurt or lost in the last 10 s, yet training
does not show the moment more often (opening_net.under_fire: commander hurt, or 500 metal lost); base: the same, and it
does; fight: shown more often, no building touched. Printed for each: share of the time, of the players' orders and of the
moments training draws; the error per part on players' orders; the chance of an order in the next 10 frames, players
and model, each moment counting for the time it stands for.
"""
import os
import pickle
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, os.environ.get("RUN_TOOLS", str(Path(__file__).resolve().parent)))    # the run's frozen tools: its own boost
import examples as ex  # noqa: E402

NAMES = ("calm", "raid", "base", "fight")
PARTS = ("sel", "with", "kind", "what", "cell", "fine", "tgt")


def kinds(g, team, last, on):
    n = int(last // ex.FPS) + 1
    boosted, times = on.under_fire(g, team, last)
    still = g.raw[:, ex.STAT_NAMES.index("speed")] <= 0
    u = g.units[(g.units[:, 3] == team) & (g.units[:, 16] >= .05)]
    u = u[still[u[:, 2].astype(int)]]
    d = g.dead[g.dead[:, 3] == team]
    foes = [t for t, i in g.teams.items() if i.get("ally") != g.ally_of(team)]
    d = d[still[d[:, 2].astype(int)] & np.isin(d[:, 6], foes)]      # lost to an enemy, not reclaimed
    hit = np.zeros(n, bool)
    hit[np.clip(np.concatenate([u[:, 0], d[:, 0]]) // ex.FPS, 0, n - 1).astype(int)] = True
    near = np.convolve(hit, np.ones(10))[:n] > 0
    b = boosted[:n] > 0
    return np.where(near & ~b, 1, np.where(near, 2, np.where(b, 3, 0))), times


def run(part, parts, save, models, per=3):
    import torch
    import opening_net as on
    torch.set_num_threads(3)
    nets, rng = [on.load_net(m, "cpu") for m in models], np.random.default_rng(part)
    on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    count, O, A = np.zeros((4, 3)), {k: [] for k in range(4)}, {k: [] for k in range(4)}
    for p in on.views("game", True)[part::parts]:
        g = ex.Game(p)
        for t in g.players():
            last = min(20 * 1800, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
            k, times = kinds(g, t, last, on)
            dec = g.decisions(t, last)
            fr, ticks = on.Stream.asked(dec), on.Stream.asks(dec, last)
            at = lambda f: k[np.minimum(np.asarray(f, int) // ex.FPS, len(k) - 1)]  # noqa: E731
            ok, tk = at(fr), at([f for f, _ in ticks])
            # what training draws: every order and 1.5 times as many asks, times the boost, each stage of the game alike
            fs = np.array(list(fr) + [f for f, _ in ticks])
            w = times[np.minimum(fs // ex.FPS, len(times) - 1)] * np.r_[np.ones(len(fr)), np.full(len(ticks), min(1, 1.5 * len(fr) / max(len(ticks), 1)))]
            st = np.searchsorted(np.array(on.Stream.STAGES) * 1800, fs, side="right")
            w = w / np.bincount(st, weights=w)[st]
            count[:, 0] += np.bincount(k, minlength=4)
            count[:, 1] += np.bincount(ok, minlength=4)
            count[:, 2] += np.bincount(np.r_[ok, tk], weights=w, minlength=4)
            nxt = np.array([d[0] for d in dec] + [10 ** 9])
            for c in range(4):
                i = np.flatnonzero(ok == c)
                for j in rng.choice(i, min(per, len(i)), replace=False):
                    O[c].append(g.example(t, fr[j], dec[j][1], dec[j][2]))
                i = np.flatnonzero(tk == c)
                for j in rng.choice(i, min(per, len(i)), replace=False):
                    f, nprev = ticks[j]
                    q = np.searchsorted(nxt, f, side="right")
                    A[c].append((g.example(t, f, None, nprev), nxt[q] <= f + 10, len(i) / min(per, len(i))))
    L = {}
    for m, net in enumerate(nets):
        for c in range(4):
            E = sorted(O[c], key=lambda e: len(e[0]))
            for a in range(0, len(E), 12):
                b = on.collate(E[a:a + 12], ctx=False)
                with torch.no_grad():
                    for q, (v, n) in on.losses(net(b), b).items():
                        r = L.setdefault((m, c, q), [0., 0])
                        r[0] += float(v) * n
                        r[1] += n
            for a in range(0, len(A[c]), 12):
                B = A[c][a:a + 12]
                with torch.no_grad():
                    x = torch.sigmoid(net(on.collate([e for e, _, _ in B], ctx=False))["act"].float()).numpy()
                for (_, y, w), z in zip(B, x):
                    for q, v in (("players", y), ("model", z)):
                        r = L.setdefault((m, c, q), [0., 0])
                        r[0] += float(v) * w
                        r[1] += w
    pickle.dump((count, L, [len(O[c]) for c in range(4)]), open(save, "wb"))


def react(views):
    """Each enemy unit that comes near a building nothing guards (opening_net.coming; once a minute at most): was one of
    the team's armed mobile units ordered to it or within 1,200 of it in the next 10 / 20 s, and how many free ones
    were there to send? First 10 minutes, as our test
    games are. Without views: held-out player games."""
    import approach
    import opening_net as on
    mine = bool(views)
    if not views:
        on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
    rows = []
    for p in views or on.views("game", True):
        g = ex.Game(p)
        I = ex.STAT_NAMES.index
        army = (g.raw[:, I("ground_dps")] > 0) & (g.raw[:, I("speed")] > 0) & (g.raw[:, I("commander")] <= 0) & (g.raw[:, I("buildpower")] <= 0)
        foe = approach.barb(p) if mine else set()     # BARb's seat is not ours
        for t in g.players():
            if t in foe:
                continue
            last = min(10 * 1800, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
            o = g.orders[(g.orders[:, 1] == t) & army[g.orders[:, 3].astype(int)]]
            seen = {}
            for f, uid, x, z in on.coming(g, t, last):
                if f - seen.get(uid, -9999) < 1800:
                    continue
                seen[uid] = f
                u = g.units[(g.units[:, 0] == f) & (g.units[:, 3] == t)]
                n = int(army[u[:, 2].astype(int)].sum())
                w = o[(o[:, 0] > f) & (o[:, 0] <= f + 600)]
                hit = (w[:, 8] == uid) | ((np.abs(w[:, 8] - x) < 1200) & (np.abs(w[:, 10] - z) < 1200) & (w[:, 16] >= 3))
                when = w[hit, 0]
                metal = g.raw[:, I("metal")]
                a = u[army[u[:, 2].astype(int)]]
                share = metal[a[np.isin(a[:, 1], w[hit, 2]), 2].astype(int)].sum() / max(metal[a[:, 2].astype(int)].sum(), 1)
                dead = ((g.dead[:, 1] == uid) & (g.dead[:, 0] > f) & (g.dead[:, 0] <= f + 1800)).any()
                own = g.dead[(g.dead[:, 3] == t) & (g.dead[:, 0] > f) & (g.dead[:, 0] <= f + 1800) & (np.hypot(g.dead[:, 4] - x, g.dead[:, 5] - z) < 1200)]
                lost = metal[own[g.raw[own[:, 2].astype(int), I("speed")] <= 0, 2].astype(int)].sum()
                rows.append([f / 1800, n, bool((when <= f + 300).any()), len(when) > 0, len(w) > 0, share, dead, lost])
    A = np.array(rows, float)
    for name, m in (("all", np.ones(len(A), bool)), ("with army", A[:, 1] > 0), ("5+ army", A[:, 1] >= 5)) if len(A) else ():
        k = int(m.sum())
        if k:
            print("%-10s %4d enemies  army sent at it within 10 s %3.0f%%  20 s %3.0f%%  army ordered anywhere in 20 s %3.0f%%  army units %.0f" % (
                name, k, *(100 * A[m][:, 2:5].mean(0)), np.median(A[m][:, 1])))
            q = A[m]
            print("           when sent, %2.0f%% of the army goes; the enemy is dead within a minute %2.0f%% (sent %2.0f%%, not sent %2.0f%%); buildings lost near it in that minute %3.0f metal" % (
                100 * q[q[:, 3] > 0, 5].mean(), 100 * q[:, 6].mean(), 100 * q[q[:, 3] > 0, 6].mean(), 100 * q[q[:, 3] == 0, 6].mean(), q[:, 7].mean()))


SPANS = ((0, 10), (10, 20), (20, 45))       # minutes


def army(views, part=0, parts=1, n=0):
    """The armies over a whole game, by stage: is an enemy near unguarded buildings met, is a building's loss answered
    (army sent within 1,200 of it in 20 s; once a minute at most), how much of the army stands with no order, how
    many units an army order moves, and what is lost: army or buildings. Without views: held-out player games."""
    import opening_net as on
    if not views:
        on.ONLY = {ln.strip() for ln in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}
        views = on.views("game", True)[part::parts]
    I = ex.STAT_NAMES.index
    T = {k: [] for k in SPANS}
    for p in views:
        g = ex.Game(p)
        speed, metal = g.raw[:, I("speed")], g.raw[:, I("metal")]
        arm = (g.raw[:, I("ground_dps")] > 0) & (speed > 0) & (g.raw[:, I("commander")] <= 0) & (g.raw[:, I("buildpower")] <= 0)
        for t in g.players():
            end = min(45 * 1800, int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
            foes = [x for x, i in g.teams.items() if i.get("ally") != g.ally_of(t)]
            o = g.orders[(g.orders[:, 1] == t) & arm[g.orders[:, 3].astype(int)]]
            u = g.units[(g.units[:, 3] == t) & arm[g.units[:, 2].astype(int)] & (g.units[:, 9] >= 1)]
            d = g.dead[(g.dead[:, 3] == t) & np.isin(g.dead[:, 6], foes)]
            dd = d[:, 2].astype(int)

            def sent(f, x, z, uid=-1):
                w = o[np.searchsorted(o[:, 0], f, side="right"):np.searchsorted(o[:, 0], f + 600, side="right")]
                return bool(((w[:, 8] == uid) & (w[:, 16] == 1) | ((np.abs(w[:, 8] - x) < 1200) & (np.abs(w[:, 10] - z) < 1200) & (w[:, 16] >= 3))).any())
            near, seen = [], {}
            for f, uid, x, z in on.coming(g, t, end):
                if f - seen.get(uid, -9999) >= 1800:
                    seen[uid] = f
                    near.append((f, sent(f, x, z, uid)))
            lost, prev = [], -9999
            for q in d[speed[dd] <= 0]:
                if q[0] - prev >= 1800:
                    prev = q[0]
                    lost.append((q[0], sent(q[0], q[4], q[5])))
            for a, b in SPANS:
                lo, hi = a * 1800, min(b * 1800, end)
                if hi - lo < 3600:
                    continue
                w = u[(u[:, 0] >= lo) & (u[:, 0] < hi)]
                oo = o[(o[:, 0] >= lo) & (o[:, 0] < hi)]
                dm = (d[:, 0] >= lo) & (d[:, 0] < hi)
                k = [x for f, x in near if lo <= f < hi]
                q = [x for f, x in lost if lo <= f < hi]
                T[a, b].append([len(k), sum(k), len(q), sum(q), len(w) / max(len(np.unique(w[:, 0])), 1), float((w[:, 11] < 0).sum()), len(w),
                                len(oo), len(np.unique(oo[:, 0])), metal[dd[dm & arm[dd]]].sum(), metal[dd[dm & (speed[dd] <= 0)]].sum(), (hi - lo) / 1800])
    return T


def army_show(names):
    print("%-9s %5s | %-22s | %-22s | %5s %6s %10s %11s | %s" % ("minutes", "sides", "enemy near, army sent", "building lost, sent", "army", "idle", "orders/min", "units/order", "metal lost a minute: army, buildings"))
    for a, b in SPANS:
        R = np.array([r for f in names for r in pickle.load(open(f, "rb"))[a, b]], float)
        if len(R):
            m = R.sum(0)
            print("%2d-%-6d %5d | %5d times %6.0f%%     | %5d times %6.0f%%     | %5.0f %5.0f%% %10.1f %11.1f | %6.0f %6.0f" % (a, b, len(R), m[0], 100 * m[1] / max(m[0], 1), m[2], 100 * m[3] / max(m[2], 1),
                  np.median(R[:, 4]), 100 * m[5] / max(m[6], 1), m[8] / m[11], m[7] / max(m[8], 1), m[9] / m[11], m[10] / m[11]))


def show(files):
    R = [pickle.load(open(f, "rb")) for f in files]
    count, n, L = sum(r[0] for r in R), np.sum([r[2] for r in R], 0), {}
    for r in R:
        for k, (s, w) in r[1].items():
            a = L.setdefault(k, [0., 0])
            a[0] += s
            a[1] += w
    share = 100 * count / count.sum(0)
    v = lambda *k: L[k][0] / max(L[k][1], 1e-9) if k in L else float("nan")  # noqa: E731
    print("%-6s %6s %7s %7s %7s | %s" % ("", "time%", "orders%", "train%", "moments", "  ".join("%5s" % p for p in PARTS)))
    for m in sorted({k[0] for k in L}):
        for c in range(4):
            print("%-6s %6.1f %7.1f %7.1f %7d | %s  sum %5.2f | order in 10 frames: players %4.1f%% model %4.1f%%" % (
                NAMES[c], *share[c], n[c], "  ".join("%5.2f" % v(m, c, p) for p in PARTS), sum(v(m, c, p) for p in PARTS[:6]),
                100 * v(m, c, "players"), 100 * v(m, c, "model")))
        print()


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        print(__doc__)
    elif a[0] == "army":         # army <save> <part> <parts> | army <save> <view.npz> ... ; army show <save> ...
        if a[1] == "show":
            army_show(a[2:])
        else:
            pickle.dump(army([], int(a[2]), int(a[3])) if a[2].isdigit() else army(a[2:]), open(a[1], "wb"))
    elif a[0] == "react":
        react(a[1:])
    elif a[0] == "show":
        show(a[1:])
    else:
        run(int(a[0]), int(a[1]), a[2], a[3:])
