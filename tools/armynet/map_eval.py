#!/usr/bin/env python3
"""How far off the model's distribution a map is (Fable 12-01, Ditched_V1): train.evaluate on every game of the
standard held-out set against the map's games, for one checkpoint. Sets: 'standard' (train.held_out over train.ROOTS,
the map's games left out), '<map> held-out' (the map's games train.held_out holds out) and '<map> all' (every game of
the map; unseen by any model trained before they were recorded). One json line per set, then a table.

    BARAI_ABSENT=1 python tools/armynet/map_eval.py <model.pt> <map name substring> [--per-game 40]
"""
import json
import sys
from pathlib import Path

import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import find_games  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, evaluate, held_out  # noqa: E402

KEEP = ("tokens", "orders", "act_logloss", "act_logloss_base", "att60_ll", "att120_ll", "kind_acc", "f_p_fight",
        "f_fight_label", "contact_p_act", "contact_act_rate")


def main(a):
    src, key = a[0], a[1].lower()
    per = int(a[a.index("--per-game") + 1]) if "--per-game" in a else 40
    torch.set_num_threads(2)
    games = find_games(ROOTS)
    mine = [p for p in games if key in Path(p).name.lower()]
    sets = {"standard": [p for p in games if held_out(p) and p not in mine],
            "%s held-out" % a[1]: [p for p in mine if held_out(p)],
            "%s all" % a[1]: mine}
    m = ArmyNet(*arch_of(src))
    load_widened(m, src, "cpu", log=lambda *x: None)
    rows = []
    for name, gs in sets.items():
        if not gs:
            print(json.dumps({"set": name, "games": 0}), flush=True)
            continue
        r = evaluate(m, gs, "cpu", n_games=len(gs), per_game=per)
        rows.append({"model": src, "set": name, "games": len(gs), **{k: r.get(k) for k in KEEP}})
        print(json.dumps(rows[-1]), flush=True)
    print()
    print("| set | games | act logloss (base) | f_p_fight [label] | contact_p_act [rate] | kind acc |")
    print("|---|---|---|---|---|---|")
    for r in rows:
        def f(k):
            return "-" if r.get(k) is None else "%.4f" % r[k]
        print("| %s | %d | %s (%s) | %s [%s] | %s [%s] | %s |" % (
            r["set"], r["games"], f("act_logloss"), f("act_logloss_base"), f("f_p_fight"), f("f_fight_label"),
            f("contact_p_act"), f("contact_act_rate"), f("kind_acc")))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
