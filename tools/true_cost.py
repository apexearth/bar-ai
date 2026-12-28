#!/usr/bin/env python3
"""What our AIs really slow a game by, everything counted: a game played as fast as it goes, then the same game replayed with no AI running. (12-26)

    python tools/true_cost.py <version> [--minutes 8] [--each 8] [--map ...] [--opts "think_at_once=3;"] ...

FrameCost (lag_game.py) counts only our work on the game's thread. This counts what our thinking threads take from the game too: cores, memory, the clock
of the processor. Both games are the same to the frame: units, paths, shots. Printed: ms of wall time a frame in each minute, with our AIs and without,
and the processor time of the whole engine. Each --opts is one more game. Ours on both sides. One engine at a time; anything else running spoils it."""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import machine  # noqa: E402
import replay_orders as ro  # noqa: E402

TOOLS = Path(__file__).resolve().parent
LAG = Path("G:/bar-ai-archive/tools-scratch/lag")
WIDGET = """function widget:GetInfo() return { name = "true_cost", layer = 0, enabled = true } end
function widget:GameFrame(f)
	if f == 5 then Spring.SendCommands({ "setmaxspeed 1000", "setminspeed 1000" }) end
	if f % 1800 == 0 then Spring.Echo("TRUE_COST " .. f) end
	if f >= LAST then Spring.SendCommands("quitforce") end
end
"""


def marks(log):
    """minute -> seconds on the engine's clock when it was reached"""
    out = {}
    for h, m, s, f in re.findall(r"\[t=(\d+):(\d+):([\d.]+)\]\[f=0*(\d+)\]", Path(log).read_text("utf-8", errors="replace")):
        k = int(f) // 1800
        if k and k not in out:
            out[k] = int(h) * 3600 + int(m) * 60 + float(s)
    return out


def watched(tag, fn):
    """Runs fn; processor seconds of the engine whose command line has the tag, as last seen (Windows; every 2 s)."""
    ps = ("while (1) { Get-CimInstance Win32_Process -Filter \"Name='spring-headless.exe'\" | Where-Object { $_.CommandLine -like '*%s*' } | "
          "ForEach-Object { ($_.KernelModeTime + $_.UserModeTime) / 1e7 }; Start-Sleep 2 }" % tag)
    look = subprocess.Popen(["powershell", "-NoProfile", "-Command", ps], stdout=subprocess.PIPE, text=True)
    fn()
    look.kill()
    seen = [float(x.replace(",", ".")) for x in look.communicate()[0].split()]
    return seen[-1] if seen else 0.0


def replay(demo, out, minutes):
    env, wd = bar_env.load(), out / "wd"
    shutil.rmtree(wd, ignore_errors=True)
    (wd / "LuaUI" / "Widgets").mkdir(parents=True)
    (wd / "LuaUI" / "Widgets" / "true_cost.lua").write_text(WIDGET.replace("LAST", str(minutes * 1800)))
    shutil.copy2(TOOLS / "headless.cfg", wd / "run.cfg")
    with open(wd / "stdout.txt", "w") as so:
        subprocess.run([str(ro.headless_for(env, demo)), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(demo)], cwd=str(wd), stdout=so,
                       stderr=subprocess.STDOUT, env={**os.environ, "SPRING_DATADIR": str(env.data)},
                       creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0), timeout=1800)
    return wd / "infolog.txt"


def main():
    a = sys.argv[1:]
    if not a or "-h" in a:
        sys.exit(__doc__)
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    minutes, each, name = opt("--minutes", 8), opt("--each", 8), opt("--map", "All That Glitters v2.2.3")
    for i, o in enumerate([a[k + 1] for k, x in enumerate(a) if x == "--opts"] or [""]):
        if machine.his_game_running():
            sys.exit("his game is running")
        tag = "-cost%d-" % i + re.sub(r"\W+", "", o)
        env = {**os.environ, "LAG_TAG": tag, "LAG_BOTH": "1", "LAG_PACE": "0", "LAG_OPTS": o}
        cmd = [sys.executable, str(TOOLS / "lag_game.py"), a[0], "--minutes", str(minutes), "--each", str(each), "--speed", "100", "--map", name]
        out = LAG / (a[0] + tag)
        out.mkdir(parents=True, exist_ok=True)
        with open(str(out) + ".log", "w") as so:
            cpu = watched(out.name, lambda: subprocess.run(cmd, env=env, stdout=so, stderr=subprocess.STDOUT))
        demo = max((out / "wd" / "demos").glob("*.sdfz"), key=lambda p: p.stat().st_mtime)
        base = LAG / ("replay-of-" + a[0] + tag)
        base.mkdir(parents=True, exist_ok=True)
        copy = base / demo.name
        shutil.copy2(demo, copy)
        cpu0 = watched(base.name, lambda: replay(copy, base, minutes))
        w, n = marks(out / "wd" / "infolog.txt"), marks(base / "wd" / "infolog.txt")
        print("%s %s: ms a frame with our AIs / the same game without | times slower" % (a[0], o or "as it is"))
        for k in sorted(set(w) & set(n)):
            if k + 1 in w and k + 1 in n:
                x, y = (w[k + 1] - w[k]) / 1.8, max((n[k + 1] - n[k]) / 1.8, 1e-6)
                print("  minute %2d  %6.2f / %6.2f  x%.2f   (%.1fx speed, %.1fx without)" % (k + 1, x, y, x / y, 33.33 / max(x, 1e-6), 33.33 / y))
        print("  processor seconds of the whole engine: %.0f / %.0f" % (cpu, cpu0), flush=True)


if __name__ == "__main__":
    main()
