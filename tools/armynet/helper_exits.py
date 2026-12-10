#!/usr/bin/env python3
"""The native helper's ways out, each tested, then no helper left (Fable 12-02, a release blocker):
  lock     a second server on a held seat exits 4; the first keeps the seat
  crash    the holder killed hard: its lock is gone and a new server takes the seat
  parent   --parent <pid>: the helper exits when that process ends
  still    the state file unchanged for 120 s after a decision: the helper exits
Ends with the process list: no armynet.exe may remain.

    python tools/armynet/helper_exits.py [--skip-still]
"""
import shutil
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
EXE = REPO / "runtime" / "armynet" / "native" / "armynet.exe"
STATES = REPO / "runtime" / "armynet" / "kd" / "states-blitz2-t1-live"
MODEL = REPO / "runtime" / "armynet" / "kd" / "s2-30k-onnx"
WORK = REPO / "runtime" / "armynet" / "native" / "exits-test"
FLAGS = ["--threads", "1", "--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19", "--cluster-fight",
         "--force-idle", "--absent"]


def helper(tag, *extra):
    return subprocess.Popen([str(EXE), "--dir", str(WORK), "--model", str(MODEL), "--log", str(WORK / ("%s.log" % tag))]
                            + FLAGS + list(extra))


def wait_exit(p, s):
    try:
        return p.wait(timeout=s)
    except subprocess.TimeoutExpired:
        return None


def wait_for(cond, s):
    t = time.time()
    while time.time() - t < s:
        if cond():
            return True
        time.sleep(0.1)
    return False


def helpers_running():
    out = subprocess.run(["tasklist", "/FI", "IMAGENAME eq armynet.exe"], capture_output=True, text=True).stdout
    return out.count("armynet.exe")


def main(a):
    if helpers_running():
        print("armynet.exe is already running somewhere; not testing over it")
        return 2
    if WORK.exists():
        shutil.rmtree(WORK)
    WORK.mkdir(parents=True)
    shutil.copy(STATES / "armynet_static.txt", WORK / "armynet_static.txt")
    first = sorted(STATES.glob("state-*.txt"))[0]
    lock = WORK / "serve.lock"
    res = {}

    a1 = helper("a1")
    wait_for(lock.exists, 10)
    b = helper("b")
    rc = wait_exit(b, 15)
    res["lock: second server exits 4, first keeps running"] = rc == 4 and a1.poll() is None

    a1.kill()   # TerminateProcess: the crash case
    a1.wait()
    gone = wait_for(lambda: not lock.exists(), 5)
    c = helper("c")
    took = wait_for(lock.exists, 10) and c.poll() is None
    res["crash: lock released, a new server takes the seat"] = gone and took
    c.kill()
    c.wait()

    hold = ("import sys, time; sys.path.insert(0, r'%s'); from seatlock import take_seat; h = take_seat(r'%s'); "
            "time.sleep(%%d)" % (REPO / "tools" / "armynet", WORK))
    py = subprocess.Popen([sys.executable, "-c", hold % 8])
    wait_for(lock.exists, 10)
    f = helper("f")
    rc = wait_exit(f, 15)
    res["python serve holds the seat: the helper exits 4"] = rc == 4 and py.poll() is None
    py.kill()
    py.wait()
    wait_for(lambda: not lock.exists(), 5)
    g = helper("g")
    wait_for(lock.exists, 10)
    py2 = subprocess.Popen([sys.executable, "-c", hold % 8])
    rc = wait_exit(py2, 15)
    res["the helper holds the seat: a python serve exits 4"] = rc == 4 and g.poll() is None
    g.kill()
    g.wait()
    wait_for(lambda: not lock.exists(), 5)

    parent = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(6)"])
    d = helper("d", "--parent", str(parent.pid))
    alive = wait_for(lambda: d.poll() is None and lock.exists(), 5)
    parent.wait()
    t0 = time.time()
    rc = wait_exit(d, 5)
    res["parent: exits 3 within 1 s of its engine ending (took %.2f s)" % (time.time() - t0)] = \
        alive and rc == 3 and time.time() - t0 < 1.0

    if "--skip-still" not in a:
        e = helper("e")
        wait_for(lock.exists, 10)
        shutil.copy(first, WORK / "armynet_state.txt")
        answered = wait_for(lambda: (WORK / "armynet_orders.txt").exists(), 30)
        t0 = time.time()
        rc = wait_exit(e, 180)
        res["still: exits 3 about 120 s after the last state (took %.0f s)" % (time.time() - t0)] = \
            answered and rc == 3 and 115 <= time.time() - t0 <= 130

    left = helpers_running()
    res["no armynet.exe left (%d running)" % left] = left == 0
    for k, v in res.items():
        print("%s  %s" % ("PASS" if v else "FAIL", k))
    for f in sorted(WORK.glob("*.log")):
        last = [ln for ln in f.read_text(errors="replace").splitlines() if ln.strip()][-1:]
        print("  %s: %s" % (f.name, last[0] if last else ""))
    return 0 if all(res.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
