#!/usr/bin/env python3
"""What our free armed units near an extractor of ours were told to do when it died (the Fable session 11-29: in 9d
the extractors died with free units near; what were they doing instead of answering?). From own-games recordings:
for each extractor of the model seat killed by the enemy (gone with a hit from the other side in its last 30 s), our
armed mobile units within NEAR_R of it in the 30 s before; each one's last order before the death, by kind and by
where it was aimed: answering (within NEAR_R of that extractor), toward their side, toward ours, elsewhere; or no
order in the last 60 s.
    python tools/armynet/mex_answer.py <run log with 'seed N model tK ... <match dir>' lines> [--npz-root DIR]
The npz of each game is looked up as <npz root>/<match name>/<match name>.npz (default runtime/armynet/own-games/<set>).
"""
import re
import sys
from collections import Counter
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import Game  # noqa: E402

NEAR_R = 1000.0
WINDOW = 30 * 30
IDLE_F = 60 * 30
MEX = re.compile(r"(mex|moho)", re.I)
KIND = {0: "stop", 1: "move", 2: "fight", 3: "attack", 4: "area attack", 5: "patrol"}
CLS_COM = 2


def starts(g):
    out = {}
    com = g.ucls == CLS_COM
    for t in np.unique(g.uteam[com]):
        m = com & (g.uteam == t)
        j = int(np.argmin(g.frames[m]))
        out.setdefault(int(g.ally_of.get(int(t), -9)), (float(g.units[m][j, 4]), float(g.units[m][j, 5])))
    return out


def read(path, team, tally, kinds, ages):
    g = Game(path, rng=np.random.default_rng(0))
    z = np.load(path)
    ally = g.ally_of.get(team, -9)
    st = starts(g)
    other = [a for a in st if a != ally]
    if ally not in st or not other:
        return 0
    ox, oz = st[ally]
    tx_, tz_ = st[other[0]]
    ax, az = tx_ - ox, tz_ - oz
    n2 = max(ax * ax + az * az, 1.0)
    axis = lambda x, z_: ((x - ox) * ax + (z_ - oz) * az) / n2  # noqa: E731
    team_of = dict(zip(g.uid.tolist(), g.ually.tolist()))
    b = (g.ucls == 0) & (g.ually == ally)
    mex_rows = b & np.array([bool(MEX.search(g.d_names.get(int(d), ""))) for d in g.udef], bool)
    uq, last = np.unique(g.uid[mex_rows][::-1], return_index=True)
    lastf = g.frames[mex_rows][::-1][last]
    pos = {int(u): (float(g.units[mex_rows][::-1][i, 4]), float(g.units[mex_rows][::-1][i, 5]))
           for u, i in zip(uq, last)}
    hits = z["hits"]
    hit_by = {}
    for f, at, v, _d in hits:
        if team_of.get(int(at), -9) not in (-9, ally) and int(v) in pos:
            hit_by.setdefault(int(v), []).append(int(f))
    end = int(g.frames.max())
    dec = g.decisions
    mine = dec[np.array([g.ally_of.get(int(t), -9) == ally for t in dec[:, 2]], bool)] if len(dec) else dec
    order = np.lexsort((mine[:, 0], mine[:, 3])) if len(mine) else np.zeros(0, np.int64)
    mine = mine[order]
    by_uid = {}
    if len(mine):
        us = mine[:, 3].astype(np.int64)
        cuts = (np.flatnonzero(np.diff(us)) + 1).tolist()
        for a, b_ in zip([0] + cuts, cuts + [len(us)]):
            by_uid[int(us[a])] = mine[a:b_]
    deaths = 0
    for u, lf in zip(uq.tolist(), lastf.tolist()):
        hf = hit_by.get(u)
        if lf >= end - 300 or not hf or max(hf) < lf - 900:
            continue
        df = lf + 150
        deaths += 1
        mx, mz = pos[u]
        near = set()
        for f in range(max(df - WINDOW, 0), df + 1, 300):
            rows = g.rows_near(f)
            sel = rows[(g.ually[rows] == ally) & (g.ucls[rows] != 0) & (g.d_g[g.udef[rows]] > 0)
                       & (g.d_speed[g.udef[rows]] > 0)]
            d = np.hypot(g.units[sel, 4] - mx, g.units[sel, 5] - mz)
            near |= set(g.uid[sel[d <= NEAR_R]].tolist())
        for v in near:
            o = by_uid.get(int(v))
            prior = o[o[:, 0] <= df] if o is not None else None
            if prior is None or not len(prior) or df - prior[-1, 0] > IDLE_F:
                tally["no order in 60 s"] += 1
                continue
            r = prior[-1]
            kinds[KIND.get(int(r[4]), str(int(r[4])))] += 1
            ages.append((df - r[0]) / 30.0)
            px, pz = float(r[5]), float(r[6])
            if px < 0:
                tally["an order with no point (stop, attack on a unit)"] += 1
            elif np.hypot(px - mx, pz - mz) <= NEAR_R:
                tally["answering (aimed within 1,000)"] += 1
            else:
                rows = g.rows_near(int(r[0]))
                hv = rows[g.uid[rows] == v]
                ux, uz = (float(g.units[hv[0], 4]), float(g.units[hv[0], 5])) if len(hv) else (mx, mz)
                dv = axis(px, pz) - axis(ux, uz)
                tally["toward their side" if dv > 0.05 else "toward ours" if dv < -0.05 else "elsewhere, sideways"] += 1
    return deaths


def main(a):
    log = Path(a[0])
    root = Path(a[a.index("--npz-root") + 1]) if "--npz-root" in a else None
    tally, kinds, ages = Counter(), Counter(), []
    games = deaths = 0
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
        deaths += read(npz, team, tally, kinds, ages)
    n = sum(tally.values())
    print("%s: %d games, %d extractors of ours killed by the enemy, %d unit-cases (our armed mobiles within 1,000 "
          "in the 30 s before)" % (log.name, games, deaths, n))
    for k, v in tally.most_common():
        print("  %-48s %5d  %.2f" % (k, v, v / max(n, 1)))
    print("  last order kinds: " + ", ".join("%s %d" % kv for kv in kinds.most_common()))
    if ages:
        print("  age of that last order: median %.0f s, mean %.0f s" % (float(np.median(ages)), float(np.mean(ages))))


if __name__ == "__main__":
    main(sys.argv[1:])
