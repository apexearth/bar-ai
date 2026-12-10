#!/usr/bin/env python3
"""Does the outcome head rank places (his 12-06 flank point: price the ground a move gives up)? On held-out games, for
each force that clicked a cell (o_kind 0) with a known outcome, the head's prediction for that cell against what
followed over 60 s, per measure (trade, territory, extractors): Spearman rank correlation and sign agreement. Also how
much the prediction varies across a force's cells (q90 - q10 of each force's 4,096 cells), against the realised spread
between forces, to see whether weighting places by it could move anything.

    python tools/armynet/territory_check.py --model <pt> --list <npz list> [--per-game 120]
Run under the model's env.txt (BARAI_OUTCOME=1).
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import BLOCKS, Game, collate  # noqa: E402

NAMES = ("trade", "territory", "extractors")


def spearman(a, b):
    ra, rb = np.argsort(np.argsort(a)), np.argsort(np.argsort(b))
    return float(np.corrcoef(ra, rb)[0, 1]) if len(a) > 2 else float("nan")


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    import torch

    from model import ArmyNet, arch_of, load_widened
    dev = "cuda" if torch.cuda.is_available() and "--cpu" not in a else "cpu"
    mp = opt("--model", "")
    model = load_widened(ArmyNet(*arch_of(mp)), mp, dev).to(dev).eval()
    per = int(opt("--per-game", "120"))
    rng = np.random.default_rng(1)
    P, R, SPREAD = [], [], []
    for p in [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()]:
        g = Game(p, neg_share=0.0)
        ex_keys = list(g.examples)
        if len(ex_keys) > per:
            ex_keys = [ex_keys[i] for i in rng.choice(len(ex_keys), per, replace=False)]
        for t, f in ex_keys:
            ex = g.example(t, f)
            if ex is None or "o_kind" not in ex or not len(ex["tok"]):
                continue
            k = np.asarray(ex["o_kind"])
            cl = np.asarray(ex["o_cell"])
            val = np.asarray(ex["o_val"])
            sel = np.flatnonzero((k == 0) & (cl >= 0) & np.isfinite(val).all(1))
            if not len(sel):
                continue
            b = {kk: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
                 for kk, v in collate([ex]).items()}
            with torch.no_grad():
                o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                          pack=b.get("pack") if BLOCKS else None)
                fo = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
            oc = fo["o_cells"][0].float().cpu().numpy()   # (nf, 3, cells)
            for fi in sel:
                if fi >= oc.shape[0]:
                    continue
                P.append(oc[fi, :, cl[fi]])
                R.append(val[fi])
                SPREAD.append(np.quantile(oc[fi], 0.9, axis=1) - np.quantile(oc[fi], 0.1, axis=1))
        print("%s done, %d clicks" % (Path(p).stem[:40], len(P)), file=sys.stderr, flush=True)
    P, R, SPREAD = np.array(P), np.array(R), np.array(SPREAD)
    print("outcome head on %d held-out clicks (%s): the clicked cell's prediction against the realised 60 s outcome"
          % (len(P), mp))
    for i, nm in enumerate(NAMES):
        r = R[:, i]
        big = np.abs(r) > 0.02
        print("  %-10s spearman %.3f | sign agreement %.2f (of %d beyond +-.02) | pred sd %.3f, realised sd %.3f | "
              "across a force's cells q90-q10 median %.3f" % (
                  nm, spearman(P[:, i], r), float((np.sign(P[big, i]) == np.sign(r[big])).mean()) if big.any() else
                  float("nan"), int(big.sum()), P[:, i].std(), r.std(), float(np.median(SPREAD[:, i]))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
