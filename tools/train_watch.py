#!/usr/bin/env python3
"""Plays each training snapshot in a game while the run goes on, so traction shows in games, not only in the loss.

    python tools/train_watch.py <model dir> [--minutes 10]

For every new line in <model dir>/snaps.jsonl (tools/opening_net.py train writes one each check): export the
snapshot to ONNX, deploy it, play a 1v1 duel of it against itself (maps from native_smoke.ONE_V_ONE in turn),
record the replay and count what happened. One line per game in <model dir>/games.jsonl: orders taken/refused,
"sides" (per side at minutes 5 and 10: tools/player_ref.py count, the same count as the players' games),
"vs_players" (the player percentile band of each stat) and "flags" (stats outside players' p5..p95, also printed).
Stops when the run prints "done" in train.log and every snapshot has had its game. Waits while his game runs.
"""
import json
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine  # noqa: E402
import game_read  # noqa: E402
import native_smoke  # noqa: E402
import odd_play  # noqa: E402
import player_ref  # noqa: E402
import replay_orders  # noqa: E402

TOOLS = Path(__file__).resolve().parent
WATCH_VERSION = "autotest"     # sorts before "latest": a hosted game loads the version that sorts last
# the last of them is played as this player game was: his watch games are on Comet Catcher, and a fault seen there in
# minutes (28 solars before a lab, 12-23) had not shown in dozens of Isidis games
ALSO = "G:/bar-ai-archive/views-full/2026-11-19_16-09-36-384_Comet Catcher Remake 1.8_2026.09.03.npz"
MORE = 2          # further games of the same snapshot, for the odd-play check only (12-22: one game says little)


def sh(*args, timeout=None):
    r = subprocess.run([sys.executable, *map(str, args)], cwd=TOOLS.parent, capture_output=True, text=True,
                       timeout=timeout)
    if r.returncode:
        raise RuntimeError("%s failed: %s" % (args[0], (r.stdout + r.stderr)[-600:]))
    return r.stdout


def play(snap, out_dir, map_name, minutes):
    onnx = out_dir / "onnx" / snap.stem
    sh(TOOLS / "opening_export.py", "export", snap, onnx)
    # its own version folder: 0.1 is his (snap_deploy --latest keeps it on the newest snapshot), and an engine he
    # runs holds 0.1's DLL
    built = TOOLS.parent / "native-build"        # a run's frozen tools: the AI built for its inputs (12-23: isidis19's first 3 games had the
    build = ("--build", built) if built.exists() else ()      # wrong one, and no order was given)
    sh(TOOLS / "native_deploy.py", "--model", onnx, "--version", WATCH_VERSION, *build)
    native_smoke.AI_VERSION = WATCH_VERSION
    folder, ok = native_smoke.run(minutes, map_name, False, native_smoke.SPEED, None, True)
    log = (Path(folder) / "infolog.txt").read_text(errors="replace")
    taken, refused = len(re.findall(r"-> taken", log)), len(re.findall(r"-> refused", log))
    demo = next(Path(folder).glob("*.sdfz"))
    rec = Path(folder) / "rec" / demo.stem
    replay_orders.run(str(demo), str(rec), minutes)
    sides = player_ref.count(rec / "orders.txt.gz", sorted({m for m in (*player_ref.MARKS, minutes) if m <= minutes}))
    cmp = player_ref.compare(sides)
    check = {}
    try:        # why it plays as it does: its pace and first factory against players' (tools/self_check.py, 12-22)
        text = sh(TOOLS / "self_check.py", folder, snap, "--players", 6, "--minutes", minutes, timeout=1800)
        rep = json.loads((Path(folder) / "self_check.json").read_text())
        check = {"text": text[text.find("by minute"):][:3000], "pace players": rep["players"]["pace"],
                 "pace sides": {t: s["pace"] for t, s in rep["sides"].items()},
                 "first factory": {t: s["first factory min"] for t, s in rep["sides"].items()},
                 "commander builds": rep["players"]["commander builds, first 3 min"]}
    except (RuntimeError, OSError, KeyError, ValueError, subprocess.TimeoutExpired) as e:
        check = {"error": str(e)[:300]}
    return {"self_check": check, "odd": odd(folder), "game": Path(folder).name, "map": map_name, "ok": bool(ok), "taken": taken, "refused": refused,
            "sides": sides, "flags": player_ref.flags(cmp, 12),
            "apm": game_read.apm(rec / "orders.txt.gz"), "apm_players": {"%d-%d" % k: v for k, v in game_read.PLAYER_APM.items()},
            "vs_players": {t: {m: {k: e["band"] for k, e in st.items()} for m, st in by_m.items()}
                           for t, by_m in cmp.items()}}


def odd(folder):
    """What is odd in a finished game against players (tools/odd_play.py), one line a side; never stops the watch."""
    try:
        return odd_play.report(folder, json.loads(odd_play.REF.read_text()))
    except (Exception, SystemExit) as e:      # noqa: BLE001
        return ["odd-play check failed: %s" % str(e)[:200]]


def more(map_name, minutes):
    """Further games of the snapshot just deployed, the start places swapped each time: {game: what is odd}."""
    out, was = {}, (native_smoke.STARTS, native_smoke.SIDE)
    for k in range(MORE):
        also = k == MORE - 1 and Path(ALSO).exists()
        if also:
            map_name = as_in(ALSO)
        while native_smoke.gate():
            time.sleep(60)
        if native_smoke.STARTS and not also:
            native_smoke.STARTS = native_smoke.STARTS[::-1]
        try:
            folder, ok = native_smoke.run(minutes, map_name, False, native_smoke.SPEED, None, True)
            out[Path(folder).name] = odd(folder)
        except (Exception, SystemExit) as e:      # noqa: BLE001
            out["failed %d" % len(out)] = [str(e)[:200]]
        if also:
            native_smoke.STARTS, native_smoke.SIDE = was
    return out


def snap_name(s):
    """A snaps.jsonl line's snapshot file stem (runs before 12-21 13:30 named them by minute only)."""
    return s.get("name") or "snap-%03d" % s["minutes"]


def as_in(view):
    """Test games as this player game was set up (12-22): its map (returned), start places and faction. The start
    boxes of a plain duel are strips at the map's edges, on some maps nowhere near where people start."""
    import examples as ex
    g = ex.Game(view)
    teams = sorted(g.start)
    native_smoke.STARTS = [g.start[t] for t in teams]
    com = str(g.meta["names"][int(g.units[(g.ufr == 0) & (g.units[:, 3] == teams[0])][0, 2])]
              if isinstance(g.meta["names"], list) else
              g.meta["names"][str(int(g.units[(g.ufr == 0) & (g.units[:, 3] == teams[0])][0, 2]))])
    native_smoke.SIDE = {"arm": "Armada", "cor": "Cortex", "leg": "Legion"}.get(com[:3], "Armada")
    return Path(view).stem.split("_", 2)[-1].rsplit("_", 1)[0]


def main(model_dir, minutes, ref=None):
    d = Path(model_dir)
    only_map = as_in(ref) if ref else None
    if ref:
        print("games as in %s: map %s, %s, starts %s" % (Path(ref).name, only_map, native_smoke.SIDE, native_smoke.STARTS),
              flush=True)
    done_games = set()
    gpath = d / "games.jsonl"
    if gpath.exists():
        done_games = {json.loads(ln)["snap"] for ln in gpath.read_text().splitlines() if ln.strip()}
    n = len(done_games)
    while True:
        snaps = [json.loads(ln) for ln in (d / "snaps.jsonl").read_text().splitlines()
                 if ln.strip()] if (d / "snaps.jsonl").exists() else []
        todo = [s for s in snaps if snap_name(s) not in done_games]
        if not todo:
            log = (d / "train.log").read_text(errors="replace") if (d / "train.log").exists() else ""
            stale = time.time() - (d / "train.log").stat().st_mtime > 3600 if (d / "train.log").exists() else True
            crashed = "Traceback" in log[log.rfind("starting a new one") + 1:]     # a loader that was replaced is no crash (12-22)
            if "\ndone " in log or crashed or stale:     # finished, crashed, or silent for an hour
                print("training over (%s) and every snapshot played" % ("done" if "\ndone " in log else "crashed or silent"),
                      flush=True)
                return
            time.sleep(120)
            continue
        s = todo[-1]        # the newest: if games fall behind, skip the older ones
        name = snap_name(s)
        for old in todo[:-1]:
            done_games.add(snap_name(old))
        while native_smoke.gate():      # his game, or memory short (native_smoke.run would exit the watch)
            time.sleep(60)
        map_name = only_map or native_smoke.ONE_V_ONE[n % len(native_smoke.ONE_V_ONE)]
        if native_smoke.STARTS and n:      # side 0 won all 14 decided duels by 12-22: is it the seat or the place?
            native_smoke.STARTS = native_smoke.STARTS[::-1]
        try:
            g = play(d / (name + ".pt"), d, map_name, minutes)
        except (Exception, SystemExit) as e:      # noqa: BLE001 -- a failed game is reported and the watch goes on
            g = {"error": str(e)[:400]}
        if "error" in g and (native_smoke.CUT or "his game is running" in g["error"]):      # his game cut it off (12-23: isidis20's first was written down as failed): again later
            native_smoke.CUT.clear()
            if native_smoke.STARTS and n:
                native_smoke.STARTS = native_smoke.STARTS[::-1]
            continue
        if "error" not in g:
            g["more"] = more(map_name, minutes)
        g.update({"snap": name, "minutes": s["minutes"], "val": s["val"]})
        with open(gpath, "a") as fh:
            fh.write(json.dumps(g) + "\n")
        print(json.dumps(g), flush=True)
        for f in g.get("flags", []):
            print("flag " + name + " " + f, flush=True)
        done_games.add(name)
        n += 1


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] in ("-h", "--help"):
        print(__doc__)
    else:
        main(a[0], int(a[a.index("--minutes") + 1]) if "--minutes" in a else 10,
             a[a.index("--ref") + 1] if "--ref" in a else None)     # --ref <player view>: its map, starts, faction
