#!/usr/bin/env python3
"""A game of BARLearned against itself on the screen, for him to watch (12-22). Its own folder, so it never touches
his dashboard's slot or the install.

    python tools/watch_game.py [--version latest] [--speed 3] [--minutes 30] [--ref <player view.npz>]

Set up as the test games are: the player game's map, start places and faction. + and - change the speed, up to 20x.
"""
import ctypes
import json
import os
import re
import shutil
import subprocess
import sys
from ctypes import wintypes
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import machine  # noqa: E402
import native_smoke as ns  # noqa: E402
import train_watch  # noqa: E402

REF = "G:/bar-ai-archive/views-full/2026-11-17_06-24-37-772_Isidis crack 1.1_2026.09.03.npz"
ROOT = Path("G:/bar-ai-archive/watch/bar-ai-matches")      # machine.his_game_running knows watch games by this name
BAR_AI = Path("C:/Users/apexe/WebstormProjects/bar-ai")     # its window settings and widget choices, read only


def keep(out):
    """A finished watch game made readable on the replay site: the gadgets' lines in its infolog, the seats' own logs beside it, result.json."""
    wd, text = out / "wd", (out / "script.txt").read_text()
    log = (wd / "infolog.txt").read_text("utf-8", errors="replace")
    gl = wd / "barai-gadgets.log"
    (out / "infolog.txt").write_text(log + (gl.read_text("utf-8", errors="replace") if gl.exists() else ""), encoding="utf-8")
    for f in wd.glob("AI/Skirmish/*/*/apex-t*.log"):
        shutil.copy2(f, out / f.name)
    demos = sorted((wd / "demos").glob("*.sdfz"))
    won, _ = ns.outcome(demos[-1]) if demos and demos[-1].stat().st_size > 400 else ([], 0)
    teams = [dict(zip(("shortName", "version"), m)) for m in re.findall(r"\[AI\d+\]\s*\{[^{}]*?ShortName=([^;]*);[^{}]*?Version=([^;]*);", text)]
    teams = [teams[0], teams[len(teams) // 2]] if len(teams) > 1 else teams      # the site names a side by its first seat
    (out / "result.json").write_text(json.dumps({"map": re.search(r"MapName=([^;]*);", text)[1], "teams": teams, "result": {
        "winners": won, "reason": "gameover" if won else "stopped", "game_minutes": round(max(map(int, re.findall(r"\]\[f=0*(\d+)\]", log)), default=0) / 1800, 1), "valid": True, "crashed": False}}))


def main(version="latest", speed=3, minutes=30, ref=REF):
    if machine.his_game_running():
        raise SystemExit("his game is running: not starting")
    free, commit = machine.memory_gb()
    if free < 14 or commit < 10:
        raise SystemExit("memory: %.1f GB free, %.1f GB commit left" % (free, commit))
    env = bar_env.load()
    ns.AI_VERSION = version
    map_name = train_watch.as_in(ref)
    out = ROOT / datetime.now().strftime("%Y%m%d-%H%M%S")
    wd = out / "wd"
    (out / "dumps").mkdir(parents=True)
    wd.mkdir()
    text = ns.script(map_name, minutes, [], out / "dumps", False, speed, True).replace("MaxSpeed=%s;" % speed, "MaxSpeed=20;")
    (out / "script.txt").write_text(text)
    if (BAR_AI / "matches/_engine/LuaUI/Config").exists():
        shutil.copytree(BAR_AI / "matches/_engine/LuaUI/Config", wd / "LuaUI/Config")
    r = wintypes.RECT()
    ctypes.windll.user32.SetProcessDPIAware()
    ctypes.windll.user32.SystemParametersInfoW(48, 0, ctypes.byref(r), 0)      # the desktop without the taskbar
    size = {"XResolution": r.right - r.left, "YResolution": r.bottom - r.top, "WindowPosX": r.left, "WindowPosY": r.top,
            "WindowBorderless": 1}
    lines = [ln for ln in (BAR_AI / "tools/watch.cfg").read_text().splitlines() if ln.split("=")[0].strip() not in size]
    (wd / "run.cfg").write_text("\n".join(lines + ["%s = %s" % kv for kv in size.items()]) + "\n")
    cmd = [str(env.spring), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(out / "script.txt")]
    with open(out / "stdout.txt", "w") as so:
        p = subprocess.Popen(cmd, cwd=str(env.engine_dir), stdout=so, stderr=subprocess.STDOUT,
                             env={**os.environ, "SPRING_DATADIR": str(env.data)})
        print("engine pid", p.pid, map_name, ns.SIDE, version, "->", out, flush=True)
        p.wait()
    for f in [wd / "infolog.txt", *(wd / "demos").glob("*.sdfz")]:
        if f.exists():
            shutil.copy2(f, out / f.name)
    keep(out)
    print("ended, exit code", p.returncode, flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    o = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d  # noqa: E731
    if "-h" in a or "--help" in a:
        print(__doc__)
    else:
        main(o("--version", "latest"), o("--speed", 3), o("--minutes", 30), o("--ref", REF))
