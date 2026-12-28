#!/usr/bin/env python3
"""Is bad data getting into training? Five checks that do not trust the pipeline's own word (12-25).

    python tools/data_audit.py list <run folder>                     which games: repeats, checked games trained on, the same match under two names, files missing,
                                                                     AIs' seats, winners, who sent the orders kept
    python tools/data_audit.py future <run folder> [games] [moments] everything after a moment cut from the files, the moment built again: must be the same
    python tools/data_audit.py hidden <run folder> [games] [moments] every enemy unit row never in sight or on radar taken out, and enemies' orders, money and queues: the same?
    python tools/data_audit.py break <run folder>                    do the two tests above notice a planted leak? (they must)
    python tools/data_audit.py fights <run folder> [seconds]         the "good" labels of d-guns, raids and getting away, by who really hit whom
    python tools/data_audit.py paid <run folder> [games]             the "good" labels of buildings again from what stood on the map, not from the finished / dead lists
"""
import json
import os
import sys
import tempfile
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")       # each thread takes memory of its own; 12-25: three helpers took the machine to its last gigabyte
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
MODE, RUN = sys.argv[1] if len(sys.argv) > 1 else "", Path(sys.argv[2]) if len(sys.argv) > 2 else None
if RUN and (RUN / "frozen/tools").exists() and not os.environ.get("AUDIT_NEXT"):      # AUDIT_NEXT=1: the working tree's, for the next run
    sys.path.insert(0, str(RUN / "frozen/tools"))        # the tools the run trains with
import examples as ex  # noqa: E402
if MODE in ("paid", "fights"):
    import opening_net as on  # noqa: E402    loads torch, a gigabyte a process: only where it is needed

WORKERS = 1 if MODE == "paid" else int(os.environ.get("AUDIT_WORKERS", 3))
FRAMED = {"units": 0, "econ": 0, "orders": 0, "queues": 0, "fin": 0, "dead": 0, "hits": 0, "removed": 0}      # which column is the frame


def held_out(p, _=None):        # as opening_net.held_out
    import hashlib
    return int(hashlib.md5(p.stem.encode()).hexdigest(), 16) % 10 == 0


def names():
    return [x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()]


def hashlib_(n):
    import hashlib
    return hashlib.md5(n.encode()).hexdigest()


def facts(n):
    try:
        z = np.load(ex.VIEWS / n)
        m = json.loads(str(z["meta"]))
        u, o = z["units"], z["orders"]
        s = u[u[:, 0] == 0]
        start = tuple(sorted((int(r[3]), int(r[4]), int(r[5]), int(r[2])) for r in s))
        first = tuple(map(tuple, o[(o[:, 4] < 0)][:12, [0, 1, 4, 8, 10]].astype(int).tolist()))
        end = int(u[:, 0].max())
        com = z["stats"][:, m["stat_names"].index("commander")] > 0 if "commander" in m["stat_names"] else None
        T = m["teams"]
        won = {t["ally"] for t in T.values() if t.get("won")}
        dead = z["dead"]
        fell = Counter()
        if com is not None:
            for d in dead[com[dead[:, 2].astype(int)]]:
                fell[T.get(str(int(d[3])), {}).get("ally", -1)] += 1
        full = int(hashlib_(n), 16) % 10 == 3        # the orders kept as a player's: for one game in ten, it takes seconds a game
        teams = {int(k): v for k, v in T.items()}
        P = sorted(set(o[:, 1].astype(int).tolist()) & {r[0] for r in start})
        g = ex.Game(ex.VIEWS / n) if full else None
        ai = [t for t in P if teams.get(t, {}).get("ai")]
        sf, src = ex.SENDERS / n, None
        if sf.exists():
            z2 = np.load(sf)
            src = (len(z2["src"]) == len(o))
        kept, raw = len(g.orders) if full else None, len(o)
        rate = {t: round(float((g.orders[:, 1] == t).sum()) / max(end / 1800, 1), 1) for t in g.players() if not g.teams[t].get("ai")} if full else {}
        return dict(n=n, start=start, first=first, end=end, won=sorted(won), known="won" in next(iter(T.values())), fell=dict(fell), ai=len(ai), people=len(P) - len(ai), src=src, hits="hits" in z.files or (ex.HITS / n).exists(),
                    kept=kept, raw=raw, rate=rate, who=[t.get("name") for t in T.values()], sortd=bool((np.diff(o[:, 0]) >= 0).all() and (np.diff(u[:, 0]) >= 0).all()), nan=int(np.isnan(u[:, :12]).sum() + np.isnan(o).sum()))
    except Exception as e:      # noqa: BLE001
        return dict(n=n, err=repr(e)[:160])


def list_():
    L = names()
    U = sorted(set(L))
    train = [n for n in U if not held_out(Path(n), "game")]
    print("%d lines, %d games (repeats, on purpose: %s); trained on %d, kept for checks %d" % (len(L), len(U), dict(Counter(Counter(L).values())), len(train), len(U) - len(train)))
    import time
    import machine
    keep = Path("G:/bar-ai-archive/tools-scratch/data-audit-list.jsonl")        # goes on where it stopped
    seen = {}
    for ln in open(keep, encoding="utf-8") if keep.exists() else ():
        r = json.loads(ln)
        seen[r["n"]] = r
    with open(keep, "a", encoding="utf-8") as out:
        for n in U:
            if n not in seen:
                while machine.memory_gb()[1] < 5:
                    time.sleep(20)
                seen[n] = facts(n)
                out.write(json.dumps(seen[n], default=lambda x: x.item()) + "\n")
                out.flush()
    F = [seen[n] for n in U]
    for f in F:
        for q in ("start", "first"):
            f[q] = tuple(map(tuple, f.get(q, ())))
    bad = [f for f in F if "err" in f]
    print("cannot be read: %d %s" % (len(bad), [(f["n"][:40], f["err"]) for f in bad[:4]]))
    F = [f for f in F if "err" not in f]
    held = {f["n"]: held_out(Path(f["n"]), "game") for f in F}
    for what in ("start", "first"):
        by = defaultdict(list)
        for f in F:
            if len(f[what]) > 1:
                by[f[what]].append(f)
        two = [v for v in by.values() if len(v) > 1]
        print("same %s in two files: %d groups; of them across trained / checked: %d %s" % ({"start": "start places and units", "first": "first twelve buildings (frame, side, kind, place): the same match"}[what], len(two), sum(len({held[f["n"]] for f in v}) > 1 for v in two), [[f["n"][:30] for f in v] for v in two[:3]]))
    print("no senders file: %d; its rows do not match the orders: %d; no hits: %d" % (sum(f["src"] is None for f in F), sum(f["src"] is False for f in F), sum(not f["hits"] for f in F)))
    print("  of the games with no senders, repeated in the list: %d; shown %d times" % (sum(f["src"] is None and L.count(f["n"]) > 1 for f in F), sum(L.count(f["n"]) for f in F if f["src"] is None)))
    print("out of order in time: %d; with missing numbers: %d" % (sum(not f["sortd"] for f in F), sum(f["nan"] > 0 for f in F)))
    print("games with an AI's seat (left out as a teacher): %d; no person in it: %d; under 3 minutes: %d" % (sum(f["ai"] > 0 for f in F), sum(f["people"] == 0 for f in F), sum(f["end"] < 5400 for f in F)))
    ours = [f["n"] for f in F if any("learned" in str(w).lower() or "barb" in str(w).lower() for w in f["who"])]
    print("a side named as an AI of ours or BARb: %d %s" % (len(ours), ours[:3]))
    print("winner not known: %d; both or no side said to have won: %d" % (sum(not f["known"] for f in F), sum(f["known"] and len(f["won"]) != 1 for f in F)))
    duel = [f for f in F if f["people"] == 2 and f["ai"] == 0 and f["known"] and len(f["won"]) == 1 and len(f["fell"]) == 1]
    wrong = [f for f in duel if int(list(f["fell"])[0]) == f["won"][0]]
    print("1v1s where just one side lost a commander (old files do not name the commander: they are left out; by unit name 1,754 of 1,754 right, 12-25): %d; and that side is down as the winner: %d %s" % (len(duel), len(wrong), [f["n"][:40] for f in wrong[:4]]))
    k = np.array([f["kept"] / max(f["raw"], 1) for f in F if f["kept"] is not None])
    print("(one game in ten) share of the recorded orders kept as a player's: middle %.2f, 5%% to 95%% %.2f-%.2f" % (np.median(k), *np.percentile(k, (5, 95))))
    r = [(v, f["n"], t) for f in F for t, v in f["rate"].items()]
    v = np.array([x[0] for x in r])
    print("orders a minute, per player: middle %.0f; under 5: %d of %d; over 1500: %d %s" % (np.median(v), (v < 5).sum(), len(v), (v > 1500).sum(), sorted(r, reverse=True)[:3]))


def rebuilt(p, change, tmp):
    """The Game of a changed copy of the file. change(dict of arrays, meta) -> the same."""
    z = dict(np.load(p))
    s = dict(np.load(ex.SENDERS / p.name)) if (ex.SENDERS / p.name).exists() else None
    if "hits" not in z and (ex.HITS / p.name).exists():
        z["hits"] = np.load(ex.HITS / p.name)["hits"]
    m = json.loads(str(z["meta"]))
    z, s, m = change(z, s, m)
    z["meta"] = np.array(json.dumps(m))
    q = Path(tmp) / p.name
    np.savez(q, **z)
    keep = ex.SENDERS
    ex.SENDERS = Path(tmp) / "senders"
    ex.SENDERS.mkdir(exist_ok=True)
    f = ex.SENDERS / p.name
    f.unlink(missing_ok=True)
    if s is not None:
        np.savez(f, **s)
    try:
        return ex.Game(q)
    finally:
        ex.SENDERS = keep


def cut(f):
    def change(z, s, m):
        keep = z["orders"][:, 0] < f
        if s is not None:
            s = {k: (v[keep] if len(v) == len(keep) else v) for k, v in s.items()}
        if "chosen" in z:      # our own games: which rows the network chose
            z["chosen"] = z["chosen"][keep]
        for k, c in FRAMED.items():
            if k in z and len(z[k]):
                z[k] = z[k][z[k][:, c] < f]
        for t in m["teams"].values():
            t.pop("won", None)
        m["minutes"] = 0
        return z, s, m
    return change


def blind(a, i, keepers):
    """Without what ally team a (its i-th sight bits) never had in sight or on radar of others' units."""
    def change(z, s, m):
        ally = {int(k): v["ally"] for k, v in m["teams"].items()}
        mine = lambda t: np.array([ally.get(int(x), -1) == a for x in t], bool)        # noqa: E731
        u = z["units"]
        ok = mine(u[:, 3]) | ((u[:, 10].astype(np.int64) >> (2 * i)) & 3 > 0) | (u[:, 0] == 0) | np.array([ally.get(int(x), -1) < 0 for x in u[:, 3]])
        seen = set(u[ok & (u[:, 0] > 0), 1].astype(int))
        z["units"] = u[ok]
        o = mine(z["orders"][:, 1])
        if s is not None:
            s = {k: (v[o] if len(v) == len(o) else v) for k, v in s.items()}
        z["orders"] = z["orders"][o]
        if "chosen" in z:
            z["chosen"] = z["chosen"][o]
        z["econ"] = z["econ"][mine(z["econ"][:, 1])]
        own = set(u[mine(u[:, 3]), 1].astype(int))
        for k in ("queues", "removed"):
            if k in z and len(z[k]):
                z[k] = z[k][np.isin(z[k][:, 1].astype(int), list(own))]
        if "fin" in z:
            z["fin"] = z["fin"][mine(z["fin"][:, 3]) | np.isin(z["fin"][:, 1].astype(int), list(seen))]
        z["dead"] = z["dead"][mine(z["dead"][:, 3]) | np.isin(z["dead"][:, 1].astype(int), list(seen))]
        return z, s, m
    return change


def differs(a, b):
    """What is not the same between two examples' inputs: {field of the token or scene: how many}."""
    (ta, ua, ga), (tb, ub, gb) = a[:3], b[:3]
    out = Counter()
    ga, gb = np.asarray(ga, float).ravel(), np.asarray(gb, float).ravel()
    for j in np.nonzero(~np.isclose(ga, gb, atol=1e-3, equal_nan=True))[0] if ga.shape == gb.shape else [-1]:
        out["scene %d" % j] += 1
    if ta.shape != tb.shape:
        ka, kb = Counter(ta[:, 0:len(ex.KINDS)].argmax(1).tolist()) if ta.shape[1] > 9 else 0, Counter(tb[:, 0:len(ex.KINDS)].argmax(1).tolist())
        out["number of tokens %d / %d, by kind %s" % (len(ta), len(tb), {ex.KINDS[k]: (ka[k], kb[k]) for k in set(ka) | set(kb) if ka[k] != kb[k]})] += 1
        return out
    if not np.array_equal(ua, ub):
        out["order of tokens"] += 1
        return out
    for i, j in zip(*np.nonzero(~np.isclose(ta.astype(float), tb.astype(float), atol=2e-3, equal_nan=True))):
        out["%s column %d" % (ex.KINDS[int(ta[i, :len(ex.KINDS)].argmax())], j)] += 1
    return out


def one(a):
    n, kind, per, seed, plant = a
    rng, p, res = np.random.default_rng(seed), ex.VIEWS / n, []
    try:
        g = ex.Game(p)
        T = [t for t in g.players() if not g.teams[t].get("ai")]
        with tempfile.TemporaryDirectory(dir="G:/bar-ai-archive/tools-scratch") as tmp:
            for t in rng.choice(T, min(len(T), 2), replace=False):
                last = min(int(g.ufr.max()), g.gave_up.get(int(t), 1 << 30))
                if last < 4000:
                    continue
                F = sorted(int(x) for x in rng.integers(1200, last, per))
                if kind == "hidden":
                    al = g.ally_of(int(t))
                    h = rebuilt(p, blind(al, g.allies.index(al), None), tmp)
                for f in F:
                    if kind == "future":
                        h = rebuilt(p, cut(f), tmp)
                    # the same moment by its orders so far: a moment is asked with the rows really given before it
                    k = int((g.oreal_of[int(t)] < f).sum()) if int(t) in g.oreal_of else 0
                    k2 = int((h.oreal_of.get(int(t), np.zeros(0)) < f).sum())
                    x, y = g.example(int(t), f, None, k), h.example(int(t), f, None, k2)
                    if plant:       # a leak put in: one enemy's hidden place, or one number from later on
                        x[2][5] += 0.05
                    d = differs(x, y)
                    if k != k2:
                        d["orders before it %d / %d" % (k, k2)] += 1
                    res.append((n, int(t), f, dict(d)))
    except Exception as e:      # noqa: BLE001
        import traceback
        return [(n, -1, -1, {"error " + repr(e)[:120] + traceback.format_exc()[-300:]: 1})]
    return res


def test(kind, games=24, per=4, plant=False):
    L = sorted(set(names()))
    pick = np.random.default_rng(3).choice(L, int(games), replace=False)
    with ProcessPoolExecutor(WORKERS) as pool:
        R = [r for q in pool.map(one, [(n, kind, int(per), i, plant) for i, n in enumerate(pick)]) for r in q]
    bad = [r for r in R if r[3]]
    print("%s: %d moments of %d games, %d not the same" % (kind + (" with a planted leak" if plant else ""), len(R), len({r[0] for r in R}), len(bad)))
    w = Counter()
    for r in bad:
        for k in r[3]:
            w[k if not k.startswith("number") else "number of tokens"] += 1
    for k, v in w.most_common(25):
        print("   %4d moments: %s" % (v, k))
    for r in bad[:6]:
        print("   e.g. %s side %d minute %.2f: %s" % (r[0][:45], r[1], r[2] / 1800, str(r[3])[:420]))


def paid_one(n):
    g, out = ex.Game(ex.VIEWS / n), []
    c = ex.STAT_NAMES.index
    F = ex.FPS
    for t in g.players():
        if g.teams[t].get("ai"):
            continue
        end = min(int(g.ufr.max()), g.gave_up.get(t, 1 << 30))
        dec = g.decisions(t, end)
        # payoff's own verdict before slices are evened out: read by the values it gives with everything else switched off
        P = dict(on.PAID)
        try:
            on.PAID.update({k: 1.0 for k in P})
            on.PAID.update(extractor=3.0, rebuilt=5.0, wasted=0.5, built=1.5, works=1.7)
            lv, ll = on.LEVEL, on.LAB_LEVEL
            src = on.payoff.__globals__
            src["LEVEL"] = {}
            w = raw_pay(g, t, dec, end)
        finally:
            on.PAID.update(P)
            src["LEVEL"], src["LAB_LEVEL"] = lv, ll
        U = g.units[(g.units[:, 3] == t)]
        I = [i for i, d in enumerate(dec) if d[1][0, 4] < 0 and d[1][0, 16] >= 3 and g.raw[int(d[1][0, 3]), c("factory")] <= 0 and len(d[1]) == 1 and d[0] + on.BUILT_IN * F + on.STOOD * F + 400 < end]
        for i in np.random.default_rng(1).permutation(I)[:40]:
            f, r = dec[i][0], dec[i][1][0]
            q = U[(U[:, 2] == -r[4]) & (abs(U[:, 4] - r[8]) <= on.SAME_SPOT) & (abs(U[:, 5] - r[10]) <= on.SAME_SPOT) & (U[:, 0] > f)]
            a = q[q[:, 9] >= 1]
            a = a[a[:, 0] <= f + on.BUILT_IN * F + 330]
            stood = False
            if len(a):
                x = q[(q[:, 1] == a[0, 1])]
                stood = x[:, 0].max() >= a[0, 0] + on.STOOD * F - 330
            # already standing before the order: not built by it
            b = U[(U[:, 2] == -r[4]) & (abs(U[:, 4] - r[8]) <= on.SAME_SPOT) & (abs(U[:, 5] - r[10]) <= on.SAME_SPOT) & (U[:, 0] <= f) & (U[:, 0] > f - 330) & (U[:, 9] >= 1)]
            out.append((w[i], bool(stood), len(b) > 0, g.raw[int(-r[4]), c("metal_extract")] > 0, n, t, f))
    return out


def raw_pay(g, t, dec, end):
    """payoff up to where it evens out by kind: its text, cut there and run."""
    import inspect
    s = inspect.getsource(on.payoff)
    s = s[:s.index("    out[raided(")] + "    return out\n"
    ns = dict(on.payoff.__globals__)
    exec(s, ns)
    return ns["payoff"](g, t, dec, end)


def paid(games=40):
    L = sorted(set(names()))
    with ProcessPoolExecutor(WORKERS) as pool:
        R = [r for q in pool.map(paid_one, np.random.default_rng(5).choice(L, int(games), replace=False)) for r in q]
    good = np.array([r[0] > 1 for r in R])
    st = np.array([r[1] for r in R])
    print("%d single building orders of %d games: called good %.1f%%, stood on the map %.1f%%" % (len(R), int(games), 100 * good.mean(), 100 * st.mean()))
    print("   called good, but did not stand: %d (%.1f%%); stood, but not called good: %d (%.1f%%); called good for one already standing: %d" % ((good & ~st).sum(), 100 * (good & ~st).mean(), (~good & st).sum(), 100 * (~good & st).mean(), sum(r[2] and r[0] > 1 for r in R)))
    for r in [r for r, a, b in zip(R, good, st) if a != b][:8]:
        print("   e.g. %s side %d minute %.2f: given %.1f, stood %s, there before %s" % (r[4][:45], r[5], r[6] / 1800, r[0], r[1], r[2]))


def fights(seconds=70):
    """Of the orders the lesson pays: was it the ordered unit that did it (the hits name the attacker)?"""
    import time
    T0, N, F, c = time.time(), Counter(), ex.FPS, ex.STAT_NAMES.index
    for n in np.random.default_rng(21).permutation(sorted(set(names()))):
        if time.time() - T0 > float(seconds):
            break
        g = ex.Game(ex.VIEWS / n)
        H = g.hits
        if not len(H):
            continue
        N["games"] += 1
        com = g.raw[:, c("commander")] > 0
        for t in g.players():
            if g.teams[t].get("ai"):
                continue
            end = min(int(g.ufr.max()), g.gave_up.get(t, 1 << 30))
            dec = g.decisions(t, end)
            foes = [x for x in g.start if g.ally_of(x) != g.ally_of(t)]
            D = g.dead[(g.dead[:, 6] == t) & np.isin(g.dead[:, 3], foes)]
            for d in dec:
                r, f = d[1][0], d[0]
                if r[4] != 105:
                    continue
                N["dgun"] += 1
                k = D[(D[:, 0] >= f) & (D[:, 0] <= f + 4 * F) & (np.hypot(D[:, 4] - r[6], D[:, 5] - r[7]) < 700)]
                if not len(k):
                    continue
                N["dgun paid"] += 1
                h = H[(H[:, 0] >= f - 5) & (H[:, 0] <= f + 4 * F + 5) & (H[:, 1] == r[2])]
                N["dgun his own kill"] += bool(np.isin(k[:, 1], h[:, 2]).any())
                N["dgun a kill nobody is down for hitting"] += not np.isin(k[:, 1], H[(H[:, 0] >= f - 5) & (H[:, 0] <= f + 4 * F + 5), 2]).any()
            if f_end := on.raided(g, t, dec).nonzero()[0].tolist():
                for i in f_end:
                    f, grp, _ = dec[i]
                    N["raid paid"] += 1
                    o = grp[0]
                    x, z = (o[8], o[10]) if o[16] >= 3 else D[D[:, 1] == o[8]][0, 4:6]
                    k = D[(D[:, 0] > f) & (D[:, 0] <= f + on.RAID_IN * F) & (np.hypot(D[:, 4] - x, D[:, 5] - z) < on.RAID_NEAR)]
                    h = H[(H[:, 0] > f) & (H[:, 0] <= f + on.RAID_IN * F) & np.isin(H[:, 1], grp[:, 2])]
                    N["raid by those sent"] += bool(np.isin(k[:, 1], h[:, 2]).any())
            died = {int(q[1]): q[0] for q in g.dead[g.dead[:, 3] == t]}
            for d in dec:       # alive a minute on, or was the game just over?
                r, f = d[1][0], d[0]
                if com[int(r[3])] and r[4] in (10, 105):
                    N["commander orders"] += 1
                    N["of them in the last minute, alive"] += f + on.LIVES * F > end and died.get(int(r[2]), 1 << 40) > end
    print(dict(N))
    p = lambda a, b: "%.1f%%" % (100 * N[a] / max(N[b], 1))        # noqa: E731
    print("d-guns paid %s of all; his own hit on what died: %s, no hit recorded on it at all: %s | raids paid whose own units hit what died: %s | commander orders where 'alive a minute on' is not known: %s" % (
        p("dgun paid", "dgun"), p("dgun his own kill", "dgun paid"), p("dgun a kill nobody is down for hitting", "dgun paid"), p("raid by those sent", "raid paid"), p("of them in the last minute, alive", "commander orders")))


if __name__ == "__main__":
    if MODE == "list":
        list_()
    elif MODE in ("future", "hidden"):
        test(MODE, *sys.argv[3:5])
    elif MODE == "break":
        test("future", 3, 2, True)
    elif MODE == "fights":
        fights(*sys.argv[3:4])
    elif MODE == "paid":
        paid(*sys.argv[3:4])
    else:
        sys.exit(__doc__)
