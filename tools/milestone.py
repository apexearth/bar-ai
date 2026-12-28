#!/usr/bin/env python3
"""The numbers to read beside a set of test games (the 16 against BARb easy at the end of a run): army, full bank, labs, builders, walls; ours by group, against players' 1v1s.

    python tools/milestone.py <group>=<game,game,...> ... [--players 20] [--maps Isidis,Comet]     (games of G:/bar-ai-archive/native-smoke; a missing recording is made first)

Middle side of each group for minutes 5-10 and 10-15, and a line of means at minute 15. Sides that did not last to the end of a stretch are left out of it: read "sides" too."""
import glob
import json
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SMOKE, VIEWS, M = Path("G:/bar-ai-archive/native-smoke"), Path("G:/bar-ai-archive/views-full"), 60 * ex.FPS
PARTS = ((5, 10), (10, 15))
NOTHING = ("speed ground_dps aa_dps sea_dps sub_dps emp_dps manual_dps buildpower metal_make metal_extract energy_make wind tidal convert_e metal_store energy_store radar sonar jam "
           "stock_damage intercept_range shield_radius factory").split()


def ours(name):
    """(view, our seats) of a test game; its recording and view are made if missing."""
    d = SMOKE / name
    if not glob.glob(str(d / "view-full/*.npz")):
        import game_view as gv
        demo = next(d.glob("*.sdfz"))
        subprocess.run([sys.executable, str(Path(__file__).parent / "replay_orders.py"), "one", str(demo), str(d / "rec-full" / demo.stem)], check=True, capture_output=True)
        gv.view_one((d / "rec-full" / demo.stem, None, 0, False, str(d / "view-full")))
    seats = [i for i, t in enumerate(json.load(open(d / "result.json"))["teams"]) if t["shortName"] == "BARLearned"]
    return glob.glob(str(d / "view-full/*.npz"))[0], seats


def one(a):
    """Per side: (rows of the two stretches, the row at minute 15 or None)."""
    path, seats = a
    g = ex.Game(path)
    R, c = g.raw, ex.STAT_NAMES.index
    metal, bp, moves, fac, com = R[:, c("metal")], R[:, c("buildpower")], R[:, c("speed")] > 0, R[:, c("factory")] > 0, R[:, c("commander")] > 0
    army, con = moves & (bp <= 0) & (R[:, c("ground_dps")] > 0), moves & (bp > 0) & ~com
    wall = (sum(R[:, c(k)] for k in NOTHING) == 0) & (R[:, c("health")] > 20 * metal) & (metal > 0) & (R[:, c("foot_x")] <= 4)
    out = []
    for t in seats if seats is not None else g.players():
        e = g.econ[g.econ[:, 1] == t]
        if not len(e):
            continue
        f, end, rows = g.fin[g.fin[:, 3] == t], e[-1, 0], []
        for lo, hi in PARTS:
            if end < hi * M:
                continue
            q, u = e[(e[:, 0] > lo * M) & (e[:, 0] <= hi * M)], f[(f[:, 0] > lo * M) & (f[:, 0] <= hi * M), 2].astype(int)
            labs, on, mine = [], 0, []
            for s in range(lo * M + M // 2, hi * M, M // 2):
                w = g.snapshot(s)
                w = w[w[:, 3] == t]
                d, done = w[:, 2].astype(int), w[:, 9] >= 1
                L, young = w[fac[d] & done], w[~done & moves[d]]
                labs.append(len(L))
                on += sum(np.hypot(young[:, 4] - x[4], young[:, 5] - x[5]).min(initial=1e9) < 80 for x in L)
                mine.append((con[d] & done).sum())
            made = q[:, 5].sum()
            rows.append((lo, made / (hi - lo) / 60, 100 * metal[u[army[u]]].sum() / max(made, 1), 100 * np.mean(q[:, 2] > .9 * q[:, 3]), 100 * np.mean(q[:, 7] < .05 * q[:, 8]),
                         np.mean(labs), 100 * on / max(sum(labs), 1), np.mean(mine)))
        last = None
        if end >= 15 * M:
            f, d = f[f[:, 0] <= 15 * M, 2].astype(int), g.dead[(g.dead[:, 3] == t) & (g.dead[:, 0] <= 15 * M)]
            foe = d[(d[:, 6] >= 0) & (d[:, 6] != t), 2].astype(int)
            last = (fac[f].sum(), con[f].sum(), con[foe].sum(), wall[f].sum(), com[d[:, 2].astype(int)].sum())
        out.append((rows, last))
    return out


def main():
    a, n, maps = sys.argv[1:], 20, "Isidis,Comet"
    for k in ("--players", "--maps"):
        if k in a:
            i = a.index(k)
            n, maps = (int(a[i + 1]), maps) if k == "--players" else (n, a[i + 1])
            del a[i:i + 2]
    sets = [(x.split("=")[0], [ours(y) for y in x.split("=")[1].split(",") if y]) for x in a]
    P = [x.strip() for x in open("G:/bar-ai-archive/models/ones1/games.txt", encoding="utf-8") if any(m in x for m in maps.split(","))]
    sets.append(("players", [(str(VIEWS / x), None) for x in P[::max(len(P) // max(n, 1), 1)][:n]]))
    with ProcessPoolExecutor(4) as pool:
        for name, S in sets:
            got = [s for r in pool.map(one, S) for s in r]
            print("%s: %d games, %d sides" % (name, len(S), len(got)))
            for lo, hi in PARTS:
                q = np.array([r for rows, _ in got for r in rows if r[0] == lo])
                if len(q):
                    print("  min %2d-%2d, %2d sides | metal a second %3.0f | army %2.0f%% of it | bank full %2.0f%% | energy empty %2.0f%% | labs %.1f, making a unit %2.0f%% | constructors %.0f" % (
                        lo, hi, len(q), *np.median(q[:, 1:], 0)))
            z = np.array([x for _, x in got if x], float)
            if len(z):
                print("  by min 15, %2d sides, mean | labs finished %.1f | constructors made %.1f, killed %.1f | walls %.0f | commanders lost %.1f" % (len(z), *z.mean(0)))


if __name__ == "__main__":
    main()
