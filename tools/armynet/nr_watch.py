#!/usr/bin/env python3
"""A game through the Python serve on any map (his 12-06 watch asks): as nr_games.py, but the match starts first and
serve i starts only once armynet-t<i> exists (seatlock cannot open a lock in a folder that is not there yet, and
reads that as a taken seat). Our seats are teams 0..n-1 against v0.5.23.

    python tools/armynet/nr_watch.py --map <name or substring> --per-side N --seed S --name <match name>
        [--minutes 55] [--speed 2] [--watch] [--blitz] [--air-model] [--model <pt>] [--env <env.txt>]
        [--serve-extra "<more serve flags>"]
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
    if ovr.his_game():
        sys.exit("his game is running")
    name, n = opt("--name", ""), int(opt("--per-side", "1"))
    model = opt("--model", "runtime/armynet/arms/arm-next-r/model-015000.pt")
    envf = ROOT / opt("--env", "runtime/armynet/arms/arm-next-r/env.txt")
    import bar_env
    launch = (bar_env.load().skirmish_dir(*LANE) / "armynet-launch.txt").read_text().split()
    keep = launch[launch.index("--keep") + 1]
    env = dict(os.environ)
    for k in [k for k in env if k.startswith(("BARAI_", "ARMYNET_"))]:
        del env[k]
    for ln in envf.read_text().splitlines():
        if "=" in ln:
            k, v = ln.strip().split("=", 1)
            env[k] = v
    w = ROOT / "matches" / ("_engine-" + name)
    cmd = [sys.executable, "tools/run_match.py", "--a", "%s:%s" % LANE, "--b", ovr.RULES[0], "--per-side", str(n),
           "--map", opt("--map", ""), "--minutes", opt("--minutes", "55"), "--seed", opt("--seed", "1"),
           "--speed", opt("--speed", "2"), "--handicap", "50,50", "--sides", "Armada,Armada",
           "--ai-option", "armynet=external", "--ai-option-b", ovr.RULES[1], "--replay",
           "--mem-game-gb", str(9 if n <= 2 else 12), "--write-dir", "matches/_engine-" + name, "--out", "matches/" + name]
    if "--blitz" in a:
        cmd += ovr.BLITZ
    if "--air-model" in a:
        cmd += ["--ai-option", "armynet_air_rules=0"]
    if "--watch" in a:
        cmd += ["--watch", "--ai-option", "apex_verbose=1"]
    log = open(ROOT / "matches" / (name + ".log"), "w")
    match = subprocess.Popen(cmd, cwd=str(ROOT), stdout=log, stderr=subprocess.STDOUT)
    serves, todo = [], list(range(n))
    while todo and match.poll() is None:
        for i in list(todo):
            seat = w / "AI/Skirmish" / LANE[0] / LANE[1] / ("armynet-t%d" % i)
            if (seat / "armynet_static.txt").exists():
                slog = open(ROOT / "matches" / ("%s-seat%d.log" % (name, i)), "w")
                serves.append(subprocess.Popen(
                    [sys.executable, "-u", "tools/armynet/serve.py", "--dir", str(seat), "--model", model,
                     "--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19", "--cluster-fight", "--absent",
                     "--keep", keep] + opt("--serve-extra", "").split(),
                    cwd=str(ROOT), env=env, stdout=slog, stderr=subprocess.STDOUT))
                todo.remove(i)
                print("serve for seat %d started" % i, flush=True)
        time.sleep(1)
    rc = match.wait()
    print("match exit %d" % rc, flush=True)
    time.sleep(70)
    for s in serves:
        if s.poll() is None:
            s.kill()
    return rc


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
