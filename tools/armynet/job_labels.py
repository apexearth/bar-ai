#!/usr/bin/env python3
"""Hindsight job labels (jobs design, part 2; Fable 12-05): is a force's job readable from a recording, and do the model
seat's forces have one?

Every SAMPLE_S, for each seat, the forces of the model's own partition (Game.example 'force'). A force's job is the
first in this order that it made contact with over the next H_S (a unit of it within CONTACT_R), checked every STEP_S
(the first contact alone is kept beside it, 'first'):
  answer  enemy army on our ground (within GROUND_R of a building of our side)
  raid    an enemy economy building
  push    another enemy building, or enemy army on their ground
  front   enemy army on neither side's ground
With no contact, by where it went along our start -> their start axis (its metal-weighted centre, in axis lengths):
  advance (> +MOVE), fall back (< -MOVE), reserve (otherwise).

Readability, per seat: coverage (force metal with a contact job), persistence (the job of the force that carries most
of the same units SAMPLE_S later is the same), and, where the force was clicked at the sample (o_kind 0), the distance
from the click cell to the job's contact place against the distance from the click to the force (does the click point
at the job).

    python tools/armynet/job_labels.py --list <npz list> [--list ...] [--save rows.npz] | --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
import standing  # noqa: E402
from data import G, Game  # noqa: E402

SAMPLE_S, H_S, STEP_S = 10, 90, 3
CONTACT_R, GROUND_R, MOVE = 600.0, 1000.0, 0.1
JOBS = ("answer", "raid", "push", "front", "advance", "fall back", "reserve")
ARMY, COM, STATIC = 3, 2, 0
COLS = ("seat", "game", "team", "frame", "force", "metal", "job", "first", "t_contact", "cx", "cz", "click_d", "force_d",
        "persist")


def rows_at(g, f):
    a, b = np.searchsorted(g.frames, [f, f + 1])
    return slice(int(a), int(b))


def mind(px, pz, qx, qz):
    if not len(qx) or not len(px):
        return np.full(len(px), np.inf), np.zeros(len(px), np.int64)
    d = np.hypot(px[:, None] - qx[None], pz[:, None] - qz[None])
    return d.min(1), d.argmin(1)


def game(path):
    g = Game(path)
    u = g.units
    x, z = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    eco = np.asarray(g.d_eco, bool)[g.udef]
    metal = g.d_metal[g.udef]
    coms = sorted(t for t in set(g.uteam[g.ucls == COM].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, coms)
    start = {}
    for t in coms:
        i = np.flatnonzero((g.uteam == t) & (g.ucls == COM))
        if len(i):
            start[t] = (float(x[i[0]]), float(z[i[0]]))
    CX, CZ = standing.cell_centres(G, g.mapx, g.mapz)
    last = int(g.frames[-1])
    out = []
    for t in coms:
        at = g.ally_of.get(t, t)
        foes = [start[o] for o in coms if g.ally_of.get(o, o) != at and o in start]
        if t not in start or not foes:
            continue
        ax0 = np.array(start[t])
        axv = np.mean(foes, 0) - ax0
        axl2 = max(float(axv @ axv), 1.0)
        prev = None   # (uid -> job) of the last sample
        for f in range(SAMPLE_S * 30 * 6, last - H_S * 30, SAMPLE_S * 30):
            ex = g.example(t, f)
            if ex is None or not len(ex["tok"]):
                prev = None
                continue
            fid, uids = ex["force"], np.asarray(ex["uid"])
            ks = sorted(set(int(k) for k in fid if k >= 0))
            if not ks:
                prev = None
                continue
            job = {k: None for k in ks}
            first = {k: None for k in ks}
            tc = {k: np.nan for k in ks}
            place = {k: (np.nan, np.nan) for k in ks}
            for s in range(f + STEP_S * 30, f + H_S * 30 + 1, STEP_S * 30):
                if all(job[k] == 0 for k in ks):
                    break
                sl = rows_at(g, s)
                if sl.stop <= sl.start:
                    continue
                al, cl, ok = g.ually[sl], g.ucls[sl], built[sl]
                sx, sz = x[sl], z[sl]
                mine = al == at
                en = (al != at) & (al >= 0)
                own_st = mine & (cl == STATIC) & ok
                en_st = en & (cl == STATIC) & ok
                en_army = en & np.isin(cl, (ARMY, COM)) & ok
                ea = np.flatnonzero(en_army)
                d_own, _ = mind(sx[ea], sz[ea], sx[own_st], sz[own_st])
                d_their, _ = mind(sx[ea], sz[ea], sx[en_st], sz[en_st])
                sets = [ea[d_own <= GROUND_R], np.flatnonzero(en_st & eco[sl]), np.flatnonzero(en_st & ~eco[sl]),
                        ea[(d_own > GROUND_R) & (d_their <= GROUND_R)], ea[(d_own > GROUND_R) & (d_their > GROUND_R)]]
                jobs_of = (0, 1, 2, 2, 3)
                pos = {int(v): i for i, v in enumerate(g.uid[sl])}
                for k in ks:
                    if job[k] == 0:
                        continue
                    r = [pos[int(v)] for v in uids[fid == k] if int(v) in pos]
                    if not r:
                        continue
                    px, pz = sx[r], sz[r]
                    for st, j in zip(sets, jobs_of):
                        if job[k] is not None and j >= job[k]:
                            break
                        d, w = mind(px, pz, sx[st], sz[st])
                        if len(d) and d.min() <= CONTACT_R:
                            if first[k] is None:
                                first[k] = j
                            job[k], tc[k] = j, (s - f) / 30
                            q = st[w[int(d.argmin())]]
                            place[k] = (float(sx[q]), float(sz[q]))
                            break
            # no contact: where it went along the axis
            sl0, sl1 = rows_at(g, f), rows_at(g, f + H_S * 30)
            p0 = {int(v): i for i, v in enumerate(g.uid[sl0])}
            p1 = {int(v): i for i, v in enumerate(g.uid[sl1])}
            cur = {}
            for k in ks:
                mem = uids[fid == k]
                if job[k] is None:
                    both = [int(v) for v in mem if int(v) in p0 and int(v) in p1]
                    if both:
                        a0 = np.array([[x[sl0][p0[v]], z[sl0][p0[v]]] for v in both])
                        a1 = np.array([[x[sl1][p1[v]], z[sl1][p1[v]]] for v in both])
                        dl = float(((a1 - a0).mean(0)) @ axv) / axl2
                        job[k] = 4 if dl > MOVE else (5 if dl < -MOVE else 6)
                    else:
                        job[k] = 6
                fm = np.flatnonzero(fid == k)
                fx = float(np.mean(ex["tok"][fm, 10])) * g.mapx
                fz = float(np.mean(ex["tok"][fm, 11])) * g.mapz
                click_d = force_d = np.nan
                if k < len(ex["o_kind"]) and int(ex["o_kind"][k]) == 0 and int(ex["o_cell"][k]) >= 0:
                    c = int(ex["o_cell"][k])
                    force_d = float(np.hypot(CX[c] - fx, CZ[c] - fz))
                    if np.isfinite(place[k][0]):
                        click_d = float(np.hypot(CX[c] - place[k][0], CZ[c] - place[k][1]))
                pj = np.nan
                if prev:
                    olds = [prev[int(v)] for v in mem if int(v) in prev]
                    if olds:
                        pj = float(max(set(olds), key=olds.count) == job[k])
                for v in mem:
                    cur[int(v)] = job[k]
                out.append({"seat": kinds.get(t, "?"), "game": Path(path).stem, "team": t, "frame": f, "force": k,
                            "metal": float(np.expm1(ex["tok"][fm, 4]).sum()), "job": job[k],
                            "first": job[k] if first[k] is None else first[k], "t_contact": tc[k],
                            "cx": place[k][0], "cz": place[k][1], "click_d": click_d, "force_d": force_d,
                            "persist": pj})
            prev = cur
    return out


def report(R):
    for col, what in (("job", "the first job in order contacted"), ("first", "the first contact alone")):
        if col not in R:
            continue
        print("hindsight jobs (%s, within %d s): share of force metal per job, per seat" % (what, H_S))
        print("  %-10s %7s | %s | %8s %8s" % ("seat", "forces", " ".join("%9s" % j for j in JOBS), "contact", "persist"))
        for seat in sorted(set(R["seat"])):
            s = R["seat"] == seat
            w = R["metal"][s]
            tot = max(w.sum(), 1e-9)
            sh = [w[R[col][s] == i].sum() / tot for i in range(len(JOBS))]
            p = R["persist"][s]
            print("  %-10s %7d | %s | %8.2f %8.2f" % (seat, s.sum(), " ".join("%9.2f" % v for v in sh), sum(sh[:4]),
                                                    np.nanmean(p) if np.isfinite(p).any() else np.nan))
        print()
    print("\nclicked forces with a contact job: click cell to the contact place vs click to the force (median, elmos);"
          " share where the click is nearer the contact place than the force is")
    for seat in sorted(set(R["seat"])):
        s = (R["seat"] == seat) & np.isfinite(R["click_d"])
        if not s.any():
            print("  %-10s none" % seat)
            continue
        line = []
        for i in range(4):
            m = s & (R["job"] == i)
            if m.any():
                line.append("%s n %d click->place %.0f click->force %.0f nearer %.2f" % (
                    JOBS[i], m.sum(), np.median(R["click_d"][m]), np.median(R["force_d"][m]),
                    float((R["click_d"][m] < R["force_d"][m]).mean())))
        print("  %-10s %s" % (seat, " | ".join(line)))


def main(a):
    if "--load" in a:
        z = np.load(a[a.index("--load") + 1], allow_pickle=True)
        report({c: z[c] for c in COLS if c in z.files})
        return 0
    paths = []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
    rows = []
    for p in paths:
        try:
            rows += game(p)
        except Exception as e:
            print("skip %s: %r" % (p, e), file=sys.stderr)
        print("%s done, %d rows" % (Path(p).stem, len(rows)), file=sys.stderr, flush=True)
    R = {c: np.array([r[c] for r in rows]) for c in COLS}
    if "--save" in a:
        np.savez_compressed(a[a.index("--save") + 1], **R)
    report(R)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
