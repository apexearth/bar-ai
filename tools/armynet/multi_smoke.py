#!/usr/bin/env python3
"""The gate for serve_multi.py (Fable 12-06 L3): every seat's orders from one process must be byte-identical to that
seat's orders from its own serve, on captured states of a team game (state_capture.py, one capture per seat of the same
game). The states are fed in lockstep: each step writes every seat's next state, then waits for every seat's answer,
so the seats are served at once as in a live game.

    python tools/armynet/multi_smoke.py --states <capture dir>,<capture dir>,... --out <dir> <serve.py flags>
        then per seat: python tools/armynet/serve_replay.py --serve tools/armynet/serve.py --states <capture dir>
        --out <dir>/ref-<seat> --no-profile <the same flags>, and --compare <dir>/<seat> <dir>/ref-<seat>
Prints per seat: states, answers, the wall time from a state written to its answer written (mean, q90, max).
"""
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent


def main(a):
    def opt(n):
        return a[a.index(n) + 1]
    caps = [Path(p) for p in opt("--states").split(",") if p]
    out = Path(opt("--out"))
    flags = [x for i, x in enumerate(a) if x not in ("--states", "--out") and (i == 0 or a[i - 1] not in ("--states", "--out"))]
    works, files, outs = [], [], []
    for c in caps:
        w = out / "work" / c.name
        if w.exists():
            shutil.rmtree(w)
        w.mkdir(parents=True)
        shutil.copy2(c / "armynet_static.txt", w / "armynet_static.txt")
        o = out / c.name
        o.mkdir(parents=True, exist_ok=True)
        for p in o.glob("orders-*.txt"):
            p.unlink()
        works.append(w)
        outs.append(o)
        files.append(sorted(c.glob("state-*.txt")))
    n = min(len(f) for f in files)
    log = open(out / "serve_multi.log", "w")
    p = subprocess.Popen([sys.executable, "-u", str(HERE / "serve_multi.py"), "--dirs", ",".join(str(w) for w in works),
                          "--logs", str(out)] + flags, stdout=log, stderr=subprocess.STDOUT)
    lat = [[] for _ in caps]
    missed = [0] * len(caps)
    for k in range(n):
        frames, t_w = [], []
        for s, w in enumerate(works):
            f = files[s][k]
            frames.append(int(f.stem.split("-")[1]))
            tmp = w / "state.tmp"
            shutil.copyfile(f, tmp)
            for _ in range(500):
                try:
                    os.replace(tmp, w / "armynet_state.txt")
                    break
                except PermissionError:
                    time.sleep(0.001)
            t_w.append(time.time())
        left = set(range(len(works)))
        t0 = time.time()
        while left and time.time() - t0 < 60 and p.poll() is None:
            for s in list(left):
                try:
                    text = (works[s] / "armynet_orders.txt").read_text(encoding="utf-8", errors="replace")
                except OSError:
                    continue
                if text.startswith("O ") and int(text.split()[1]) >= frames[s] and text.rstrip().endswith("E"):
                    (outs[s] / ("orders-%07d.txt" % frames[s])).write_text(text, encoding="utf-8")
                    lat[s].append(time.time() - t_w[s])
                    left.discard(s)
            time.sleep(0.002)
        for s in left:
            missed[s] += 1
        if p.poll() is not None:
            print("serve_multi exited early; see %s" % (out / "serve_multi.log"))
            break
    p.wait()
    log.close()
    for s, c in enumerate(caps):
        L = np.array(lat[s]) if lat[s] else np.zeros(1)
        print("%s: %d states, %d answers, %d missed, answer latency mean %.3f q90 %.3f max %.3f s" % (
            c.name, n, len(lat[s]), missed[s], L.mean(), np.quantile(L, 0.9), L.max()))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
