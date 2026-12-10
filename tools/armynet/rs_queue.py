#!/usr/bin/env python3
"""The paired test of serve's --range-stop (design (m), Fable 12-05): the played model against v0.5.23's rules army on
Comet Catcher 1v1 and Battle Blitz 1v1, seeds 1-4 in both seatings, flag off (Apexrsoff:lane-rsoff) and on
(Apexrson:lane-rson; the two slots differ only by the flag in armynet-launch.txt), the arms interleaved game by game.
own_queue.py plays them under its engine rules and records each replay into
runtime/armynet/own-games-heldout/<held>/<game>/<game>.npz.

    python tools/armynet/rs_queue.py <set> <heldout name> [--seeds 1,2] [--one-seat] [--hybrid-arm]
--seeds: only these seeds; --one-seat: the model in the first seat only (no swap games); --hybrid-arm: a third arm,
hybrid with the rule off (Apexrshyb:lane-rshyb, whose launch file adds --hybrid to lane-rsoff's).
--ms-arms (Fable 12-06, the move-state arms; use with --one-seat): off, msreach, msall on Apexms:lane-ms with the AI
option armynet_movestate 0 / 1 / 2, and msrule on Apexmsr:lane-msr (the range rule) with armynet_movestate 1.
--air-arms (Fable 12-06): see air_games.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import own_queue  # noqa: E402
import own_vs_rel as ovr  # noqa: E402

ARMS = (("off", "Apexrsoff:lane-rsoff"), ("on", "Apexrson:lane-rson"))
if "--hybrid-arm" in sys.argv:
    ARMS += (("hyb", "Apexrshyb:lane-rshyb"),)
MS = {}
if "--ms-arms" in sys.argv:
    ARMS = (("off", "Apexms:lane-ms"), ("msreach", "Apexms:lane-ms"), ("msall", "Apexms:lane-ms"),
            ("msrule", "Apexmsr:lane-msr"))
    MS = {"off": 0, "msreach": 1, "msall": 2, "msrule": 1}
AIR = "--air-arms" in sys.argv
_games = ovr.games


def air_games(set_, only, seeds):
    """--air-arms (Fable 12-06, design (n)'s game arm): the model flies its aircraft (armynet_air_rules=0) on the fixed
    bridge (Apexrsoff:lane-rsoff), Comet Catcher 1v1 and Red Comet 2v2, model in the first seat; the rules-air control
    (armynet_air_rules=1) on Red Comet only, Comet's being the rsc/msa off games."""
    kinds, model = ovr.KINDS, ovr.MODEL
    red = ("Red Comet Remake 1.8", 2, 40, seeds, False, 9)
    ovr.MODEL = ("Apexrsoff:lane-rsoff", "armynet=4M")
    out = []
    for arm, ks, v in (("mair", ("comet1", "redc2"), 0), ("rair", ("redc2",), 1)):
        ovr.KINDS = {k: (red if k == "redc2" else kinds[k][:3] + (seeds,) + kinds[k][4:]) for k in ks}
        out += [(n, c + ["--ai-option", "armynet_air_rules=%d" % v]) for n, c in _games("%s-%s" % (set_, arm), only)
                if not n.endswith("swap")]
    ovr.KINDS, ovr.MODEL = kinds, model
    return sorted(out, key=lambda g: g[0].rsplit("-", 1)[1])


def games(set_, only):
    a = sys.argv
    seeds = [int(v) for v in a[a.index("--seeds") + 1].split(",")] if "--seeds" in a else range(1, 5)
    if AIR:
        return air_games(set_, only, seeds)
    kinds, model = ovr.KINDS, ovr.MODEL
    ovr.KINDS = {k: kinds[k][:3] + (seeds,) + kinds[k][4:] for k in ("comet1", "blitz1")}
    per = []
    for arm, ai in ARMS:
        ovr.MODEL = (ai, "armynet=4M")
        gs = _games("%s-%s" % (set_, arm), only)
        if arm in MS:   # the model is side a in a first-seat game; swap games are not played with --ms-arms
            gs = [(n, c + ["--ai-option", "armynet_movestate=%d" % MS[arm]]) for n, c in gs if not n.endswith("swap")]
        per.append(gs)
    ovr.KINDS, ovr.MODEL = kinds, model
    if "--one-seat" in a:
        per = [[g for g in p if not g[0].endswith("swap")] for p in per]
    # seed by seed, both maps and every arm each, so a part-played batch is still paired
    return sorted([g for pair in zip(*per) for g in pair], key=lambda g: g[0].rsplit("-", 1)[1])


ovr.games = games

if __name__ == "__main__":
    sys.exit(own_queue.main(sys.argv[1:]))
