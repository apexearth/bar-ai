#!/usr/bin/env python3
"""Pairwise agreement of models' force heads on the same states (Fable 12-05 (2): a yardstick for outcome_eval's
'agreement with ref'). Same sampling as outcome_eval (per game, every len/per_game-th example), same measures: click
(p > 0.5), kind and place argmax over present, masked forces; member (> 0) over units in forces.

    python tools/armynet/agree.py --list <npz list> [--per-game 40] name=<ckpt> ... --pairs a:b,c:d
Run with BARAI_BLOCKS unset for the one-block reference (tokens cut to the 160 largest, no link): every model then
runs unblocked. With BARAI_BLOCKS=1 a model whose name ends in '+blk' gets the block pack, the others none.
"""
import sys
from pathlib import Path

import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
from data import BLOCKS, G, Game, collate  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    per = int(opt("--per-game", "40"))
    import json
    models = {}
    for x in a:
        if "=" in x and not x.startswith("--"):
            n, p = x.split("=", 1)
            side = Path(p + ".switches.json")
            if not BLOCKS and side.exists() and json.loads(side.read_text()).get("BARAI_BLOCKS"):
                # the one-block reference: a blocked checkpoint without its block layers (unused with no pack)
                import tempfile
                then = json.loads(side.read_text())
                sd = torch.load(p, map_location="cpu")
                inner = sd.get("model", sd) if isinstance(sd, dict) else sd
                for k in [k for k in inner if k.startswith(("blk.", "blk_out."))]:
                    del inner[k]
                tmp = Path(tempfile.mkdtemp()) / Path(p).name
                torch.save(sd, tmp)
                then.update({"BARAI_BLOCKS": "", "BARAI_BLOCK_MIN": ""})
                Path(str(tmp) + ".switches.json").write_text(json.dumps(then))
                arch = arch_of(p)
                p = str(tmp)
                models[n] = load_widened(ArmyNet(*arch), p, "cpu").eval()
                continue
            models[n] = load_widened(ArmyNet(*arch_of(p)), p, "cpu").eval()
    pairs = [tuple(p.split(":")) for p in opt("--pairs", "").split(",")] if "--pairs" in a else []
    agree = {p: {"click": [0, 0], "kind": [0, 0], "place": [0, 0], "member": [0, 0]} for p in pairs}
    near = {p: [0.0, 0, 0, 0.0, 0] for p in pairs}   # cell distance sum, within 1, within 2, top-5 overlap sum, n
    seats = set(opt("--acc-seats", "").split(",")) if "--acc-seats" in a else set()
    acc = {n: [0, 0, 0, 0] for n in models}            # top-1, within 2 cells, top-5, n (clicked forces of those seats)
    games = [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()]

    def cell_d(u, v):   # Chebyshev distance in cells between flat indices on the G x G grid
        return torch.maximum((u // G - v // G).abs(), (u % G - v % G).abs())
    dump = {} if "--dump" in a else None
    for gi, path in enumerate(games):
        g = Game(path, neg_share=0.0)
        if not g.examples:
            continue
        kinds = raid_answer.seat_kinds(path, g, sorted(g.ally_of)) if seats else {}
        tf = [(t, f) for t, f in g.examples[::max(1, len(g.examples) // per)]]
        got = [(t, g.example(t, f)) for t, f in tf]
        got = [(t, e) for t, e in got if e is not None and len(e["tok"])]
        for i in range(0, len(got), 8):
            exs = [e for _, e in got[i:i + 8]]
            teams = [t for t, _ in got[i:i + 8]]
            b = {k: tuple(torch.as_tensor(t) for t in v) if isinstance(v, tuple) else torch.as_tensor(v)
                 for k, v in collate(exs).items()}
            args = (b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"))
            fo = {}
            with torch.no_grad():
                for n, m in models.items():
                    o = m(*args, pack=b.get("pack") if (BLOCKS and n.endswith("+blk")) else None)
                    fo[n] = m.forces(o["h"], o["u64"], b["force"], g=m.glayer_inputs(o, b))
            if dump is not None:   # per force and per unit, keyed by (game, example, force | unit), for --compare
                for n, x in fo.items():
                    nf = x["present"].shape[1]
                    msk = x["present"] & b["f_mask"][:, :nf]
                    r, k = torch.nonzero(msk, as_tuple=True)
                    um = b["mask"] & (b["force"] >= 0)
                    ur, uk = torch.nonzero(um, as_tuple=True)
                    d = dump.setdefault(n, {"fkey": [], "act": [], "kind": [], "cell": [], "top5": [], "ukey": [], "mem": []})
                    d["fkey"].append(torch.stack([torch.full_like(r, gi), r + i, k], 1))
                    d["act"].append((x["act"] > 0)[r, k])
                    d["kind"].append(x["kind"].argmax(-1)[r, k])
                    d["cell"].append(x["cells"].argmax(-1)[r, k])
                    d["top5"].append(x["cells"].topk(5, -1).indices[r, k])
                    d["ukey"].append(torch.stack([torch.full_like(ur, gi), ur + i, uk], 1))
                    d["mem"].append((x["member"] > 0)[ur, uk])
            for p in pairs:
                x, y = fo[p[0]], fo[p[1]]
                nf = x["present"].shape[1]
                msk = x["present"] & b["f_mask"][:, :nf]
                for name, u, v in (("click", x["act"] > 0, y["act"] > 0),
                                   ("kind", x["kind"].argmax(-1), y["kind"].argmax(-1)),
                                   ("place", x["cells"].argmax(-1), y["cells"].argmax(-1))):
                    agree[p][name][0] += int((u == v)[msk].sum())
                    agree[p][name][1] += int(msk.sum())
                um = b["mask"] & (b["force"] >= 0)
                agree[p]["member"][0] += int(((x["member"] > 0) == (y["member"] > 0))[um].sum())
                agree[p]["member"][1] += int(um.sum())
                d = cell_d(x["cells"].argmax(-1), y["cells"].argmax(-1))[msk]
                tx, ty = x["cells"].topk(5, -1).indices[msk], y["cells"].topk(5, -1).indices[msk]
                near[p][0] += float(d.float().sum())
                near[p][1] += int((d <= 1).sum())
                near[p][2] += int((d <= 2).sum())
                near[p][3] += float((tx[:, :, None] == ty[:, None, :]).any(-1).float().sum(-1).div(5).sum())
                near[p][4] += int(msk.sum())
            if seats:
                nf = b["f_mask"].shape[1]
                sel = torch.tensor([[kinds.get(t) in seats] * nf for t in teams])
                lab = b["o_cell"][:, :nf]   # a real click's cell (o_kind 0); the synthetic wake clicks are left out
                ok = b["f_mask"][:, :nf] & (b["o_kind"][:, :nf] == 0) & (lab >= 0) & sel
                for n in models:
                    c = fo[n]["cells"][:, :nf]
                    ok_n = ok & fo[n]["present"][:, :nf]
                    top = c.topk(5, -1).indices
                    acc[n][0] += int(((c.argmax(-1) == lab) & ok_n).sum())
                    acc[n][1] += int(((cell_d(c.argmax(-1), lab.clamp(min=0)) <= 2) & ok_n).sum())
                    acc[n][2] += int(((top == lab[..., None]).any(-1) & ok_n).sum())
                    acc[n][3] += int(ok_n.sum())
    if dump is not None:
        import numpy as np
        np.savez_compressed(opt("--dump", ""), **{"%s|%s" % (n, k): torch.cat(v).numpy() for n, d in dump.items()
                                                 for k, v in d.items()})
    print("%d games, BARAI_BLOCKS=%d" % (len(games), int(BLOCKS)))
    for p in pairs:
        q = near[p]
        print("  %-28s %s | place cells apart %.2f, within 1 %.3f, within 2 %.3f, top-5 overlap %.3f" % (
            "%s vs %s" % p, ", ".join("%s %.3f (n %d)" % (k, s / max(n, 1), n) for k, (s, n) in agree[p].items()),
            q[0] / max(q[4], 1), q[1] / max(q[4], 1), q[2] / max(q[4], 1), q[3] / max(q[4], 1)))
    if seats:
        print("  place accuracy on the clicks of seats %s (the click's cell):" % ",".join(sorted(seats)))
        for n, (t1, w2, t5, k) in acc.items():
            print("    %-10s n %6d  top-1 %.3f  within 2 cells %.3f  top-5 %.3f" % (n, k, t1 / max(k, 1), w2 / max(k, 1),
                                                                             t5 / max(k, 1)))


if __name__ == "__main__":
    main(sys.argv[1:])
