#!/usr/bin/env python3
"""The biggest and most crowded maps against the AI's limits: native_parity's comparison on them, late into the game
(python tools/big_maps.py parity <0|1>), and the network's time a look there on one CPU core (... speed <onnx dir>)."""
import json
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

MAPS = (("Jade Empress", "Pinch Point", "Tartar"), ("Glitters Extended", "Serene Caldera", "Flats and Forests"))


def view(name):
    return next(p for p in sorted(ex.VIEWS.glob("*.npz")) if name in p.name and ".tmp" not in p.name)


if sys.argv[1] == "parity":
    import native_parity as np_
    half = int(sys.argv[2])
    np_.OUT, np_.LAST = Path("G:/bar-ai-archive/native-parity-big%d" % half), 25 * 60 * ex.FPS
    np_.OUT.mkdir(parents=True, exist_ok=True)
    (np_.OUT / "games.json").write_text(json.dumps([{"group": "big", "game": view(m).name, "held_out": False} for m in MAPS[half]]))
    np_.make(3, 24, 0, True)
    raise SystemExit(np_.run())
import opening_export as oe  # noqa: E402
import opening_net as on  # noqa: E402
onx = oe.Onnx(sys.argv[2])
for m in ("Isidis",) + MAPS[0] + MAPS[1]:
    g = ex.Game(view(m))
    t = list(g.players())[0]
    f, grp, nprev = [d for d in g.decisions(t, 25 * 60 * ex.FPS) if d[1] is not None][-1]
    tok, tuid, glob, (y, opt) = g.example(t, f, grp, nprev)
    b = on.collate([(tok, tuid, glob, (y, opt))], ctx=False)
    enc, hd = [], []
    for _ in range(4):
        a = time.perf_counter()
        s, h = onx.encode(b["tok"].numpy(), b["pad"].numpy(), b["glob"].numpy())
        c = time.perf_counter()
        onx.heads(s, h, b["tok"].numpy(), b["pad"].numpy(), b["opt"].numpy(), b["opad"].numpy(), b["pick"].numpy(),
                  {k: int(b[k][0]) for k in oe.PART_IN[1:] + ["finer", "gap", "dir", "sn", "rows"]}, b["sel"].numpy())
        enc.append(1000 * (c - a))
        hd.append(1000 * (time.perf_counter() - c))
    print("%-28s minute %2d  %5d rows  encode %4.0f ms  one pass of the choosing steps %4.0f ms" % (g.meta["map"][:28], f // 1800, len(tok), min(enc), min(hd)))
