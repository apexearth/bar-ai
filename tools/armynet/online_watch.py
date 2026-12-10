#!/usr/bin/env python3
"""The army model for every Apex seat set to Army = Own server in a game he plays or hosts (his 12-06): watches the
hosted version's write folder, and for each armynet-t<N>/ whose static file is written after this started (a new
game) starts one serve.py from the frozen online copy (online_freeze.py) with --dir on that seat, under the model's
env.txt. A seat whose serve ended is served again when the game writes another state (a pause, an exception) after
10, 20, 40, 80, 160 s, at most 5 times a game; never after exit 4 (another server holds the seat) or 3 (game ended);
always when a newer game starts.

    python tools/armynet/online_watch.py [--root <Apex version write folder>] [--model <pt>] [--env <env.txt>]
        [--flags "<serve flags>"] [--now] [--threads N] [--one-process]
--one-process: one serve_multi.py for every seat (one model on the card), restarted with the same backoff if it ends.
"""
import os
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
sys.path.insert(0, str(REPO / "tools/armynet"))
BACKOFF = (10, 20, 40, 80, 160)
FLAGS = ("--forces --learned --rally --arc --fbias -0.19 --cluster-fight --absent --sample-place "
         "--group-head runtime/armynet/arms/group-head/head.pt --air-commit 0.5")


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    from online_freeze import current
    serve = current(REPO)
    if serve is None:
        raise SystemExit("no frozen online serve: run python tools/armynet/online_freeze.py first")
    root = Path(opt("--root", str(Path(os.environ["LOCALAPPDATA"]) / "Programs/Beyond-All-Reason/data/AI/Skirmish/Apex/v0.5.24")))
    model = str((REPO / opt("--model", "runtime/armynet/arms/arm-next-r/model-015000.pt")).resolve())
    flags = [str((REPO / f).resolve()) if f.endswith(".pt") else f for f in opt("--flags", FLAGS).split()]
    keep = None
    for p in root.parents[3].glob("engine/*/AI/Skirmish/Apex/%s/armynet-launch.txt" % root.name):
        t = p.read_text().split()
        if "--keep" in t:
            keep = t[t.index("--keep") + 1]
    env = dict(os.environ)
    for k in [k for k in env if k.startswith(("BARAI_", "ARMYNET_"))]:
        del env[k]
    for ln in (REPO / opt("--env", "runtime/armynet/arms/arm-next-r/env.txt")).read_text().splitlines():
        if "=" in ln:
            k, v = ln.strip().split("=", 1)
            env[k] = v
    env["ARMYNET_DEFS"] = str(REPO / env.get("ARMYNET_DEFS", "runtime/armynet/defs.json"))
    if "BARAI_ATTN_TABLE" in env:
        env["BARAI_ATTN_TABLE"] = str(REPO / env["BARAI_ATTN_TABLE"])
    # his 12-06 lag with 8 seats: each serve ran 27 threads (8 x 27 spinning on 16 cores); two each, below his game
    for k in ("OMP_NUM_THREADS", "MKL_NUM_THREADS", "OPENBLAS_NUM_THREADS", "NUMEXPR_NUM_THREADS"):
        env[k] = opt("--threads", "2")
    env["OMP_WAIT_POLICY"] = "PASSIVE"
    # --now: also serve the seats of a game already running (state written in the last 30 s)
    start = time.time()
    now_ = "--now" in a
    running = {}   # seat folder -> (Popen, static mtime it serves, when it was seen dead)
    print("serve %s\nmodel %s\nwatching %s (seats set to Army = Own server)" % (serve, model, root), flush=True)
    logs = REPO / "matches" / "online"
    logs.mkdir(parents=True, exist_ok=True)
    serve_args = ["--model", model] + flags + (["--keep", keep] if keep else [])
    if "--one-process" in a:
        # his 12-06: every seat from one process, one model on the card (serve_multi.py, from the same frozen copy)
        multi = serve.parent / "serve_multi.py"
        runs = 0
        while True:
            runs += 1
            log = open(logs / ("%s-serve_multi.log" % time.strftime("%m%d-%H%M%S")), "w")
            p = subprocess.Popen([sys.executable, "-u", str(multi), "--root", str(root), "--logs", str(logs)]
                                 + (["--now"] if now_ or runs > 1 else []) + serve_args,
                                 cwd=str(serve.parents[2]), env=env, stdout=log, stderr=subprocess.STDOUT,
                                 creationflags=0x4000)   # below normal
            print("%s serve_multi started (run %d)" % (time.strftime("%H:%M:%S"), runs), flush=True)
            rc = p.wait()
            log.close()
            print("%s serve_multi ended, exit %s" % (time.strftime("%H:%M:%S"), rc), flush=True)
            time.sleep(BACKOFF[min(runs, len(BACKOFF)) - 1])

    def mtime(p):
        try:
            return p.stat().st_mtime
        except OSError:   # the bridge replaced or removed it at a new game
            return None
    tries = {}   # seat folder -> (static mtime, starts in that game)
    while True:
        for seat in sorted(root.glob("armynet-t*")):
            mt = mtime(seat / "armynet_static.txt")
            if mt is None:
                continue
            written = mtime(seat / "armynet_state.txt") or 0.0
            if mt < start and not (now_ and time.time() - written < 30):
                continue
            cur = running.get(seat)
            if cur is not None:
                if cur[0].poll() is None:
                    continue
                if cur[2] is None:
                    cur[3].close()
                    cur = running[seat] = (cur[0], cur[1], time.time(), cur[3])
                    print("%s %s serve ended, exit %s" % (time.strftime("%H:%M:%S"), seat.name, cur[0].returncode),
                          flush=True)
                if cur[1] == mt:
                    # this game: restart while it still writes states, unless another server holds the seat (4), the
                    # game ended (3), or the seat has failed BACKOFF times; waits 10, 20, 40, 80, 160 s
                    n = tries.get(seat, (mt, 1))[1]
                    if cur[0].returncode in (3, 4) or n > len(BACKOFF) or written <= cur[2] \
                            or time.time() - cur[2] < BACKOFF[n - 1]:
                        continue
            n = tries[seat][1] + 1 if seat in tries and tries[seat][0] == mt else 1
            tries[seat] = (mt, n)
            cmd = [sys.executable, "-u", str(serve), "--dir", str(seat)] + serve_args
            log = open(logs / ("%s-%s.log" % (time.strftime("%m%d-%H%M%S"), seat.name)), "w")
            running[seat] = (subprocess.Popen(cmd, cwd=str(serve.parents[2]), env=env, stdout=log,
                                              stderr=subprocess.STDOUT, creationflags=0x4000), mt, None, log)
            print("%s serving %s (start %d this game)" % (time.strftime("%H:%M:%S"), seat.name, n), flush=True)
        time.sleep(1)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
