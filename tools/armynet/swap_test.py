#!/usr/bin/env python3
"""Which inputs make our own states quiet? (Fable 12-05, group-model-design.md (h)4; runs on the Mac.)

The click head reads human raid states at their own click rate (predicted 0.160, actual 0.161) and the model seat's at
0.026. Here, in raid states (raid_answer stretches, first 8 min, every 10 s, the seat's force nearest the intruders),
the predicted click of that force is read with one input block at a time replaced by values drawn from the other
group's states, both ways:
  since     unit token col 35, time since the unit's last order
  standing  unit token cols 15-23 (command slot, has target, target offset) and 28-35 (order batch: in one, its size,
            age, drift, offset to its centre, time since the order): the standing state as the other side has it
            (a group ordered once and left, against ours re-issued every few seconds)
  history   the history scalars (scal[ECO_END:])
  enemies   the enemy tokens in a shuffled order (ours list in-sight first, raiders near the top)
  all       every swap above at once
Donor values are drawn per unit (token blocks) or per state (history) from the donor group's raid states, from the
nearest force's members. Our states get human donors; human states get model-seat donors (the reverse check).

    python tools/armynet/swap_test.py --model <ckpt> --list <own npz list> --human-list <npz list>
        [--max-games N] [--seed 0] [--save rows.npz]  |  --load rows.npz
Run with the switches the model was trained under (as serve_rule.py).
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
from data import ECO_END, Game  # noqa: E402
from serve_rule import forward  # noqa: E402

STEP_F = 300
STAND_COLS = np.r_[15:24, 28:36]
SWAPS = ("base", "since", "standing", "history", "enemies", "all")


def states(path):
    """(seat, example, nearest force index) of the raid states of one game"""
    keep = {}
    raid_answer.UNTIL_F = 8 * 1800
    ra = raid_answer.game(path, keep=keep)
    seat = {r["team"]: r["seat"] for r in ra}
    g = Game(path, neg_share=0.0)
    for t, secs in keep.items():
        last = -1 << 40
        for f in sorted(secs):
            if f - last < STEP_F:
                continue
            last = f
            ex = g.example(t, f)
            if ex is None or not len(ex["tok"]):
                continue
            ux, uz = ex["tok"][:, 10] * g.mapx, ex["tok"][:, 11] * g.mapz
            cx, cz = float(np.mean(secs[f][0])), float(np.mean(secs[f][1]))
            best, bd = None, 1e18
            for k in sorted(set(int(v) for v in ex["force"] if v >= 0)):
                mem = np.flatnonzero(ex["force"] == k)
                d = float(np.hypot(ux[mem].mean() - cx, uz[mem].mean() - cz))
                if d < bd:
                    best, bd = k, d
            if best is not None and best < len(ex["f_mask"]) and ex["f_mask"][best]:
                yield seat.get(t, "?"), ex, best


def pool_add(pool, ex, k):
    mem = np.flatnonzero(ex["force"] == k)
    pool["stand"].append(ex["tok"][mem][:, STAND_COLS].copy())
    pool["hist"].append(np.asarray(ex["scal"])[ECO_END:].copy())


def swapped(ex, k, how, donor, rng):
    e = dict(ex)
    tok = ex["tok"].copy()
    if how in ("since", "standing", "all") and donor["stand"]:
        rows = np.concatenate(donor["stand"])
        pick = rows[rng.integers(0, len(rows), len(tok))]
        if how == "since":
            tok[:, 35] = pick[:, list(STAND_COLS).index(35)]
        else:
            tok[:, STAND_COLS] = pick
    e["tok"] = tok
    if how in ("history", "all") and donor["hist"]:
        scal = np.asarray(ex["scal"]).copy()
        scal[ECO_END:] = donor["hist"][rng.integers(0, len(donor["hist"]))]
        e["scal"] = scal
    if how in ("enemies", "all") and ex.get("etok") is not None and len(ex["etok"]):
        n = int(np.asarray(ex["emask"]).sum()) if "emask" in ex else len(ex["etok"])
        p = np.r_[rng.permutation(n), np.arange(n, len(ex["etok"]))]
        e["etok"] = ex["etok"][p]
        if "emask" in ex:
            e["emask"] = np.asarray(ex["emask"])[p]
    return e


def p_click(model, ex, k):
    return float(1 / (1 + np.exp(-forward(model, ex)["act"][k])))


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d

    if "--load" in a:
        z = np.load(opt("--load", ""), allow_pickle=True)
        report({c: z[c] for c in z.files})
        return 0
    from model import ArmyNet, arch_of, load_widened
    ck = opt("--model", "")
    model = load_widened(ArmyNet(*arch_of(ck)), ck, "cpu").eval()
    rng = np.random.default_rng(int(opt("--seed", "0")))
    mx = int(opt("--max-games", "0")) or None
    own = [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()][:mx]
    hum = [s.strip() for s in open(opt("--human-list", ""), encoding="utf-8") if s.strip()][:mx]
    pools = {"human": {"stand": [], "hist": []}, "model": {"stand": [], "hist": []}}
    for p in own + hum:   # first pass: donor pools from the raid states
        for seat, ex, k in states(p):
            if seat in pools:
                pool_add(pools[seat], ex, k)
    rows = []
    for p in own + hum:
        for seat, ex, k in states(p):
            donor = pools["model"] if seat == "human" else pools["human"]
            clicked = ex["o_kind"][k] == 0 if "o_kind" in ex else ex["f_click"][k] > 0
            r = {"seat": seat, "game": Path(p).stem, "actual": int(clicked)}
            for how in SWAPS:
                r[how] = p_click(model, ex if how == "base" else swapped(ex, k, how, donor, rng), k)
            rows.append(r)
        print("%s done, %d states" % (Path(p).stem, len(rows)), file=sys.stderr, flush=True)
    R = {c: np.array([r[c] for r in rows]) for c in rows[0]}
    if "--save" in a:
        np.savez_compressed(opt("--save", ""), **R)
    report(R)
    return 0


def report(R):
    print("raid states, first 8 min: mean predicted click of the nearest force, each input block swapped for the other"
          " side's (our seats take human values; human seats take the model seat's)")
    print("  %-8s %6s %7s | %s" % ("seat", "n", "actual", " ".join("%9s" % s for s in SWAPS)))
    for seat in sorted(set(R["seat"])):
        s = R["seat"] == seat
        print("  %-8s %6d %7.3f | %s" % (seat, s.sum(), R["actual"][s].mean(),
                                          " ".join("%9.3f" % R[w][s].mean() for w in SWAPS)))


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
