#!/usr/bin/env python3
"""Delivery (1) of the maps (todo/armynet-objectives.md 10c; the Fable session 11-28): do the maps mean something on
recorded games, before any use? Each side's maps are built from its own view only (maps.py), every SAMPLE_S from
minute 3.
  (i)   the winner scores better on security: per game, each side's mean over samples of log security (the cluster
        mean, building-metal weighted), winner against loser;
  (ii)  a fall in security at an area precedes building losses there: per side, sample and area (AREA x AREA cells)
        holding our buildings, the change of its security over the last 60 s against our building metal lost there
        in the next 60 s;
  (iii) the gap predicts where the next break-in lands: a break-in is an armed enemy unit seen within BREAK_R of our
        buildings in an area with none there in the two samples before; at the sample before, where that area ranks
        among our areas by gap (1 = the largest), as a percentile (chance 0.5).
    python tools/armynet/maps_check.py <dir of recordings or .npz files> [--n 50] [--out file.json] [--min 8] [--undecided]
"""
import argparse
import glob
import json
import os
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import maps as M  # noqa: E402
from data import G, Game  # noqa: E402

SAMPLE_S = 30
DEBUG = "--debug" in sys.argv
UNDECIDED = "--undecided" in sys.argv    # keep games with no winner (time-capped) for (ii)-(iv)
AREA = 8
BREAK_R = 600.0
CLS_COM = 2


def below_normal():
    if os.name == "nt":
        import ctypes
        ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)


def first_positions(g):
    out = {}
    com = g.ucls == CLS_COM
    for t in np.unique(g.uteam[com]):
        m = com & (g.uteam == t)
        j = int(np.argmin(g.frames[m]))
        out[int(g.ally_of.get(int(t), -9))] = out.get(int(g.ally_of.get(int(t), -9)), []) + [
            (float(g.units[m][j, 4]), float(g.units[m][j, 5]))]
    return out


def side_samples(g, mp, ally, other, starts, frames):
    """Per sample: our security per cluster, the area tables and gaps; in time order."""
    u = g.units
    rows_out = []
    poss = None
    peak = []
    seen_ever = [False]
    for f in frames:
        own, (ex, ez, ed, eage, est, evx, evz), seen = mp.view(f, ally)
        if not len(own):
            rows_out.append(None)
            continue
        od = g.udef[own]
        built = u[own, 9] >= 1.0
        ob = own[(g.ucls[own] == 0) & built]
        armed_own = own[(mp.dps_g[od] > 0) & built]
        our_pow = mp.power(g.udef[armed_own], u[armed_own, 4], u[armed_own, 5])
        # their side as we know it: seen-now mobiles and remembered buildings
        now = (eage <= 2.0) | est
        armed_e = now & (mp.dps_g[ed] > 0)
        their_pow = mp.power(ed[armed_e], ex[armed_e], ez[armed_e])
        mob_e = ~est & (mp.dps_g[ed] > 0) & (g.d_speed[ed] > 0)
        remembered_m = float(g.d_metal[ed[mob_e]].sum())
        seen_m = float(g.d_metal[ed[mob_e & (eage <= 2.0)]].sum())
        own_army = float(g.d_metal[od[(g.ucls[own] != 0) & (mp.dps_g[od] > 0)]].sum())
        peak = [(ff, m) for ff, m in peak if ff >= f - 180 * 30] + [(f, remembered_m)]
        believed = max(max(m for _, m in peak), own_army)
        raid_m = max(believed, 1.0)
        # their raid's movement: their most common seen army def, else ours
        cand = ed[mob_e] if mob_e.any() else od[(g.ucls[own] != 0) & (mp.dps_g[od] > 0) & (g.d_speed[od] > 0)]
        cand = cand[~mp.fly[cand]] if len(cand) else cand
        if not len(cand):
            rows_out.append(None)
            continue
        rd = int(np.bincount(cand).argmax())
        mv = g.d_move[rd]
        speed = float(np.median(g.d_speed[cand]))
        rng = float(np.median(g.d_range[cand]))
        src = np.zeros((G, G), bool)
        for (sx_, sz_) in starts.get(other, []):
            cx, cz = mp.cells([sx_], [sz_])
            oz, ox = M.disk_offsets(1000.0 / mp.cell)
            src[np.clip(cz[0] + oz, 0, G - 1), np.clip(cx[0] + ox, 0, G - 1)] = True
        if est.any():
            cx, cz = mp.cells(ex[est], ez[est])
            src[cz, cx] = True
        cl = mp.clusters(u[ob, 4], u[ob, 5], g.d_metal[g.udef[ob]]) if len(ob) else []
        sec = mp.security(our_pow, src, cl, mv, raid_m)
        # threat, safety, gap
        if poss is None:
            poss = M.Possible(mp, src, mv)
            poss.now = poss.home & ~seen
            t_from = M.travel(src, mp.passable(mv) | src, mp.cell)
        else:
            poss.step(SAMPLE_S, speed, seen)
        reach = M.disk_offsets((rng + speed * M.MOVE_S) / mp.cell)
        unseen = max(believed - seen_m, 0.0)
        thr = mp.threat(their_pow, poss.now, unseen, t_from / max(speed, 1.0), reach)
        # our ground: nearer our buildings than any of theirs known (or their start)
        zz, xx = np.mgrid[0:G, 0:G]
        px, pz = (xx + .5) * mp.cell, (zz + .5) * mp.cell
        ours_d = np.full((G, G), np.inf)
        for x_, z_ in zip(u[ob, 4], u[ob, 5]):
            ours_d = np.minimum(ours_d, np.hypot(px - x_, pz - z_))
        theirs_pts = list(zip(ex[est], ez[est])) + starts.get(other, [])
        th_d = np.full((G, G), np.inf)
        for x_, z_ in theirs_pts:
            th_d = np.minimum(th_d, np.hypot(px - x_, pz - z_))
        ours = ours_d < th_d
        gap = np.where(ours, thr - our_pow, 0.0)
        # variants (Fable 11-28): (a) exposure security, (b) threat from their last seen places and headings, (c) the
        # gap from (b)
        hp_m = float(np.median(g.d_hp[cand] / np.maximum(g.d_metal[cand], 1.0)))
        dmg = our_pow * mp.k_g * mp.cell / max(speed, 1.0)
        exp_cells = M.min_cost(src, dmg, mp.passable(mv) | src, step_cost=1e-6)
        mob_any = ~est
        thr_b = mp.threat_seen(ex[mob_any], ez[mob_any], ed[mob_any], eage[mob_any], evx[mob_any], evz[mob_any], seen)
        thr_b += mp.power(ed[est & (mp.dps_g[ed] > 0)], ex[est & (mp.dps_g[ed] > 0)], ez[est & (mp.dps_g[ed] > 0)])
        gap_b = np.where(ours, thr_b - our_pow, 0.0)
        # (b'): their remembered army's power given to the clusters of ours it could have reached; before any is seen,
        # an army of our own power presumed at their start
        if mob_any.any() and (mp.dps_g[ed[mob_any]] > 0).any():
            seen_ever[0] = True
            sel_b = mob_any & (mp.dps_g[ed] > 0)
            thr_cl = mp.threat_clusters(ex[sel_b], ez[sel_b], ed[sel_b], eage[sel_b], evx[sel_b], evz[sel_b],
                                        [c[2] for c in cl])
        elif not seen_ever[0] and starts.get(other) and len(cand):
            own_m = own[(g.ucls[own] != 0) & (mp.dps_g[od] > 0) & (g.d_speed[od] > 0)]
            pwr = float((mp.dps_g[g.udef[own_m]] / mp.k_g).sum())
            s0 = starts[other][0]
            thr_cl = mp.threat_clusters(np.array([s0[0]]), np.array([s0[1]]), np.array([rd]), np.array([f / 30.0]),
                                        np.zeros(1), np.zeros(1), [c[2] for c in cl], power=np.array([pwr]))
        else:
            thr_cl = np.zeros(len(cl))
        mob_own = own[(g.ucls[own] != 0) & (mp.dps_g[od] > 0) & (g.d_speed[od] > 0) & built]
        # areas
        cx, cz = mp.cells(u[ob, 4], u[ob, 5])
        area = (cz // AREA) * (G // AREA) + cx // AREA
        bm = g.d_metal[g.udef[ob]]
        b_ids = g.uid[ob]
        sec_cells = M.bottleneck(src, our_pow, mp.passable(mv) | src)
        areas = {}
        sel_e = mob_e & (eage <= 2.0)
        st_o = starts.get(other, [])
        for a in np.unique(area):
            sel = area == a
            v = sec_cells[cz[sel], cx[sel]]
            v = float(v[np.isfinite(v)].min()) if np.isfinite(v).any() else float(our_pow[cz[sel], cx[sel]].max())
            az, ax = divmod(int(a), G // AREA)
            gm = gap[az * AREA:(az + 1) * AREA, ax * AREA:(ax + 1) * AREA]
            mx_, mz_ = float(u[ob[sel], 4].mean()), float(u[ob[sel], 5].mean())
            ev = exp_cells[cz[sel], cx[sel]]
            ev = float(ev[np.isfinite(ev)].min()) if np.isfinite(ev).any() else float(dmg[cz[sel], cx[sel]].sum())
            gb = gap_b[az * AREA:(az + 1) * AREA, ax * AREA:(ax + 1) * AREA]
            md_ = g.udef[mob_own]
            reach20 = np.hypot(u[mob_own, 4] - mx_, u[mob_own, 5] - mz_) <= g.d_speed[md_] * 20.0
            in_a = [k for k, c in enumerate(cl) if int((mp.cells([c[2][0]], [c[2][1]])[1][0] // AREA) * (G // AREA)
                                                         + mp.cells([c[2][0]], [c[2][1]])[0][0] // AREA) == int(a)]
            pw_a = float(our_pow[cz[sel], cx[sel]].max())
            areas[int(a)] = dict(sec=v / (v + raid_m), metal=float(bm[sel].sum()), ids=set(b_ids[sel].tolist()),
                                 gap=float(np.maximum(gm, 0).sum()),
                                 gap_bp=max(max((float(thr_cl[k]) for k in in_a), default=0.0) - pw_a, 0.0),
                                 sec_exp=ev / (ev + max(raid_m * hp_m, 1.0)),
                                 gap_b=float(np.maximum(gb, 0).sum()),
                                 army20=float(g.d_metal[md_[reach20]].sum()),
                                 pow=float(our_pow[cz[sel], cx[sel]].max()),
                                 to_start=min([np.hypot(mx_ - p[0], mz_ - p[1]) for p in st_o], default=np.inf),
                                 foe1500=bool(sel_e.any() and (np.hypot(ex[sel_e] - mx_, ez[sel_e] - mz_) <= 1500).any()))
        # the break-in label from where their armed units truly are (ground truth for labels only: seen ones alone
        # would put every break-in where our units, and so our sight and power, already stand)
        near = set()
        rows_f = g.rows_near(f)
        foe_r = rows_f[(g.ually[rows_f] == other) & (g.ucls[rows_f] != 0) & (mp.dps_g[g.udef[rows_f]] > 0)]
        if len(foe_r) and len(ob):
            d2 = (u[foe_r, 4][:, None] - u[ob, 4][None]) ** 2 + (u[foe_r, 5][:, None] - u[ob, 5][None]) ** 2
            hit = (d2 <= BREAK_R ** 2).any(0)
            near = set(area[hit].tolist())
        if DEBUG:
            print("  ally %d min %4.1f our pow max %6.0f cells>0 %4d | their pow max %6.0f | believed %6.0f seen %6.0f "
                  "own army %6.0f | clusters %d sec %s | possible %4d seen %4d | threat max %6.0f | gap>0 %4d gaps %d"
                  % (ally, f / 1800, our_pow.max(), (our_pow > 0).sum(), their_pow.max(), believed, seen_m, own_army,
                     len(cl), ",".join("%.0f/%.2f" % s for s in sec[:4]), poss.now.sum(), seen.sum(), thr.max(),
                     (gap > 0).sum(), len(M.gaps(gap, ours))))
        w = np.array([c[1] for c in cl]) if cl else np.zeros(0)
        lg = np.array([s[1] for s in sec]) if sec else np.zeros(0)
        rows_out.append(dict(f=f, sec_mean=float((lg * w).sum() / w.sum()) if len(w) else None,
                             sec_min=float(lg.min()) if len(lg) else None, areas=areas, near=near,
                             n_gaps=len(M.gaps(gap, ours)), own_army=own_army))
    return rows_out


def read_game(path, min_minutes):
    g = Game(path, rng=np.random.default_rng(0))
    z = np.load(path)
    if len(g.allies) != 2:
        return None
    end = int(g.frames.max()) if g.desync < 0 else min(int(g.frames.max()), g.desync)
    if end < min_minutes * 1800:
        return None
    d = g.decisions
    res = {}
    for t in np.unique(d[:, 2]).astype(int):
        r = g.result[d[:, 2] == t]
        if len(r):
            res[g.ally_of.get(t, -9)] = int(r[0])
    if sorted(res.values()) != [0, 1]:
        if not UNDECIDED:
            return None
        res = None      # a capped game: checks (ii)-(iv) only
    mp = M.Maps(g, z["heights"])
    starts = first_positions(g)
    frames = list(range(3 * 1800, end - 60 * 30, SAMPLE_S * 30))
    out = {}
    for a, b in ((g.allies[0], g.allies[1]), (g.allies[1], g.allies[0])):
        out[a] = side_samples(g, mp, a, b, starts, frames)
    return dict(res=res, sides=out, end=end, killed=killed_buildings(g, z["hits"], end))


def killed_buildings(g, hits, end):
    """{uid: frame} of buildings the enemy killed: gone before the end, with a hit from the other side in their last
    30 s (statics are sampled every 10 s, so gone means its last sample plus up to 10 s)."""
    b = g.ucls == 0
    uq, last = np.unique(g.uid[b][::-1], return_index=True)
    lastf = g.frames[b][::-1][last]
    ally = dict(zip(g.uid[b].tolist(), g.ually[b].tolist()))
    team_of = dict(zip(g.uid.tolist(), g.ually.tolist()))
    hit_by = {}
    for f, at, v, _d in hits:
        if team_of.get(int(at), -9) not in (-9, ally.get(int(v), -9)) and int(v) in ally:
            hit_by.setdefault(int(v), []).append(int(f))
    out = {}
    for u_, lf in zip(uq.tolist(), lastf.tolist()):
        if lf >= end - 300:
            continue
        hf = hit_by.get(u_)
        if hf and max(hf) >= lf - 900:
            out[u_] = lf + 150
    return out


# each measure: (field, the end that predicts trouble: -1 = low values, +1 = high values)
MEASURES = {"security (bottleneck)": ("sec", -1), "security (a: exposure)": ("sec_exp", -1),
            "gap (spread prior)": ("gap", 1), "gap (c: from b)": ("gap_b", 1), "gap (b': at clusters)": ("gap_bp", 1),
            "our power": ("pow", -1)}
TIERS = ("front", "middle", "back")


def tiers_of(areas):
    """Each area's third of our areas by distance to their start (0 front, 2 back)."""
    order = sorted(areas, key=lambda k: areas[k]["to_start"])
    return {k: min(3 * i // max(len(order), 1), 2) for i, k in enumerate(order)}


def analyse(games):
    win = {"security (bottleneck)": [], "security (a: exposure)": [], "own army metal": []}
    trend = []     # (tier, killed in the next 60 s, change of security over 60 s, measures...)
    ranks = {k: [] for k in list(MEASURES) + ["nearest their start"]}
    thin = []      # (iv) per break-in: (tier, percentile of its area by gap_b within its tier, army metal there in 20 s)
    every = []     # (iv) per area-sample: (tier, gap_b, army20)
    lag = 60 // SAMPLE_S
    names = list(MEASURES)
    for gm in games:
        res = gm["res"]
        killed = gm["killed"]
        means = {}
        for a, rows in gm["sides"].items():
            ok = [r for r in rows if r is not None and r["areas"]]
            def wmean(key):
                v = [sum(s[key] * s["metal"] for s in r["areas"].values()) / sum(s["metal"] for s in r["areas"].values())
                     for r in ok]
                return float(np.mean(v)) if v else None
            means[a] = (wmean("sec"), wmean("sec_exp"),
                        float(np.mean([r["own_army"] for r in ok])) if ok else None)
            for i, r in enumerate(rows):
                if r is None or not r["areas"]:
                    continue
                tr = tiers_of(r["areas"])
                for ar, s in r["areas"].items():
                    every.append((tr[ar], s["gap_b"], s["army20"], s["gap_bp"]))
                if i >= lag and i + lag < len(rows) and rows[i - lag] is not None:
                    f = r["f"]
                    for ar, s in r["areas"].items():
                        before = rows[i - lag]["areas"].get(ar)
                        if before is None:
                            continue
                        lost = any(f < killed.get(u_, -1) <= f + 60 * 30 for u_ in s["ids"])
                        trend.append([tr[ar], float(lost), s["sec"] - before["sec"]]
                                     + [s[MEASURES[n][0]] for n in names])
                if i >= 2 and rows[i - 1] is not None and rows[i - 2] is not None:
                    prev = rows[i - 1]["areas"]
                    if not prev:
                        continue
                    pt = tiers_of(prev)
                    for ar in r["near"] - rows[i - 1]["near"] - rows[i - 2]["near"]:
                        if ar not in prev:
                            continue
                        same = [k for k in prev if pt[k] == pt[ar]]
                        if len(same) < 2:
                            continue
                        for name in names:
                            fld, sgn = MEASURES[name]
                            order = sorted(same, key=lambda k: -sgn * prev[k][fld])
                            ranks[name].append(1.0 - order.index(ar) / (len(order) - 1))
                        order = sorted(same, key=lambda k: prev[k]["to_start"])
                        ranks["nearest their start"].append(1.0 - order.index(ar) / (len(order) - 1))
                        order = sorted(same, key=lambda k: -prev[k]["gap_b"])
                        order2 = sorted(same, key=lambda k: -prev[k]["gap_bp"])
                        thin.append((pt[ar], 1.0 - order.index(ar) / (len(order) - 1), prev[ar]["army20"],
                                     1.0 - order2.index(ar) / (len(order2) - 1)))
        if res is None:
            continue
        w = [a for a, r in res.items() if r == 1][0]
        l_ = [a for a, r in res.items() if r == 0][0]
        for k, key in enumerate(win):
            if means.get(w) and means.get(l_) and means[w][k] is not None and means[l_][k] is not None:
                win[key].append(means[w][k] - means[l_][k])
    out = {}
    for k, v in win.items():
        v = np.array(v)
        out["i %s: games, winner higher" % k] = [len(v), float((v > 0).mean()) if len(v) else None]
    t = np.array(trend, np.float64).reshape(-1, 3 + len(names))
    out["ii area-samples, killed in the next 60 s"] = [len(t), float(t[:, 1].mean()) if len(t) else None]
    for tier, tn in enumerate(TIERS):
        s_ = t[t[:, 0] == tier]
        if not len(s_):
            continue
        fell = s_[:, 2] < -0.05
        out["ii %s third, killed: after security fell / did not (n %d)" % (tn, len(s_))] = [
            float(s_[fell, 1].mean()) if fell.any() else None, float(s_[~fell, 1].mean())]
        for j, name in enumerate(names):
            fld, sgn = MEASURES[name]
            v = s_[:, 3 + j]
            med = float(np.median(v))
            bad = (v < med) if sgn < 0 else (v > med)
            if not bad.any() or bad.all():
                bad = (v <= med) if sgn < 0 else (v >= med)
            out["ii %s third, killed: %s on the trouble side of its median / the other" % (tn, name)] = [
                float(s_[bad, 1].mean()) if bad.any() else None, float(s_[~bad, 1].mean()) if (~bad).any() else None]
    for name, r in ranks.items():
        r = np.array(r)
        out["iii break-in area's percentile within its third, by %s (chance .5): n, mean" % name] = [
            len(r), float(r.mean()) if len(r) else None]
    th = np.array(thin).reshape(-1, 4)
    ev = np.array(every).reshape(-1, 4)
    for col, gname in ((1, "gap c"), (3, "gap b'")):
        for tier, tn in enumerate(TIERS):
            s_ = th[th[:, 0] == tier]
            if len(s_):
                hi_, lo_ = s_[s_[:, col] >= 2 / 3], s_[s_[:, col] <= 1 / 3]
                out["iv %s third, break-ins: army metal within 20 s, area in the top / bottom third by %s (n %d)" % (
                    tn, gname, len(s_))] = [float(hi_[:, 2].mean()) if len(hi_) else None,
                                            float(lo_[:, 2].mean()) if len(lo_) else None]
        for tier, tn in enumerate(TIERS):
            s_ = ev[ev[:, 0] == tier]
            if len(s_):
                v = s_[:, 1 if col == 1 else 3]
                pos = v > 0
                out["iv %s third, all area-samples: army metal within 20 s where %s > 0 / = 0 (n %d / %d)" % (
                    tn, gname, int(pos.sum()), int((~pos).sum()))] = [
                    float(s_[pos, 2].mean()) if pos.any() else None, float(s_[~pos, 2].mean()) if (~pos).any() else None]
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("root")
    ap.add_argument("--n", type=int, default=50)
    ap.add_argument("--min", type=float, default=8.0)
    ap.add_argument("--out")
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--debug", action="store_true")
    ap.add_argument("--undecided", action="store_true")
    a = ap.parse_args()
    below_normal()
    paths = sorted(glob.glob(os.path.join(a.root, "*", "*.npz"))) or sorted(glob.glob(os.path.join(a.root, "*.npz")))
    rng = np.random.default_rng(a.seed)
    rng.shuffle(paths)
    games = []
    t0 = time.time()
    for p in paths:
        if len(games) >= a.n:
            break
        try:
            gm = read_game(p, a.min)
        except Exception as e:  # a broken recording is skipped, and said so
            print("skip %s: %s" % (Path(p).name, e), flush=True)
            continue
        if gm is None:
            continue
        games.append(gm)
        print("%d %s %.0f s" % (len(games), Path(p).name, time.time() - t0), flush=True)
    res = analyse(games)
    print(json.dumps(res, indent=1))
    if a.out:
        Path(a.out).write_text(json.dumps(res, indent=1))


if __name__ == "__main__":
    main()
