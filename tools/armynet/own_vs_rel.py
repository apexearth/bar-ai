#!/usr/bin/env python3
"""Own games: the played model (lane hist: s1-30k, stand head, fixed library) against a release's rules army, every
kind in both seatings, replays kept; then each replay's orders recorded and built with BARAI_ALL_TEAMS=1 into
runtime/armynet/own-games/<set>/<game>/<game>.npz (Fable 12-04 night).

Engines: at most 2 while any replay build or trainer runs on the machine (rebuild_one.py / replay_dataset.py / train.py), else 4, counted
machine-wide (every spring-headless / spring process), never while his game runs; run_match's memory gate on every
launch (--mem-game-gb per kind).

    python tools/armynet/own_vs_rel.py <set> [--only kind,...] [--dry]
"""
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
MODEL = ("Apexhist:lane-hist", "armynet=4M")
RULES = ("Apex:v0.5.23", "armynet=barb")
BLITZ = ["--modoption", "experimentallegionfaction=1", "--modoption", "multiplier_energyconversion=0.5",
         "--modoption", "multiplier_energyproduction=0.8"] + sum(
    (["--modoption", "%s=@%s" % (f, (ROOT / "runtime/battleblitz/live" / (f + ".b64")).as_posix())]
     for f in ["tweakdefs", "tweakunits"] + ["tweakunits%d" % i for i in range(1, 10)]), [])
# kind: map, per side, minutes, seeds (each in both seatings), blitz, memory per game
KINDS = {
    "comet1": ("Comet Catcher Remake 1.8", 1, 40, range(1, 9), False, 7),
    "blitz1": ("Comet Catcher Remake 1.8", 1, 40, range(1, 9), True, 7),
    "blitz4": ("Baryon Tar Lake v1.1", 4, 55, range(1, 5), True, 12),
    "carrot4": ("Carrot Mountains v2.0", 4, 55, range(1, 5), False, 12),
}


def engines():
    out = subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower()
    return sum(1 for ln in out.splitlines() if ln.startswith("spring"))


def builds():
    out = subprocess.run(["wmic", "process", "where", "name='python.exe'", "get", "commandline"],
                         capture_output=True, text=True).stdout
    return sum(1 for ln in out.splitlines() if "rebuild_one.py" in ln or "replay_dataset.py" in ln or "train.py" in ln)


_his = {"seen": -1e9}


def his_game():
    """True while his game runs or within 5 minutes of the last sighting; a failed test counts as his game."""
    try:
        import mp_archive
        if mp_archive.his_game_running():
            _his["seen"] = time.time()
    except Exception:
        _his["seen"] = time.time()
    return time.time() - _his["seen"] < 300


def games(set_, only):
    out = []
    for kind, (mp, n, mins, seeds, blitz, mem) in KINDS.items():
        if only and kind not in only:
            continue
        for s in seeds:
            for swap in (False, True):
                a, b = (RULES, MODEL) if swap else (MODEL, RULES)
                name = "%s-%s-s%d%s" % (set_, kind, s, "swap" if swap else "")
                cmd = [sys.executable, "tools/run_match.py", "--a", a[0], "--b", b[0], "--per-side", str(n), "--map", mp,
                       "--minutes", str(mins), "--seed", str(s), "--speed", "4", "--handicap", "50,50",
                       "--sides", "Armada,Armada", "--ai-option", a[1], "--ai-option-b", b[1], "--replay",
                       "--mem-game-gb", str(mem), "--write-dir", "matches/_engine-" + name, "--out", "matches/" + name]
                out.append((name, cmd + (BLITZ if blitz else [])))
    return out


def main(a):
    set_ = a[0]
    only = a[a.index("--only") + 1].split(",") if "--only" in a else None
    todo = [g for g in games(set_, only) if not (ROOT / "matches" / g[0] / "result.json").exists()]
    print("%d games to play" % len(todo), flush=True)
    if "--dry" in a:
        for name, cmd in todo[:3]:
            print(name, " ".join(cmd))
        return 0
    running = []
    while todo or running:
        for r in [r for r in running if r[1].poll() is not None]:
            running.remove(r)
            print("%s %s finished, exit %d" % (time.strftime("%H:%M"), r[0], r[1].returncode), flush=True)
        cap = 2 if builds() else 4
        if todo and not his_game() and engines() < cap and len(running) < cap:
            name, cmd = todo.pop(0)
            log = open(ROOT / "matches" / (name + ".log"), "w")
            running.append((name, subprocess.Popen(cmd, cwd=str(ROOT), stdout=log, stderr=subprocess.STDOUT)))
            print("%s %s started (%d engines before, cap %d)" % (time.strftime("%H:%M"), name, engines(), cap), flush=True)
            time.sleep(90)          # let it reach the engine before the next count
            continue
        time.sleep(20)
    print("all games played", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
