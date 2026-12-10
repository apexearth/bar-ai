#!/usr/bin/env python3
"""The model's click chance for each of a seat's forces, second by second over a window of one recorded game, with each
force's distance to a point (a raid, a tower line): did the model want to move the forces standing near it? Run with
the checkpoint's switches (its env.txt).

    python tools/armynet/raid_p.py <npz> <model.pt> --team T --from MIN --to MIN --at X,Z [--near 2000]
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    import torch

    from data import BLOCKS, Game, collate
    from model import ArmyNet, arch_of, load_widened
    dev = "cuda" if torch.cuda.is_available() else "cpu"
    model = load_widened(ArmyNet(*arch_of(a[1])), a[1], dev).to(dev).eval()
    team = int(opt("--team", "0"))
    px, pz = (float(v) for v in opt("--at", "0,0").split(","))
    near = float(opt("--near", "2000"))
    g = Game(a[0], neg_share=0.0)
    f0, f1 = int(float(opt("--from", "0")) * 1800), int(float(opt("--to", "1")) * 1800)
    print("min    force  units metal  dist  p/step  recorded click")
    for f in range(f0 - f0 % 30, f1, 30):
        ex = g.example(team, f)
        if ex is None or not len(ex["tok"]) or "force" not in ex:
            continue
        b = {k: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
             for k, v in collate([ex]).items()}
        with torch.no_grad():
            o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                      pack=b.get("pack") if BLOCKS else None)
            fo = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
        p = 1 / (1 + np.exp(-fo["act"][0].float().cpu().numpy()))
        tok, force = ex["tok"], ex["force"]
        x, z = tok[:, 10] * g.mapx, tok[:, 11] * g.mapz
        for k in range(int(force.max()) + 1 if len(force) else 0):
            m = force == k
            if not m.any():
                continue
            d = float(np.hypot(x[m].mean() - px, z[m].mean() - pz))
            if d > near:
                continue
            metal = float(np.expm1(tok[m, 4]).sum())
            click = float(ex["f_click"][k]) if k < len(ex["f_click"]) else 0.0
            print("%5.2f  %5d  %5d %5.0f %5.0f  %6.3f  %s" % (f / 1800, k, int(m.sum()), metal, d, p[k],
                                                           "yes" if click > 0 else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
