#!/usr/bin/env python3
"""History inputs, serve's path against training's (todo/armynet-objectives.md 'History inputs', step 2): a recording
played through serve's own bookkeeping second by second -- recent rows plus the folded store (data.fold_history /
history_rows), Game.live, history.Live -- against history.inputs_at on the cache. The recording samples buildings every
10 s; the bridge sends them every state, so each second's buildings are the last 10-s sample stamped with that second.
The K line is replaced by the recording's own totals (history.deaths and history.damage, as the cache's), so this
checks everything but the K line, which the smoke game checked against BARAI_DEATH.

    BARAI_ABSENT=1 python tools/armynet/history_parity.py [--games 3] [--seconds 900] [<game.npz> ...]
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ABSENT_ON, RECENT_S, STEP, Game, absence_ctx, absent_of, find_games, fold_history, history_rows  # noqa: E402
import history  # noqa: E402
from train import ROOTS  # noqa: E402


def one(p, seconds):
    z = np.load(p)
    g = Game(p)
    cache = history.cache_path(p)
    if not cache.exists():
        print("%s: no cache" % Path(p).name)
        return
    c = np.load(cache)
    t = sorted({t for t, _f in g.examples})[0]
    k = g.allies.index(g.ally_of[t])
    ally_of, my_ally = g.ally_of, g.ally_of[t]
    ev = history.deaths(g, t, k)
    dm = sorted(history.damage(g, t))
    u = z["units"]
    u = u[np.argsort(u[:, 0], kind="stable")]
    defs = z["defs"]
    static_defs = np.array(sorted(int(r[0]) for r in defs if int(r[1]) == 0), np.int64)
    is_static = np.isin(u[:, 2].astype(np.int64), static_defs)
    actx = absence_ctx(defs, z["teams"], z["allies"]) if ABSENT_ON else None
    store, recent = {}, []
    lv = history.Live(t)
    tot = np.zeros(len(history.TOTALS))
    ie = idm = 0
    worst, at = 0.0, 0
    last_static = None
    end = min(int(u[:, 0].max()), seconds * 30)
    for f in range(30, end + 1, 30):
        # serve reads a state every STEP (10) frames: every recorded mover sample, not one a second (a unit seen only
        # between seconds is remembered by serve and by training alike)
        for fs in range(f - 30 + STEP, f + 1, STEP):
            mob = u[(u[:, 0] == fs) & ~is_static]
            srows = u[(u[:, 0] == fs - fs % 300) & is_static]
            if len(srows):
                last_static = srows[np.array([ally_of.get(int(x), -9) == my_ally for x in srows[:, 3]], bool)]
            # our buildings every state (the bridge sends them every state); theirs at their recorded 10-s samples
            # only, as parity.py does. The bridge sends visible enemy buildings every state, which a recording cannot
            # reproduce: stamping them forward between samples was tried (11-30) and differs more, either way
            st = last_static.copy() if last_static is not None else u[:0]
            st[:, 0] = fs
            foe_st = u[(u[:, 0] == fs) & is_static]
            foe_st = foe_st[np.array([ally_of.get(int(x), -9) != my_ally for x in foe_st[:, 3]], bool)]
            recent.append(np.concatenate([mob, st, foe_st]))
            while len(recent) > 1 and (not len(recent[0]) or recent[0][0, 0] < fs - RECENT_S * 30):
                fold_history(store, recent.pop(0), len(z["allies"]), actx)
        units = history_rows(store, np.concatenate(recent), f, static_defs)
        live = Game.live(units, defs, z["map"], z["allies"], z["teams"], z["spots"], z["heights"],
                         names=z["def_names"] if "def_names" in z.files else None, absent=absent_of(store))
        while ie < len(ev) and ev[ie][0] <= f:
            tot[ev[ie][1]] += ev[ie][2]
            if ev[ie][3] >= 0:
                lv.dead.add(ev[ie][3])
            ie += 1
        while idm < len(dm) and dm[idm][0] <= f:
            tot[4] += dm[idm][1]
            idm += 1
        lv.totals = tot.copy()
        lv.k_seen = True
        eco = g.eco_b_at(t, f) if hasattr(g, "eco_r") else None
        lv.update(live, f, eco)
        if (f // 30) % 60 == 0:
            a = lv.inputs()
            b = history.inputs_at(c["rows_%d" % t], c["tail_%d" % t], f)
            d = np.abs(a - b)
            if d.max() > worst:
                worst, at = float(d.max()), f
            names = history.TOTALS + history.LEVELS
            ra, rb = lv.ser.rows[-1], c["rows_%d" % t][f // 30 - 1]
            off = ["%s %.4g/%.4g" % (names[j], ra[j], rb[j]) for j in range(len(names))
                   if abs(ra[j] - rb[j]) > 1e-3 * max(1.0, abs(rb[j]))]
            rows_a = np.array(lv.ser.rows)
            rows_b = c["rows_%d" % t][:f // 30][-len(rows_a):]
            rows_off = int((np.abs(rows_a - rows_b) > 1e-3 * np.maximum(1.0, np.abs(rows_b))).any(1).sum())
            nm_in = history.input_names()
            top = np.argsort(-d)[:4]
            print("  %s t%d %2d min: max |serve - cache| %.4f, inputs differing > 1e-3: %d of %d (top: %s); series "
                  "off now (serve/cache): %s; kept rows differing: %d of %d" % (
                      Path(p).stem[:26], t, f // 1800, d.max(), int((d > 1e-3).sum()), len(d),
                      ", ".join("%s %.3g/%.3g" % (nm_in[j], a[j], b[j]) for j in top if d[j] > 1e-3) or "-",
                      ", ".join(off) or "none", rows_off, len(rows_a)), flush=True)
    print("%s: worst %.4f at minute %.1f" % (Path(p).name, worst, at / 1800.0), flush=True)


def main(a):
    ps = [x for x in a if x.endswith(".npz")]
    if not ps:
        ps = [p for p in find_games(ROOTS) if history.cache_path(p).exists()][:int(a[a.index("--games") + 1])
                                                                            if "--games" in a else 3]
    for p in ps:
        one(p, int(a[a.index("--seconds") + 1]) if "--seconds" in a else 900)


if __name__ == "__main__":
    main(sys.argv[1:])
