#!/usr/bin/env python3
"""Run a command and report the CPU seconds (user + kernel) of every process whose command line holds <token>, the
command itself and the serves it starts (Fable 12-07 L8: one process at 8 seats against 8 separate serves). Sampled
every 2 s, the last reading of each process kept, so a process's final 2 s may be missed.

    python tools/armynet/proc_cpu.py <token> -- <command ...>
"""
import csv
import subprocess
import sys
import time


def sample(token, seen):
    out = subprocess.run(["wmic", "process", "get", "ProcessId,CommandLine,KernelModeTime,UserModeTime", "/format:csv"],
                         capture_output=True, text=True, errors="replace").stdout
    for row in (ln.strip().split(",") for ln in out.splitlines() if ln.strip()):
        if len(row) < 5 or row[0] == "Node":
            continue
        cmd = ",".join(row[1:-3])   # a command line with commas splits into several fields
        if token not in cmd or "proc_cpu.py" in cmd:
            continue
        try:
            seen[row[-2]] = (int(row[-3]) + int(row[-1])) / 1e7
        except ValueError:
            pass


def main(a):
    token, cmd = a[0], a[a.index("--") + 1:]
    # a process already alive counts only what it spends from here (a dead serve held open kept 642 s, 12-07)
    before, seen = {}, {}
    sample(token, before)
    t0 = time.time()
    p = subprocess.Popen(cmd)
    while p.poll() is None:
        sample(token, seen)
        time.sleep(2)
    wall = time.time() - t0
    seen = {k: v - before.get(k, 0.0) for k, v in seen.items() if v - before.get(k, 0.0) > 0}
    print("cpu %.1f s over %d processes, wall %.1f s, %.2f cores" % (sum(seen.values()), len(seen), wall,
                                                                     sum(seen.values()) / wall), flush=True)
    return p.returncode


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
