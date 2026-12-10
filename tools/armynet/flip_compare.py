#!/usr/bin/env python3
"""Tonight's flip instruments (order_flips.py / trace_flips.py definitions) on players and on our model, side by side,
split by contact (an enemy inside the unit's own weapon range when the order is given) and by game minute.

    python tools/armynet/flip_compare.py --players [--games 100]
    python tools/armynet/flip_compare.py --trace <match dir> --team <t> [...]      (no positions of enemies: contact ?)
    python tools/armynet/flip_compare.py --fixture <states dir> <orders dir>       (the holder's captured view)

Per order A and the same unit's next order B:
  flip1/flip3 @128, @256  B within 1 s / 3 s and another kind, or a point more than 128 / 256 from A's
  far-stay   A a march (point > 600 from the unit), B within 1 s to within 150 of the unit (share of marches)
  reversed   A a march, B while the unit is still > 200 from A's point and pointing > 90 degrees off A's direction
  spread>point / point>spread  within 3 s (share of spread / point orders). A click is one team's orders of one kind
             in one frame; an order is "point" when another unit of the click has the same point (within 1 elmo),
             "spread" when none does but another order of the click lies within 400, else "single".
"""
import collections
import glob
import math
import re
import sys
from pathlib import Path

import numpy as np

ROOTS = ["G:/bar-ai-archive/public-replays/recordings", "G:/bar-ai-archive/replay-orders"]
PKIND = {0: "stop", 1: "move", 2: "fight", 3: "attack", 4: "area", 5: "patrol"}
CMD = {0: "stop", 10: "move", 16: "fight", 20: "attack", 21: "area", 15: "patrol"}
BINS = [(0, 5), (5, 10), (10, 15), (15, 20), (20, 999)]
KEYS = ["orders", "f1_128", "f1_256", "f3_128", "f3_256", "marches", "farstay", "reversed", "spread", "s2p", "point",
        "p2s"]


def shapes(orders):
    """orders: list of dicts with f, team, kind, x, z; sets o['shape']."""
    clicks = collections.defaultdict(list)
    for o in orders:
        clicks[(o["f"], o["team"], o["kind"])].append(o)
    for c in clicks.values():
        if len(c) == 1:
            c[0]["shape"] = "single"
            continue
        xs = np.array([[o["x"], o["z"]] for o in c])
        d = np.hypot(xs[:, None, 0] - xs[None, :, 0], xs[:, None, 1] - xs[None, :, 1])
        np.fill_diagonal(d, 1e9)
        for i, o in enumerate(c):
            o["shape"] = "point" if d[i].min() <= 1.0 else ("spread" if d[i].min() <= 400 else "single")


def tally(orders, out):
    by_u = collections.defaultdict(list)
    for o in orders:
        by_u[(o["team"], o["uid"])].append(o)
    for seq in by_u.values():
        seq.sort(key=lambda o: o["f"])
        for a, b in zip(seq, seq[1:] + [None]):
            m = a["f"] / 1800.0
            bn = next(i for i, (lo, hi) in enumerate(BINS) if lo <= m < hi)
            for key in (("all", "all"), (a["contact"], "all"), ("all", bn), (a["contact"], bn)):
                c = out[key]
                c["orders"] += 1
                if a["shape"] == "spread":
                    c["spread"] += 1
                if a["shape"] == "point":
                    c["point"] += 1
                if b is None:
                    continue
                df = b["f"] - a["f"]
                dd = math.hypot(b["x"] - a["x"], b["z"] - a["z"])
                for thr in (128, 256):
                    moved = b["kind"] != a["kind"] or dd > thr
                    if moved and df <= 30:
                        c["f1_%d" % thr] += 1
                    if moved and df <= 90:
                        c["f3_%d" % thr] += 1
                if df <= 90:
                    if a["shape"] == "spread" and b["shape"] == "point":
                        c["s2p"] += 1
                    if a["shape"] == "point" and b["shape"] == "spread":
                        c["p2s"] += 1
                ax, az = a["x"] - a["ux"], a["z"] - a["uz"]
                if math.hypot(ax, az) <= 600:
                    continue
                c["marches"] += 1
                if df <= 30 and math.hypot(b["x"] - b["ux"], b["z"] - b["uz"]) <= 150:
                    c["farstay"] += 1
                if math.hypot(b["ux"] - a["x"], b["uz"] - a["z"]) > 200:
                    if ax * (b["x"] - b["ux"]) + az * (b["z"] - b["uz"]) < 0:
                        c["reversed"] += 1


def report(name, out):
    print("== %s" % name)
    print("%-16s %8s %6s %6s %6s %6s %8s %6s %6s %7s %7s" % ("split", "orders", "f1@128", "f1@256", "f3@128", "f3@256",
                                                              "marches", "fstay", "rev", "s>p", "p>s"))
    for key in sorted(out, key=lambda k: (str(k[0]), str(k[1]))):
        c = out[key]
        n, mm = max(c["orders"], 1), max(c["marches"], 1)
        lab = "%s/%s" % ({True: "contact", False: "free"}.get(key[0], key[0]),
                         key[1] if key[1] == "all" else "m%d-%s" % (BINS[key[1]][0], BINS[key[1]][1] if BINS[key[1]][1] < 999 else "+"))
        print("%-16s %8d %5.1f%% %5.1f%% %5.1f%% %5.1f%% %8d %5.1f%% %5.1f%% %6.1f%% %6.1f%%" % (
            lab, c["orders"], 100 * c["f1_128"] / n, 100 * c["f1_256"] / n, 100 * c["f3_128"] / n,
            100 * c["f3_256"] / n, c["marches"], 100 * c["farstay"] / mm, 100 * c["reversed"] / mm,
            100 * c["s2p"] / max(c["spread"], 1), 100 * c["p2s"] / max(c["point"], 1)))


def contact_of(pos_e, rng):
    """pos_e: enemy positions (n,2); returns a function (x, z, r) -> bool."""
    if len(pos_e) == 0:
        return lambda x, z, r: False
    from scipy.spatial import cKDTree
    t = cKDTree(pos_e)
    return lambda x, z, r: r > 0 and bool(t.query_ball_point((x, z), r, return_length=True) > 0)


def players(n):
    files = []
    for r in ROOTS:
        files += sorted(glob.glob(str(Path(r) / "*" / "*.npz")))
    rng = np.random.default_rng(1)
    if len(files) > n:
        files = list(rng.choice(files, n, replace=False))
    out = collections.defaultdict(collections.Counter)
    games = 0
    for p in files:
        try:
            z = np.load(p)
            d, u, teams, defs = z["decisions"], z["units"], z["teams"], z["defs"]
        except Exception:
            continue
        if d.size == 0 or u.size == 0:
            continue
        games += 1
        ally = {int(t[0]): int(t[1]) for t in teams}
        human = {int(t[0]) for t in teams if int(t[2]) == 0}
        rng_of = {int(r[0]): float(r[5]) for r in defs}
        u = u[np.argsort(u[:, 0], kind="stable")]
        fr = u[:, 0]
        d = d[np.isin(d[:, 2], list(human))]
        orders = []
        for s, rows in _by_sample(d):
            a, b = np.searchsorted(fr, s), np.searchsorted(fr, s, side="right")
            if a == b:
                continue
            us = u[a:b]
            where = {int(r[1]): r for r in us}
            al = np.array([ally.get(int(t), -1) for t in us[:, 3]])
            near = {}
            for r in rows:
                me = where.get(int(r[3]))
                if me is None:
                    continue
                my = ally.get(int(r[2]), -1)
                if my not in near:
                    e = us[(al != my) & (al >= 0)]
                    near[my] = contact_of(e[:, 4:6], None)
                orders.append({"f": int(r[0]), "team": int(r[2]), "uid": int(r[3]), "kind": PKIND.get(int(r[4]), "?"),
                               "x": float(r[5]), "z": float(r[6]), "ux": float(me[4]), "uz": float(me[5]),
                               "contact": near[my](float(me[4]), float(me[5]), rng_of.get(int(me[2]), 0.0))})
        shapes(orders)
        tally(orders, out)
    report("players (%d games)" % games, out)


def _by_sample(d):
    s = (d[:, 0] // 10 * 10).astype(np.int64)
    order = np.argsort(s, kind="stable")
    d, s = d[order], s[order]
    cut = np.flatnonzero(np.diff(s)) + 1
    for a, b in zip(np.r_[0, cut], np.r_[cut, len(s)]):
        yield s[a], d[a:b]


ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) \S+ f=(\d+) src=(\S+) kind=(\S+) to=(-?\d+),(-?\d+) tgt=-?\d+ "
                 r"jump=\S+ gap=\S+ task=(-?\d+)/\S+ dup=(\d) q=(\d) at=(-?\d+),(-?\d+)")


def trace(pairs):
    out = collections.defaultdict(collections.Counter)
    for match, team in pairs:
        orders = []
        for ln in (Path(match) / "infolog.txt").open(errors="replace"):
            m = ORD.search(ln)
            if not m:
                continue
            t, uid, f, src, kind, x, z, task, dup, q, ax, az = m.groups()
            if int(t) != team or src not in ("other", "attack", "patrol") or task != "1" or dup == "1" or q == "1":
                continue
            orders.append({"f": int(f), "team": int(t), "uid": int(uid), "kind": kind, "x": float(x), "z": float(z),
                           "ux": float(ax), "uz": float(az), "contact": "?"})
        shapes(orders)
        tally(orders, out)
    report("ours, order trace (%d seats)" % len(pairs), out)


def fixture(states, orders_dir):
    st = Path(states)
    z = np.load(sorted(glob.glob(ROOTS[1] + "/*/*.npz"))[-1])
    by_name = {str(n): float(r[5]) for n, r in zip(z["def_names"], z["defs"])}
    rng_of, ally = {}, {}
    for ln in (st / "armynet_static.txt").read_text(errors="replace").splitlines():
        v = ln.split()
        if v and v[0] == "D" and len(v) >= 3:
            rng_of[int(v[1])] = by_name.get(v[2], 0.0)
        elif v and v[0] == "T":
            ally[int(v[1])] = int(v[2])
    orders = []
    for p in sorted(Path(orders_dir).glob("orders-*.txt")):
        lines = p.read_text(errors="replace").splitlines()
        if not lines or not lines[0].startswith("O "):
            continue
        f = int(lines[0].split()[1])
        sp = st / ("state-%07d.txt" % f)
        if not sp.exists():
            continue
        us = [ln.split() for ln in sp.read_text(errors="replace").splitlines() if ln.startswith("U ")]
        where = {int(v[2]): v for v in us}
        cache = {}
        for ln in lines[1:]:
            if ln == "E" or not ln.strip():
                continue
            v = ln.split(",")
            uid, cmd = int(float(v[0])), int(float(v[1]))
            if cmd == -1 or len(v) < 4 or uid not in where:
                continue
            me = where[uid]
            my = ally.get(int(me[4]), -1)
            if my not in cache:
                e = np.array([[float(w[5]), float(w[6])] for w in us if ally.get(int(w[4]), -1) != my]).reshape(-1, 2)
                cache[my] = contact_of(e, None)
            orders.append({"f": f, "team": int(me[4]), "uid": uid, "kind": CMD.get(cmd, str(cmd)), "x": float(v[2]),
                           "z": float(v[3]), "ux": float(me[5]), "uz": float(me[6]),
                           "contact": cache[my](float(me[5]), float(me[6]), rng_of.get(int(me[3]), 0.0))})
    shapes(orders)
    out = collections.defaultdict(collections.Counter)
    tally(orders, out)
    report("ours, fixture %s" % Path(orders_dir).name, out)


def main(a):
    if "--players" in a:
        players(int(a[a.index("--games") + 1]) if "--games" in a else 100)
    if "--trace" in a:
        rest, pairs, i = a[a.index("--trace") + 1:], [], 0
        while i + 2 < len(rest) + 1 and i < len(rest) and rest[i] != "--fixture":
            pairs.append((rest[i], int(rest[i + 2])))
            i += 3
        trace(pairs)
    if "--fixture" in a:
        i = a.index("--fixture")
        fixture(a[i + 1], a[i + 2])


if __name__ == "__main__":
    main(sys.argv[1:])
