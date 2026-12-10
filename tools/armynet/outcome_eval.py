"""The outcome head's quality and the drift it costs (Fable 12-04), on held-out states.

Per group (own play, human play), per action taken (clicked, keep, none) and by contact (the force dealt or
took fire in the window), forces without a label (f_mask) left out: the head's predicted trade for that
action against the realised trade, as sign accuracy (realised beyond +-0.02) and Spearman rank correlation. Drift: the
model's force heads against a reference (s1, unblocked) on the same states, as agreement of click (p > 0.5), kind and
place (argmax) and member (p > 0.5).

Run with the training switches the model was trained under (BARAI_OUTCOME=1, BARAI_BLOCKS, BARAI_BAL, ...):
    python tools/armynet/outcome_eval.py --model <ckpt> --ref <s1.pt> --own <root> --human <root> [--games 20]
        [--own-unseen <root no training read, every game; or a frozen .txt list>] [--human <root or .txt list>]
        [--per-game 40] [--device cpu] [--no-raid]
Per group, unless --no-raid: raid_heads.py's reading of the model in raid_answer.py's stretches (first 8 minutes, a
sample every 10 s, no fbias), by seat.
Both groups are held-out games (train.held_out) made by the frozen builder; own games come from their root.
"""
import os
import sys

import numpy as np
import torch

from data import BLOCKS, Game, collate, find_games
from model import ArmyNet, arch_of, load_widened
from train import held_out
import raid_answer
import raid_heads

raid_answer.UNTIL_F = 8 * 1800

KINDS = ("clicked", "keep", "none")


def rebuilt(path):
    """made by the frozen builder (8-column kills): the only games with outcome labels"""
    try:
        with np.load(path) as z:
            return "kills" in z.files and z["kills"].ndim == 2 and z["kills"].shape[1] == 8
    except Exception:
        return False


def spearman(a, b):
    if len(a) < 3:
        return float("nan")
    ra, rb = np.argsort(np.argsort(a)), np.argsort(np.argsort(b))
    return float(np.corrcoef(ra, rb)[0, 1])


def run(model, ref, games, per_game, dev):
    pred, real, kind, cont = [], [], [], []
    agree = {"click": [0, 0], "kind": [0, 0], "place": [0, 0], "member": [0, 0]}
    for path in games:
        g = Game(path, neg_share=0.0)
        if not g.examples:
            continue
        exs = [e for e in (g.example(t, f) for t, f in g.examples[::max(1, len(g.examples) // per_game)])
               if e is not None and len(e["tok"])]
        for i in range(0, len(exs), 8):
            b = collate(exs[i:i + 8])
            b = {k: tuple(torch.as_tensor(t).to(dev) for t in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
                 for k, v in b.items()}
            args = (b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"))
            with torch.no_grad():
                o = model(*args, pack=b.get("pack") if BLOCKS else None)
                fo = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
                r = ref(*args)
                fr = ref.forces(r["h"], r["u64"], b["force"], g=ref.glayer_inputs(r, b))
            nf = fo["present"].shape[1]
            k, v = b["o_kind"][:, :nf], b["o_val"][:, :nf, 0]
            cell = b["o_cell"][:, :nf].clamp(min=0)
            pc = fo["o_cells"][:, :, 0].gather(2, cell[..., None])[..., 0]
            p = torch.where(k == 0, pc, torch.where(k == 1, fo["o_alt"][:, :, 0, 0], fo["o_alt"][:, :, 1, 0]))
            ok = (k >= 0) & fo["present"] & b["f_mask"][:, :nf] & torch.isfinite(v) & ((k != 0) | (b["o_cell"][:, :nf] >= 0))
            pred.append(p[ok].cpu().numpy())
            real.append(v[ok].cpu().numpy())
            kind.append(k[ok].cpu().numpy())
            cont.append(b["o_contact"][:, :nf][ok].cpu().numpy())
            m = fo["present"] & b["f_mask"][:, :nf]
            for name, a_, b_ in (("click", fo["act"] > 0, fr["act"] > 0),
                                 ("kind", fo["kind"].argmax(-1), fr["kind"].argmax(-1)),
                                 ("place", fo["cells"].argmax(-1), fr["cells"].argmax(-1))):
                agree[name][0] += int((a_ == b_)[m].sum())
                agree[name][1] += int(m.sum())
            um = b["mask"] & (b["force"] >= 0)
            agree["member"][0] += int(((fo["member"] > 0) == (fr["member"] > 0))[um].sum())
            agree["member"][1] += int(um.sum())
    pred, real, kind, cont = (np.concatenate(x) if x else np.zeros(0) for x in (pred, real, kind, cont))
    rows = []
    for kk, name, c in [(kk, name, c) for kk, name in enumerate(KINDS) for c in ("all", "contact", "no contact")]:
        s = (kind == kk) & (cont > 0 if c == "contact" else (cont == 0 if c == "no contact" else True))
        name = "%s, %s" % (name, c)
        moved = s & (np.abs(real) > 0.02)
        rows.append((name, int(s.sum()), float((np.sign(pred[moved]) == np.sign(real[moved])).mean()) if moved.any()
                     else float("nan"), spearman(pred[s], real[s])))
    return rows, {k: a / max(n, 1) for k, (a, n) in agree.items()}


def main(a):
    def opt(name, default):
        return a[a.index(name) + 1] if name in a else default
    dev = opt("--device", "cpu")
    model = load_widened(ArmyNet(*arch_of(opt("--model", ""))).to(dev), opt("--model", ""), dev).eval()
    ref = load_widened(ArmyNet(*arch_of(opt("--ref", ""))).to(dev), opt("--ref", ""), dev).eval()
    n, per = int(opt("--games", "20")), int(opt("--per-game", "40"))
    groups = []
    if "--own" in a:
        groups.append(("own play (held out)", [g for g in find_games([opt("--own", "")]) if held_out(g) and rebuilt(g)][:n]))
    def listed(p):   # a .txt is a frozen list (runtime/armynet/arms/lists/eval-*.txt), taken whole
        return [s.strip() for s in open(p, encoding="utf-8") if s.strip()] if p.endswith(".txt") else None
    if "--own-unseen" in a:   # a root no training read: every game of it
        p = opt("--own-unseen", "")
        groups.append(("own play (unseen set)", listed(p) or [g for g in find_games([p]) if rebuilt(g)][:n]))
    if "--human" in a:
        p = opt("--human", "")
        groups.append(("human (held out)", listed(p) or [g for g in find_games([p]) if held_out(g) and rebuilt(g)][:n]))
    print("model %s, ref %s, outcome detached %s" % (os.path.basename(opt("--model", "")),
                                                     os.path.basename(opt("--ref", "")),
                                                     os.environ.get("BARAI_OUTCOME_DETACH", "") == "1"))
    for name, games in groups:
        rows, agree = run(model, ref, games, per, dev)
        print("%s, %d games:" % (name, len(games)))
        for k, cnt, acc, rho in rows:
            print("  %-22s n %6d  sign accuracy %.3f  Spearman %+.3f" % (k, cnt, acc, rho))
        print("  agreement with ref: " + ", ".join("%s %.3f" % kv for kv in agree.items()))
        if "--no-raid" not in a:
            try:
                rr = []
                for p in games:
                    rr += raid_heads.game(p, model, None, None, 10, 0.0)
                for s in sorted({r["seat"] for r in rr}):
                    print("  raid (raid_answer stretches, first 8 min): " + raid_heads.summary(rr, s))
            except Exception as e:
                print("  raid: failed %r" % (e,))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
