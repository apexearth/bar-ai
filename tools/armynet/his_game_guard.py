#!/usr/bin/env python3
"""Stop our headless engines the moment his game starts (fresh live bot logs: mp_archive.his_game_running). Kills
every spring.exe whose command line is under one of the given write dirs, then writes runtime/armynet/guard.stop so
the queue scripts launch nothing more, and exits. Another session's engines (other lanes) are left alone.

    python tools/armynet/his_game_guard.py bar-ai/matches/ public-replays/recordings   (write-dir path fragments)
"""
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import mp_archive  # noqa: E402


def ours(dirs):
    out = subprocess.run(["powershell", "-NoProfile", "-Command",
                          "Get-CimInstance Win32_Process -Filter \"Name='spring.exe' OR Name='spring-headless.exe'\" | "
                          "ForEach-Object { $_.ProcessId.ToString() + '|' + $_.CommandLine }"],
                         capture_output=True, text=True).stdout
    pids = []
    for ln in out.splitlines():
        pid, _, cmd = ln.partition("|")
        c = cmd.replace("\\", "/").lower()
        if any(d in c for d in dirs):
            pids.append(pid.strip())
    return pids


def main(a):
    # path fragments of the engines' --write-dir, as the command line spells them (a junction is not followed there)
    dirs = [d.replace("\\", "/").lower() for d in a] or ["bar-ai/matches/"]
    print("guard: watching for his game; ours = spring.exe under %s" % dirs, flush=True)
    while True:
        if mp_archive.his_game_running():
            pids = ours(dirs)
            (REPO / "runtime" / "armynet" / "guard.stop").write_text(time.strftime("%Y-%m-%d %H:%M:%S\n"))
            for p in pids:
                subprocess.run(["taskkill", "/F", "/T", "/PID", p], capture_output=True)
            print("guard: his game at %s, stopped %d engine(s): %s" % (time.strftime("%H:%M:%S"), len(pids), pids),
                  flush=True)
            return 0
        time.sleep(20)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
