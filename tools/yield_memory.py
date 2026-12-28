#!/usr/bin/env python3
"""While a watch game is on his screen: stops our training run (by its id) if the machine is nearly out of memory. Its last snapshot has all it takes to go on.

    python tools/yield_memory.py <training pid> <GB of commit to keep free> <minutes>"""
import subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine   # noqa: E402

pid, keep, end = sys.argv[1], float(sys.argv[2]), time.time() + 60 * float(sys.argv[3])
line = subprocess.run(["powershell", "-NoProfile", "-Command", "(Get-CimInstance Win32_Process -Filter 'ProcessId=%s').CommandLine" % pid], capture_output=True, text=True).stdout
assert "opening_net.py train" in line, "not a training run of ours: " + line[:200]
low = 1e9
while time.time() < end:
    free = machine.memory_gb()[1]; low = min(low, free)
    if free < keep:
        subprocess.run(["taskkill", "/F", "/T", "/PID", pid]); print("training stopped at %.1f GB left" % free, flush=True); break
    time.sleep(2)
print("least left %.1f GB" % low)
