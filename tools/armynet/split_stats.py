#!/usr/bin/env python3
"""Selection statistics when enemy army comes through to our economy (Fable 12-05 evening, jobs design part 2): what a seat's
next order batches are, measured as selections, with no job named.

An event: the start of a raid_answer stretch (enemy army at the seat's extractors while its own army near them outweighs
it: the reference situation, a few units through toward the economy, a split affordable); the intruders are those of
its first second. The seat's standing groups at that second are the
model's forces (Game.example 'force': a live order batch is one force, units in none are clustered by place). Then,
over the next WINDOW_S, the seat's order batches of armed ground units (decisions with the same frame and group):
- the first batch, and the first batch with a target within TOWARD_R of an intruder (toward them; a unit already that
  near is not counted as sent);
for each: the delay from the event, whether it is a split (a strict subset of one standing group), the whole of one
group, or spans groups; its share of the metal of the group(s) it draws from; its metal over the intruders' then; and
what the remainder of those groups does over the next REST_S: ordered again (another batch), moved (centre more than
MOVED_R from where it stood), or stayed.

    python tools/armynet/split_stats.py --list <npz list> [--list ...] [--save rows.npz] | --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import raid_answer  # noqa: E402
from data import Game  # noqa: E402

TOWARD_R, MOVED_R = 600.0, 300.0
WINDOW_S, REST_S = 60, 30
ARMY, COM, STATIC = 3, 2, 0
KINDS = ("split", "whole", "spans")
COLS = ("seat", "game", "team", "start", "int_m", "army_m",
        "a_delay", "a_kind", "a_share", "a_ratio", "a_rest_ord", "a_rest_moved",
        "t_delay", "t_kind", "t_share", "t_ratio", "t_rest_ord", "t_rest_moved")


def rows_at(g, f):
    a, b = np.searchsorted(g.frames, [f, f + 1])
    return slice(int(a), int(b))


def events(g, t, at, x, z, built, keep):
    """[(first second, intruder rows slice, intruder mask)]: the starts of raid_answer's stretches (enemy army at our
    extractors while our army near them outweighs it: a few units through, a split affordable)"""
    out = []
    secs = keep.get(t, {})
    for f0, _ in raid_answer.stretches(sorted(secs)):
        sl = rows_at(g, f0)
        al, cl, ok = g.ually[sl], g.ucls[sl], built[sl]
        en = (al != at) & (al >= 0) & (cl == ARMY)
        m = en & np.isin(x[sl], secs[f0][0]) & np.isin(z[sl], secs[f0][1])
        if m.any():
            out.append((f0, sl, m))
    return out


def batch_row(g, b, f0, uforce, fmetal, mdef, int_xy, int_m, dec_t, x, z, built):
    ids = [int(v) for v in b[:, 3] if int(v) in uforce]   # units outside the standing groups read (token cap) left out
    if not ids:
        return {}
    fs = {uforce.get(v, -1) for v in ids}
    fs.discard(-1)
    bm = sum(float(g.d_metal[mdef[v]]) for v in ids if v in mdef)
    if len(fs) == 1:
        k = next(iter(fs))
        members = [u for u, ff in uforce.items() if ff == k]
        kind = 1 if set(members) <= set(ids) else 0
    else:
        kind = 2
    gm = sum(fmetal.get(k, 0.0) for k in fs)
    rest = [u for u, ff in uforce.items() if ff in fs and u not in set(ids)]
    fb = int(b[0, 0])
    ro = rm = np.nan
    if rest:
        later = dec_t[(dec_t[:, 0] > fb) & (dec_t[:, 0] <= fb + REST_S * 30)]
        ordered = set(int(v) for v in later[:, 3]) & set(rest)
        rmet = {u: float(g.d_metal[mdef[u]]) for u in rest if u in mdef}
        tot = max(sum(rmet.values()), 1.0)
        ro = sum(rmet.get(u, 0) for u in ordered) / tot
        s0, s1 = rows_at(g, fb - fb % 10), rows_at(g, fb - fb % 10 + REST_S * 30)
        p0 = {int(u): i for i, u in enumerate(g.uid[s0])}
        p1 = {int(u): i for i, u in enumerate(g.uid[s1])}
        both = [u for u in rest if u in p0 and u in p1 and u not in ordered]
        if both:
            w = np.array([rmet.get(u, 0) for u in both])
            mv = np.array([np.hypot(x[s1][p1[u]] - x[s0][p0[u]], z[s1][p1[u]] - z[s0][p0[u]]) for u in both])
            rm = float(w[mv > MOVED_R].sum() / tot)
    return {"delay": (fb - f0) / 30, "kind": kind, "share": bm / max(gm, 1.0), "ratio": bm / max(int_m, 1.0),
            "rest_ord": ro, "rest_moved": rm}


def game(path):
    keep = {}
    raid_answer.game(path, keep=keep)
    g = Game(path)
    z = np.load(path)
    dec = pred_batches.decisions(path, z["decisions"])   # BARAI_PRED_DIR: the model's predicted batches
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    metal = g.d_metal[g.udef]
    fi = np.unique(g.uid, return_index=True)
    mdef = dict(zip(fi[0].tolist(), g.udef[fi[1]].tolist()))
    armed = {k for k, v in mdef.items() if int(g.d_cls[v]) == ARMY}
    coms = sorted(t for t in set(g.uteam[g.ucls == COM].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, coms)
    out = []
    for t in coms:
        at = g.ally_of.get(t, t)
        dt = dec[(dec[:, 2] == t)]
        dt = dt[np.array([int(v) in armed for v in dt[:, 3]], bool)] if len(dt) else dt
        if not len(dt):
            continue
        for f0, sl, im in events(g, t, at, x, zz, built, keep):
            ex = g.example(t, f0)
            if ex is None or not len(ex["tok"]):
                continue
            uforce = {int(v): int(k) for v, k in zip(ex["uid"], ex["force"]) if k >= 0 and int(v) in armed}
            if not uforce:
                continue
            fmetal = {}
            for v, k in uforce.items():
                fmetal[k] = fmetal.get(k, 0.0) + float(g.d_metal[mdef[v]])
            ix, iz = x[sl][im], zz[sl][im]
            int_m = float(metal[sl][im].sum())
            own_now = (g.uteam[sl] == t) & (g.ucls[sl] == ARMY) & built[sl]
            row = {"seat": kinds.get(t, "?"), "game": Path(path).stem, "team": t, "start": f0 / 1800, "int_m": int_m,
                   "army_m": float(metal[sl][own_now].sum())}
            for c in COLS[6:]:
                row[c] = np.nan
            w = dt[(dt[:, 0] >= f0) & (dt[:, 0] <= f0 + WINDOW_S * 30)]
            if len(w):
                keys = sorted(set(zip(w[:, 0].astype(np.int64).tolist(), w[:, 7].astype(np.int64).tolist())))
                pos = {int(v): i for i, v in enumerate(g.uid[sl])}
                first_any = first_tow = None
                for fb, gb in keys:
                    b = w[(w[:, 0] == fb) & (w[:, 7] == gb)]
                    if first_any is None:
                        first_any = b
                    if first_tow is None:
                        tow = np.hypot(b[:, 5][:, None] - ix[None], b[:, 6][:, None] - iz[None]).min(1) <= TOWARD_R
                        away = np.array([int(v) not in pos or np.hypot(x[sl][pos[int(v)]] - ix, zz[sl][pos[int(v)]] - iz).min()
                                         > TOWARD_R for v in b[:, 3]], bool)
                        if (tow & away).any():
                            first_tow = b[tow & away]
                    if first_any is not None and first_tow is not None:
                        break
                for pre, b in (("a_", first_any), ("t_", first_tow)):
                    if b is not None:
                        r = batch_row(g, b, f0, uforce, fmetal, mdef, (ix, iz), int_m, dt, x, zz, built)
                        for k, v in r.items():
                            row[pre + k] = v
            out.append(row)
    return out


def report(R):
    early = R["start"] < 8
    print("enemy army through to our extractors (raid_answer stretch starts): the seat's next order batches of armed units (within %d s), as selections" % WINDOW_S)
    for pre, what in (("a_", "the first batch"), ("t_", "the first batch sent toward the intruders")):
        print("\n%s: share of events with one | delay s | split / whole group / spans groups | share of the groups'"
              " metal | metal over the intruders' | remainder ordered again / moved (by metal) -- medians" % what)
        for seat in sorted(set(R["seat"])):
            cells = []
            for m in ((R["seat"] == seat) & early, (R["seat"] == seat) & ~early):
                n = int(m.sum())
                o = m & np.isfinite(R[pre + "delay"])
                if not o.any():
                    cells.append("n %5d none" % n)
                    continue
                kd = [float((R[pre + "kind"][o] == i).mean()) for i in range(3)]

                def md(c, mm=o):
                    v = R[pre + c][mm]
                    v = v[np.isfinite(v)]
                    return float(np.median(v)) if len(v) else float("nan")
                sp = o & (R[pre + "kind"] == 0)
                cells.append("n %5d had %.2f %4.1fs %.2f/%.2f/%.2f share %.2f x%.2f rest %.2f/%.2f (splits: share %.2f"
                             " rest %.2f/%.2f)" % (n, o.sum() / max(n, 1), md("delay"), *kd, md("share"), md("ratio"),
                                                    md("rest_ord"), md("rest_moved"), md("share", sp), md("rest_ord", sp),
                                                    md("rest_moved", sp)))
            print("  %-8s first 8 min %s\n  %-8s after       %s" % (seat, cells[0], "", cells[1]))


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
