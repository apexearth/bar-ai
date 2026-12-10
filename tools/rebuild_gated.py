#!/usr/bin/env python3
"""Rebuild replay npz with the frozen builder, each build its own process, every launch gated on free memory.

A build starts only when free physical memory AND free commit, less his reserve (12 GB) and less the expected peaks of
the builds already running, cover its own expected peak (BASE_GB + PEAK_PER_GB x its orders file, at least FLOOR). A build whose
expected peak is over BIG runs alone. Stops launching while his game runs (mp_archive.his_game_running). Each build
prints its measured peak; the batch log keeps them.

    python tools/rebuild_gated.py hosted <dir of recordings> [--jobs 4] [--force]
    python tools/rebuild_gated.py own [--jobs 4] [--sets a,b]      (runtime/armynet/own-games, BARAI_ALL_TEAMS=1)
    python tools/rebuild_gated.py list <file of npz paths> <out root> [--jobs 4]   (each into <out root>/<name>/, ALL_TEAMS)
"""
import ctypes
import ctypes.wintypes as wt
import os
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
RESERVE_GB = 12.0
PEAK_PER_GB = float(os.environ.get("REBUILD_PEAK_PER_GB", "14"))  # 95 hosted builds 12-04: peak <= 0.7 + 14 x orders GB
BASE_GB = 0.7
FLOOR_GB = 2.0
BIG_GB = 10.0
LONG_ORDERS = 20 * 2 ** 20  # orders.txt.gz bytes: a build over this takes minutes and is stopped for his game (atomic save)
KINDS = ("orders.txt.gz", "orders.1hz.txt.gz", "orders.packed.txt.gz")


class MS(ctypes.Structure):
    _fields_ = [("dwLength", wt.DWORD), ("dwMemoryLoad", wt.DWORD), ("ullTotalPhys", ctypes.c_ulonglong),
                ("ullAvailPhys", ctypes.c_ulonglong), ("ullTotalPageFile", ctypes.c_ulonglong),
                ("ullAvailPageFile", ctypes.c_ulonglong), ("ullTotalVirtual", ctypes.c_ulonglong),
                ("ullAvailVirtual", ctypes.c_ulonglong), ("ullAvailExtendedVirtual", ctypes.c_ulonglong)]


def free_gb():
    m = MS()
    m.dwLength = ctypes.sizeof(MS)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return min(m.ullAvailPhys, m.ullAvailPageFile) / 2 ** 30


QUIET_S = 300          # his game must have been over this long before a build starts
_his = {"at": 0.0, "seen": -1e9}


def his_game():
    """True while his game runs or within QUIET_S of the last sighting; a failed test counts as his game (12-04: 17
    builds started during his game, the test read false between sightings)."""
    now = time.time()
    if now - _his["at"] >= 20:
        _his["at"] = now
        try:
            import mp_archive
            if mp_archive.his_game_running():
                _his["seen"] = now
        except Exception:
            _his["seen"] = now
    return now - _his["seen"] < QUIET_S


def npz_done(p):
    import numpy as np
    try:
        with np.load(p) as z:
            return "kills" in z.files and z["kills"].ndim == 2 and z["kills"].shape[1] == 8
    except Exception:
        return False


def jobs_hosted(d, force):
    out = []
    for g in sorted(Path(d).iterdir()):
        o = next((g / k for k in KINDS if (g / k).exists()), None) if g.is_dir() else None
        if o is None:
            continue
        dest = g / (g.name + ".npz")
        if force or not npz_done(dest):
            out.append((o, g, dest, False))
    return out


def jobs_list(lst, root):
    """list mode (12-05, the held-out public games): each npz path in <lst> names a recording dir (its parent, with
    orders.txt.gz); built with BARAI_ALL_TEAMS=1 into <root>/<name>/<name>.npz, the original left as it is."""
    out = []
    for p in [s.strip() for s in open(lst, encoding="utf-8") if s.strip()]:
        g = Path(p).parent
        o = next((g / k for k in KINDS if (g / k).exists()), None)
        dest = Path(root) / g.name / (g.name + ".npz")
        if o is not None and not npz_done(dest):
            dest.parent.mkdir(parents=True, exist_ok=True)
            out.append((o, dest.parent, dest, True))
    return out


def jobs_own(sets, only=None):
    """only: a set of npz paths to rebuild even when already frozen-built (12-05: the end reason)."""
    rec = {}
    for r in (ROOT / "matches", Path("G:/bar-ai-archive/matches")):
        for d in (r.glob("rec-*") if r.exists() else ()):
            if (d / "orders.txt.gz").exists():
                rec.setdefault(d.name[4:], d / "orders.txt.gz")
    out = []
    for npz in sorted((ROOT / "runtime/armynet/own-games").glob("*/*/*.npz")):
        s, name = npz.parent.parent.name, npz.parent.name
        if only is not None:
            if npz.resolve() in only and name in rec:
                out.append((rec[name], npz.parent, npz, True))
            continue
        if npz.stem == name and name in rec and (not sets or s in sets) and not npz_done(npz):
            out.append((rec[name], npz.parent, npz, True))
    return out


def main(a):
    jobs = int(a[a.index("--jobs") + 1]) if "--jobs" in a else 4
    if a[0] == "hosted":
        todo = jobs_hosted(a[1], "--force" in a)
    elif a[0] == "list":
        todo = jobs_list(a[1], a[2])
    else:
        only = {(ROOT / p).resolve() for p in Path(a[a.index("--only") + 1]).read_text().split()} if "--only" in a else None
        todo = jobs_own(a[a.index("--sets") + 1].split(",") if "--sets" in a else None, only)
    todo = [(o, out, dest, allt, max(FLOOR_GB, BASE_GB + PEAK_PER_GB * o.stat().st_size / 2 ** 30)) for o, out, dest, allt in todo]
    todo.sort(key=lambda j: -j[4])                     # the biggest first, while the machine is emptiest
    print("%s: %d builds, expected peaks %.1f-%.1f GB, %.1f GB free" % (
        a[0], len(todo), min((j[4] for j in todo), default=0), max((j[4] for j in todo), default=0), free_gb()), flush=True)
    running = []                                       # (proc, job, started)
    worker = Path(__file__).resolve().parent / "rebuild_one.py"
    while todo or running:
        for r in [r for r in running if r[0].poll() is not None]:
            running.remove(r)
            out = r[0].stdout.read().strip().splitlines()
            print("%s %s" % (time.strftime("%H:%M"), out[-1] if out else "no output, exit %d" % r[0].returncode), flush=True)
        if running and his_game():
            for r in [r for r in running if r[1][0].stat().st_size > LONG_ORDERS and r[0].poll() is None]:
                r[0].kill()
                r[0].wait()
                running.remove(r)
                todo.insert(0, r[1])
                print("%s his game: stopped %s, requeued" % (time.strftime("%H:%M"), r[1][0]), flush=True)
        if todo and len(running) < jobs and not his_game():
            j = todo[0]
            held = sum(r[1][4] for r in running)
            big_running = any(r[1][4] > BIG_GB for r in running)
            fits = free_gb() - RESERVE_GB - held >= j[4]
            if fits and not big_running and not (j[4] > BIG_GB and running):
                todo.pop(0)
                env = dict(os.environ, **({"BARAI_ALL_TEAMS": "1"} if j[3] else {}))
                p = subprocess.Popen([sys.executable, str(worker), str(j[0]), str(j[1]), str(j[2])], env=env,
                                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
                running.append((p, j, time.time()))
                continue
        time.sleep(5)
    print("done", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
