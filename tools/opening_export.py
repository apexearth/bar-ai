#!/usr/bin/env python3
"""The opening model for the native AI: two ONNX graphs, the decision drawn from them, and test cases.

    python tools/opening_export.py export <model.pt> <out dir>       encode.onnx + heads.onnx, checked against torch
    python tools/opening_export.py cases <out dir> [--games 6]       decisions on held-out games for the C++ check
    python tools/opening_export.py speed <out dir>                   CPU time per decision, one thread

encode: (tok [1,T,F], pad [1,T] bool, glob [1,24]) -> (g [1,D], h [1,T,D]), the scene read once.
heads:  (g, h, tok, pad, opt [1,O,NSTAT], opad [1,O] bool, sel [1,T] (the unit drawn first, one-hot), kind, mode,
        what, cell, fine [1] int64) -> logits of every part given the parts drawn so far (-1 = not drawn), as in
        training; models from 12-21 on add l_with.

A decision (decide): act now? (a coin from its chance) -> one own unit (by its chance) -> kind -> mode -> then what
the kind's order carries: a unit type (lab), a type and a place and facing (build, insert at front), a place (move,
patrol, fight), a unit or feature (repair, guard, reclaim, attack), an item of a build queue (remove), a value
(move state, fire state, repeat), or nothing (stop, wait). Each part is drawn from its chances. Kinds the selected
unit cannot carry (a build for a unit with nothing to build) are left out and the rest drawn by their chances, as
when the engine refuses an order. Last, the other own units that get the same order: each joins by its own chance
(models with the group head; older ones give every order to one unit).
"""
import sys
import time
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import gesture  # noqa: E402
import native_view  # noqa: E402
import opening_net as on  # noqa: E402

KIND_FORM = {"build": "place", "lab": "what", 10: "pos", 15: "pos", 16: "pos",
             40: "tgt", 25: "tgt", 90: "tgt", 20: "tgt", 0: "none", 5: "none",
             2: "remove", 50: "state", 45: "state", 115: "state", 145: "state",
             **{k: "circle" for k in ex.AREA_KINDS}, ex.SET_TARGET: "tgt", ex.RESURRECT: "tgt", ex.STOP_LAB: "none", ex.DGUN: "tgt"}
FORM = [KIND_FORM.get(k) for k in ex.ORDER_KINDS]     # None: cannot be sent yet
PART_IN = ["sel", "kind", "mode", "what", "cell", "fine"]
OUTS = ["act", "sel", "kind", "mode", "state", "what", "cell", "fine", "finer", "face", "tgt"]
NUS = 18     # uniforms per decision: one per part drawn; 11 the group; 12-14 the line (gap, direction, build count); 15 a circle's size; 16, 17 a grid's rows and the step to the next
OPOS = len(ex.KINDS) + ex.NSTAT                          # token columns x/8192, z/8192


class Encode(torch.nn.Module):
    def __init__(self, net):
        super().__init__()
        self.net = net

    def forward(self, tok, pad, glob, nq=None):
        """nq (context models): how many tokens come before the map context; the tokens in on.ctx_order."""
        return self.net.encode({"tok": tok, "pad": pad, "glob": glob, "nq": nq})


class Heads(torch.nn.Module):
    def __init__(self, net):
        super().__init__()
        self.net = net

    def forward(self, g, h, tok, pad, opt, opad, sel, kind, mode, what, cell, fine, grp=None, gap=None, dir=None, sn=None, rows=None, finer=None):
        """sel: the unit drawn first, one-hot; grp (models with the line parts): the units the order goes to."""
        b = {"tok": tok, "pad": pad, "opt": opt, "opad": opad, "pick": sel, "kind": kind, "mode": mode,
             "what": what, "cell": cell, "fine": fine}
        if grp is not None:
            b.update(grp=grp, gap=gap, dir=dir)
        if sn is not None:
            b.update(sn=sn, rows=rows)
        if finer is not None:
            b.update(finer=finer)
        o = self.net.heads(g, h, b)
        return tuple(o[k] for k in outs(self.net))


def outs(net):
    """The heads graph's outputs: a model with the group head adds "with" (one logit per token)."""
    return OUTS + (["with"] if net.group else []) + (["gap", "dir", "sn"] if getattr(net, "span", False) else []) + ["rad"] + (["rows", "across"] if getattr(net, "grids", False) else []) + (["aim"] if getattr(net, "aims", False) else [])


def load(model_path):
    return on.load_net(model_path, "cpu")


def sample_inputs(T=300, O=12):
    tok = torch.zeros(1, T, ex.F)
    tok[0, :, 0] = 1
    return (tok, torch.zeros(1, T, dtype=torch.bool), torch.zeros(1, on.NG)), O


def export(model_path, out):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    net = load(model_path)
    if not net.areas:       # a model from before the circles: it never learned the nine kinds that came with them
        with torch.no_grad():
            net.kind.bias[len(ex.ORDER_KINDS) - 10:len(ex.ORDER_KINDS) - 1] = -1e4
    (tok, pad, glob), O = sample_inputs()
    with torch.no_grad():
        if net.ctx:
            nq = torch.tensor(100)
            torch.onnx.export(Encode(net), (tok, pad, glob, nq), out / "encode.onnx",
                              input_names=["tok", "pad", "glob", "nq"], output_names=["g", "h"], opset_version=17,
                              dynamic_axes={"tok": {1: "T"}, "pad": {1: "T"}, "h": {1: "T"}})
        else:
            nq = None
            torch.onnx.export(Encode(net), (tok, pad, glob), out / "encode.onnx", input_names=["tok", "pad", "glob"],
                              output_names=["g", "h"], opset_version=17,
                              dynamic_axes={"tok": {1: "T"}, "pad": {1: "T"}, "h": {1: "T"}})
        g, h = net.encode({"tok": tok, "pad": pad, "glob": glob, "nq": nq})
        args = (g, h, tok, pad, torch.zeros(1, O, ex.NSTAT), torch.zeros(1, O, dtype=torch.bool), torch.zeros(1, 300),
                *[torch.full((1,), 0, dtype=torch.long) for _ in range(5)])
        names = ["g", "h", "tok", "pad", "opt", "opad", "sel", "kind", "mode", "what", "cell", "fine"]
        axes = {"h": {1: "T"}, "tok": {1: "T"}, "pad": {1: "T"}, "sel": {1: "T"}, "opt": {1: "O"}, "opad": {1: "O"},
                "l_what": {1: "O"}, "l_sel": {1: "T"}, "l_cell": {1: "T"}, "l_tgt": {1: "T"}, "l_with": {1: "T"}}
        if getattr(net, "span", False):
            args += (torch.zeros(1, 300), torch.full((1,), 0, dtype=torch.long), torch.full((1,), 0, dtype=torch.long))
            names += ["grp", "gap", "dir"]
            axes["grp"] = {1: "T"}
        if getattr(net, "grids", False):
            args += (torch.full((1,), 0, dtype=torch.long), torch.full((1,), 0, dtype=torch.long))
            names += ["sn", "rows"]
        if net.sees:
            args += (torch.full((1,), 0, dtype=torch.long),)
            names += ["finer"]
        torch.onnx.export(Heads(net), args, out / "heads.onnx", input_names=names,
                          output_names=["l_" + k for k in outs(net)], opset_version=17, dynamic_axes=axes)
    split_heads(out)
    print("exported", out)
    check(net, out)


def split_heads(out):
    """heads_<output>.onnx for each output of heads.onnx: what that output alone needs, so a part drawn in the game
    costs only itself (native/src/net.cpp; one graph paid for all sixteen parts at each draw, 12-22)."""
    import onnx
    from onnx.utils import Extractor
    for old in out.glob("heads_*.onnx"):
        old.unlink()
    m = onnx.load(str(out / "heads.onnx"))
    x, ins = Extractor(m), [i.name for i in m.graph.input]
    for o in m.graph.output:
        q = x.extract_model(ins, [o.name])
        used = {i for n in q.graph.node for i in n.input}
        keep = [i for i in q.graph.input if i.name in used]
        del q.graph.input[:]
        q.graph.input.extend(keep)
        onnx.save(q, str(out / ("heads_%s.onnx" % o.name)))


class Onnx:
    """The two graphs on ONNX Runtime's CPU, one thread: what the native AI runs."""

    def __init__(self, folder, threads=1):
        import onnxruntime as ort
        so = ort.SessionOptions()
        so.intra_op_num_threads = threads
        so.inter_op_num_threads = 1
        self.enc = ort.InferenceSession(str(Path(folder) / "encode.onnx"), so, providers=["CPUExecutionProvider"])
        self.hd = ort.InferenceSession(str(Path(folder) / "heads.onnx"), so, providers=["CPUExecutionProvider"])
        self.ctx = "nq" in [i.name for i in self.enc.get_inputs()]
        self.outs = [o.name[2:] for o in self.hd.get_outputs()]
        self.group = "with" in self.outs
        self.span = "gap" in self.outs
        self.grids = "rows" in self.outs
        self.sees = "finer" in [i.name for i in self.hd.get_inputs()]      # the facing is chosen after the place

    def encode(self, tok, pad, glob, nq=None):
        feed = {"tok": tok, "pad": pad, "glob": glob}
        if self.ctx:
            feed["nq"] = np.array(nq, np.int64)
        return self.enc.run(None, feed)

    def heads(self, g, h, tok, pad, opt, opad, sel, parts, grp=None):
        feed = {"g": g, "h": h, "tok": tok, "pad": pad, "opt": opt, "opad": opad, "sel": sel,
                **{k: np.array([parts[k]], np.int64) for k in PART_IN[1:]}}
        if self.span:
            feed["grp"] = sel if grp is None else grp
            feed["gap"] = np.array([parts.get("gap", -1)], np.int64)
            feed["dir"] = np.array([parts.get("dir", -1)], np.int64)
        if self.grids:
            for k in ("sn", "rows"):
                feed[k] = np.array([parts.get(k, -1)], np.int64)
        if self.sees:
            feed["finer"] = np.array([parts.get("finer", -1)], np.int64)
        return dict(zip(self.outs, self.hd.run(None, feed)))


def real_examples(n_games=6, per_game=20, seed=0):
    """(game, team, frame, tok, tuid, glob, opt, y) at order decisions of held-out games."""
    rng = np.random.default_rng(seed)
    paths = [p for p in on.views("game", True)][:n_games]
    for p in paths:
        g = ex.Game(p)
        moments = [(t, f, grp, nprev) for t in g.players() for f, grp, nprev in g.decisions(t, 8 * 60 * ex.FPS)]
        for i in rng.choice(len(moments), min(per_game, len(moments)), replace=False):
            t, f, grp, nprev = moments[i]
            tok, tuid, glob, (y, opt) = g.example(t, f, grp, nprev)
            yield p, g, t, f, nprev, tok, tuid, glob, opt, y


def check(net, out):
    """Torch and ONNX logits on real examples with the player's parts given."""
    net.eval()       # the exporter leaves it in training mode, where the scene is hidden at random (12-23)
    onx = Onnx(out)
    worst = 0.0
    for _, _, _, _, _, tok, tuid, glob, opt, y in real_examples(3, 10):
        b = on.collate([(tok, tuid, glob, (y, opt))], ctx=net.ctx)
        with torch.no_grad():
            ref = {k: v.numpy() for k, v in net(b).items()}
        g, h = onx.encode(b["tok"].numpy(), b["pad"].numpy(), b["glob"].numpy(), b.get("nq"))
        parts = {k: int(b[k][0]) for k in PART_IN[1:] + ["finer", "gap", "dir", "sn", "rows"]}
        got = onx.heads(g, h, b["tok"].numpy(), b["pad"].numpy(), b["opt"].numpy(), b["opad"].numpy(),
                        b["pick"].numpy(), parts, b["sel"].numpy())
        for k in onx.outs:
            r, o = ref[k], got[k]
            m = r > -1e8
            worst = max(worst, float(np.abs(r[m] - o[m]).max()) if m.any() else 0.0)
    print("torch vs onnx: worst logit difference %.2e" % worst)


def draw(logits, u, mask=None):
    """Index drawn from softmax(logits) by the uniform u (inverse of the running sum); masked entries never."""
    z = logits.astype(np.float64).ravel()
    if mask is not None:
        z = np.where(mask, z, -np.inf)
    if not np.isfinite(z).any():
        return -1
    p = np.exp(z - z[np.isfinite(z)].max())
    c = np.cumsum(p / p.sum())
    return int(min(np.searchsorted(c, u, side="right"), len(c) - 1))


def decide(onx, tok, tuid, glob, opts_of, us):
    """One decision; opts_of(uid) -> option stats [O, NSTAT] of that own unit's type. us: uniforms, one per part.
    Returns (parts, None) when it does not act, else (parts, order dict). A context model reads the tokens in
    on.ctx_order; the token indices in parts (unit_tok, cell, tgt) are then in that order."""
    nq = None
    if onx.ctx:
        perm, nq = on.ctx_order(tok)
        tok, tuid = tok[perm], tuid[perm]
    T = len(tok)
    tokb, pad, globb = tok[None].astype(np.float32), np.zeros((1, T), bool), glob[None].astype(np.float32)
    g, h = onx.encode(tokb, pad, globb, nq)
    sel = np.zeros((1, T), np.float32)
    parts = {"kind": -1, "mode": -1, "what": -1, "cell": -1, "fine": -1}
    no_opt = (np.zeros((1, 1, ex.NSTAT), np.float32), np.ones((1, 1), bool))
    run = lambda o: onx.heads(g, h, tokb, pad, o[0], o[1], sel, parts)  # noqa: E731
    out = run(no_opt)
    p_act = 1 / (1 + np.exp(-float(out["act"][0])))
    rec = {"p_act": p_act}
    if us[0] >= p_act:
        return rec, None
    own = tok[:, ex.KINDS.index("own")] > 0
    i = draw(out["sel"][0], us[1], own)
    if i < 0:
        return rec, None
    sel[0, i] = 1
    o = opts_of(int(tuid[i]))
    opt = (o[None].astype(np.float32), np.zeros((1, len(o)), bool)) if len(o) else no_opt
    out = run(opt)
    has_q = bool(((tuid <= -ex.QTOK) & ((-tuid - ex.QTOK) // ex.QSTEP == tuid[i])).any())     # its own queue has items
    ok = np.array([f is not None and (f not in ("what", "place") or len(o) > 0) and (f != "remove" or has_q)
                   for f in FORM])
    parts["kind"] = k = draw(out["kind"][0], us[2], ok)
    form = FORM[k]
    out = run(opt)
    parts["mode"] = draw(out["mode"][0], us[3])
    out = run(opt)
    rec.update(unit=int(tuid[i]), unit_tok=int(i), kind=k, mode=parts["mode"])
    order = {"units": [int(tuid[i])], "mods": parts["mode"], "params": []}
    kk = ex.ORDER_KINDS[k]
    if form in ("what", "place"):
        parts["what"] = w = draw(out["what"][0], us[4], ~opt[1][0])
        rec["what"] = w
        out = run(opt)
    if form in ("place", "pos", "circle", "spot"):
        parts["cell"] = c = draw(out["cell"][0], us[5], tok[:, ex.KINDS.index("cell")] > 0)
        out = run(opt)
        parts["fine"] = fi = draw(out["fine"][0], us[6])
        out = run(opt)
        parts["finer"] = fr = draw(out["finer"][0], us[7])
        out = run(opt)
        face = draw(out["face"][0], us[8])
        cx, cz = tok[c, OPOS] * 8192 - ex.CELL / 2, tok[c, OPOS + 1] * 8192 - ex.CELL / 2
        x = float(cx + (fi % 8) * 64 + (fr % 4) * 16 + 8)
        z = float(cz + (fi // 8) * 64 + (fr // 4) * 16 + 8)
        rec.update(cell=c, fine=fi, finer=fr, face=face, x=x, z=z)
        if form == "circle":
            rec["rad"] = draw(out["rad"][0], us[15])
    if form == "tgt":
        t = draw(out["tgt"][0], us[9], (tuid >= 0) & (out["tgt"][0] > -1e8))   # among the kinds players target
        rec["tgt"] = t
        if t < 0:
            return rec, None
        order.update(cmd=kk, params=[float(tuid[t])])
    elif form == "remove":      # an item of the unit's own queue (the game removes only from the ordered unit's)
        own_q = (tuid <= -ex.QTOK) & ((-tuid - ex.QTOK) // ex.QSTEP == tuid[i])
        t = draw(out["tgt"][0], us[9], own_q)
        rec["tgt"] = t
        if t < 0:
            return rec, None
        order.update(cmd=2, params=[], item=int(tuid[t]))
    elif form == "state":
        rec["state"] = st = draw(out["state"][0], us[10])
        order.update(cmd=kk, params=[float(st)])
    elif form == "what":
        order.update(cmd=-1, what=rec["what"], params=[])
    elif form == "place":
        order.update(cmd=-1, what=rec["what"], params=[x, 0, z, face])
    elif form == "circle":
        order.update(cmd=kk - ex.AREA, params=[x, 0, z, ex.rad_of(rec["rad"])])
    elif form in ("pos", "spot"):
        order.update(cmd=kk, params=[x, 0, z])
    else:
        order.update(cmd=kk)
    if onx.group:       # the other own units given the same order, from the last parts' run
        rec["with"] = joined = join(out["with"][0], us[11], own, i)
        order["units"] += [int(tuid[j]) for j in joined]
    if onx.span and form in ("pos", "place"):      # the gesture's line, given the units that take it
        grp = sel.copy()
        for j in rec.get("with", []):
            grp[0, j] = 1
        parts["gap"] = parts["dir"] = parts["sn"] = parts["rows"] = -1
        out = onx.heads(g, h, tokb, pad, opt[0], opt[1], sel, parts, grp)
        rec["gap"] = parts["gap"] = gp = draw(out["gap"][0], us[12])
        if gp > 0:
            out = onx.heads(g, h, tokb, pad, opt[0], opt[1], sel, parts, grp)
            rec["dir"] = parts["dir"] = dr = draw(out["dir"][0], us[13])
            line = {"gap": ex.gap_of(gp) if form == "pos" else ex.build_gap_of(gp), "dir": ex.dir_of(dr) if form == "pos" else ex.row_dir(dr),
                    "fold": form == "pos"}
            if form == "place":
                out = onx.heads(g, h, tokb, pad, opt[0], opt[1], sel, parts, grp)
                rec["sn"] = parts["sn"] = sn = draw(out["sn"][0], us[14])
                line["n"] = sn + 2
                if onx.grids:
                    out = onx.heads(g, h, tokb, pad, opt[0], opt[1], sel, parts, grp)
                    rec["rows"] = parts["rows"] = rw = draw(out["rows"][0], us[16])
                    if rw > 0:
                        out = onx.heads(g, h, tokb, pad, opt[0], opt[1], sel, parts, grp)
                        rec["across"] = draw(out["across"][0], us[17])
                        line.update(rows=rw + 1, across=gesture.across_of(rec["across"]))
            order["line"] = line
    return rec, order


WITH_TAIL = 0.05


def join(logits, u, own, first):
    """Token indices of the own units (not `first`) that join the order: each by its own chance, sigmoid(logit), one draw for all (native/src/net.cpp)."""
    one = WITH_TAIL + (1 - 2 * WITH_TAIL) * float(np.float32(u))
    out = []
    for t in np.nonzero(own)[0]:
        t = int(t)
        if t != first and one < 1 / (1 + np.exp(-float(logits[t]))):
            out.append(t)
    return out


def line_want(tok, rec, order):
    """gap, dir, sn drawn and the laid-out line's check value: a formation's total distance from the units' token
    places (whole elmos), a build line's sum of x + z; -1 where none."""
    v = -1.0
    if order and "line" in order:
        ln = order["line"]
        if ln["fold"]:
            toks = [rec["unit_tok"]] + rec.get("with", [])
            starts = tok[toks][:, OPOS:OPOS + 2].astype(np.float64) * 8192
            _, v = gesture.formation((rec["x"], rec["z"]), ln["gap"], ln["dir"], starts)
        elif "rows" in ln:
            v = float(gesture.build_grid((rec["x"], rec["z"]), ln["gap"], ln["dir"], ln["n"], ln["rows"], ln["across"]).sum())
        else:
            v = float(gesture.build_line((rec["x"], rec["z"]), ln["gap"], ln["dir"], ln["n"]).sum())
    return [rec.get("gap", -1), rec.get("dir", -1), rec.get("sn", -1), v]


def cases(out, n_games=6):
    """Real moments with fixed uniforms: inputs, the options of each own unit, and the decision drawn in Python."""
    onx = Onnx(out)
    rng = np.random.default_rng(1)
    rows = {"tok": [], "tuid": [], "glob": [], "case": [], "us": [], "optdef": [], "opt": [], "want": []}
    toff = ooff = 0
    for n, (p, g, team, f, nprev, tok, tuid, glob, _, _) in enumerate(real_examples(n_games, 10, seed=2)):
        snap = g.snapshot(f - 1)
        defs = {int(r[1]): int(r[2]) for r in snap}
        opts = {}
        for i in np.nonzero(tok[:, 0] > 0)[0]:
            d = defs.get(int(tuid[i]), 0)
            if d not in opts:
                opts[d] = g.stat[g.opts.get(d, [])[:ex.MAX_OPT]] if g.opts.get(d) else np.zeros((0, ex.NSTAT))
        us = rng.random(NUS)
        us[0] *= 0.05                    # make most cases act, to test the drawing
        rec, order = decide(onx, tok, tuid, glob, lambda uid: opts[defs.get(uid, 0)], us)
        want = [rec.get(k, -1) for k in ("unit", "kind", "mode", "what", "cell", "fine", "finer", "face", "tgt",
                                         "state")]
        w = rec.get("with", [])     # the units that joined: how many, and the sum of their token indices + 1
        rows["want"].append(want + [rec["p_act"], len(w), sum(t + 1 for t in w)] + line_want(tok, rec, order) + [rec.get("rad", -1), rec.get("rows", -1), rec.get("across", -1)])
        rows["case"].append([toff, len(tok), len(rows["optdef"])])
        rows["tok"].append(tok)
        rows["tuid"].append(tuid)
        rows["glob"].append(glob)
        rows["us"].append(us)
        for d, o in opts.items():
            rows["optdef"].append([len(rows["case"]) - 1, d, ooff, len(o)])
            rows["opt"].append(o)
            ooff += len(o)
        rows["case"][-1].append(len(rows["optdef"]))
        rows.setdefault("unitdef", []).extend([[len(rows["case"]) - 1, uid, d] for uid, d in defs.items()])
        toff += len(tok)
    arrays = {"tok": np.concatenate(rows["tok"]).astype(np.float32), "tuid": np.concatenate(rows["tuid"]),
              "glob": np.stack(rows["glob"]).astype(np.float32), "case": np.array(rows["case"], np.int64),
              "us": np.stack(rows["us"]), "optdef": np.array(rows["optdef"], np.int64),
              "opt": np.concatenate([o for o in rows["opt"] if len(o)]).astype(np.float32),
              "unitdef": np.array(rows["unitdef"], np.int64), "want": np.array(rows["want"], np.float64)}
    arrays["us"] = arrays["us"].astype(np.float32)
    arrays["want"] = arrays["want"].astype(np.float32)
    native_view.save(Path(out) / "cases.bla", arrays)
    acted = int((arrays["want"][:, 1] >= 0).sum())
    print("cases", len(rows["case"]), "acted", acted, "->", Path(out) / "cases.bla")


def speed(out, n=30):
    onx = Onnx(out, threads=1)
    times, ts = [], []
    for _, g, team, f, nprev, tok, tuid, glob, _, _ in real_examples(4, n // 4 + 1, seed=3):
        snap = g.snapshot(f - 1)
        defs = {int(r[1]): int(r[2]) for r in snap}
        opts_of = lambda uid: g.stat[g.opts.get(defs.get(uid, 0), [])[:ex.MAX_OPT]]  # noqa: E731
        t0 = time.perf_counter()
        decide(onx, tok, tuid, glob, opts_of, [0.0] + [0.5] * (NUS - 1))
        times.append((time.perf_counter() - t0) * 1000)
        ts.append(len(tok))
    t = np.array(times)
    print("decision ms, one thread: median %.1f  p90 %.1f  max %.1f  (%d tokens median)" %
          (np.median(t), np.percentile(t, 90), t.max(), np.median(ts)))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["export"]:
        export(a[1], a[2])
    elif a[:1] == ["cases"]:
        cases(a[1], int(a[a.index("--games") + 1]) if "--games" in a else 6)
    elif a[:1] == ["speed"]:
        speed(a[1])
    else:
        print(__doc__)
        raise SystemExit(1)
