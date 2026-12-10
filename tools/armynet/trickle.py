#!/usr/bin/env python3
"""Trickle (his hosted games 12-05, group-model-requirements.md last section): does a side send its army into the enemy
a few units at a time?

A forward order: an order batch (decisions with one frame and group) of a seat's armed ground units, with a place
LOCAL_R or more from the batch's centre, where the seat's side knows enemy strength: remembered enemy armed ground army
within REACH_R of the place (faded over 60 s, as the balance planes) plus remembered enemy turrets whose range covers
it. A batch most of whose units were sent to within REISSUE_R of the same place in the last REISSUE_S is a re-issue
(an AI re-gives the same order every few seconds): not a forward order, but it counts for others' joined. Per forward
order:
- ratio: the batch's metal over that enemy strength;
- others: the seat's other armed ground metal (built, not in the batch) that could walk to the place within WALK_S
  (distance over its speed), and the allies' (ally_m);
- joined: a batch of other units of the seat ordered to within JOIN_DEST_R of the same place within JOIN_S before or
  after;
- alone_more: not joined, and more than the batch's own metal stood within WALK_S of the place;
- lost: of the batch's units, the metal killed by the enemy within LOSS_S (recorded games only);
- gathered: some of the batch's units were ordered in the GATHER_S before to a place beside other own army (a join:
  a place with no enemy strength, within JOIN_R of own armed units not in that batch weighing at least half of it).

Seats as raid_answer.seat_kinds (model / rules / human ...). Under BARAI_PRED_DIR (pred_batches.py) the predicted
teams' orders replace the recorded ones; the state is still the recorded one (open loop), so lost is left out there.

    python tools/armynet/trickle.py --list <npz list> [--save rows.npz] | --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import raid_answer  # noqa: E402
from data import Game  # noqa: E402

LOCAL_R, REACH_R, TURRET_PAD = 600.0, 1000.0, 100.0
WALK_S, JOIN_S, JOIN_DEST_R, LOSS_S = 30.0, 20.0, 800.0, 60.0
REISSUE_S, REISSUE_R = 30.0, 300.0
GATHER_S, JOIN_R = 90.0, 600.0
FADE_S = 60.0
ARMY, STATIC = 3, 0
COLS = ("seat", "game", "team", "minute", "fm", "em", "ratio", "others", "ally_m", "joined", "alone_more", "lost",
        "gathered")


def rows_at(g, f):
    a, b = np.searchsorted(g.frames, [f - f % 10, f - f % 10 + 1])
    return slice(int(a), int(b))


def game(path):
    g = Game(path, neg_share=0.0)
    z = np.load(path)
    rec = z["decisions"]
    if "ai_decisions" in z.files and len(z["ai_decisions"]):
        have = set(rec[:, 2].astype(np.int64).tolist()) if len(rec) else set()
        ai = z["ai_decisions"]
        ai = ai[~np.isin(ai[:, 2].astype(np.int64), list(have))]
        w = max(rec.shape[1] if rec.ndim == 2 else 0, ai.shape[1])
        rec, ai = (np.pad(m, ((0, 0), (0, w - m.shape[1]))) if m.ndim == 2 else m.reshape(0, w) for m in (rec, ai))
        rec = np.concatenate([rec, ai.astype(rec.dtype)]) if len(rec) else ai
    dec = pred_batches.decisions(path, rec)
    pred = bool(pred_batches.PRED_DIR)
    kills = z["kills"] if "kills" in z.files else np.zeros((0, 8))
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    metal = g.d_metal[g.udef]
    armed = (g.ucls == ARMY) & (g.d_g[g.udef] > 0) & built
    teams = sorted(t for t in set(g.uteam[g.ucls == 2].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, teams)
    out = []
    for t in teams:
        if t not in g.ally_of or g.ally_of[t] not in g.allies:
            continue
        ally = g.ally_of[t]
        k = g.allies.index(ally)
        dt = dec[dec[:, 2] == t] if len(dec) else dec
        if not len(dt):
            continue
        keys = np.unique(dt[:, [0, 7]], axis=0)
        batches = []
        last = {}   # uid -> (frame, x, z) of its last order
        for fr, gr in keys:
            b = dt[(dt[:, 0] == fr) & (dt[:, 7] == gr)]
            f = int(fr)
            sl = rows_at(g, f)
            pos = {int(v): i for i, v in enumerate(g.uid[sl])}
            idx = [pos[int(v)] for v in b[:, 3] if int(v) in pos]
            idx = [i for i in idx if g.uteam[sl][i] == t and armed[sl][i]]
            tgt = b[b[:, 5] >= 0]
            if not idx or not len(tgt):
                continue
            px, pz = float(tgt[:, 5].mean()), float(tgt[:, 6].mean())
            bx, bz, bm = x[sl][idx], zz[sl][idx], metal[sl][idx]
            fm = float(bm.sum())
            ids = set(int(g.uid[sl][i]) for i in idx)
            # an AI re-gives a unit the same order every few seconds: a batch most of whose units were sent to within
            # REISSUE_R of this place in the last REISSUE_S is a re-issue, kept for the join test only
            same = sum(1 for v in ids if v in last and f - last[v][0] <= REISSUE_S * 30
                       and np.hypot(last[v][1] - px, last[v][2] - pz) <= REISSUE_R)
            for v in ids:
                last[v] = (f, px, pz)
            reissue = same * 2 > len(ids)
            if np.hypot(px - np.average(bx, weights=bm), pz - np.average(bz, weights=bm)) < LOCAL_R:
                continue
            mx, mz, md, mage, mst, _, _ = g._memory(k, f - f % 10, ally)
            em = 0.0
            if len(md):
                d = np.hypot(mx - px, mz - pz)
                arm = ~mst & (g.d_cls[md] == ARMY) & (g.d_g[md] > 0) & (d <= REACH_R)
                tur = mst & (g.d_g[md] > 0) & (d <= g.d_range[md] + TURRET_PAD)
                em = float((g.d_metal[md[arm]] * np.exp(-mage[arm] / FADE_S)).sum() + g.d_metal[md[tur]].sum())
            own = (g.uteam[sl] == t) & armed[sl]
            own_out = own & ~np.isin(g.uid[sl], list(ids))
            batches.append({"f": f, "px": px, "pz": pz, "fm": fm, "em": em, "ids": ids, "sl": sl, "own_out": own_out,
                            "re": reissue})
        for i, b in enumerate(batches):
            if b["em"] > 0:
                continue
            sl = b["sl"]
            near = b["own_out"] & (np.hypot(x[sl] - b["px"], zz[sl] - b["pz"]) <= JOIN_R)
            b["join"] = float(metal[sl][near].sum()) >= 0.5 * b["fm"]
        for b in batches:
            if b["em"] <= 0 or b["re"]:
                continue
            f, sl = b["f"], b["sl"]
            d = np.hypot(x[sl] - b["px"], zz[sl] - b["pz"])
            spd = np.maximum(g.d_speed[g.udef[sl]], 1.0)
            reach = d / spd <= WALK_S
            others = float(metal[sl][b["own_out"] & reach].sum())
            ally_m = float(metal[sl][(g.ually[sl] == ally) & (g.uteam[sl] != t) & armed[sl] & reach].sum())
            joined = any(o is not b and (o["ids"] - b["ids"]) and abs(o["f"] - f) <= JOIN_S * 30
                         and np.hypot(o["px"] - b["px"], o["pz"] - b["pz"]) <= JOIN_DEST_R for o in batches)
            gathered = any(o.get("join") and f - GATHER_S * 30 <= o["f"] < f and o["ids"] & b["ids"] for o in batches)
            lost = np.nan
            if not pred and len(kills):
                kk = kills[(kills[:, 0] > f) & (kills[:, 0] <= f + LOSS_S * 30) & (kills[:, 5] > 0)]
                hit = np.isin(kk[:, 1].astype(np.int64), list(b["ids"]))
                lost = float(g.d_metal[kk[hit, 2].astype(np.int64)].sum()) if hit.any() else 0.0
            out.append({"seat": ("pred-" if pred else "") + kinds.get(t, "?"), "game": Path(path).stem, "team": t,
                        "minute": f / 1800, "fm": b["fm"], "em": b["em"], "ratio": b["fm"] / b["em"], "others": others,
                        "ally_m": ally_m, "joined": joined, "alone_more": (not joined) and others > b["fm"],
                        "lost": lost, "gathered": gathered})
    return out


def report(R):
    print("forward orders (a place where the side knows enemy army or turret cover): per seat kind and phase")
    print("  %-12s %-6s %6s | %7s %7s | %8s | %7s %7s | %8s" % (
        "seat", "phase", "orders", "<0.5x", "med x", "alone>", "joined", "gather", "lost/m"))
    for seat in sorted(set(R["seat"])):
        for ph, lo, hi in (("<8", 0, 8), ("8+", 8, 1e9), ("all", 0, 1e9)):
            s = (R["seat"] == seat) & (R["minute"] >= lo) & (R["minute"] < hi)
            if not s.any():
                continue
            fm = R["fm"][s]
            lost = R["lost"][s]
            lm = "%8.2f" % (np.nansum(lost) / fm[~np.isnan(lost)].sum()) if (~np.isnan(lost)).any() else "%8s" % "-"
            print("  %-12s %-6s %6d | %7.2f %7.2f | %8.2f | %7.2f %7.2f | %s" % (
                seat, ph, s.sum(), (R["ratio"][s] < 0.5).mean(), np.median(R["ratio"][s]),
                fm[R["alone_more"][s].astype(bool)].sum() / max(fm.sum(), 1e-9),
                R["joined"][s].mean(), R["gathered"][s].mean(), lm))
    print("  <0.5x: share of forward orders sent at under half the enemy strength there; med x: median strength ratio;"
          " alone>: share of forward metal sent alone (no batch to the same place within %ds either way) while more than its own"
          " metal stood within %ds' walk; joined: share with such a batch; gather: share whose units joined other own"
          " army in the %ds before; lost/m: metal lost within %ds over metal sent" % (JOIN_S, WALK_S, GATHER_S, LOSS_S))


def main(a):
    if "--load" in a:
        z = np.load(a[a.index("--load") + 1], allow_pickle=True)
        report({c: z[c] for c in z.files})
        return 0
    paths = []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
    rows = []
    for p in paths:
        try:
            rows += game(p)
        except FileNotFoundError as e:
            print("skip %s: %s" % (Path(p).stem, e), file=sys.stderr)
        print("%s done, %d forward orders" % (Path(p).stem, len(rows)), file=sys.stderr, flush=True)
    if not rows:
        print("no forward orders")
        return 1
    R = {c: np.array([r[c] for r in rows]) for c in COLS}
    if "--save" in a:
        np.savez_compressed(a[a.index("--save") + 1], **R)
    report(R)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
