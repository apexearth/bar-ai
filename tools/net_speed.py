#!/usr/bin/env python3
"""What one look of the network costs on one processor thread, part by part, and what a lighter copy of it (8-bit weights) costs and changes.

    python tools/net_speed.py light <onnx folder> <new folder>        the same model with 8-bit weights (matrix products only)
    python tools/net_speed.py time <onnx folder> ... [--tokens 200,600,1500] [--times 12]     encode.onnx: ms a look at each number of things on the map
    python tools/net_speed.py profile <onnx folder> [--tokens 600]    which kinds of step the time goes to

Same answers or not: net_parity on the folder (its cases.bla), and the held-out choices, before anything light is played. Not while he plays."""
import json
import os
import shutil
import sys
import time
from collections import Counter
from pathlib import Path

import numpy as np
import onnxruntime as ort


def session(p, profile=False):
    o = ort.SessionOptions()
    o.intra_op_num_threads = o.inter_op_num_threads = 1
    o.enable_profiling = profile
    return ort.InferenceSession(str(p), o, providers=["CPUExecutionProvider"])


def feed(s, tokens):
    """Made-up things on the map: the time depends on how many, not on which."""
    r, kinds, out = np.random.default_rng(1), {"tensor(float)": np.float32, "tensor(int64)": np.int64, "tensor(bool)": bool}, {}
    for i in s.get_inputs():
        shape = [d if isinstance(d, int) else (tokens if k and "nq" not in str(d) else 1) for k, d in enumerate(i.shape)]
        if not i.shape:      # a count
            out[i.name] = np.array(tokens, kinds[i.type])
        elif i.type == "tensor(float)":
            out[i.name] = r.random(shape, np.float32)
        else:
            out[i.name] = np.zeros(shape, kinds[i.type])
    return out


def main():
    a = sys.argv[1:]
    opt = lambda k, v: a[a.index(k) + 1] if k in a else v      # noqa: E731
    what, folders = a[0], [Path(x) for x in a[1:] if x[:2] != "--" and Path(x).is_dir()]
    if what == "light":
        from onnxruntime.quantization import QuantType, quantize_dynamic
        src, dst = Path(a[1]), Path(a[2])
        dst.mkdir(parents=True, exist_ok=True)
        for p in sorted(src.iterdir()):
            if p.suffix == ".onnx":
                quantize_dynamic(str(p), str(dst / p.name), weight_type=QuantType.QInt8, op_types_to_quantize=["MatMul"], reduce_range=True, extra_options={"DefaultTensorType": 1})
            else:
                shutil.copy2(p, dst / p.name)
        print("%.0f -> %.0f MB" % tuple(sum(q.stat().st_size for q in f.glob("*.onnx")) / 1e6 for f in (src, dst)))
    elif what == "time":
        for f in folders:
            s = session(f / "encode.onnx")
            for n in map(int, opt("--tokens", "200,600,1500").split(",")):
                x, t = feed(s, n), []
                for _ in range(int(opt("--times", "12")) + 2):
                    q = time.perf_counter()
                    s.run(None, x)
                    t.append(1000 * (time.perf_counter() - q))
                print("%-60s %5d things: %6.1f ms (%.1f-%.1f)" % (f, n, np.median(t[2:]), min(t[2:]), max(t[2:])))
    elif what == "profile":
        os.chdir(os.environ.get("TEMP", "."))
        s = session(folders[0] / "encode.onnx", True)
        x = feed(s, int(opt("--tokens", "600")))
        for _ in range(8):
            s.run(None, x)
        ops = Counter()
        for e in json.load(open(s.end_profiling())):
            if e.get("cat") == "Node" and e["name"].endswith("kernel_time"):
                ops[e["args"]["op_name"]] += e["dur"] / 8000
        for k, v in ops.most_common(14):
            print("%-24s %7.2f ms" % (k, v))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
