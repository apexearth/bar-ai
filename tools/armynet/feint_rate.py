#!/usr/bin/env python3
"""How often is a closing enemy group a real attack? (the Fable session 11-30: sizing the defend answer by the chance
the attack is real.) Every 10 s from minute 3, per side: a costly building of ours (60 s of our income and 300 metal or
more) with enemy armed mobile metal within 1,500 of at least 300 and up by a quarter or more on 20 s earlier (closing;
as at_risk.py). Real: an enemy unit hits that building within the next 60 s; otherwise a feint (it turned away or
held off). By the group's distance then (its metal-weighted mean distance to the building: under 600, 600-1,000,
1,000-1,500) and its size against the building's cost (under 1, 1-3, over 3). One moment per building per minute.
Players (all recordings, 1v1 and teams apart) and our games (G2's seat, the rules army's). Writes the table and
runtime/armynet/feint-rate.json (P(real) by distance band and size band, all players), which defend.py reads.

    python tools/armynet/feint_rate.py [--games N] [--workers 2]
"""
import json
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
OUT = REPO / "runtime" / "armynet" / "feint-rate.txt"
JSON = REPO / "runtime" / "armynet" / "feint-rate.json"
RISK_R, MIN_FOE, HIT_S = 1500.0, 300.0, 60
D_BANDS = ((0, 600), (600, 1000), (1000, 1500))
S_BANDS = ((0, 1), (1, 3), (3, 1e9))


def band(v, bands):
    for i, (lo, hi) in enumerate(bands):
        if lo <= v < hi:
            return i
    return len(bands) - 1


def side_rows(job):
    p, seats = job
    try:
        r = Rec(p)
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return []
    if not len(r.f):
        return []
    teams = [t for t in r.ally_of if t >= 0]
    duel = len(np.unique(r.team[r.team >= 0])) <= 2
    if seats is None:
        seats = [(t, "players 1v1" if duel else "players teams") for t in teams if not r.is_ai.get(t, False)]
    hits = r.hits[np.argsort(r.hits[:, 0])] if len(r.hits) else r.hits
    out, seen = [], set()
    sframes = np.unique(r.f[r.static_row])
    ally_arr = np.array([r.ally_of.get(int(t), -9) for t in r.team])
    for fr in sframes[(sframes >= 5400) & (sframes <= r.end - HIT_S * 30)]:
        lo, hi = np.searchsorted(r.f, fr, "left"), np.searchsorted(r.f, fr, "right")
        p0 = np.searchsorted(r.f, fr - 600, "left")
        p1 = np.searchsorted(r.f, r.f[p0] if p0 < len(r.f) else fr, "right")
        u, d, tm, al = r.u[lo:hi], r.d[lo:hi], r.team[lo:hi], ally_arr[lo:hi]
        for t, label in seats:
            a = r.ally_of[t]
            own_b = r.static_row[lo:hi] & (tm == t)
            inc = float(r.inc[d[own_b & (u[:, 9] >= 1.0)]].sum())
            big = np.flatnonzero(own_b & (r.metal[d] >= max(60.0 * inc, 300.0)))
            if not len(big):
                continue
            foe = r.army_row[lo:hi] & (al != a) & (al >= 0)
            fx, fz, fm = u[foe, 4], u[foe, 5], r.metal[d[foe]]
            pv = r.army_row[p0:p1] & (ally_arr[p0:p1] != a) & (ally_arr[p0:p1] >= 0)
            px, pz, pm = r.u[p0:p1][pv, 4], r.u[p0:p1][pv, 5], r.metal[r.d[p0:p1][pv]]
            for i in big:
                bx, bz, uid = float(u[i, 4]), float(u[i, 5]), int(u[i, 1])
                dd = np.hypot(fx - bx, fz - bz)
                near = dd <= RISK_R
                now = float(fm[near].sum())
                before = float(pm[np.hypot(px - bx, pz - bz) <= RISK_R].sum())
                if now < MIN_FOE or now < 1.25 * before:
                    continue
                key = (t, uid, int(fr // 1800))
                if key in seen:
                    continue
                seen.add(key)
                dist = float((dd[near] * fm[near]).sum() / now)
                h0, h1 = np.searchsorted(hits[:, 0], [fr, fr + HIT_S * 30]) if len(hits) else (0, 0)
                hh = hits[h0:h1]
                real = False
                for row in hh[hh[:, 2] == uid] if len(hh) else ():
                    at = r.utd.get(int(row[1])) if row[1] >= 0 else None
                    if at is not None and r.ally_of.get(at[0]) != a:
                        real = True
                        break
                out.append((label, band(dist, D_BANDS), band(now / max(r.metal[d[i]], 1.0), S_BANDS), int(real)))
    return out


def main(a):
    import yield_guard
    yield_guard.start()
    ps = find_games(ROOTS)
    if "--games" in a:
        ps = ps[:int(a[a.index("--games") + 1])]
    jobs = [(p, None) for p in ps]
    jobs += [(p, [(t, lab) for t, lab in seats if lab in ("G2", "rules")]) for p, seats in own_sets().items()]
    rows = []
    with Pool(int(a[a.index("--workers") + 1]) if "--workers" in a else 2) as pool:
        yield_guard.track(pool)
        for i, rs in enumerate(pool.imap_unordered(side_rows, jobs, chunksize=1)):
            rows.extend(rs)
            if (i + 1) % 200 == 0:
                print("games %d of %d, moments %d" % (i + 1, len(jobs), len(rows)), flush=True)
    cell = defaultdict(lambda: [0, 0])
    for lab, db, sb, real in rows:
        for k in ((lab, db, sb), (lab, db, -1), ("players", db, sb) if lab.startswith("players") else None):
            if k is not None:
                cell[k][0] += real
                cell[k][1] += 1
    dn = ["<600", "600-1000", "1000-1500"]
    sn = ["<1x", "1-3x", ">3x", "all sizes"]
    out = ["P(real): a closing enemy group (enemy armed metal >= 300 within 1,500 of a costly building, up 25%+ on 20 s "
           "before) hits the building within 60 s; by its distance then and its size over the building's cost "
           "(share real, n)"]
    for lab in ("players 1v1", "players teams", "players", "G2", "rules"):
        out.append("\n%s" % lab)
        out.append("  %-10s " % "distance" + "".join("%-16s" % s for s in sn))
        for db in range(len(D_BANDS)):
            row = []
            for sb in (0, 1, 2, -1):
                c = cell.get((lab, db, sb))
                if lab == "players" and sb == -1:
                    c = [sum(cell.get(("players", db, s), [0, 0])[0] for s in range(3)),
                         sum(cell.get(("players", db, s), [0, 0])[1] for s in range(3))]
                row.append("%.2f n%-9d" % (c[0] / c[1], c[1]) if c and c[1] else "%-16s" % "-")
            out.append("  %-10s " % dn[db] + "".join(row))
    table = {"%d,%d" % (db, sb): (cell[("players", db, sb)][0] / cell[("players", db, sb)][1], cell[("players", db, sb)][1])
             for db in range(len(D_BANDS)) for sb in range(len(S_BANDS)) if cell.get(("players", db, sb), [0, 0])[1]}
    JSON.write_text(json.dumps({"d_bands": D_BANDS, "s_bands": [list(b) for b in S_BANDS], "p_real": table}))
    OUT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main(sys.argv[1:])
