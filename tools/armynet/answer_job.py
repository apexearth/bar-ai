#!/usr/bin/env python3
"""Who took the answer job (Fable 12-05, jobs part 2 addition): for each raid_answer stretch (enemy army at the seat's
extractors, the seat's army within OUR_R outweighing it), which of the seat's units answered, when, and with how much.

Per stretch: the first second the seat's armed metal within ANSWER_R of the intruders matches theirs (answered) or, if
never, the first second any of its units is that near (touched). The answering units are the seat's armed units within
ANSWER_R then. Reported: delays from the stretch start, the answer's metal over the raiders' at that second, the share
of the seat's armed metal sent, and where the answerers came from at the stretch start: their distance to the
intruders, how spread they were (one group or several: the median distance to their own centre), and whether they were
the seat's nearest armed metal (the share of the answer's metal that was among the nearest units, nearest first, until
the raiders' metal is matched). And the first order sending the seat's armed units toward the intruders (a target within
ANSWER_R of one, to a unit not already that near): its delay from the stretch start, the sent metal over the raiders',
and on arrival (half the sent live metal within ANSWER_R) the delay and the same ratio.

    python tools/armynet/answer_job.py --list <npz list> [--list ...] [--until <min>] [--save rows.npz] | --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import raid_answer  # noqa: E402
from data import Game  # noqa: E402

ARMY, COM = 3, 2
COLS = ("seat", "game", "team", "start", "secs", "outcome", "delay", "ratio", "share", "from_d", "spread", "nearest", "n",
        "o_delay", "o_ratio", "arr_delay", "arr_ratio")
OUTCOMES = ("answered", "touched only", "never")


def rows_at(g, f):
    a, b = np.searchsorted(g.frames, [f, f + 1])
    return slice(int(a), int(b))


def game(path):
    keep = {}
    raid_answer.game(path, keep=keep)
    g = Game(path)
    u = g.units
    x, z = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    metal = g.d_metal[g.udef]
    teams = sorted(keep)
    kinds = raid_answer.seat_kinds(path, g, sorted(t for t in set(g.uteam[g.ucls == COM].tolist()) if t >= 0))
    ally = {t: g.ally_of.get(t, t) for t in set(g.uteam.tolist()) if t >= 0}
    dec = pred_batches.decisions(path, np.load(path)["decisions"])   # BARAI_PRED_DIR: predicted batches
    fi = np.unique(g.uid, return_index=True)
    mdef = dict(zip(fi[0].tolist(), g.udef[fi[1]].tolist()))
    cls_of = {k: int(g.d_cls[v]) for k, v in mdef.items()}
    out = []
    for t in teams:
        secs = keep[t]
        memo = {}

        def raiders(s, t=t, secs=secs, memo=memo):
            if s not in memo:
                sl = rows_at(g, s)
                tm = g.uteam[sl]
                en = (g.ucls[sl] == ARMY) & np.array([int(w) in ally and ally[int(w)] != ally[t] for w in tm], bool)
                hit = np.isin(x[sl][en], secs[s][0]) & np.isin(z[sl][en], secs[s][1])
                memo[s] = float(metal[sl][en][hit].sum())
            return memo[s]
        for f0, f1 in raid_answer.stretches(sorted(secs)):
            ss = [s for s in sorted(secs) if f0 <= s <= f1]
            ans = next((s for s in ss if secs[s][2]), None)
            tch = next((s for s in ss if secs[s][3]), None)
            at = ans if ans is not None else tch
            row = {"seat": kinds.get(t, "?"), "game": Path(path).stem, "team": t, "start": f0 / 1800,
                   "secs": (f1 - f0) // 30 + 1, "outcome": 0 if ans is not None else (1 if tch is not None else 2),
                   "delay": np.nan, "ratio": np.nan, "share": np.nan, "from_d": np.nan, "spread": np.nan,
                   "nearest": np.nan, "n": 0}
            if at is not None:
                ix, iz = secs[at][0], secs[at][1]
                sl = rows_at(g, at)
                tm = g.uteam[sl]
                own = (tm == t) & (g.ucls[sl] == ARMY) & built[sl]
                en = (g.ucls[sl] == ARMY) & np.array([int(w) in ally and ally[int(w)] != ally[t] for w in tm], bool)
                ex, ez = x[sl][en], z[sl][en]
                hit = np.isin(ex, ix) & np.isin(ez, iz)
                their = float(metal[sl][en][hit].sum())
                ox, oz = x[sl][own], z[sl][own]
                d = np.hypot(ox[:, None] - ix[None], oz[:, None] - iz[None]).min(1) if len(ox) else np.zeros(0)
                near = d <= raid_answer.ANSWER_R
                ids = set(g.uid[sl][own][near].tolist())
                mine = float(metal[sl][own][near].sum())
                row.update(delay=(at - f0) / 30, ratio=mine / max(their, 1.0), share=mine / max(float(metal[sl][own].sum()), 1.0),
                           n=len(ids))
                s0 = rows_at(g, f0)
                own0 = (g.uteam[s0] == t) & (g.ucls[s0] == ARMY) & built[s0]
                cx, cz = float(np.mean(secs[f0][0])), float(np.mean(secs[f0][1]))
                px, pz, pid, pm = x[s0][own0], z[s0][own0], g.uid[s0][own0], metal[s0][own0]
                was = np.isin(pid, list(ids))
                if was.any():
                    dd = np.hypot(px - cx, pz - cz)
                    row["from_d"] = float(np.average(dd[was], weights=pm[was]))
                    mx, mz = float(np.average(px[was], weights=pm[was])), float(np.average(pz[was], weights=pm[was]))
                    row["spread"] = float(np.median(np.hypot(px[was] - mx, pz[was] - mz)))
                    order = np.argsort(dd)
                    cum = np.cumsum(pm[order])
                    k = int(np.searchsorted(cum, max(their, 1.0))) + 1
                    first = np.zeros(len(pid), bool)
                    first[order[:k]] = True
                    row["nearest"] = float(pm[was & first].sum() / max(pm[was].sum(), 1.0))
            row.update(order_timing(g, dec, t, f0, f1, ss, secs, raiders, x, z, built, metal, cls_of, mdef))
            out.append(row)
    return out


def order_timing(g, dec, t, f0, f1, ss, secs, raiders, x, z, built, metal, cls_of, mdef):
    """The first order of the seat's armed ground units toward the intruders (target within ANSWER_R of one of them, at
    or after the stretch start): its delay, the ordered units' metal over the raiders' then, and on arrival (the first
    second at least half the ordered units' live metal stands within ANSWER_R of the intruders) the same ratio and
    delay. Intruders and raiders' metal are those of the nearest stretch second at or before the moment."""
    nan = {"o_delay": np.nan, "o_ratio": np.nan, "arr_delay": np.nan, "arr_ratio": np.nan}
    m = (dec[:, 2] == t) & (dec[:, 0] >= f0) & (dec[:, 0] <= f1)
    if not m.any():
        return nan
    d = dec[m]
    d = d[np.array([cls_of.get(int(v)) == ARMY for v in d[:, 3]], bool)] if len(d) else d
    def sent(r):   # an order toward the intruders, to a unit not already beside them (sent, not fighting where it is)
        s = ss[max(0, int(np.searchsorted(ss, r[0], "right")) - 1)]
        ix, iz = secs[s][0], secs[s][1]
        if np.hypot(ix - r[5], iz - r[6]).min() > raid_answer.ANSWER_R:
            return False
        sl = rows_at(g, int(r[0]) - int(r[0]) % 10)
        w = np.flatnonzero(g.uid[sl] == int(r[3]))
        return not len(w) or np.hypot(ix - x[sl][w[0]], iz - z[sl][w[0]]).min() > raid_answer.ANSWER_R

    first = None
    for r in d[np.argsort(d[:, 0], kind="stable")]:
        if sent(r):
            first = int(r[0])
            break
    if first is None:
        return nan
    s = ss[max(0, int(np.searchsorted(ss, first, "right")) - 1)]
    sel = [r for r in d[(d[:, 0] >= first) & (d[:, 0] <= first + 30)] if sent(r)]
    ids = set(int(r[3]) for r in sel)
    om = sum(float(g.d_metal[mdef[v]]) for v in ids if v in mdef)
    out = {"o_delay": (first - f0) / 30, "o_ratio": om / max(raiders(s), 1.0), "arr_delay": np.nan, "arr_ratio": np.nan}
    idl = np.array(sorted(ids), np.int64)
    for f in range(first - first % 30 + 30, f1 + 30, 30):
        s = ss[max(0, int(np.searchsorted(ss, f, "right")) - 1)]
        ix, iz = secs[s][0], secs[s][1]
        sl = rows_at(g, f)
        mine = np.isin(g.uid[sl], idl) & built[sl]
        if not mine.any():
            break
        live = float(metal[sl][mine].sum())
        dd = np.hypot(x[sl][mine][:, None] - ix[None], z[sl][mine][:, None] - iz[None]).min(1)
        there = float(metal[sl][mine][dd <= raid_answer.ANSWER_R].sum())
        if there >= 0.5 * live:
            out.update(arr_delay=(f - f0) / 30, arr_ratio=there / max(raiders(s), 1.0))
            break
    return out


def report(R):
    print("raid_answer stretches: who answered, when, with how much (medians over stretches; delay in s from the start)")
    print("  %-10s %6s | %-24s | %6s %6s %6s %6s %7s %6s %7s %4s" % (
        "seat", "n", "answered/touched/never", "delay", "touchd", "ratio", "share", "from", "spread", "nearest", "units"))
    for seat in sorted(set(R["seat"])):
        s = R["seat"] == seat
        oc = [float((R["outcome"][s] == i).mean()) for i in range(3)]
        a, tch = s & (R["outcome"] == 0), s & (R["outcome"] == 1)

        def med(c, m):
            v = R[c][m]
            v = v[np.isfinite(v)]
            return float(np.median(v)) if len(v) else float("nan")
        print("  %-10s %6d | %.2f / %.2f / %.2f       | %6.0f %6.0f %6.2f %6.2f %7.0f %6.0f %7.2f %4.0f" % (
            seat, s.sum(), *oc, med("delay", a), med("delay", tch), med("ratio", a), med("share", a), med("from_d", a),
            med("spread", a), med("nearest", a), med("n", a)))
    if "o_delay" in R:
        print("  the first order sending units toward the intruders (medians over stretches with one): share of stretches"
              " with one, delay from the stretch start, sent metal over the raiders' then, delay and ratio on arrival")
        for seat in sorted(set(R["seat"])):
            s = R["seat"] == seat
            o = s & np.isfinite(R["o_delay"])
            a = o & np.isfinite(R["arr_delay"])
            print("  %-10s ordered %.2f  delay %5.1f s  sent/raiders %5.2f | arrived %.2f  delay %5.1f s  there/raiders %5.2f" % (
                seat, o.sum() / max(s.sum(), 1), np.median(R["o_delay"][o]) if o.any() else np.nan,
                np.median(R["o_ratio"][o]) if o.any() else np.nan, a.sum() / max(o.sum(), 1),
                np.median(R["arr_delay"][a]) if a.any() else np.nan, np.median(R["arr_ratio"][a]) if a.any() else np.nan))
    print("  ratio: answering metal over the raiders' at the answer; share: of the seat's armed metal; from: metal-weighted"
          " distance of the answerers to the intruders at the start; spread: their median distance to their own centre"
          " then; nearest: share of the answer's metal that was among the seat's nearest units enough to match the raiders")


def main(a):
    if "--load" in a:
        z = np.load(a[a.index("--load") + 1], allow_pickle=True)
        report({c: z[c] for c in COLS if c in z.files})
        return 0
    if "--until" in a:
        raid_answer.UNTIL_F = int(float(a[a.index("--until") + 1]) * 1800)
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
    R = {c: np.array([r[c] for r in rows]) for c in COLS}
    if "--save" in a:
        np.savez_compressed(a[a.index("--save") + 1], **R)
    report(R)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
