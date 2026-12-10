#!/usr/bin/env python3
"""One engine queue for the own games (Fable 12-05): recording a finished game comes before starting the next one, so
the held-out set grows while the games run. Each recording's npz is built with BARAI_ALL_TEAMS=1 into
runtime/armynet/own-games-heldout/<heldout>/<game>/<game>.npz, one build at a time beside the engines.
Engine cap and his-game rule as own_vs_rel (2 while a build or trainer runs, else 4; machine-wide count; never in his
game or within 5 minutes of it). A game already running (its folder or log exists, no result.json) is never restarted.

    python tools/armynet/own_queue.py <set> <heldout name> [--record-only] [--control <set>] [--control-first]
--control <set>: after the set's games, the control set (lane hist with armynet=barb against v0.5.23, Blitz 1v1
seeds 1-4 both seatings); its games are played, not recorded.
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


def finished(name):
    return (ROOT / "matches" / name / "result.json").exists()


def started(name):
    return (ROOT / "matches" / name).exists() or (ROOT / "matches" / (name + ".log")).exists()


def elsewhere(set_):
    """Game names a recording or build started by an earlier queue is still working on (python command lines)."""
    out = subprocess.run(["wmic", "process", "where", "name='python.exe'", "get", "commandline"],
                         capture_output=True, text=True).stdout
    names = set()
    for ln in out.splitlines():
        if "replay_orders.py" in ln or "rebuild_one.py" in ln:
            for part in ln.replace("\\", "/").split("/"):
                if part.startswith(set_ + "-") or part.startswith("rec-" + set_ + "-"):
                    names.add(part[4:] if part.startswith("rec-") else part)
    return names


def main(a):
    set_, held = a[0], a[1]
    control = a[a.index("--control") + 1] if "--control" in a else None
    out_root = ROOT / "runtime/armynet/own-games-heldout" / held
    games = [] if "--record-only" in a else [g for g in ovr.games(set_, None) if not started(g[0])]
    ctl = []
    if control:
        model = ovr.MODEL
        ovr.MODEL = ("Apexhist:lane-hist", "armynet=barb")
        mp, n, mins, seeds, blitz, mem = ovr.KINDS["blitz1"]
        kinds = ovr.KINDS
        ovr.KINDS = {"blitz1": (mp, n, mins, range(1, 5), blitz, mem)}
        ctl = [g for g in ovr.games(control, None) if not started(g[0])]
        ovr.MODEL, ovr.KINDS = model, kinds
    # Fable 12-05: the control before the set's remaining games
    games = ctl + games if "--control-first" in a else games + ctl
    print("%d games to play" % len(games), flush=True)
    engines_running, build = [], None
    built = set()
    while True:
        for r in [r for r in engines_running if r[2].poll() is not None]:
            engines_running.remove(r)
            print("%s %s %s finished, exit %d" % (time.strftime("%H:%M"), r[0], r[1], r[2].returncode), flush=True)
        if build is not None and build[1].poll() is not None:
            print("%s build %s exit %d" % (time.strftime("%H:%M"), build[0], build[1].returncode), flush=True)
            built.add(build[0])
            build = None
        recorded = [d.name[4:] for d in sorted((ROOT / "matches").glob("rec-%s-*" % set_))
                    if d.is_dir() and (d / "orders.txt.gz").exists()]
        busy = {r[1] for r in engines_running} | elsewhere(set_)
        if build is None:
            for g in recorded:
                dest = out_root / g / (g + ".npz")
                if g not in built and not dest.exists() and g not in busy:
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    log = open(ROOT / "matches" / ("rec-%s.build.log" % g), "w")
                    env = dict(os.environ, BARAI_ALL_TEAMS="1")
                    build = (g, subprocess.Popen([sys.executable, "tools/rebuild_one.py",
                                                  str(ROOT / "matches" / ("rec-" + g) / "orders.txt.gz"),
                                                  str(dest.parent), str(dest)], cwd=str(ROOT), stdout=log,
                                                 stderr=subprocess.STDOUT, env=env))
                    print("%s build %s started" % (time.strftime("%H:%M"), g), flush=True)
                    break
        to_record = [d.name for d in sorted((ROOT / "matches").glob("%s-*" % set_), key=lambda p: p.stat().st_mtime)
                     if d.is_dir() and finished(d.name) and d.name not in recorded and d.name not in busy
                     and not (ROOT / "matches" / ("rec-" + d.name) / "orders.txt.gz").exists()]
        cap = 2 if ovr.builds() or build is not None else 4
        free = not ovr.his_game() and ovr.engines() < cap and len(engines_running) < cap
        if free and to_record:
            g = to_record[0]
            demo = next((ROOT / "matches" / g).glob("*.sdfz"))
            log = open(ROOT / "matches" / ("rec-%s.log" % g), "w")
            p = subprocess.Popen([sys.executable, "tools/replay_orders.py", "one", str(demo),
                                  str(ROOT / "matches" / ("rec-" + g))], cwd=str(ROOT), stdout=log,
                                 stderr=subprocess.STDOUT)
            engines_running.append(("record", g, p))
            print("%s record %s started (%d engines before, cap %d)" % (time.strftime("%H:%M"), g, ovr.engines(), cap),
                  flush=True)
            time.sleep(60)
            continue
        if free and games:
            name, cmd = games.pop(0)
            log = open(ROOT / "matches" / (name + ".log"), "w")
            engines_running.append(("game", name, subprocess.Popen(cmd, cwd=str(ROOT), stdout=log,
                                                                   stderr=subprocess.STDOUT)))
            print("%s game %s started (%d engines before, cap %d)" % (time.strftime("%H:%M"), name, ovr.engines(), cap),
                  flush=True)
            time.sleep(90)
            continue
        if not games and not to_record and not engines_running and build is None and not any(
                ovr.engines() and not finished(d.name) for d in (ROOT / "matches").glob("%s-*" % set_) if d.is_dir()):
            break
        time.sleep(20)
    print("queue done", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
