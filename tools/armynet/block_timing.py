"""The blocked model's decision cost in ONNX Runtime, one thread (the helper's setting), at several army sizes.

Exports main (with the block pack as inputs) and forces from a checkpoint, then times one decision -- main, then
forces -- on states built from a recorded one: its own tokens repeated to N, its enemy tokens to E, blocks of up
to 160 in token order, a force per 16 units.

    BARAI_BLOCKS=1 BARAI_ABSENT=1 python tools/armynet/block_timing.py <ckpt> <npz> [--sizes 200,700,1000,2000]
        [--enemy same|160] [--reps 5] [--out DIR]
"""
import os
import sys
import tempfile
import time
from pathlib import Path

import numpy as np
import onnxruntime as ort
import torch
import torch.nn as nn

from data import Game, collate, pack_blocks
from export_onnx import FORCE_OUT, Forces
from model import ArmyNet, arch_of, load_widened

MAIN_OUT = ["h", "act", "kind", "cells", "u64"]


class MainB(nn.Module):
    def __init__(self, m):
        super().__init__()
        self.m = m

    def forward(self, grid, scal, tok, mask, etok, emask, idx, pb):
        o = self.m(grid, scal, tok, mask, etok, emask, pack=(idx, pb))
        return tuple(o[k] for k in MAIN_OUT)


def state(ex, n, e):
    """One state of n own and e enemy tokens from example ex (its tokens repeated), as numpy inputs."""
    b = collate([ex], numpy=True)
    tok = np.resize(b["tok"][0], (n, b["tok"].shape[2]))[None]
    et = b["etok"][0] if b["etok"].shape[1] else np.zeros((1, b["etok"].shape[2]), np.float32)
    etok = np.resize(et, (e, et.shape[1]))[None]
    block = np.arange(n) // 160
    idx, pb = pack_blocks(block[None, :])
    force = (np.arange(n) // 16)[None].astype(np.int64)
    return {"grid": b["grid"], "scal": b["scal"], "tok": tok.astype(np.float32), "mask": np.ones((1, n), bool),
            "etok": etok.astype(np.float32), "emask": np.ones((1, e), bool), "idx": idx.astype(np.int64),
            "pb": pb.astype(np.int64)}, force


def main(a):
    ck, npz = a[0], a[1]
    sizes = [int(x) for x in (a[a.index("--sizes") + 1] if "--sizes" in a else "200,700,1000,2000").split(",")]
    reps = int(a[a.index("--reps") + 1]) if "--reps" in a else 5
    out = Path(a[a.index("--out") + 1]) if "--out" in a else Path(tempfile.mkdtemp())
    out.mkdir(parents=True, exist_ok=True)
    m = ArmyNet(*arch_of(ck))
    load_widened(m, ck, "cpu", log=lambda *_: None)
    m.eval()
    for mod in m.modules():
        if isinstance(mod, nn.TransformerEncoder):
            mod.enable_nested_tensor = False
    torch.backends.mha.set_fastpath_enabled(False)
    g = Game(npz, neg_share=0.0)
    ex = next(e for e in (g.example(t, f) for t, f in g.examples[len(g.examples) // 2:]) if e is not None and len(e["tok"]) >= 20)
    inp, force = state(ex, 320, 320)
    tin = tuple(torch.as_tensor(inp[k]) for k in ("grid", "scal", "tok", "mask", "etok", "emask", "idx", "pb"))
    Dn, Dk, Dp = torch.export.Dim("n", min=2, max=8192), torch.export.Dim("k", min=2, max=8192), torch.export.Dim("p", min=1, max=64)
    with torch.no_grad():
        ref = m(*tin[:6], pack=(tin[6], tin[7]))["act"].numpy()   # before the export, which disturbs the module
        torch.onnx.export(MainB(m), tin, out / "main.onnx", opset_version=18,
                          input_names=["grid", "scal", "tok", "mask", "etok", "emask", "idx", "pb"], output_names=MAIN_OUT,
                          dynamic_shapes=(None, None, {1: Dn}, {1: Dn}, {1: Dk}, {1: Dk}, {0: Dp}, {0: Dp}),
                          dynamo=True, optimize=True)
        o = m(*tin[:6], pack=(tin[6], tin[7]))
        nf = int(force.max()) + 1
        torch.onnx.export(Forces(m), (o["h"], o["u64"], torch.as_tensor(force), torch.zeros(1, nf)), out / "forces.onnx",
                          opset_version=18, input_names=["h", "u64", "force", "slots"],
                          output_names=FORCE_OUT + (["judge"] if hasattr(m, "f_judgeq") else []),
                          dynamic_axes={"h": {1: "n"}, "force": {1: "n"}, "slots": {1: "nf"}, "member": {1: "n"},
                                        "fh": {1: "nf"}, "act": {1: "nf"}, "kind": {1: "nf"}, "cells": {1: "nf"},
                                        "goal": {1: "nf"}, "spread": {1: "nf"}, "shape": {1: "nf"}, "alive": {1: "nf"},
                                        "present": {1: "nf"}, **({"judge": {1: "nf"}} if hasattr(m, "f_judgeq") else {})},
                          dynamo=False)
    so = ort.SessionOptions()
    so.intra_op_num_threads = 1
    so.inter_op_num_threads = 1
    sm = ort.InferenceSession(str(out / "main.onnx"), so, providers=["CPUExecutionProvider"])
    sf = ort.InferenceSession(str(out / "forces.onnx"), so, providers=["CPUExecutionProvider"])
    got = sm.run(["act"], inp)[0]
    print("%s: %d weights; export check at 320 units, largest act difference %.1e" % (
        os.path.basename(ck), sum(p.numel() for p in m.parameters()), float(np.abs(got - ref).max())), flush=True)
    enemy = a[a.index("--enemy") + 1] if "--enemy" in a else "same"
    for n in sizes:
        e = n if enemy == "same" else int(enemy)
        inp, force = state(ex, n, e)
        nf = int(force.max()) + 1
        tm, tf = [], []
        for r in range(reps + 2):
            t0 = time.perf_counter()
            h, act, kind, cells, u64 = sm.run(None, inp)
            t1 = time.perf_counter()
            sf.run(None, {"h": h, "u64": u64, "force": force, "slots": np.zeros((1, nf), np.float32)})
            t2 = time.perf_counter()
            if r >= 2:
                tm.append(1000 * (t1 - t0))
                tf.append(1000 * (t2 - t1))
        print("  %5d units, %5d enemy, %2d blocks, %3d forces: main %7.1f ms, forces %6.1f ms, total %7.1f ms" % (
            n, e, len(inp["pb"]), nf, np.median(tm), np.median(tf), np.median(tm) + np.median(tf)), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
