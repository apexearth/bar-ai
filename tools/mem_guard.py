#!/usr/bin/env python3
"""Stops one test game of ours when the machine is short of memory, so that a training run beside it lives.

    python tools/mem_guard.py <the game's script.txt> <GB of commit to keep free>

The engine is found by its command line and stopped by its id; ends with the game."""
import subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine   # noqa: E402

want, keep = str(Path(sys.argv[1])).lower().replace("/", "\\"), float(sys.argv[2])
q = "Get-CimInstance Win32_Process -Filter \"Name='spring-headless.exe'\" | ForEach-Object { \"$($_.ProcessId)|$($_.CommandLine)\" }"
pid = None
for _ in range(20):
    for ln in subprocess.run(["powershell", "-NoProfile", "-Command", q], capture_output=True, text=True).stdout.splitlines():
        i, _, c = ln.partition("|")
        if want in c.lower().replace("/", "\\"): pid = int(i)
    if pid: break
    time.sleep(3)
if not pid: raise SystemExit("mem_guard: no such game")
low, n = 1e9, 0
while str(pid) in subprocess.run(["tasklist", "/FI", "PID eq %d" % pid, "/NH"], capture_output=True, text=True).stdout:
    free = machine.memory_gb()[1]; low = min(low, free); n = n + 1 if free < keep else 0
    if n >= 2:
        subprocess.run(["taskkill", "/F", "/PID", str(pid)]); print("mem_guard: stopped the game, %.1f GB left" % free, flush=True); break
    time.sleep(4)
print("mem_guard: least commit left %.1f GB" % low)
