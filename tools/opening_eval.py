"""Step 4: the opening model against always guessing the most common choice, on games it never saw.

    python tools/opening_net.py eval <model.pt> [--split game|map]

For each part of the order: how often the model's first choice is the player's (top-1), and how likely it found
what the player did (mean -log chance, nats; lower is better). The most-common guess is counted from the training
games: act now (the rate), kind, mode given kind, state given kind, what given the builder, map cell as an offset from the builder's
cell, the 64- and 16-elmo squares, facing. Sel and tgt have no such guess; the even chance among the candidates is
given instead. Rows are split by game size (1v1 / team) and by the player's skill.

with (models with the group head): which other own units got the same order, given the first. nll is summed over
the units that could join, per order; top1 is the whole set right (each unit at even odds or better joins). The
guess: one chance for every unit, the share of units that joined over these games (so top1: nobody joins).
"""
import functools
import json
import math
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np
import torch

import examples as ex
import opening_net as on


def offset(r):
    bdef, cmd, built, ux, uz, px, pz = r
    return (int(px // ex.CELL) - int(ux // ex.CELL), int(pz // ex.CELL) - int(uz // ex.CELL))


def tables(paths, minutes):
    """Counts from the training games' orders."""
    last = int(minutes * 60 * ex.FPS)
    t = {"kind": Counter(), "mode": defaultdict(Counter), "what": defaultdict(Counter), "cell": Counter(),
         "fine": Counter(), "finer": Counter(), "face": Counter(), "state": defaultdict(Counter), "act": [0, 0]}
    for p in paths:
        g = ex.Game(p)
        for team in g.players():
            dec = g.decisions(team, last)
            bins = {f // 10 for f, _, _ in dec}
            t["act"][0] += len(bins)
            t["act"][1] += last // 10
            for f, grp, _ in dec:
                g0 = grp[0]
                cmd, npar = int(g0[4]), int(g0[16])
                k = ex.order_kind(cmd, npar)
                t["kind"][k] += 1
                t["mode"][k][int(g0[5]) & ex.MODE_BITS] += 1
                if cmd < 0:
                    t["what"][int(g0[3])][-cmd] += 1
                if cmd in ex.STATE_KINDS and npar >= 1:
                    t["state"][k][int(np.clip(g0[8], 0, 2))] += 1
                if cmd < 0 and npar >= 3:
                    px, pz = g0[8], g0[10]
                    t["cell"][offset([0, 0, 0, g0[6], g0[7], px, pz])] += 1
                    t["fine"][int((pz % ex.CELL) // 64) * 8 + int((px % ex.CELL) // 64)] += 1
                    t["finer"][int((pz % 64) // 16) * 4 + int((px % 64) // 16)] += 1
                    t["face"][int(g0[11]) % 4 if npar >= 4 else 0] += 1
    return t


def chance(counter, value, n_values):
    tot = sum(counter.values())
    return (counter.get(value, 0) + 0.5) / (tot + 0.5 * max(n_values, len(counter) + 1))


def main(model_path, split, minutes=8.0, workers=4):
    net = on.load_net(model_path)
    held, train = on.views(split, True), on.views(split, False)
    print("held out %d games (%s split), most-common counts from %d" % (len(held), split, len(train)), flush=True)
    t = tables(train, minutes)
    p_act = t["act"][0] / t["act"][1]
    top = {k: (max(c, key=c.get) if c else None) for k, c in t.items() if isinstance(c, Counter)}
    acc = defaultdict(lambda: np.zeros(5))     # n, model nll, model top1, base nll, base top1
    gacc = defaultdict(lambda: np.zeros(6))    # group: orders, model nll, set right, joined, could join, none joined
    dl = torch.utils.data.DataLoader(on.Stream(held, minutes, shuffle=False), batch_size=64, num_workers=workers,
                                     collate_fn=functools.partial(on.collate, ctx=net.ctx))
    with torch.no_grad():
        for b in dl:
            b = on.to_dev(b, "cuda")
            with torch.autocast("cuda", dtype=torch.bfloat16):
                out = net(b)
            team_game = (b["glob"][:, -2] * 8 > 1.5).cpu().numpy()
            skill = (b["glob"][:, -3] * 50).cpu().numpy()
            for i in range(len(b["raw"])):
                groups = ["all", "team" if team_game[i] else "1v1",
                          "skill<20" if skill[i] < 20 else "skill 20-30" if skill[i] < 30 else "skill 30+"]
                rows = part_rows(out, b, i, t, p_act, top)
                for part, row in rows.items():
                    for gname in groups:
                        acc[(gname, part)] += row
                if net.group and b["raw"][i] is not None and b["has_sel"][i]:
                    row = group_row(out, b, i)
                    for gname in groups:
                        gacc[gname] += row
    res = {}
    for (gname, part), a in sorted(acc.items()):
        n = a[0]
        res.setdefault(gname, {})[part] = {"n": int(n), "model_nll": a[1] / n, "model_top1": a[2] / n,
                                           "base_nll": a[3] / n, "base_top1": a[4] / n}
    if gacc:
        q = gacc["all"][3] / max(gacc["all"][4], 1)
        for gname, a in gacc.items():
            k, n = a[3], a[4]
            base = -(k * math.log(max(q, 1e-9)) + (n - k) * math.log(max(1 - q, 1e-9)))
            res[gname]["with"] = {"n": int(a[0]), "model_nll": a[1] / a[0], "model_top1": a[2] / a[0],
                                  "base_nll": base / a[0], "base_top1": a[5] / a[0], "joined": int(k),
                                  "could_join": int(n)}
    out_path = Path(model_path).with_name("eval-%s.json" % split)
    out_path.write_text(json.dumps(res, indent=1))
    for gname, parts in res.items():
        print("\n%s" % gname)
        print("%-6s %8s  %-17s %-17s" % ("part", "n", "model top1 / nll", "common top1 / nll"))
        for part in on.HEADS + ["with"]:
            if part in parts:
                r = parts[part]
                print("%-6s %8d  %5.1f%%  %6.3f    %5.1f%%  %6.3f" % (part, r["n"], 100 * r["model_top1"],
                      r["model_nll"], 100 * r["base_top1"], r["base_nll"]))


def part_rows(out, b, i, t, p_act, top):
    rows = {}
    a = int(b["act"][i])
    if a >= 0:
        p = torch.sigmoid(out["act"][i]).item()
        rows["act"] = np.array([1, -math.log(max(p if a else 1 - p, 1e-9)), (p > .5) == a,
                                -math.log(p_act if a else 1 - p_act), (p_act > .5) == a])
        return rows
    raw = b["raw"][i]
    if raw is None:
        return rows
    bdef, cmd, built = raw[0], raw[1], raw[2]
    if b["has_sel"][i]:
        lp = torch.log_softmax(out["sel"][i], 0)
        s = b["sel"][i]
        n_own = int((b["tok"][i, :, ex.KINDS.index("own")] > 0).sum())
        rows["sel"] = np.array([1, float(-(lp * s).sum() / s.sum()), bool(s[out["sel"][i].argmax()] > 0),
                                math.log(max(n_own, 1)), float(s.sum()) / max(n_own, 1)])
    for part in ("kind", "mode", "state", "what", "cell", "fine", "finer", "face", "tgt"):
        y = int(b[part][i])
        if y < 0:
            continue
        lp = torch.log_softmax(out[part][i], 0)
        row = [1, float(-lp[y]), int(lp.argmax()) == y, 0, 0]
        k = int(b["kind"][i])
        if part == "kind":
            row[3:] = -math.log(chance(t["kind"], y, len(ex.ORDER_KINDS))), top["kind"] == y
        elif part == "mode":
            row[3:] = -math.log(chance(t["mode"][k], y, ex.NMODE)), (max(t["mode"][k], key=t["mode"][k].get)
                                                             if t["mode"][k] else 0) == y
        elif part == "state":
            row[3:] = -math.log(chance(t["state"][k], y, 3)), (max(t["state"][k], key=t["state"][k].get)
                                                              if t["state"][k] else 0) == y
        elif part == "what":
            row[3:] = what_base(t["what"][bdef], built, int((~b["opad"][i]).sum()))
        elif part == "cell":
            off = offset(raw[:7])
            row[3:] = -math.log(chance(t["cell"], off, 400)), top["cell"] == off
        elif part in ("fine", "finer", "face"):
            row[3:] = -math.log(chance(t[part], y, {"fine": 64, "finer": 16, "face": 4}[part])), top[part] == y
        elif part == "tgt":
            n = int((~b["pad"][i]).sum())
            row[3:] = math.log(n), 1 / n
        rows[part] = np.array(row, dtype=float)
    return rows


def group_row(out, b, i):
    """orders, model nll (summed over the units that could join), set right, joined, could join, none joined."""
    lw = out["with"][i].float()
    can = lw > -1e8
    y = (b["sel"][i] - b["pick"][i]).clamp(min=0)[can]
    lw = lw[can]
    nll = float(torch.nn.functional.binary_cross_entropy_with_logits(lw, y, reduction="sum"))
    k = float(y.sum())
    return np.array([1, nll, bool(((lw > 0).float() == y).all()), k, float(can.sum()), k == 0])


def what_base(c, built, n_opts):
    if not c:
        return math.log(max(n_opts, 1)), 0
    return -math.log(chance(c, built, n_opts)), max(c, key=c.get) == built
