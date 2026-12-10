#!/usr/bin/env python3
"""Does the army go to a costly building that enemy army is closing on? (issues/army-ignores-buildings-at-risk.md;
E5's held-out measure, the Fable session 11-29.)

Moments: held-out games, player seats, every 10 s from minute 3. A building of ours costing 60 s of our income or
more (and 300 metal or more), with enemy armed mobile metal within RISK_R of it of at least 300 and up by a quarter or
more on 20 s earlier (ground truth: a label, never an input). One moment per building per minute. Died: gone at
+180 s, the recording still running. Contrast: the same side's costly buildings at moments with no enemy army within
RISK_R.

Per moment, of our armed mobile metal:
  players  ordered    share given an order in the next 30 s whose target lies within NEAR_R of the building
           when sent  of the metal given an order in the next 30 s, the share sent within NEAR_R
  model    when sent  each unit's place distribution (unit heads) mass within NEAR_R, metal-weighted
           act        mean act probability
Split by whether the building died.

    BARAI_ECO=1 BARAI_ABSENT=1 python tools/armynet/at_risk.py <model.pt> [<model.pt> ...] [--games N] [--workers 3]
"""
import ctypes
import math
import random
import sys
import zlib
from multiprocessing import Pool
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import G, Game, collate, find_games  # noqa: E402
from train import ROOTS, held_out  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
RISK_R = 1500.0
NEAR_R = 800.0
MIN_FOE = 300.0
WIN = 900
DIE_H = 5400
MODELS = []


def low_priority():
    if sys.platform == "win32":
        ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)


def init(paths):
    import torch
    from model import ArmyNet, arch_of, load_widened
    low_priority()
    torch.set_num_threads(2)
    for p in paths:
        m = ArmyNet(*arch_of(p))
        load_widened(m, p, "cpu", log=lambda s: None)
        m.eval()
        MODELS.append(m)


def model_shares(g, team, f, bx, bz):
    import torch
    e = g.example(team, f)
    if not len(e["tok"]):
        return None
    b = collate([e])
    tok = e["tok"]
    armed = np.isin(np.argmax(tok[:, 0:4], 1), (0, 1)) & ((tok[:, 8] > 0) | (tok[:, 9] > 0))
    if not armed.any():
        return None
    w = np.expm1(tok[:, 4])[armed]
    sx, sz = g.mapx / G, g.mapz / G
    cz, cx = np.mgrid[0:G, 0:G]
    near = (np.hypot((cx + .5) * sx - bx, (cz + .5) * sz - bz) <= NEAR_R).ravel()
    out = []
    with torch.no_grad():
        for m in MODELS:
            o = m(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"))
            n = len(tok)
            p = torch.softmax(o["cells"][0, :n].float(), -1).numpy()[armed]
            act = torch.sigmoid(o["act"][0, :n].float()).numpy()[armed]
            out.append((float((p[:, near].sum(1) * w).sum() / w.sum()), float((act * w).sum() / w.sum())))
    return out


def game_rows(p):
    try:
        g = Game(p, rng=np.random.default_rng(0))
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return []
    u, fr = g.units, g.frames
    if not len(fr):  # a recording with no unit samples (the Mac hit one at game ~1,580)
        return []
    # a 1v1: two teams own units (the teams list also names gaia, which owns none)
    duel = len(np.unique(g.uteam[g.uteam >= 0])) <= 2
    last = int(fr.max())
    if g.desync >= 0:
        last = min(last, g.desync)
    static = g.ucls == 0
    sframes = np.unique(fr[static])
    # each building's last sample (frames ascend: the last occurrence of its id)
    sid, sfr = g.uid[static], fr[static]
    uq, ri = np.unique(sid[::-1], return_index=True)
    lastseen = dict(zip(uq.tolist(), sfr[::-1][ri].tolist()))
    armed_def = (g.d_g + g.d_a) > 0
    d = g.decisions
    rows, seen = [], set()
    rng = random.Random(zlib.crc32(str(p).encode()))
    for t in [t for t in g.ally_of if t >= 0 and not g.is_ai.get(t, False)]:
        ally = g.ally_of[t]
        mine_d = d[d[:, 2] == t] if len(d) else d
        for f in sframes[(sframes >= 5400) & (sframes <= last - DIE_H)]:
            lo, hi = np.searchsorted(fr, f, "left"), np.searchsorted(fr, f, "right")
            uu, dd, tt, cc = u[lo:hi], g.udef[lo:hi], g.uteam[lo:hi], g.ucls[lo:hi]
            own_b = (tt == t) & (cc == 0)
            inc = float(g.d_income[dd[own_b & (uu[:, 9] >= 1.0)]].sum())
            cost = g.d_metal[dd]
            big = np.flatnonzero(own_b & (cost >= max(60.0 * inc, 300.0)))
            if not len(big):
                continue
            # enemy armed mobile now and 20 s before (the nearest mobile sample)
            def foe_at(fx):
                a_, b_ = np.searchsorted(fr, fx, "left"), np.searchsorted(fr, fx, "right")
                v = u[a_:b_]
                al = g.ually[a_:b_]
                sel = (al != ally) & (al >= 0) & np.isin(g.ucls[a_:b_], (3, 4)) & armed_def[g.udef[a_:b_]] & (v[:, 9] >= 1)
                return v[sel, 4], v[sel, 5], g.d_metal[g.udef[a_:b_][sel]]
            fx_, fz_, fm_ = foe_at(f)
            px, pz, pm = foe_at(int(fr[np.searchsorted(fr, f - 600)]))
            for i in big:
                bx, bz, uid = float(uu[i, 4]), float(uu[i, 5]), int(uu[i, 1])
                now = float(fm_[np.hypot(fx_ - bx, fz_ - bz) <= RISK_R].sum())
                before = float(pm[np.hypot(px - bx, pz - bz) <= RISK_R].sum())
                risk = now >= MIN_FOE and now >= 1.25 * before
                calm = now == 0
                if not risk and not (calm and rng.random() < 0.1):
                    continue
                key = (t, uid, int(f // 1800), risk)
                if key in seen:
                    continue
                seen.add(key)
                later = u[(fr >= f + DIE_H - 300) & (fr <= f + DIE_H + 300)]
                died = int(not np.any(later[:, 1] == uid))
                # players: our armed mobile metal and the orders of the next 30 s
                arm = (tt == t) & np.isin(cc, (3, 4)) & armed_def[dd]
                # the one sample at f (mobile units are sampled every 10 frames: a wider window counts each several times)
                a_lo = np.searchsorted(fr, f, "left")
                a_hi = np.searchsorted(fr, fr[a_lo], "right") if a_lo < len(fr) else a_lo
                mv = u[a_lo:a_hi]
                msel = (g.uteam[a_lo:a_hi] == t) & np.isin(g.ucls[a_lo:a_hi], (3, 4)) & armed_def[g.udef[a_lo:a_hi]] & (mv[:, 9] >= 1)
                uid_m = {int(r[1]): float(g.d_metal[int(dd_)]) for r, dd_ in zip(mv[msel], g.udef[a_lo:a_hi][msel])}
                if not uid_m:
                    continue
                tot = sum(uid_m.values())
                w = mine_d[(mine_d[:, 1] > f) & (mine_d[:, 1] <= f + WIN)] if len(mine_d) else mine_d
                first = {}
                for r in w:
                    k = int(r[3])
                    if k in uid_m and k not in first:
                        first[k] = math.hypot(r[5] - bx, r[6] - bz) <= NEAR_R
                sent = sum(uid_m[k] for k in first)
                toward = sum(uid_m[k] for k, v in first.items() if v)
                ms = model_shares(g, t, int(f), bx, bz) if MODELS else []
                if ms is None:
                    continue
                ox, oz = mv[msel, 4], mv[msel, 5]
                om = g.d_metal[g.udef[a_lo:a_hi][msel]].astype(np.float64)
                osp = np.maximum(g.d_speed[g.udef[a_lo:a_hi][msel]].astype(np.float64), 1.0)
                dist = np.hypot(ox - bx, oz - bz)
                near_own = float(om[dist <= RISK_R].sum())
                # could the army arrive in time (Fable 11-30): straight-line travel at each unit's speed against the time
                # from this moment to the building's last sample
                t_left = (lastseen.get(uid, f) - f) / 30.0 if died else np.nan
                travel = dist / osp
                arr = float(om[travel <= t_left].sum()) if died else np.nan
                rows.append((risk, died, toward / tot, toward / sent if sent > 0 else np.nan, ms,
                             duel, now, near_own, float(cost[i]), uid, t_left, arr, float(travel.min()), tot,
                             zlib.crc32(str(p).encode()), int(f)))
    return rows


RATIO_B = ((0, 0.5), (0.5, 1), (1, 2), (2, 4), (4, 1e18))
COST_B = ((0, 1), (1, 3), (3, 1e18))
SENT_HI, SENT_LO = 0.2, 0.05


def matched(rows):
    """Does responding save the building, at matched threat? Threatened moments only, by band of enemy metal over
    our army metal within RISK_R (none of ours there: the top band) and of enemy metal over the building's cost:
    survival when at least SENT_HI of our army metal was ordered toward it in 30 s vs under SENT_LO."""
    out = ["\nmatched threat (players): survival when >= %.0f%% of army metal ordered toward it in 30 s vs < %.0f%%"
           % (100 * SENT_HI, 100 * SENT_LO)]
    for scope, keep in (("all", lambda r: True), ("1v1", lambda r: r[5]), ("teams", lambda r: not r[5])):
        rs = [r for r in rows if r[0] and keep(r)]
        out.append("  %s (%d threatened moments)" % (scope, len(rs)))
        out.append("    %-14s %-11s %18s %18s %8s" % ("enemy/our army", "enemy/cost", "sent >=20%: n, lived",
                                                    "sent <5%: n, lived", "diff"))
        num = den = 0.0
        for rlo, rhi in RATIO_B:
            for clo, chi in COST_B:
                cell = [r for r in rs if rlo <= r[6] / max(r[7], 1e-9) < rhi and clo <= r[6] / max(r[8], 1) < chi]
                hi = [1 - r[1] for r in cell if r[2] >= SENT_HI]
                lo = [1 - r[1] for r in cell if r[2] < SENT_LO]
                if not hi and not lo:
                    continue
                d = (np.mean(hi) - np.mean(lo)) if hi and lo else float("nan")
                if hi and lo:
                    wgt = 2.0 / (1.0 / len(hi) + 1.0 / len(lo))
                    num += wgt * d
                    den += wgt
                out.append("    %-14s %-11s %8d %8s %8d %8s %+8.3f" % (
                    "%g-%g" % (rlo, rhi) if rhi < 1e17 else ">%g" % rlo, "%g-%g" % (clo, chi) if chi < 1e17 else ">%g" % clo,
                    len(hi), "%.3f" % np.mean(hi) if hi else "-", len(lo), "%.3f" % np.mean(lo) if lo else "-", d))
        out.append("    pooled (cells with both, harmonic-n weights): %+.3f" % (num / den if den else float("nan")))
    return out


def in_time(rows):
    """Of the buildings that died, at their first threatened moment: how long until they died, and how much of our
    armed metal could have reached them by then (straight-line travel, so an upper bound)."""
    out = ["\ncould the army have arrived in time? died buildings, first threatened moment (straight-line travel: an "
           "upper bound)"]
    for scope, keep in (("all", lambda r: True), ("1v1", lambda r: r[5]), ("teams", lambda r: not r[5])):
        first = {}
        for r in rows:
            if r[0] and r[1] and keep(r):
                k = (r[14], r[9])
                if k not in first or r[15] < first[k][15]:
                    first[k] = r
        rs = list(first.values())
        if not rs:
            out.append("  %s: none" % scope)
            continue
        t_left = np.array([r[10] for r in rs])
        arr = np.array([r[11] for r in rs])
        foe = np.array([r[6] for r in rs])
        tot = np.array([r[13] for r in rs])
        any_ = np.array([r[12] <= r[10] for r in rs])
        out.append("  %s: %d buildings; time from first threat to death median %.0f s (p25 %.0f, p75 %.0f)" % (
            scope, len(rs), np.median(t_left), np.percentile(t_left, 25), np.percentile(t_left, 75)))
        out.append("    our armed metal that could arrive in time >= the enemy's near it: %.1f%%; >= half of it %.1f%%;"
                   " any unit %.1f%%; none %.1f%%" % (100 * np.mean(arr >= foe), 100 * np.mean(arr >= 0.5 * foe),
                                                    100 * np.mean(any_), 100 * np.mean(~any_)))
        out.append("    share of our army that could arrive: median %.2f" % np.median(arr / np.maximum(tot, 1)))
    return out


def main(a):
    import yield_guard
    yield_guard.start()
    paths = [x for x in a if x.endswith(".pt")]
    roots = [a[i + 1] for i, x in enumerate(a) if x == "--roots"] or ROOTS
    games = [p for p in find_games(roots) if held_out(p) or "--all" in a]
    if "--games" in a:
        games = games[:int(a[a.index("--games") + 1])]
    nw = int(a[a.index("--workers") + 1]) if "--workers" in a else 3
    rows = []
    with Pool(nw, initializer=init, initargs=(paths,)) as pool:
        yield_guard.track(pool)
        for i, rs in enumerate(pool.imap_unordered(game_rows, games, chunksize=1)):
            rows.extend(rs)
            if (i + 1) % 20 == 0:
                print("games %d of %d, moments %d" % (i + 1, len(games), len(rows)), flush=True)
    out = ["at-risk measure: %d %s; moments: enemy armed metal >= %d within %d of a costly building of ours,"
           " up 25%%+ on 20 s before; toward = order target within %d" % (
               len(games), "games (all)" if "--all" in a else "held-out games", MIN_FOE, RISK_R, NEAR_R)]
    cases = []
    for scope, keep in (("all", lambda r: True), ("1v1", lambda r: r[5]), ("teams", lambda r: not r[5])):
        cases += [("%s: threatened, lived" % scope, lambda r, k=keep: k(r) and r[0] and not r[1]),
                  ("%s: threatened, died" % scope, lambda r, k=keep: k(r) and r[0] and r[1]),
                  ("%s: no enemy near" % scope, lambda r, k=keep: k(r) and not r[0])]
    for label, sel in cases:
        rs = [r for r in rows if sel(r)]
        if not rs:
            out.append("%s: none" % label)
            continue
        ordered = np.mean([r[2] for r in rs])
        when = np.nanmean([r[3] for r in rs])
        line = "%-30s n %5d | players: ordered toward %.3f, of metal sent %.3f" % (label, len(rs), ordered, when)
        for j, p in enumerate(paths):
            line += " | %s: when sent %.3f, act %.3f" % (Path(p).parent.name + "/" + Path(p).stem,
                                                        np.mean([r[4][j][0] for r in rs]), np.mean([r[4][j][1] for r in rs]))
        out.append(line)
    out += matched(rows)
    out += in_time(rows)
    txt = "\n".join(out)
    (REPO / "runtime" / "armynet" / ("at-risk-all.txt" if "--all" in a else "at-risk.txt")).write_text(txt + "\n")
    print(txt)


if __name__ == "__main__":
    main(sys.argv[1:])
