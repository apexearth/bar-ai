#!/usr/bin/env python3
"""Run a serve module on captured states, no engine (Fable 12-02: profile serve's own Python; prove a faster serve
gives identical orders). States from state_capture.py are fed one at a time into a work folder, the next as soon as
the last is answered; each answer is kept as orders-<frame>.txt. The serve runs in its own process through
serve_rate.py --every 1 (which logs the model's own time per decision), profiled with cProfile into <out>/serve.prof;
it exits by its own rule 60 s after the last state.

    python tools/armynet/serve_replay.py --serve <serve module .py> --states <capture dir> --out <dir> [--no-profile]
        <that module's arguments, e.g. --model ... --seed 1 and the flags>
        --dump <dir>: serve_dump.py instead of serve_rate.py (per decision: inputs, model calls, random draws)
    python tools/armynet/serve_replay.py --compare <out A> <out B>      (every answer byte-identical?)
    python tools/armynet/serve_replay.py --top <out> [n]                (the serve's functions by own time, ms a decision)
"""
import filecmp
import os
import pstats
import shutil
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent


def compare(a, b):
    fa = sorted(p.name for p in Path(a).glob("orders-*.txt"))
    fb = sorted(p.name for p in Path(b).glob("orders-*.txt"))
    same = [f for f in fa if f in fb and filecmp.cmp(Path(a) / f, Path(b) / f, shallow=False)]
    print("%d answers in A, %d in B, %d identical" % (len(fa), len(fb), len(same)))
    return 0 if len(same) == len(fa) == len(fb) else 1


def top(out, n):
    """Own time (tottime) per function in ms a decision, idle polling (time.sleep) left out."""
    out = Path(out)
    k = len(list(out.glob("orders-*.txt")))
    st = pstats.Stats(str(out / "serve.prof"))
    rows = []
    for (fn, line, name), (cc, nc, tt, ct, callers) in st.stats.items():
        rows.append((tt, ct, nc, "%s:%d(%s)" % (Path(fn).name, line, name)))
    rows.sort(reverse=True)
    print("%d decisions; own ms a decision, cumulative ms a decision, calls, function" % k)
    for tt, ct, nc, f in rows[:n]:
        print("%8.2f %8.2f %8d  %s" % (1000 * tt / k, 1000 * ct / k, nc, f))
    rows.sort(key=lambda r: -r[1])
    print("\nby cumulative time:")
    for tt, ct, nc, f in rows[:n]:
        print("%8.2f %8.2f %8d  %s" % (1000 * tt / k, 1000 * ct / k, nc, f))
    return 0


def main(a):
    if "--compare" in a:
        i = a.index("--compare")
        return compare(a[i + 1], a[i + 2])
    if "--top" in a:
        i = a.index("--top")
        return top(a[i + 1], int(a[i + 2]) if len(a) > i + 2 else 30)
    opt = lambda k: a[a.index(k) + 1]
    src, states, out = Path(opt("--serve")), Path(opt("--states")), Path(opt("--out"))
    drop = {i for i, x in enumerate(a) if x in ("--serve", "--states", "--out", "--dump")}
    rest = [x for i, x in enumerate(a) if i not in drop and i - 1 not in drop and x != "--no-profile"]
    work = out / "work"
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    for p in out.glob("orders-*.txt"):
        p.unlink()
    shutil.copy2(states / "armynet_static.txt", work / "armynet_static.txt")
    files = sorted(states.glob("state-*.txt"))
    prof = [] if "--no-profile" in a else ["-m", "cProfile", "-o", str(out / "serve.prof")]
    if "--dump" in a:
        wrap = [str(HERE / "serve_dump.py"), "--serve", str(src), "--dump", opt("--dump")]
    else:
        wrap = [str(HERE / "serve_rate.py"), "--serve", str(src), "--every", "1"]
    cmd = [sys.executable, "-u", *prof, *wrap, "--dir", str(work), *rest]
    log = open(out / "serve.log", "w")
    p = subprocess.Popen(cmd, stdout=log, stderr=subprocess.STDOUT)
    t_start = time.time()
    missed = 0
    for f in files:
        frame = int(f.stem.split("-")[1])
        tmp = work / "state.tmp"
        shutil.copyfile(f, tmp)
        for _ in range(500):
            try:
                os.replace(tmp, work / "armynet_state.txt")
                break
            except PermissionError:  # the serve has the file open for a moment
                time.sleep(0.001)
        t0 = time.time()
        while time.time() - t0 < 30:
            try:
                text = (work / "armynet_orders.txt").read_text(encoding="utf-8", errors="replace")
            except OSError:
                text = ""
            if text.startswith("O ") and int(text.split()[1]) >= frame and text.rstrip().endswith("E"):
                (out / ("orders-%07d.txt" % frame)).write_text(text, encoding="utf-8")
                break
            if p.poll() is not None:
                break
            time.sleep(0.002)
        else:
            missed += 1
        if p.poll() is not None:
            print("the serve exited early; see %s" % (out / "serve.log"))
            break
    fed = time.time() - t_start
    p.wait()
    log.close()
    n = len(list(out.glob("orders-*.txt")))
    print("%d states, %d answers, %d missed, %.1f s feeding" % (len(files), n, missed, fed))
    for ln in (out / "serve.log").read_text(errors="replace").splitlines():
        if "compute mean" in ln or "serve_rate model time" in ln:
            print("  " + ln)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
