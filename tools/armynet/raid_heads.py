#!/usr/bin/env python3
"""What a model's heads say in raid stretches (Fable 12-05, with raid_answer.py), against what the seat did.

For each raid_answer stretch second (one sample every --every s, before --until minutes), the seat's force nearest the
intruders' centre: the model's click probability (sigmoid of act; serve adds --fbias before it), its place mass on
cells within ANSWER_R of an intruder, the stand head's none/keep/adjust/new (stand4.onnx on the force features and
standing.block; seconds since the force's last order are not known offline and read as the cap), and the labels: did
the seat order that force this step (f_click), was the click's cell within ANSWER_R of an intruder, the outcome
labels' action (o_kind: clicked / keep / none) and their [trade, territory, extractors] values, and the outcome head's
prediction for clicking the best raid cell against keep and none (o_pred; meaningful only for a model trained with it).

    python tools/armynet/raid_heads.py --model <ckpt> [--stand <dir>] [--seats model,rules,human] [--until 8]
        [--every 5] [--fbias -0.19] [--list <file of npz paths>] <npz or folder> ...
Run it with the input switches the model was served with (the played s1-30k: BARAI_ABSENT=1, no blocks, no BAL).
"""
import json
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
import standing  # noqa: E402
from data import BLOCKS, G, Game, collate, find_games  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402


def softmax(v):
    e = np.exp(v - v.max(-1, keepdims=True))
    return e / e.sum(-1, keepdims=True)


def game(path, model, stand, seats, every, fbias):
    keep = {}
    rows = raid_answer.game(path, keep=keep)
    kinds = {r["team"]: r["seat"] for r in rows}
    g = Game(path, neg_share=0.0)
    CX, CZ = standing.cell_centres(G, g.mapx, g.mapz)
    out = []
    for t, secs in keep.items():
        if seats and kinds.get(t) not in seats:
            continue
        last = -1 << 40
        for f in sorted(secs):
            if f - last < every * 30:
                continue
            last = f
            ix, iz, answered, touched = secs[f]
            try:
                ex = g.example(t, f)
            except Exception:
                continue
            if ex is None or not len(ex["tok"]):
                continue
            dev = next(model.parameters()).device
            b = {k: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
                 for k, v in collate([ex]).items()}
            with torch.no_grad():
                o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                          pack=b.get("pack") if BLOCKS else None)
                fo = {n: v.cpu() for n, v in model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b)).items()}
            force = ex["force"]
            tok = ex["tok"]
            ux, uz = tok[:, 10] * g.mapx, tok[:, 11] * g.mapz
            cx, cz = float(np.mean(ix)), float(np.mean(iz))
            best, bd = None, 1e18
            for k in sorted(set(int(v) for v in force if v >= 0)):
                mem = np.flatnonzero(force == k)
                d = float(np.hypot(ux[mem].mean() - cx, uz[mem].mean() - cz))
                if d < bd:
                    best, bd = k, d
            if best is None or not bool(fo["present"][0, best]):
                continue
            k = best
            near_cells = (np.hypot(CX[:, None] - ix[None], CZ[:, None] - iz[None]) <= raid_answer.ANSWER_R).any(1)
            pc = softmax(fo["cells"][0, k].numpy().astype(np.float64))
            act = float(fo["act"][0, k])
            row = {"game": Path(path).stem, "team": t, "seat": kinds.get(t), "min": round(f / 1800, 2),
                   "answered": bool(answered), "touched": bool(touched), "force_dist": round(bd),
                   "p_click": 1 / (1 + np.exp(-act)), "p_click_served": 1 / (1 + np.exp(-(act + fbias))),
                   "place_mass_raid": float(pc[near_cells].sum()),
                   "place_argmax_dist": float(np.hypot(CX[pc.argmax()] - ix, CZ[pc.argmax()] - iz).min()),
                   "did_click": bool(ex["f_click"][k] > 0),
                   "click_on_raid": bool(ex["f_click"][k] > 0 and ex["f_cell"][k] >= 0 and near_cells[int(ex["f_cell"][k])]),
                   "o_kind": int(ex["o_kind"][k]), "o_val": [float(v) for v in ex["o_val"][k]]}
            if "o_cells" in fo and near_cells.any():
                oc = fo["o_cells"][0, k].numpy()[:, near_cells]
                oa = fo["o_alt"][0, k].numpy()
                row["o_pred"] = {"raid": [float(oc[i].max()) for i in range(3)],
                                 "keep": [float(v) for v in oa[0]], "none": [float(v) for v in oa[1]],
                                 "best_on_raid": [bool(near_cells[int(fo["o_cells"][0, k, i].argmax())]) for i in range(3)]}
            if stand is not None:
                nF = int(fo["present"].shape[1])
                exb = np.zeros((1, nF, standing.NEX), np.float32)
                for fk in range(nF):
                    mem = np.flatnonzero(force == fk)
                    if len(mem):
                        exb[0, fk], _ = standing.block(tok, mem, g.mapx, g.mapz, None, bool(ex["f_contact"][fk] > 0))
                lg = stand.run(None, {"fh": fo["fh"].numpy().astype(np.float32)[:1, :nF], "ex": exb})[0][0]
                row["stand"] = [round(float(v), 4) for v in softmax(lg[k].astype(np.float64))]
            out.append(row)
    return out


def summary(rows, seat):
    r = [x for x in rows if x["seat"] == seat]
    if not r:
        return "%-8s no samples" % seat

    def mean(key, sel=lambda x: True):
        v = [x[key] for x in r if sel(x) and x[key] == x[key]]
        return float(np.mean(v)) if v else float("nan")
    st = np.array([x["stand"] for x in r if "stand" in x]) if any("stand" in x for x in r) else None
    stayed = [x for x in r if x["o_kind"] in (1, 2) and x["o_val"][0] == x["o_val"][0]]
    clicked = [x for x in r if x["o_kind"] == 0 and x["o_val"][0] == x["o_val"][0]]
    ov = lambda xs, i: float(np.nanmean([x["o_val"][i] for x in xs])) if xs else float("nan")
    op = [x["o_pred"] for x in r if "o_pred" in x]
    opd = ""
    if op:
        gap = lambda i: np.array([p["raid"][i] - max(p["keep"][i], p["none"][i]) for p in op])
        bor = lambda i: float(np.mean([p["best_on_raid"][i] for p in op]))
        opd = (" | outcome head, raid cell minus best stay: trade %+.3f (raid ahead %.2f), extr %+.3f (ahead %.2f); "
               "map's best cell on the raid: trade %.2f, extr %.2f" % (
                   gap(0).mean(), (gap(0) > 0).mean(), gap(2).mean(), (gap(2) > 0).mean(), bor(0), bor(2)))
    return ("%-8s %4d samples (%d games): p_click %.3f (served %.3f), place mass on raiders %.3f, argmax dist %.0f, "
            "force dist %.0f | stand none/keep/adjust/new %s | did click %.3f, click on raid %.3f | stayed %d: trade %.3f "
            "terr %.3f extr %.3f; clicked %d: trade %.3f terr %.3f extr %.3f" % (
                seat, len(r), len({x["game"] for x in r}), mean("p_click"), mean("p_click_served"),
                mean("place_mass_raid"), mean("place_argmax_dist"), mean("force_dist"),
                "/".join("%.3f" % v for v in st.mean(0)) if st is not None and len(st) else "-",
                mean("did_click"), mean("click_on_raid"), len(stayed), ov(stayed, 0), ov(stayed, 1), ov(stayed, 2),
                len(clicked), ov(clicked, 0), ov(clicked, 1), ov(clicked, 2))) + opd


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    flags = {"--model", "--stand", "--seats", "--until", "--every", "--fbias", "--list"}
    model = load_widened(ArmyNet(*arch_of(opt("--model", ""))), opt("--model", ""), "cpu").eval()
    stand = None
    if "--stand" in a:
        import onnxruntime as ort
        stand = ort.InferenceSession(str(Path(opt("--stand", "")) / "stand4.onnx"), providers=["CPUExecutionProvider"])
    seats = opt("--seats", "").split(",") if "--seats" in a else None
    raid_answer.UNTIL_F = int(float(opt("--until", "8")) * 1800)
    every, fbias = int(opt("--every", "5")), float(opt("--fbias", "-0.19"))
    paths = []
    for i, p in enumerate(a):
        if p.startswith("--") or (i and a[i - 1] in flags):
            continue
        paths += [p] if p.endswith(".npz") else find_games([p])
    if "--list" in a:   # a file of npz paths, one per line
        paths += [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()]
    rows = []
    for p in paths:
        try:
            rows += game(p, model, stand, seats, every, fbias)
        except Exception as e:
            print("skip", p, repr(e)[:160], file=sys.stderr)
    for r in rows:
        print(json.dumps(r))
    for s in sorted({r["seat"] for r in rows}):
        print("SUMMARY " + summary(rows, s))


if __name__ == "__main__":
    main(sys.argv[1:])
