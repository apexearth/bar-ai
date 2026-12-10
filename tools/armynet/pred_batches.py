#!/usr/bin/env python3
"""The model's own order batches on recorded states (Fable 12-05, design (j)): how a checkpoint is judged offline.

For every seat of every game on a list, at readings every BASE_S seconds and every second for the first DENSE_S of
each raid stretch (raid_answer), the model reads the seat's state and, as serve.py plays it, clicks each force with
1 - (1 - p)^steps-since-the-last-reading, takes the members its member head picks (all if none), the kind's argmax
and the place head's argmax cell with its offset. The clicks are written in the npz's decisions format to
<out>/<game>.pred.npz, so split_stats.py and answer_job.py score them in place of the recorded orders with
BARAI_PRED_DIR=<out>. Open loop: the state after a predicted order is still the recorded one, so what is measured is
the decision (whether a force is clicked, who goes, where, when after first sight), never the arrival or what followed.

Per reading and force the file also keeps the churn table (Fable: a flat rate per force on a seat with many forces is
many fresh orders a step): the step's click chance, whether the place would change the force's standing target by
more than REISSUE_R (a real change) or not (a re-issue), and the recorded click and its real-change flag at the same
reading for the human reference.

    python tools/armynet/pred_batches.py --model <ckpt> --list <npz list> --out <dir> [--seed 0] [--device cpu]
        [--max-games N] [--zero threat,bal,commit,lossmem]  (run with the switches the checkpoint was trained under;
                                                 --zero: those input planes read 0, an ablation at eval)
    python tools/armynet/pred_batches.py --report <dir>         (churn by force count, predicted beside recorded)
"""
import os
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))

BASE_S = 10
DENSE_S = 60
REISSUE_R = 300.0
BUCKETS = ((1, 3), (4, 8), (9, 16), (17, 10 ** 6))
PRED_DIR = os.environ.get("BARAI_PRED_DIR", "")
COLS = ("team", "seat", "frame", "n", "p", "real_p", "click", "real")
ZERO = []   # --zero threat,bal,commit,lossmem: those input planes set to 0 at eval (Fable 12-06 ablation)


def decisions(path, real):
    """The decisions a scorer reads: under BARAI_PRED_DIR, the predicted rows of every team the model was run on and
    the recorded rows of the others; else the recorded ones."""
    if not PRED_DIR:
        return real
    p = Path(PRED_DIR) / (Path(path).stem + ".pred.npz")
    if not p.exists():
        raise FileNotFoundError("BARAI_PRED_DIR: no predicted batches for %s" % Path(path).stem)
    z = np.load(p)
    pd_ = z["decisions"]
    if len(real) and real.shape[1] > pd_.shape[1]:
        # the builder's own-game rows carry an 11th column, the task id (data._chain, outcome labels only; no scorer
        # reads it): a predicted batch is its own task
        pad = np.zeros((len(pd_), real.shape[1] - pd_.shape[1]), pd_.dtype)
        pad[:, 0] = pd_[:, 7]
        pd_ = np.concatenate([pd_, pad], 1)
    keep = ~np.isin(real[:, 2].astype(np.int64), z["teams"]) if len(real) else np.zeros(0, bool)
    out = np.concatenate([real[keep], pd_.astype(real.dtype)]) if len(real) else pd_
    return out[np.argsort(out[:, 0], kind="stable")]


def _standing_target(tok, mem, mapx, mapz):
    has = tok[mem, 21] > 0.5
    if not has.any():
        return None
    x = tok[mem, 10] * mapx + tok[mem, 22] * 2000
    z = tok[mem, 11] * mapz + tok[mem, 23] * 2000
    return float(x[has].mean()), float(z[has].mean())


def _real(st, tx, tz):
    return st is None or np.hypot(tx - st[0], tz - st[1]) > REISSUE_R


def run_game(path, model, rng, dev):
    import torch

    import raid_answer
    from data import BLOCKS, G, STEP, Game, collate
    keep = {}
    raid_answer.game(path, keep=keep)
    g = Game(path, neg_share=0.0)
    teams = sorted(t for t in g.ally_of if t >= 0 and g.ally_of[t] in g.allies)   # no gaia or spectators
    kinds = raid_answer.seat_kinds(path, g, teams)
    last = int(g.frames.max()) if len(g.frames) else 0
    rows, table, gid = [], {c: [] for c in COLS}, 0
    for t in teams:
        reads = set(range(0, last, BASE_S * 30))
        if t in keep:
            for f0, _ in raid_answer.stretches(sorted(keep[t])):
                reads |= set(range(f0, min(f0 + DENSE_S * 30, last), 30))
        prev = None
        for f in sorted(reads):
            f = f - f % STEP
            ex = g.example(t, f)
            steps = max((f - prev) // STEP, 1) if prev is not None else 1
            prev = f
            if ex is None or not len(ex["tok"]) or "force" not in ex:
                continue
            b = {k: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
                 for k, v in collate([ex]).items()}
            if ZERO:
                b["grid"][:, ZERO] = 0
            with torch.no_grad():
                o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                          pack=b.get("pack") if BLOCKS else None)
                fo = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
                cell = fo["cells"][0].argmax(-1)
                off = model.offset_at(fo["fh"], o["u64"], cell[None])[0].cpu().numpy()
            cell = cell.cpu().numpy()
            p = 1 / (1 + np.exp(-fo["act"][0].float().cpu().numpy()))
            kind = fo["kind"][0].argmax(-1).cpu().numpy()
            pm = 1 / (1 + np.exp(-fo["member"][0].float().cpu().numpy()))
            present = fo["present"][0].cpu().numpy()
            force, tok = ex["force"], ex["tok"]
            n = int(present.sum())
            for k in np.flatnonzero(present):
                mem = np.flatnonzero(force == k)
                tx = (cell[k] % G + off[k, 0]) / G * g.mapx
                tz = (cell[k] // G + off[k, 1]) / G * g.mapz
                st = _standing_target(tok, mem, g.mapx, g.mapz)
                real = _real(st, tx, tz)
                lab_real = 0.0
                if k < len(ex["f_click"]) and ex["f_click"][k] > 0 and ex["f_cell"][k] >= 0:
                    c = int(ex["f_cell"][k])
                    lab_real = float(_real(st, (c % G + ex["f_off"][k, 0]) / G * g.mapx,
                                           (c // G + ex["f_off"][k, 1]) / G * g.mapz))
                for c_, v in zip(COLS, (t, kinds.get(t, "?"), f, n, p[k], p[k] * real,
                                        float(ex["f_click"][k]) if k < len(ex["f_click"]) else 0.0, lab_real)):
                    table[c_].append(v)
                if rng.random() >= 1.0 - (1.0 - p[k]) ** steps:
                    continue
                go = mem[pm[mem] > 0.5] if (pm[mem] > 0.5).any() else mem
                kd = int(kind[k])
                x_, z_ = (-1.0, -1.0) if kd == 0 else (tx, tz)   # kind 0 is a stop: no place
                gid += 1
                for j in go:
                    rows.append((f, f, t, int(ex["uid"][j]), kd, x_, z_, gid, 1, 0))
    dec = np.array(rows, np.float64).reshape(-1, 10)
    return dec, np.array(teams, np.int64), {c: np.array(v) for c, v in table.items()}


def report(d):
    T = {c: [] for c in COLS}
    for p in sorted(Path(d).glob("*.pred.npz")):
        z = np.load(p, allow_pickle=True)
        for c in COLS:
            T[c].append(z["t_" + c])
    T = {c: np.concatenate(v) for c, v in T.items()}
    print("churn: per force-count bucket, per seat kind. p/force = the step's click chance (recorded: the click share);"
          " clicks/s = per seat per second; real = share of clicks that move the standing target by more than %d"
          % REISSUE_R)
    print("  %-6s %-7s | %7s %8s %6s | %7s %8s %6s | %7s" % ("seat", "forces", "p/force", "clicks/s", "real",
                                                          "rec p", "rec c/s", "rec re", "states"))
    steps_s = 3.0
    for seat in sorted(set(T["seat"])):
        for lo, hi in BUCKETS:
            s = (T["seat"] == seat) & (T["n"] >= lo) & (T["n"] <= hi)
            if not s.any():
                continue
            reads = len(set(zip(T["team"][s].tolist(), T["frame"][s].tolist())))
            pc = T["p"][s].sum() / reads * steps_s
            rc = T["click"][s].sum() / reads * steps_s
            print("  %-6s %-7s | %7.3f %8.2f %6.2f | %7.3f %8.2f %6.2f | %7d" % (
                seat, "%d-%s" % (lo, hi if hi < 10 ** 6 else "+"), T["p"][s].mean(), pc,
                T["real_p"][s].sum() / max(T["p"][s].sum(), 1e-9), T["click"][s].mean(), rc,
                T["real"][s].sum() / max(T["click"][s].sum(), 1e-9), reads))


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d

    if "--report" in a:
        report(opt("--report", ""))
        return 0
    import torch

    from model import ArmyNet, arch_of, load_widened
    dev = opt("--device", "cpu")
    if "--zero" in a:
        import data
        planes = {"threat": [29], "bal": list(range(data.BAL_C, data.BAL_C + 3 * data.BAL)),
                  "commit": [data.COMMIT_C] if data.COMMIT else [],
                  "lossmem": list(range(data.LOSS_C, data.LOSS_C + 2 * data.LOSSMEM))}
        for n in opt("--zero", "").split(","):
            if not planes.get(n):
                sys.exit("--zero %s: not a plane this checkpoint's switches have" % n)
            ZERO.extend(planes[n])
        print("zeroed planes %s" % ZERO, flush=True)
    ck = opt("--model", "")
    model = load_widened(ArmyNet(*arch_of(ck)), ck, dev).to(dev).eval()
    torch.set_grad_enabled(False)
    rng = np.random.default_rng(int(opt("--seed", "0")))
    out = Path(opt("--out", ""))
    out.mkdir(parents=True, exist_ok=True)
    games = [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()]
    games = games[:int(opt("--max-games", "0")) or None]
    for path in games:
        dst = out / (Path(path).stem + ".pred.npz")
        if dst.exists():
            continue
        dec, teams, table = run_game(path, model, rng, dev)
        tmp = dst.with_suffix(".part.npz")
        np.savez_compressed(tmp, decisions=dec, teams=teams, **{"t_" + c: v for c, v in table.items()})
        tmp.replace(dst)
        print("%s: %d predicted order rows, %d force readings" % (Path(path).stem, len(dec), len(table["p"])),
              flush=True)
    report(out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
