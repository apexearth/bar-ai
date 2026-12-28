#!/usr/bin/env python3
"""Splits an exported model's encode.onnx where the choice to act needs no more of it (12-26, performance): same answers, less work.

    python tools/onnx_split.py <onnx folder>      writes encode_read.onnx (the scene reads everything and thinks: g, x, lat) and
                                                  encode_back.onnx (each thing on the map reads the scene back: x, lat -> h), and checks them

Each thing reads back for itself alone, and "an order now?" takes only the enemies' rows of h. So a look that ends in no order (three of four)
works out just those rows; one that acts does the rest after. The AI (native/src/net.cpp) uses the two files when both are there. Works on any
latent model already exported."""
import re
import sys
from pathlib import Path

import numpy as np


def split(folder):
    import onnx
    from onnx.utils import Extractor
    folder = Path(folder)
    m = onnx.load(str(folder / "encode.onnx"))
    byname = {n.name: n for n in m.graph.node}
    if "/backs.0/nq/LayerNormalization" not in byname:
        return False
    x, lat = byname["/backs.0/nq/LayerNormalization"].input[0], byname["/backs.0/nc/LayerNormalization"].input[0]
    m = onnx.shape_inference.infer_shapes(m)
    e, ins = Extractor(m), [i.name for i in m.graph.input]
    a, b = e.extract_model(ins, ["g", x, lat]), e.extract_model([x, lat], ["h"])
    for g in (a, b):       # their own names, whatever torch called them
        for n in g.graph.node:
            for k, v in enumerate(n.input):
                n.input[k] = {x: "x", lat: "lat"}.get(v, v)
            for k, v in enumerate(n.output):
                n.output[k] = {x: "x", lat: "lat"}.get(v, v)
        for v in list(g.graph.input) + list(g.graph.output) + list(g.graph.value_info):
            v.name = {x: "x", lat: "lat"}.get(v.name, v.name)
    onnx.save(a, str(folder / "encode_read.onnx"))
    onnx.save(b, str(folder / "encode_back.onnx"))
    return True


def check(folder):
    import net_speed
    whole, a, b = (net_speed.session(Path(folder) / f) for f in ("encode.onnx", "encode_read.onnx", "encode_back.onnx"))
    worst = 0.0
    for n in (90, 700, 1500):
        f = net_speed.feed(whole, n)
        g, h = whole.run(None, f)
        g2, x, lat = a.run(["g", "x", "lat"], f)
        some = np.sort(np.random.default_rng(n).choice(n, n // 5, replace=False))       # a few rows alone, then all
        h1, h2 = b.run(None, {"x": x[:, some], "lat": lat})[0], b.run(None, {"x": x, "lat": lat})[0]
        assert all(np.isfinite(v).all() and np.abs(v).max() > 0 for v in (g, h, g2, h1, h2)), "not numbers"
        worst = max(worst, np.abs(g - g2).max(), np.abs(h - h2).max(), np.abs(h[:, some] - h1).max())
    return worst


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help"):
        sys.exit(__doc__)
    print("split:", split(sys.argv[1]), " largest difference in g or h:", check(sys.argv[1]))
