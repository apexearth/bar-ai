#!/usr/bin/env python3
"""How long a decision takes with 1 and with 8 helpers at once, per model (Fable 12-02, a release blocker). Each seat is
its own folder fed the captured states in order, one at a time, as a game would; a decision is timed from the state
landing to its orders landing. Every helper runs at 1 thread, as the package launches it. Run with no engine going.

    python tools/armynet/seat_timing.py <package dir> [--seats 1,8] [--models 1.6M,4M,8M] [--states 300]
"""
import os
import shutil
import statistics
import subprocess
import sys
import threading
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
STATES = REPO / "runtime" / "armynet" / "kd" / "states-blitz2-t1-live"
WORK = REPO / "runtime" / "armynet" / "native" / "seat-timing"
KEEP = ("armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy,legaspy,"
        "legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper")
FLAGS = ["--threads", "1", "--keep", KEEP, "--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19",
         "--cluster-fight", "--force-idle", "--absent"]


def frame_of(p):
    with open(p) as f:
        for ln in f:
            if ln.startswith("F ") or ln.startswith("frame "):
                return int(ln.split()[1])
    return None


def orders_frame(p):
    try:
        with open(p) as f:
            first = f.readline().split()
        return int(first[1]) if len(first) >= 2 and first[0] == "O" else None
    except (OSError, ValueError):
        return None


def seat(pkg, size, d, states, out):
    if d.exists():
        shutil.rmtree(d)
    d.mkdir(parents=True)
    shutil.copy(STATES / "armynet_static.txt", d / "armynet_static.txt")
    p = subprocess.Popen([str(pkg / "armynet.exe"), "--dir", str(d), "--models", str(pkg / "models.txt"), "--size", size,
                          "--log", str(d / "helper.log")] + FLAGS)
    lat = []
    try:
        time.sleep(3)
        for i, s in enumerate(states):
            if i % 30 == 0 and (REPO / "runtime" / "armynet" / "guard.stop").exists():
                raise SystemExit("his game began: stopping")
            fr = frame_of(s)
            tmp = d / "armynet_state.tmp"
            shutil.copy(s, tmp)
            for _ in range(1000):   # the helper may hold the last state open for a moment
                try:
                    os.replace(tmp, d / "armynet_state.txt")
                    break
                except PermissionError:
                    time.sleep(0.001)
            t0 = time.perf_counter()
            while time.perf_counter() - t0 < 10:
                of = orders_frame(d / "armynet_orders.txt")
                if of is not None and of >= fr:
                    lat.append((time.perf_counter() - t0) * 1000)
                    break
                time.sleep(0.001)
            time.sleep(max(0, 1 / 3 - (time.perf_counter() - t0)))   # three states a second, as in a game
    finally:
        p.kill()
        p.wait()
        out.extend(lat)


def main(a):
    def opt(k, v):
        return a[a.index(k) + 1] if k in a else v
    pkg = Path(a[0])
    n_states = int(opt("--states", "300"))
    states = sorted(STATES.glob("state-*.txt"))[:n_states]
    if frame_of(states[0]) is None:
        print("cannot read the frame of %s" % states[0])
        return 2
    rows = []
    for size in opt("--models", "1.6M,4M,8M").split(","):
        for n in [int(x) for x in opt("--seats", "1,8").split(",")]:
            outs = [[] for _ in range(n)]
            th = [threading.Thread(target=seat, args=(pkg, size, WORK / ("%s-%d-%d" % (size, n, i)), states, outs[i]))
                  for i in range(n)]
            t0 = time.time()
            for t in th:
                t.start()
            for t in th:
                t.join()
            lat = sorted(x for o in outs for x in o)
            got = len(lat)
            q = lambda f: lat[min(len(lat) - 1, int(f * len(lat)))] if lat else float("nan")
            row = "%-5s seats %d: %d of %d answered, median %.1f ms, 95th %.1f, max %.1f, over 333 ms %d (%.0f s)" % (
                size, n, got, n * len(states), statistics.median(lat) if lat else float("nan"), q(0.95),
                lat[-1] if lat else float("nan"), sum(x > 333 for x in lat), time.time() - t0)
            (WORK / ("lat-%s-%d.txt" % (size, n))).write_text("".join("%.2f\n" % x for o in outs for x in o))
            print(row, flush=True)
            rows.append(row)
    (REPO / "runtime" / "armynet" / "seat-timing.out").write_text("\n".join(rows) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
