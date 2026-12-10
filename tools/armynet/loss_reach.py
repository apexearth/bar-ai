#!/usr/bin/env python3
"""'Loss in reach' (Fable 12-05 (A), analysis only): for a force's decision at frame f, the metal value of the side's own
economy buildings (extractors, generators, converters: replay_dataset.ECO) killed by the enemy within reach of the
force's position at f over (f, f + W], reach = the force's slowest unit's speed x 30 s, capped at CAP. Measured the
same way whatever the force did (clicked, kept, nothing), so actions are comparable. W = 60 and 90 s.

States as serve_rule.py: raid states (raid_answer stretches, first 8 min, the seat's force nearest the intruders,
every 10 s) and other states (the outcome_eval sample, every force, teams not in a raid stretch). Actions from the
outcome labels: clicked (onto the raid: the click cell within ANSWER_R of an intruder; or elsewhere), keep, none.

    python tools/armynet/loss_reach.py --list <npz list> [--human-list <list>] [--per-game 40] [--cap 1500]
        [--save rows.npz]  |  --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
import standing  # noqa: E402
from data import G, Game  # noqa: E402

REACH_S = 30
COLS = ("grp", "raid", "act", "gm", "reach", "l60", "l90", "o_kind", "s60", "s90", "answered")
SMALL = 800.0   # the second reach beside --cap (Fable 12-05: the 1500 disc is the same for nearly every force)
ACTS = ("click raid", "click else", "keep", "none")


def loss_in(g, ally, f, x, z, r, w):
    if not hasattr(g, "_dth"):
        g.place_outcome(ally, f, x, z, 1)   # builds g._dth: (frame, value, ally, x, z, eco) of enemy-caused deaths
    df, dv, da, dx, dz, de = g._dth
    lo, hi = np.searchsorted(df, [f, f + w * 30], "right")
    s = slice(lo, hi)
    m = de[s] & (da[s] == ally) & ((dx[s] - x) ** 2 + (dz[s] - z) ** 2 <= r * r)
    return float(dv[s][m].sum())


def rows_of(g, ex, t, f, forces, grp, raid, cap, CX, CZ, near=None, answered=False):
    ally = g.ally_of.get(int(t))
    if ally is None:
        return []
    tok = ex["tok"]
    ux, uz = tok[:, 10] * g.mapx, tok[:, 11] * g.mapz
    metal, speed = np.expm1(tok[:, 4]), tok[:, 6] * 100
    out = []
    for k in forces:
        mem = np.flatnonzero(ex["force"] == k)
        if not len(mem) or k >= len(ex["f_mask"]) or not ex["f_mask"][k] or ex["o_kind"][k] < 0:
            continue
        kind = int(ex["o_kind"][k])
        oc = int(ex["o_cell"][k])
        if kind == 0:
            act = 0 if (near is not None and oc >= 0 and near[oc]) else 1
        else:
            act = kind + 1
        x, z = float(ux[mem].mean()), float(uz[mem].mean())
        r = min(max(float(speed[mem].min()), 1.0) * REACH_S, cap)
        out.append({"grp": grp, "raid": raid, "act": act, "gm": float(metal[mem].sum()), "reach": r,
                    "l60": loss_in(g, ally, f, x, z, r, 60), "l90": loss_in(g, ally, f, x, z, r, 90), "o_kind": kind,
                    "s60": loss_in(g, ally, f, x, z, min(r, SMALL), 60), "s90": loss_in(g, ally, f, x, z, min(r, SMALL), 90),
                    "answered": bool(answered)})
    return out


def game(path, per_game, cap, human_only):
    keep = {}
    ra = raid_answer.game(path, keep=keep)
    seat = {r["team"]: r["seat"] for r in ra}
    g = Game(path, neg_share=0.0)
    CX, CZ = standing.cell_centres(G, g.mapx, g.mapz)
    out = []
    for t, secs in keep.items():
        if human_only and seat.get(t) != "human":
            continue
        last = -1 << 40
        for f in sorted(secs):
            if f - last < 300:
                continue
            last = f
            ix, iz = secs[f][0], secs[f][1]
            ex = g.example(t, f)
            if ex is None or not len(ex["tok"]):
                continue
            ux, uz = ex["tok"][:, 10] * g.mapx, ex["tok"][:, 11] * g.mapz
            cx, cz = float(np.mean(ix)), float(np.mean(iz))
            best, bd = None, 1e18
            for k in sorted(set(int(v) for v in ex["force"] if v >= 0)):
                mem = np.flatnonzero(ex["force"] == k)
                d = float(np.hypot(ux[mem].mean() - cx, uz[mem].mean() - cz))
                if d < bd:
                    best, bd = k, d
            if best is None:
                continue
            near = (np.hypot(CX[:, None] - ix[None], CZ[:, None] - iz[None]) <= raid_answer.ANSWER_R).any(1)
            out += rows_of(g, ex, t, f, [best], seat.get(t, "?"), True, cap, CX, CZ, near, secs[f][2])
    if g.examples:
        for t, f in g.examples[::max(1, len(g.examples) // per_game)]:
            if human_only and seat.get(t) != "human":
                continue
            if any(abs(f - s) <= 150 for s in keep.get(t, {})):
                continue
            ex = g.example(t, f)
            if ex is None or not len(ex["tok"]):
                continue
            out += rows_of(g, ex, t, f, range(len(ex["f_mask"])), seat.get(t, "?"), False, cap, CX, CZ)
    return out


def auc(hi, lo):
    """P(a value from hi > one from lo), ties half: how well the measure separates the two sets"""
    if not len(hi) or not len(lo):
        return float("nan")
    allv = np.concatenate([hi, lo])
    r = np.argsort(np.argsort(allv, kind="stable"), kind="stable").astype(np.float64) + 1
    for v in np.unique(allv):   # average ranks over ties
        m = allv == v
        r[m] = r[m].mean()
    return float((r[:len(hi)].sum() - len(hi) * (len(hi) + 1) / 2) / (len(hi) * len(lo)))


def report(R):
    if "answered" in R and R["raid"].any():
        print("\nanswered against unanswered raid states (every action): mean loss and AUC (unanswered above answered)")
        for grp in sorted(set(R["grp"])):
            s = (R["grp"] == grp) & R["raid"]
            a_, u_ = s & R["answered"], s & ~R["answered"]
            print("  %-7s n %d / %d | " % (grp, a_.sum(), u_.sum()) + " | ".join(
                "%s %.0f vs %.0f AUC %.3f" % (lab, R[c][a_].mean() if a_.any() else np.nan,
                                               R[c][u_].mean() if u_.any() else np.nan, auc(R[c][u_], R[c][a_]))
                for lab, c in (("1500/60s", "l60"), ("1500/90s", "l90"), ("800/60s", "s60"), ("800/90s", "s90"))))
    for cols, lab in ((("l60", "l90"), "reach min(speed x 30 s, %.0f)" % CAP_USED), (("s60", "s90"), "reach %.0f" % SMALL)):
        if cols[0] in R:
            report_reach(R, cols, lab)


def report_reach(R, cols, lab):
    print("\n#### %s" % lab)
    for grp in sorted(set(R["grp"])):
        s = R["grp"] == grp
        print("\n== %s" % grp)
        print("  %-26s %7s | %-34s | %-34s" % ("", "n", "loss in reach, 60 s: mean  >0  per force metal",
                                              "90 s: mean  >0  per force metal"))
        sets = [("raid states, " + a, s & R["raid"] & (R["act"] == i)) for i, a in enumerate(ACTS)]
        sets += [("raid states, stayed", s & R["raid"] & (R["act"] >= 2)),
                 ("other states, stayed", s & ~R["raid"] & (R["act"] >= 2)),
                 ("other states, clicked", s & ~R["raid"] & (R["act"] <= 1))]
        for name, m in sets:
            if not m.any():
                print("  %-26s %7d" % (name, 0))
                continue
            cells = []
            for col in cols:
                v = R[col][m]
                cells.append("%10.0f %5.2f %10.3f" % (v.mean(), (v > 0).mean(), (v / np.maximum(R["gm"][m], 1)).mean()))
            print("  %-26s %7d | %-34s | %-34s" % (name, m.sum(), cells[0], cells[1]))
        st = s & (R["act"] >= 2)
        tot = R[cols[0]][s].sum()
        print("  share of this seat's 60 s loss-in-reach carried by staying forces: %.2f (raid states %.2f)" % (
            R[cols[0]][st].sum() / max(tot, 1), R[cols[0]][st & R["raid"]].sum() / max(tot, 1)))
        print("  reach: median %.0f, capped %.2f" % (np.median(R["reach"][s]), (R["reach"][s] >= CAP_USED - 1).mean()))


CAP_USED = 1500.0


def main(a):
    global CAP_USED

    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    CAP_USED = float(opt("--cap", "1500"))
    if "--load" in a:
        z = np.load(opt("--load", ""), allow_pickle=True)
        R = {c: z[c] for c in COLS if c in z.files}
    else:
        raid_answer.UNTIL_F = 8 * 1800
        rows = []
        for lst, human in ((opt("--list", ""), False), (opt("--human-list", ""), True)):
            if not lst:
                continue
            for p in [s.strip() for s in open(lst, encoding="utf-8") if s.strip()]:
                try:
                    rows += game(p, int(opt("--per-game", "40")), CAP_USED, human)
                except Exception as e:
                    print("skip", p, repr(e)[:160], file=sys.stderr)
        R = {c: np.array([r[c] for r in rows]) for c in COLS}
        if "--save" in a:
            np.savez_compressed(opt("--save", ""), **R)
    print("loss in reach: own economy buildings killed by the enemy within min(speed x %d s, %.0f) of the force, "
          "%d force rows" % (REACH_S, CAP_USED, len(R["grp"])))
    report(R)


if __name__ == "__main__":
    main(sys.argv[1:])
