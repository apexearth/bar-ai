#!/usr/bin/env python3
"""A game with a checkpoint on our side through the Python serve (Fable 12-06, A2): one serve.py per seat of ours
(lane rsoff, armynet=external; serve i answers armynet-t<i>, our seats being teams 0..n-1), the game as own_vs_rel sets that kind against v0.5.23
(map, team size, minutes, Battle Blitz options, speed 4, +50 both, Armada, replay kept), so the death trace reads
beside the msa-* games. Serve flags as the lane's armynet-launch.txt without --stand (s1's head); the serves run under
the checkpoint's env.txt.

    python tools/armynet/nr_games.py <kind: comet1|comet4|blitz1|blitz4|carrot4> <seed> <name> [--model <pt>]
        [--env <env.txt>] [--speed N] [--watch] [--always: the serve orders every force every decision]
        [--air-model: the model flies our planes too] [--serve-extra "<more serve flags>"]
"""
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools/armynet"))
sys.path.insert(0, str(ROOT / "tools"))
import own_vs_rel as ovr  # noqa: E402

LANE = ("Apexrsoff", "lane-rsoff")


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    kind, seed, name = a[0], int(a[1]), a[2]
    model = opt("--model", "runtime/armynet/arms/arm-next-r/model-015000.pt")
    envf = ROOT / opt("--env", "runtime/armynet/arms/arm-next-r/env.txt")
    mp, n, mins, _, blitz, mem = dict(ovr.KINDS, comet4=("Comet Catcher Remake 1.8", 4, 55, range(1, 5), False, 12))[kind]
    if ovr.his_game():
        sys.exit("his game is running")
    import bar_env
    lane_dir = bar_env.load().skirmish_dir(*LANE)
    launch = (lane_dir / "armynet-launch.txt").read_text().split()
    keep = launch[launch.index("--keep") + 1]
    env = dict(os.environ)
    for k in [k for k in env if k.startswith(("BARAI_", "ARMYNET_"))]:
        del env[k]
    for ln in envf.read_text().splitlines():
        if "=" in ln:
            k, v = ln.strip().split("=", 1)
            env[k] = v
    w = ROOT / "matches" / ("_engine-" + name)
    (w / "AI/Skirmish" / LANE[0]).mkdir(parents=True, exist_ok=True)
    serves = []
    for i in range(n):
        log = open(ROOT / "matches" / ("%s-serve%d.log" % (name, i)), "w")
        serves.append(subprocess.Popen(
            [sys.executable, "-u", "tools/armynet/serve.py", "--dir", str(w / "AI/Skirmish" / LANE[0] / LANE[1] / ("armynet-t%d" % i)), "--model", model,
             "--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19", "--cluster-fight", "--absent",
             "--keep", keep] + (["--always"] if "--always" in a else []) + opt("--serve-extra", "").split(),
            cwd=str(ROOT), env=env, stdout=log,
            stderr=subprocess.STDOUT))
    print("%d serves started" % n, flush=True)
    cmd = [sys.executable, "tools/run_match.py", "--a", "%s:%s" % LANE, "--b", ovr.RULES[0], "--per-side", str(n),
           "--map", mp, "--minutes", str(mins), "--seed", str(seed), "--speed", opt("--speed", "4"),
           "--handicap", "50,50", "--sides", "Armada,Armada", "--ai-option", "armynet=external",
           "--ai-option-b", ovr.RULES[1], "--replay", "--mem-game-gb", str(mem), "--write-dir", "matches/_engine-" + name,
           "--out", "matches/" + name] + (ovr.BLITZ if blitz else [])
    if "--air-model" in a:
        cmd += ["--ai-option", "armynet_air_rules=0"]
    if "--watch" in a:
        cmd += ["--watch", "--ai-option", "apex_verbose=1"]
    with open(ROOT / "matches" / (name + ".log"), "w") as log:
        rc = subprocess.call(cmd, cwd=str(ROOT), stdout=log, stderr=subprocess.STDOUT)
    print("match exit %d" % rc, flush=True)
    time.sleep(70)
    for s in serves:
        if s.poll() is None:
            s.kill()
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
