#!/usr/bin/env python3
"""E5's baseline table and its checks (the Fable session 11-29; design in todo/armynet-objectives.md, E5).

Per player state (every 30 s from minute 3 of every sidecar game): R = Game.e5_r, (the 180-s trade minus our
buildings the enemy killed, by metal) over our income x 180 s. Baseline = mean R per (3-min bin, log2 income band, a
build of 60 s income or more in progress, threat band: enemy armed metal near our buildings), a cell under 20 states
falling back to the same cell over all threat bands; A = (R - baseline) / spread of R in that cell. Reports the share of states
with such a build and its fate, the building losses, the weights' effective sample size, A's correlation 30 s apart;
writes runtime/armynet/e5-table.json (BARAI_E5 reads it in training).

    BARAI_ECO=1 python tools/armynet/e5_table.py [--games N] [--workers 4]
"""
import json
import math
import sys
from collections import defaultdict
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO, Game, find_games  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "runtime" / "armynet" / "e5-table.json"
TXT = REPO / "runtime" / "armynet" / "e5-table.txt"
H = 180 * 30


def side_at(g, a, fr):
    s = g.sides[a]
    i = int(np.searchsorted(s[:, 0], fr, "right")) - 1
    return s[max(i, 0)]


def build_fate(g, team, n, f, inc):
    """(cost of the costliest qualifying build in progress, 1 if it lived / 0 if dead or unfinished at +180 s), or None."""
    now = n[(n[:, 0] == f // 30 * 30) & (n[:, 4] < 1.0)]
    best = None
    for row in now:
        d = int(row[1])
        if not 0 <= d < len(g.d_metal):
            continue
        c = float(g.d_metal[d])
        if c >= 60.0 * inc and (best is None or c > best[0]):
            best = (c, d, float(row[2]), float(row[3]))
    if best is None:
        return None
    c, d, x, z = best
    sel = (g.uteam == team) & (g.udef == d) & (g.frames > f) & (g.frames <= f + H)
    u = g.units[sel]
    done = u[(np.hypot(u[:, 4] - x, u[:, 5] - z) < 64) & (u[:, 9] >= 1.0)]
    if len(done):
        alive = g.units[(g.units[:, 1] == done[0, 1]) & (g.frames >= f + H - 600)]
        return c, 1.0 if len(alive) else 0.0
    return c, 0.0


def game_rows(p):
    try:
        g = Game(p, rng=np.random.default_rng(0))
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return []
    if len(getattr(g, "sides", {})) < 2:
        return []
    last = min(float(s[-1, 0]) for s in g.sides.values())
    rows = []
    for team in g.eco_r:
        if g.ally_of.get(team) not in g.sides or g.is_ai.get(team, False):
            continue
        n = g.eco_n.get(team)
        for f in range(5400, int(last) - H, 900):
            r = g.e5_r(team, f)
            if r is None:
                continue
            R, key = r
            inc = max(float(g.eco_b_at(team, f)[0]), 1.0)
            fate = build_fate(g, team, n, f, inc) if key.split(",")[2] == "1" and n is not None else None
            lost = g._e5_lost(team)
            bl = float(lost[(lost[:, 0] > f) & (lost[:, 0] <= f + H), 1].sum()) if len(lost) else 0.0
            rows.append((str(p), team, f, key, -1 if fate is None else fate[1], R, bl / (inc * 180.0)))
    return rows


def main(a):
    if not ECO:
        raise SystemExit("run with BARAI_ECO=1")
    ps = eco_games(find_games([a[i + 1] for i, x in enumerate(a) if x == "--roots"] or ROOTS))
    if "--games" in a:
        ps = ps[:int(a[a.index("--games") + 1])]
    rows = []
    import yield_guard
    yield_guard.start()
    with Pool(int(a[a.index("--workers") + 1]) if "--workers" in a else 4) as pool:
        yield_guard.track(pool)
        for i, rs in enumerate(pool.imap(game_rows, ps, chunksize=1)):
            rows.extend(rs)
            if (i + 1) % 100 == 0:
                print("games %d of %d, states %d" % (i + 1, len(ps), len(rows)), flush=True)
    cells = defaultdict(list)
    for r in rows:
        cells[r[3]].append(r[5])
        cells["c:" + r[3].rsplit(",", 1)[0]].append(r[5])
    table = {k: (float(np.mean(v)), float(np.std(v)) + 1e-3, len(v)) for k, v in cells.items()}

    def cell(k):  # as Game.e5_weight: a sparse cell falls back to the same cell over every threat band
        c = table.get(k)
        return c if c is not None and c[2] >= 20 else table["c:" + k.rsplit(",", 1)[0]]
    A = np.array([(r[5] - cell(r[3])[0]) / cell(r[3])[1] for r in rows])
    A0 = np.array([(r[5] - table["c:" + r[3].rsplit(",", 1)[0]][0]) / table["c:" + r[3].rsplit(",", 1)[0]][1]
                   for r in rows])
    tb = np.array([int(r[3].rsplit(",", 1)[1]) for r in rows])
    Rr = np.array([r[5] for r in rows])
    band_lines = ["threat band (enemy armed metal within 1,500 of our buildings: 0 none, then log2 over 300):"]
    for b_ in range(7):
        m = tb == b_
        if m.any():
            band_lines.append("  band %d: %5.1f%% of states, R mean %+.3f, mean A without the band %+.3f" % (
                b_, 100 * m.mean(), Rr[m].mean(), A0[m].mean()))
    band_lines.append("states on a sparse cell (n < 20, coarse fallback): %.1f%%" % (
        100 * np.mean([table.get(r[3], (0, 0, 0))[2] < 20 for r in rows])))
    w = np.exp(0.5 * np.clip(A, -2, 2))
    ess = w.sum() ** 2 / (w ** 2).sum() / len(w)
    byst = {(r[0], r[1], r[2]): a_ for r, a_ in zip(rows, A)}
    pairs = [(v, byst[(k[0], k[1], k[2] + 900)]) for k, v in byst.items() if (k[0], k[1], k[2] + 900) in byst]
    ac = float(np.corrcoef(np.array(pairs).T)[0, 1]) if len(pairs) > 2 else float("nan")
    flag = np.array([r[3].split(",")[2] == "1" for r in rows])
    fate = np.array([r[4] for r in rows])
    R = np.array([r[5] for r in rows])
    BL = np.array([r[6] for r in rows])
    out = ["E5 table: %d player states, %d games, %d cells" % (len(rows), len({r[0] for r in rows}), len(table)),
           "build of 60 s income or more in progress: %.1f%% of states; of those dead or unfinished at +180 s %.1f%%"
           % (100 * flag.mean(), 100 * np.mean(fate[flag] == 0) if flag.any() else 0),
           "buildings of ours killed in the 180 s: in %.1f%% of states; their metal over income x 180 s: mean %.3f, "
           "p95 %.3f" % (100 * np.mean(BL > 0), BL.mean(), np.percentile(BL, 95)),
           "R ((trade - buildings killed) / income x 180 s): median %.3f, p5 %.3f, p95 %.3f" % (
               np.median(R), np.percentile(R, 5), np.percentile(R, 95)),
           "weights exp(0.5 clip(A,-2,2)): mean %.3f, min %.3f, max %.3f, effective sample share %.3f" % (
               w.mean(), w.min(), w.max(), ess),
           "A correlation 30 s apart (same side): %.3f over %d pairs" % (ac, len(pairs))] + band_lines
    OUT.write_text(json.dumps(table))
    TXT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main(sys.argv[1:])
