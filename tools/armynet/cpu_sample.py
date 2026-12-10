#!/usr/bin/env python3
"""CPU of the engine and of every army-model process, sampled while a game runs (Fable 12-07 L5 lag sweep). Every
10 s: the engine's game frame (its infolog's last line) and CPU seconds (user + kernel) for spring-headless.exe and
for every python process whose command line holds serve, stub_serve or serve_replay. Ends when the engine is gone.

    python tools/armynet/cpu_sample.py <apex log> <out.csv> [<seats folder>: also the unit rows of a served seat]
    python tools/armynet/cpu_sample.py --read <out.csv> [band minutes, 5]
"""
import csv
import re
import subprocess
import sys
import time
from pathlib import Path

LINE = re.compile(rb"\[f=(-?\d+)\]")
MODEL = ("serve.py", "serve_multi.py", "stub_serve.py", "serve_replay.py", "serve_rate.py")


def procs():
    out = subprocess.run(["wmic", "process", "get", "Name,CommandLine,KernelModeTime,UserModeTime", "/format:csv"],
                         capture_output=True, text=True, errors="replace").stdout
    eng = mod = 0.0
    seen = False
    for row in (ln.strip().split(",") for ln in out.splitlines() if ln.strip()):
        if len(row) < 5 or row[0] == "Node":
            continue
        cmd, k, name, u = ",".join(row[1:-3]), row[-3], row[-2], row[-1]   # commas in a command line split it
        try:
            s = (int(k) + int(u)) / 1e7
        except ValueError:
            continue
        if name.lower() == "spring-headless.exe":
            eng += s
            seen = True
        elif name.lower().startswith("python") and any(m in cmd for m in MODEL):
            mod += s
    return seen, eng, mod


def frame_of(p):
    try:
        with open(p, "rb") as fh:
            fh.seek(0, 2)
            fh.seek(max(0, fh.tell() - 4096))
            m = LINE.findall(fh.read())
        return int(m[-1]) if m else -1
    except OSError:
        return -1


def rows_of(seats):
    """Unit rows in the freshest served seat's state: all of them, and the seat's own (team column)."""
    if seats is None:
        return "", "", -1, -1
    best = None
    for d in seats.glob("armynet-t*"):
        try:
            mt = (d / "armynet_state.txt").stat().st_mtime
        except OSError:
            continue
        if time.time() - mt < 30 and (best is None or d.name < best.name):
            best = d
    if best is None:
        return "", "", -1, -1
    try:
        lines = (best / "armynet_state.txt").read_text(errors="replace").splitlines()
    except OSError:
        return "", "", -1, -1
    team = best.name[len("armynet-t"):]
    us = [ln.split() for ln in lines if ln.startswith("U ")]
    return best.name, team, len(us), sum(1 for p in us if len(p) > 4 and p[4] == team)


def main(a):
    if a[0] == "--read":
        band = int(a[2]) if len(a) > 2 else 5
        rows = [r for r in csv.DictReader(open(a[1]))]
        by = {}
        for r0, r1 in zip(rows, rows[1:]):
            f0, f1 = int(r0["frame"]), int(r1["frame"])
            if f0 < 0 or f1 <= f0:
                continue
            m = f0 // (1800 * band)
            e = by.setdefault(m, [0.0, 0.0, 0.0, 0, [], []])
            e[0] += float(r1["engine_cpu"]) - float(r0["engine_cpu"])
            e[1] += max(0.0, float(r1["model_cpu"]) - float(r0["model_cpu"]))
            e[2] += float(r1["wall"]) - float(r0["wall"])
            e[3] += f1 - f0
            if int(r1.get("rows_total") or -1) >= 0:
                e[4].append(int(r1["rows_total"]))
                e[5].append(int(r1["rows_own"]))
        print("min     engine-cpu-s/sim-min  model-cpu-s/sim-min  sim-speed  rows(all/own, one served seat)")
        for m in sorted(by):
            e = by[m]
            k = 1800.0 / e[3]
            rw = ("%5.0f/%4.0f" % (sum(e[4]) / len(e[4]), sum(e[5]) / len(e[5]))) if e[4] else "    -"
            print("%2d-%-2d  %8.1f  %8.1f  %6.3f  %s" % (m * band, (m + 1) * band, e[0] * k, e[1] * k,
                                                      e[3] / 30.0 / e[2], rw))
        return
    log, out = Path(a[0]), Path(a[1])
    seats = Path(a[2]) if len(a) > 2 else None
    with open(out, "w", newline="") as fh:
        w = csv.writer(fh)
        w.writerow(["wall", "frame", "engine_cpu", "model_cpu", "seat", "team", "rows_total", "rows_own"])
        while not log.exists():
            time.sleep(1)
        gone = 0
        while gone < 3:
            seen, eng, mod = procs()
            gone = 0 if seen else gone + 1
            if seen:
                w.writerow(["%.2f" % time.time(), frame_of(log), "%.2f" % eng, "%.2f" % mod] + list(rows_of(seats)))
                fh.flush()
            time.sleep(10)


if __name__ == "__main__":
    main(sys.argv[1:])
