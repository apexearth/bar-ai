#!/usr/bin/env python3
"""BAR's own statistics screen (luaui/include/teamstats_model.lua), worked out from recordings: a side of ours against
players' at the same minutes (12-23).

    python tools/side_stats.py players <save.json> <list of view names> [n]     10 / 50 / 90% of up to n games' sides
    python tools/side_stats.py show <save.json> <view.npz> ...                  ours: median, and how many sides are outside

By span of minutes, per side: metal value standing at its end (army, air, defence, economy, labs, builders and nano
turrets, the rest), enemy value killed and own value lost to the enemy in it, metal and energy made in it, the share of build
power with no order, constructors and labs with none, extractors at its end, and how far forward the army stands (0 own
start, 1 the enemy's). Damage is not recorded, so fights are read by value alone.
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

SPANS = ((0, 3), (3, 6), (6, 8), (8, 10))
I = ex.STAT_NAMES.index
NAMES = ["army value", "air value", "defence value", "economy value", "lab value", "builder value", "other value",
         "killed value", "lost value", "metal made", "energy made", "build power idle %", "cons idle %", "labs idle %",
         "extractors", "army forward %"]


def side(g, t):
    raw = g.raw.astype(np.float64)
    c = lambda n: raw[:, I(n)]      # noqa: E731
    still, bp, com, fac, gun = c("speed") <= 0, c("buildpower") > 0, c("commander") > 0, c("factory") > 0, c("ground_dps") > 0
    air = (c("fly") > 0) & ~bp
    army = ~still & (gun | (c("aa_dps") > 0)) & ~bp & ~com & ~air
    mex = c("metal_extract") > 0
    eco = still & ~fac & ~bp & (mex | (c("energy_make") > 0) | (c("wind") > 0) | (c("tidal") > 0) | (c("convert_e") > 0)
                                | (c("energy_upkeep") < 0) | (c("metal_make") > 0) | (c("metal_store") > 0) | (c("energy_store") > 0))
    guns = still & ~eco & (gun | (c("aa_dps") > 0))
    build = bp & ~fac & ~com
    groups = [army, air, guns, eco, fac, build]
    groups.append(~np.any(groups, axis=0) & ~com)
    cost = c("metal")
    end = min(int(g.ufr.max()), g.gave_up.get(t, 10 ** 9))
    foe = [s for s in g.start if g.ally_of(s) != g.ally_of(t)]
    own, his = np.array(g.start[t], float), np.array(g.start[foe[0]], float)
    way = his - own
    dead, ec = g.dead, g.econ[g.econ[:, 1] == t]
    out = {}
    for a, b in SPANS:
        lo, hi = a * 1800, b * 1800
        if hi > end + 300:
            continue
        s = g.snapshot(hi - 1)
        s = s[(s[:, 3] == t) & (s[:, 9] >= 1)]
        d = s[:, 2].astype(int)
        row = [float(cost[d[m[d]]].sum()) for m in groups]
        w = (dead[:, 0] >= lo) & (dead[:, 0] < hi)
        dd = dead[:, 2].astype(int)
        ours = dead[:, 3] == t
        by = dead[:, 6]
        row += [float(cost[dd[w & ~ours & (by == t)]].sum()), float(cost[dd[w & ours & np.isin(by, foe)]].sum())]
        e = ec[(ec[:, 0] >= lo) & (ec[:, 0] < hi)]
        row += [float(e[:, 5].mean() * (b - a) * 60), float(e[:, 10].mean() * (b - a) * 60)] if len(e) else [np.nan] * 2
        idle, cons, labs = [], [], []
        for f in range(lo + 450, hi, 450):
            q = g.snapshot(f)
            q = q[(q[:, 3] == t) & (q[:, 9] >= 1)]
            k = q[:, 2].astype(int)
            no = q[:, 11] == -1
            for j in np.nonzero(bp[k] & still[k])[0]:      # a lab's and a nano turret's work is in its queue, never in its row
                n = g.queue_at(int(q[j, 1]), f)
                no[j] = n is None or n < 0 or g.queues[n][2] == 0
            p = c("buildpower")[k]
            if p.sum() > 0:
                idle.append((p * no).sum() / p.sum())
            for m, to in ((build & ~still, cons), (fac, labs)):
                if m[k].any():
                    to.append(no[m[k]].mean())
        row += [100 * float(np.mean(x)) if x else np.nan for x in (idle, cons, labs)]
        row.append(float(mex[d].sum()))
        m = army[d]
        row.append(100 * float(np.average(((s[m][:, 4:6] - own) @ way) / (way @ way), weights=cost[d[m]])) if m.any() else np.nan)
        out["%d-%d" % (a, b)] = row
    return out


def game(p):
    try:
        g = ex.Game(p)
        return Path(p).name, [side(g, t) for t in g.players()]
    except (KeyError, ValueError, IndexError) as e:
        return Path(p).name, "%s: %s" % (type(e).__name__, e)


def run(paths):
    with ProcessPoolExecutor(4) as p:
        got = list(p.map(game, paths))
    for n, s in got:
        if isinstance(s, str):
            print("left out", n, s)
    return [x for _, s in got if not isinstance(s, str) for x in s]


def main(a):
    if a[0] == "players":
        names = [x.strip() for x in open(a[2]) if x.strip()][:int(a[3]) if len(a) > 3 else 60]
        sides = run([str(ex.VIEWS / n) if "/" not in n else n for n in names])
        Path(a[1]).write_text(json.dumps(sides))
        return print(len(sides), "sides ->", a[1])
    ref, ours = json.loads(Path(a[1]).read_text()), run(a[2:])
    for b in SPANS:
        k = "%d-%d" % b
        R, O = np.array([s[k] for s in ref if k in s]), np.array([s[k] for s in ours if k in s])
        if not len(R) or not len(O):
            continue
        print("minutes %s: players %d sides (10 / 50 / 90%%), ours %d" % (k, len(R), len(O)))
        for i, n in enumerate(NAMES):
            r, o = R[:, i][~np.isnan(R[:, i])], O[:, i][~np.isnan(O[:, i])]
            if len(r) and len(o):
                lo, mid, hi = np.percentile(r, (10, 50, 90))
                print("  %-20s %7.0f %7.0f %7.0f | ours %7.0f   below %d above %d of %d" % (n, lo, mid, hi, np.median(o), (o < lo).sum(), (o > hi).sum(), len(o)))


if __name__ == "__main__":
    main(sys.argv[1:])
