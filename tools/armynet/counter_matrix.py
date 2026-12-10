#!/usr/bin/env python3
"""Which of our unit types are sent at which enemy types (Fable 12-02: does the army model counter the units it sees,
next to the rules side and players), from recorder dumps (orders.txt.gz).

Per armed mobile unit and 10-s window, its last move / patrol / fight / attack order: the target is the attacked unit's
own class for an attack on a unit, else the class holding the most enemy metal within 500 elmos of the ordered
position at the window's snapshot ('none' when no enemy stands there). Classes from the unit table: air, AA (no
ground weapon), artillery (range 900+), long range (550-900), raider (speed 75+ and under 200 metal), assault (the
rest); for targets also builder (constructors, commander), static defence (an armed building) and economy (any other
building). Per sender class: the share of its orders by target class, and the lift over the side's overall shares
(x1.5 = that type is sent at that enemy type 1.5 times as often as the side's orders are in general).

    python tools/armynet/counter_matrix.py <orders.txt.gz> [...] --side ai|human|won|lost [--json out.json]
"""
import collections
import gzip
import json
import sys
from pathlib import Path

from scipy.spatial import cKDTree

SNAP = 300
R = 500.0
ORDERS = {10, 15, 16, 20}
SENDERS = ("raider", "assault", "long range", "artillery", "AA", "air")
TARGETS = ("raider", "assault", "long range", "artillery", "AA", "air", "builder", "static defence", "economy", "none")


def klass(d):
    if d["cls"] == "static":
        return "static defence" if d["ground"] > 0 else "economy"
    if d["cls"] in ("builder", "com"):
        return "builder"
    if d["cls"] == "air":
        return "air"
    if d["cls"] != "army":
        return None
    if d["ground"] <= 0 and d["aa"] > 0:
        return "AA"
    if d["range"] >= 900:
        return "artillery"
    if d["range"] >= 550:
        return "long range"
    if d["speed"] >= 75 and d["cost"] < 200:
        return "raider"
    return "assault"


def parse(path):
    defs, ally, ai, winners = {}, {}, {}, None
    snaps = collections.defaultdict(list)   # frame -> (uid, team, def, x, z)
    last = {}                               # (uid, window) -> (team, def, target)
    with gzip.open(path, "rt", errors="replace") as f:
        for ln in f:
            c = ln[0]
            if c == "U":
                p = ln.split(None, 7)
                fr = int(p[1])
                if fr % SNAP == 0:
                    snaps[fr].append((int(p[2]), int(p[4]), int(p[3]), float(p[5]), float(p[6])))
            elif c == "C":
                p = ln.split()
                if len(p) < 10 or int(p[5]) not in ORDERS:
                    continue
                par = p[9].split(",")
                if len(par) >= 3:
                    tgt = ("pos", float(par[0]), float(par[2]))
                elif len(par) == 1 and par[0] not in ("", "nil"):
                    tgt = ("unit", int(float(par[0])))
                else:
                    continue
                last[(int(p[3]), int(p[1]) // SNAP)] = (int(p[2]), int(p[4]), tgt)
            elif c == "D":
                p = ln.split()
                defs[int(p[1])] = {"cls": p[3], "cost": float(p[4]), "speed": float(p[6]), "range": float(p[7]),
                                   "ground": float(p[8]), "aa": float(p[9])}
            elif c == "T":
                p = ln.split()
                ally[int(p[1])] = int(p[2])
                ai[int(p[1])] = p[3] == "true"
            elif c == "W":
                p = ln.split()
                winners = [int(v) for v in p[2].split(",") if v] if len(p) > 2 else []
    return defs, ally, ai, winners, snaps, last


def tally(path, side, out):
    defs, ally, ai, winners, snaps, last = parse(path)
    kl = {d: klass(v) for d, v in defs.items()}
    gaia = max(ally) if ally else None
    allies = sorted({a for t, a in ally.items() if t != gaia})
    if len(allies) != 2:
        return 0
    cache = {}

    def at(fr):
        if fr not in cache:
            rows = snaps.get(fr) or []
            per = {}
            for a in allies:
                mine = [(x, z, kl[d], defs[d]["cost"]) for u, t, d, x, z in rows
                        if ally.get(t) == a and kl.get(d) and x >= 0]
                per[a] = (cKDTree([(m[0], m[1]) for m in mine]) if mine else None, mine)
            cache[fr] = (per, {u: d for u, t, d, x, z in rows})
        return cache[fr]

    n = 0
    for (uid, w), (team, d, tgt) in last.items():
        a = ally.get(team)
        if a is None or team == gaia or kl.get(d) not in SENDERS:
            continue
        ok = {"ai": ai.get(team), "human": not ai.get(team),
              "won": winners is not None and a in winners, "lost": winners is not None and a not in winners}[side]
        if not ok or w * SNAP not in snaps:
            continue
        enemy = next(x for x in allies if x != a)
        per, uid_def = at(w * SNAP)
        if tgt[0] == "unit":
            td = uid_def.get(tgt[1])
            t_cls = kl.get(td) if td is not None else None
            if t_cls is None:
                continue
        else:
            tree, mine = per[enemy]
            near = tree.query_ball_point((tgt[1], tgt[2]), R) if tree is not None else []
            if not near:
                t_cls = "none"
            else:
                m = collections.Counter()
                for i in near:
                    m[mine[i][2]] += mine[i][3]
                t_cls = m.most_common(1)[0][0]
        out.setdefault(kl[d], collections.Counter())[t_cls] += 1
        n += 1
    return n


def show(out, title):
    """Target shares among orders with an enemy at the target; 'none' (no enemy within R) shown apart."""
    tot = collections.Counter()
    for v in out.values():
        tot.update(v)
    n_all = sum(tot.values())
    tg = [t for t in TARGETS if t != "none"]
    n = n_all - tot["none"]
    print("### %s: %d unit-orders (one per unit per 10 s), %.0f%% with no enemy within %d of the target" % (
        title, n_all, 100 * tot["none"] / max(n_all, 1), R))
    print()
    print("| sender (orders at an enemy / no enemy share) | " + " | ".join(tg) + " |")
    print("|---|" + "---|" * len(tg))
    print("| all (%d / %.0f%%) | " % (n, 100 * tot["none"] / max(n_all, 1))
          + " | ".join("%.0f%%" % (100 * tot[t] / max(n, 1)) for t in tg) + " |")
    for s in SENDERS:
        v = out.get(s)
        if not v:
            continue
        m = sum(v.values()) - v["none"]
        if m < 30:
            continue
        cells = []
        for t in tg:
            base = tot[t] / max(n, 1)
            cells.append("%.0f%% x%.1f" % (100 * v[t] / m, (v[t] / m) / base) if base > 0 else "-")
        print("| %s (%d / %.0f%%) | " % (s, m, 100 * v["none"] / sum(v.values())) + " | ".join(cells) + " |")
    print()


def main(a):
    side = a[a.index("--side") + 1]
    files = [x for i, x in enumerate(a) if not x.startswith("--") and (i == 0 or a[i - 1] not in ("--side", "--json"))]
    out, used = {}, 0
    for p in files:
        try:
            used += tally(p, side, out) > 0
        except Exception as e:  # noqa: BLE001  (a truncated dump)
            print("skip", p, e, file=sys.stderr)
    show(out, "%s side, %d games" % (side, used))
    if "--json" in a:
        Path(a[a.index("--json") + 1]).write_text(json.dumps({k: dict(v) for k, v in out.items()}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
