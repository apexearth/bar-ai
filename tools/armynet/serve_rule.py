#!/usr/bin/env python3
"""Offline test of an outcome-head serve rule, before any serve code (Fable 12-05 (3)).

The rule, per force: candidates are the place head's top-k cells plus keep and none; it clicks the best candidate
cell when that cell's predicted outcome beats the better stay option by more than a margin m, else it takes the better
stay option. Scored on one outcome component (trade by default; --score extr or sum). Reported per k and m:
- raid states (raid_answer stretches, first 8 min, the seat's force nearest the intruders, every 10 s): the share where
  the rule clicks onto the raid (a cell within ANSWER_R of an intruder), and where it clicks at all;
- other states (the outcome_eval sample: states of a team not in a raid stretch, every force): the share where it clicks
  (s1 served clicks about 3.5% of own states, human players about 17%);
- the realised 60 s outcome (the labels: trade, extractors) where the game's actual action matches the rule's pick (a
  click within ANSWER_R of the rule's cell; or the same stay option) against where it does not.

    python tools/armynet/serve_rule.py --model <ckpt> --list <frozen own list> [--human-list <list>] [--per-game 40]
        [--save rows.npz] [--score trade|extr|sum]
    python tools/armynet/serve_rule.py --load rows.npz [--score ...]
Run with the switches the model was trained under (BARAI_OUTCOME=1, BARAI_BLOCKS, ...).
"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
import standing  # noqa: E402
from data import BLOCKS, G, Game, collate  # noqa: E402

K = 8
MARGINS = (-0.1, 0.0, 0.05, 0.1, 0.2, 0.3, 0.5)
COLS = ("grp", "raid", "ocell", "oalt", "on_raid", "dtop", "kind", "val", "pclick")


def forward(model, ex):
    dev = next(model.parameters()).device
    b = {k: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
         for k, v in collate([ex]).items()}
    with torch.no_grad():
        o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                  pack=b.get("pack") if BLOCKS else None)
        return {n: v[0].cpu().numpy() for n, v in model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b)).items()}


def rows_of(ex, fo, forces, grp, raid, CX, CZ, near=None):
    out = []
    nf = int(fo["present"].shape[0])
    for k in forces:
        if k >= nf or not fo["present"][k] or not ex["f_mask"][k] or ex["o_kind"][k] < 0:
            continue
        top = np.argsort(-fo["cells"][k])[:K]
        kind = int(ex["o_kind"][k])
        oc = int(ex["o_cell"][k])
        dtop = (np.hypot(CX[top] - CX[oc], CZ[top] - CZ[oc]) if kind == 0 and oc >= 0
                else np.full(K, np.inf)).astype(np.float32)
        out.append({"grp": grp, "raid": raid, "ocell": fo["o_cells"][k][:, top].astype(np.float32),
                    "oalt": fo["o_alt"][k].astype(np.float32),
                    "on_raid": near[top] if near is not None else np.zeros(K, bool), "dtop": dtop, "kind": kind,
                    "val": np.asarray(ex["o_val"][k], np.float32), "pclick": float(1 / (1 + np.exp(-fo["act"][k])))})
    return out


def game(path, model, per_game, human_seats_only):
    keep = {}
    ra = raid_answer.game(path, keep=keep)
    seat = {r["team"]: r["seat"] for r in ra}
    g = Game(path, neg_share=0.0)
    CX, CZ = standing.cell_centres(G, g.mapx, g.mapz)
    out = []
    for t, secs in keep.items():
        if human_seats_only and seat.get(t) != "human":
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
            out += rows_of(ex, forward(model, ex), [best], seat.get(t, "?"), True, CX, CZ, near)
    if g.examples:
        for t, f in g.examples[::max(1, len(g.examples) // per_game)]:
            if human_seats_only and seat.get(t) != "human":
                continue
            if any(abs(f - s) <= 150 for s in keep.get(t, {})):
                continue
            ex = g.example(t, f)
            if ex is None or not len(ex["tok"]):
                continue
            out += rows_of(ex, forward(model, ex), range(len(ex["f_mask"])), seat.get(t, "?"), False, CX, CZ)
    return out


def score(a, how):
    """a: (..., 3) [trade, territory, extractors] -> the score the rule ranks on"""
    return {"trade": a[..., 0], "extr": a[..., 2], "sum": a[..., 0] + a[..., 2]}[how]


def report(R, how):
    for grp in sorted(set(R["grp"])):
        s = R["grp"] == grp
        print("\n== %s: raid states %d, other states %d (forces); actual clicks: raid %.3f, other %.3f; "
              "p_click mean raid %.3f, other %.3f" % (
                  grp, (s & R["raid"]).sum(), (s & ~R["raid"]).sum(), (R["kind"][s & R["raid"]] == 0).mean(),
                  (R["kind"][s & ~R["raid"]] == 0).mean(), R["pclick"][s & R["raid"]].mean(),
                  R["pclick"][s & ~R["raid"]].mean()))
        print("   k     m | raid: onto raid  click | other: click | realised where actual = rule: n  trade  extr"
              " | where not: n  trade  extr")
        for k in (3, 8):
            oc = score(np.moveaxis(R["ocell"][:, :, :k], 1, 2), how)        # (n, k)
            alt = score(R["oalt"], how)                                      # (n, 2) keep, none
            ci = oc.argmax(1)
            cbest = oc[np.arange(len(oc)), ci]
            stay = alt.argmax(1)
            sbest = alt.max(1)
            for m in MARGINS:
                click = cbest > sbest + m
                onraid = click & R["on_raid"][np.arange(len(oc)), ci]
                near = R["dtop"][np.arange(len(oc)), ci] <= raid_answer.ANSWER_R
                match = np.where(click, (R["kind"] == 0) & near, R["kind"] == stay + 1)
                fin = np.isfinite(R["val"][:, 0])
                a_, b_ = s & fin & match, s & fin & ~match
                print("  %2d %5.2f | %13.3f %6.3f | %12.3f | %21d %+6.3f %+5.3f | %12d %+6.3f %+5.3f" % (
                    k, m, onraid[s & R["raid"]].mean(), click[s & R["raid"]].mean(), click[s & ~R["raid"]].mean(),
                    a_.sum(), np.nanmean(R["val"][a_, 0]), np.nanmean(R["val"][a_, 2]),
                    b_.sum(), np.nanmean(R["val"][b_, 0]), np.nanmean(R["val"][b_, 2])))


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    how = opt("--score", "trade")
    if "--load" in a:
        z = np.load(opt("--load", ""), allow_pickle=True)
        R = {c: z[c] for c in COLS}
    else:
        from model import ArmyNet, arch_of, load_widened
        raid_answer.UNTIL_F = 8 * 1800
        model = load_widened(ArmyNet(*arch_of(opt("--model", ""))), opt("--model", ""), "cpu").eval()
        rows, per = [], int(opt("--per-game", "40"))
        for lst, human in ((opt("--list", ""), False), (opt("--human-list", ""), True)):
            if not lst:
                continue
            for p in [s.strip() for s in open(lst, encoding="utf-8") if s.strip()]:
                try:
                    rows += game(p, model, per, human)
                except Exception as e:
                    print("skip", p, repr(e)[:160], file=sys.stderr)
        R = {c: np.array([r[c] for r in rows]) for c in COLS}
        if "--save" in a:
            np.savez_compressed(opt("--save", ""), **R)
    print("model %s, score %s, %d force rows" % (opt("--model", opt("--load", "")), how, len(R["grp"])))
    report(R, how)


if __name__ == "__main__":
    main(sys.argv[1:])
