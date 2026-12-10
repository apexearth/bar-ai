#!/usr/bin/env python3
"""The model seat's order kinds by where they are aimed (the Fable session 11-29: is the 96%-moves pattern at our
extractors the model's fights in general?). From own-games recordings, every order of the model seat's armed mobile
units with a point, classed by that point at its frame, from what the side knew then (data.Game's memory):
  our ground       within NEAR_R of one of our buildings
  enemy buildings  within NEAR_R of a remembered enemy building (where --cluster-fight turns moves into fights)
  enemy army       within NEAR_R of an enemy armed mobile unit in sight
  elsewhere
and per class the share of move / fight / attack / patrol / other.
    python tools/armynet/order_mix.py <run log with 'seed N model tK ... <match dir>' lines> [--npz-root DIR]
"""
import sys
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import Game  # noqa: E402
from mex_answer import KIND  # noqa: E402

NEAR_R = 1000.0
CLASSES = ("our ground", "enemy buildings", "enemy army", "elsewhere")


def read(path, team, mix):
    g = Game(path, rng=np.random.default_rng(0))
    ally = g.ally_of.get(team, -9)
    if ally not in g.allies:
        return 0
    k = g.allies.index(ally)
    dec = g.decisions
    if not len(dec):
        return 0
    mine = dec[np.array([g.ally_of.get(int(t), -9) == ally for t in dec[:, 2]], bool)]
    mine = mine[mine[:, 5] >= 0]
    n = 0
    cache = {}
    for r in mine:
        f = int(r[0])
        fb = f - f % 30
        if fb not in cache:
            rows = g.rows_near(fb)
            own_b = rows[(g.ually[rows] == ally) & (g.ucls[rows] == 0)]
            ex, ez, ed, eage, est, _vx, _vz = g._memory(k, fb, ally)
            army = ~est & (eage <= 2.0) & (g.d_g[ed] > 0)
            cache[fb] = (g.units[own_b, 4], g.units[own_b, 5], ex[est], ez[est], ex[army], ez[army],
                         {int(u): (g.ucls[j] != 0) and g.d_g[g.udef[j]] > 0 and g.d_speed[g.udef[j]] > 0
                          for u, j in zip(g.uid[rows], rows)})
        bx, bz, sx, sz, ax, az, armed = cache[fb]
        if not armed.get(int(r[3]), False):
            continue
        px, pz = float(r[5]), float(r[6])
        if len(bx) and (np.hypot(bx - px, bz - pz) <= NEAR_R).any():
            c = "our ground"
        elif len(sx) and (np.hypot(sx - px, sz - pz) <= NEAR_R).any():
            c = "enemy buildings"
        elif len(ax) and (np.hypot(ax - px, az - pz) <= NEAR_R).any():
            c = "enemy army"
        else:
            c = "elsewhere"
        mix[c][KIND.get(int(r[4]), "other")] += 1
        n += 1
    return n


def main(a):
    log = Path(a[0])
    root = Path(a[a.index("--npz-root") + 1]) if "--npz-root" in a else None
    mix = defaultdict(Counter)
    games = orders = 0
    for ln in open(log, encoding="utf-8"):
        p = ln.split()
        if len(p) < 7 or p[0] != "seed":
            continue
        team, d = int(p[3].lstrip("t")), Path(p[6])
        name = d.name
        cand = [root / name / (name + ".npz")] if root else []
        cand += list(d.glob("*.npz")) + list(Path("runtime/armynet/own-games").glob("*/%s/%s.npz" % (name, name)))
        npz = next((c for c in cand if c.exists()), None)
        if npz is None:
            print("no npz for %s" % name)
            continue
        games += 1
        orders += read(npz, team, mix)
    print("%s: %d games, %d orders of the model seat's armed mobile units with a point" % (log.name, games, orders))
    for c in CLASSES:
        t = sum(mix[c].values())
        print("  %-16s %6d (%.2f)  %s" % (c, t, t / max(orders, 1), ", ".join(
            "%s %.2f" % (kname, v / max(t, 1)) for kname, v in mix[c].most_common())))


if __name__ == "__main__":
    main(sys.argv[1:])
