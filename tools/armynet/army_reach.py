#!/usr/bin/env python3
"""Where the army stands against its costliest buildings (the Fable session 11-30: half the buildings players lost in
team games were out of reach on position alone). Every 30 s from minute 3, per side: its three costliest buildings
(finished or building), and the share of its armed mobile metal whose straight-line travel time (distance over its
speed) to the nearest of them is within 30 s and within 60 s; and the metal-weighted median travel time. Players (all
recordings, 1v1 and team games apart) against our games (own-games sets: G2's seat and the rules army's).

    python tools/armynet/army_reach.py [--games N] [--workers 3]
"""
import sys
from collections import defaultdict
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import find_games  # noqa: E402
from lab_exposure import Rec, own_sets  # noqa: E402
from train import ROOTS  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "runtime" / "armynet" / "army-reach.txt"
BANDS = ((3, 8), (8, 15), (15, 25), (25, 99))


def side_rows(job):
    p, seats = job
    try:
        r = Rec(p)
        spd = np.zeros(len(r.metal))
        for row in np.load(p)["defs"]:
            spd[int(row[0])] = max(float(row[4]), 1.0)
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return []
    teams = [t for t in r.ally_of if t >= 0]
    duel = len(np.unique(r.team[r.team >= 0])) <= 2
    if seats is None:   # a recording: every player seat
        seats = [(t, "players 1v1" if duel else "players teams") for t in teams if not r.is_ai.get(t, False)]
    out = []
    sframes = np.unique(r.f[r.static_row])
    for fr in sframes[sframes >= 5400]:
        lo, hi = np.searchsorted(r.f, fr, "left"), np.searchsorted(r.f, fr, "right")
        u, d, tm = r.u[lo:hi], r.d[lo:hi], r.team[lo:hi]
        st, ar = r.static_row[lo:hi], r.army_row[lo:hi]
        for t, label in seats:
            b = np.flatnonzero(st & (tm == t))
            a = np.flatnonzero(ar & (tm == t))
            if len(b) == 0 or len(a) == 0:
                continue
            top = b[np.argsort(-r.metal[d[b]], kind="stable")[:3]]
            bx, bz = u[top, 4], u[top, 5]
            dist = np.min(np.hypot(u[a, 4][:, None] - bx[None], u[a, 5][:, None] - bz[None]), axis=1)
            tt = dist / spd[d[a]]
            m = r.metal[d[a]]
            if m.sum() <= 0:   # armed units with no metal value (some recordings' defs): no share to take
                continue
            o = np.argsort(tt)
            med = float(tt[o][np.searchsorted(np.cumsum(m[o]), m.sum() / 2.0)])
            out.append((label, fr / 1800.0, float(m[tt <= 30].sum() / m.sum()), float(m[tt <= 60].sum() / m.sum()), med,
                        float(m.sum())))
    return out


def main(a):
    import yield_guard
    yield_guard.start()
    jobs = []
    ps = find_games(ROOTS)
    if "--games" in a:
        ps = ps[:int(a[a.index("--games") + 1])]
    jobs += [(p, None) for p in ps]
    jobs += [(p, [(t, lab) for t, lab in seats if lab in ("G2", "rules")]) for p, seats in own_sets().items()]
    rows = []
    with Pool(int(a[a.index("--workers") + 1]) if "--workers" in a else 3) as pool:
        yield_guard.track(pool)
        for i, rs in enumerate(pool.imap_unordered(side_rows, jobs, chunksize=1)):
            rows.extend(rs)
            if (i + 1) % 200 == 0:
                print("games %d of %d" % (i + 1, len(jobs)), flush=True)
    by = defaultdict(list)
    for lab, minute, s30, s60, med, m in rows:
        for lo, hi in BANDS:
            if lo <= minute < hi:
                by[(lab, lo)].append((s30, s60, med))
    labels = ("players 1v1", "players teams", "G2", "rules")
    out = ["army within reach of its three costliest buildings (straight-line travel at each unit's speed), every 30 s "
           "from minute 3; mean share of armed mobile metal within 30 s / 60 s, median travel time (s), n side-moments",
           "%-14s " % "" + "  ".join("%-24s" % ("min %d-%d" % (lo, hi) if hi < 99 else "min %d+" % lo) for lo, hi in BANDS)]
    for lab in labels:
        cells = []
        for lo, _hi in BANDS:
            v = by.get((lab, lo))
            cells.append("%.2f / %.2f %4.0fs n%-5d" % (np.mean([x[0] for x in v]), np.mean([x[1] for x in v]),
                                                     np.median([x[2] for x in v]), len(v)) if v else "%-24s" % "-")
        out.append("%-14s " % lab + "  ".join(cells))
    OUT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main(sys.argv[1:])
