#!/usr/bin/env python3
"""Retreat out of fights, players vs the rules army (the Fable session 11-27): train.py's retreat measure (an ordered
unit under enemy weapons sent 0.1+ of the axis back) scored on the held-out player games and on the rules sides of
the held-out own games. retreat_share = how often the label retreats in that state; retreat_recall = how often the
model's place does too, on those labels.

    BARAI_ABSENT=1 python tools/armynet/retreat_share.py <model.pt> [<model.pt> ...] [--players]
"""
import sys
from pathlib import Path

import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from contact_data import held_out_contact, sets_games  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, evaluate, find_games, held_out  # noqa: E402

SETS = "mvr-a,mvr-a2,mvr-b,mvr-cabs,mvr-cctl,mvr-e1,mvr-e2,mvr-e3,mvr-g0,mvr-g1,mvr-g2,mvr-t,mvr-tb,rules-r2"
KEYS = ("retreat_orders", "retreat_share", "retreat_recall", "p_act_retreat", "retreat_mass", "retreat_mass_when_not")


def main(a):
    rules = {p: t for p, t in sets_games(SETS.split(",")) if held_out_contact(p)}
    players = [g for g in find_games(ROOTS) if held_out(g)]
    dev = a[a.index("--device") + 1] if "--device" in a else "cpu"
    for path in [x for i, x in enumerate(a) if not x.startswith("--") and a[i - 1] != "--device"]:
        net = ArmyNet(*arch_of(path)).to(dev)
        load_widened(net, path, dev, log=lambda s: None)
        r = evaluate(net, list(rules), dev, n_games=len(rules), per_game=400, only=rules)
        print("%s rules sides (%d games): %s" % (path, len(rules), {k: r.get(k) for k in KEYS}), flush=True)
        if "--players" in a:
            r = evaluate(net, players, dev)
            print("%s players (%d games, train.py's sample): %s" % (path, len(players), {k: r.get(k) for k in KEYS}),
                  flush=True)


if __name__ == "__main__":
    torch.set_num_threads(4)
    raise SystemExit(main(sys.argv[1:]))
