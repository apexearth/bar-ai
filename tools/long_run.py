#!/usr/bin/env python3
"""One long training run that gives the PC back at once when the user plays online, and goes on where it stood (12-28).

    python tools/long_run.py <run folder> --init <snap.pt> --state <state.pt> [--hours 12] [--every 30] [--lr 3e-4] [--workers 5]

The folder holds games.txt and about.txt. The code is frozen at the first start. The user's game kills the training (no memory, no card held); after ten
minutes without one it starts again from the last check: averaged weights, weights, optimiser, step, place in the rate curve. Lost: at most --every minutes,
and the ten times faster learning of parts new to this run. A check without progress does not end it: after a restart of the rate the first hours are worse.
The same command goes on with a run that was cut."""
import json, os, shutil, subprocess, sys, time      # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine      # noqa: E402

T = Path(__file__).resolve().parent


def patched(run, last, seed):
    """The frozen tools with the clock, the step and the averaged weights of the last check put in."""
    shutil.rmtree(run / "going", ignore_errors=True); shutil.copytree(run / "frozen/tools", run / "going", ignore=shutil.ignore_patterns("__pycache__"))
    p = run / "going/opening_net.py"; s = p.read_text(encoding="utf-8")

    def r(a, b):
        nonlocal s
        assert s.count(a) == 1, (s.count(a), a)
        s = s.replace(a, b)
    r("            if bad >= PATIENCE:\n", "            if False:\n")
    r('    if (out / "snaps.jsonl").exists()', '    if False and (out / "snaps.jsonl").exists()')
    if last:
        r("    t0, step, run, checked = time.time(), 0, {}, 0.0\n", "    ema.load_state_dict(torch.load(%r, map_location=dev)[\"net\"])\n    t0, step, run, checked = time.time() - %d * 60, %d, {}, 0.0\n" % (str(run / (last["name"] + ".pt")), last["minutes"], last["step"]))
        r("total, bad, next_check = hours * 3600, 0, every * 60\n", "total, bad, next_check = hours * 3600, 0, (%d + every) * 60\n" % last["minutes"])
        r("next_save = save * 60 if save", "next_save = (%d + save) * 60 if save" % last["minutes"])
        r("    best, _ = val_loss(net, vs, dev)\n", "    best, _ = %r, 0\n" % min(json.loads(x)["best"] for x in (run / "snaps.jsonl").read_text().splitlines()))
    p.write_text(s, encoding="utf-8")
    return p


def main(run, a):
    o = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    run = Path(run); hours, every, quiet, first, failed = o("--hours", 12.0), o("--every", 30), 0, True, 0
    if not (run / "frozen").exists(): shutil.copytree(T, run / "frozen/tools", ignore=shutil.ignore_patterns("__pycache__"))
    while True:
        while quiet < (3 if first else 10) or machine.memory_gb()[1] < 24:
            quiet = 0 if machine.his_game_running() else quiet + 1; time.sleep(60)
        first = False; f = run / "snaps.jsonl"; L = f.read_text().splitlines() if f.exists() else []; last = json.loads(L[-1]) if L else None
        if last and last["minutes"] >= hours * 60 - 5: print("done", last["val"], flush=True); return
        code = patched(run, last, len(L)); init, state = (str(run / (last["name"] + ".pt")), str(run / "state.pt")) if last else (o("--init", ""), o("--state", ""))
        print(time.strftime("%m-%d %H:%M"), "start from", init, "minute", last["minutes"] if last else 0, flush=True); began = time.time()
        with open(run / "train.log", "a") as fh:
            p = subprocess.Popen([sys.executable, "-u", str(code), "train", "--hours", str(hours), "--minutes", "0", "--out", str(run), "--games", str(run / "games.txt"), "--workers", str(o("--workers", 5)),
                                  "--every", str(every), "--save", str(o("--save", 10)), "--lr", str(o("--lr", 3e-4)), "--init", init, "--state", state, "--no-pause"], stdout=fh, stderr=subprocess.STDOUT)
        while p.poll() is None:
            if machine.his_game_running():
                subprocess.run(["taskkill", "/F", "/T", "/PID", str(p.pid)], capture_output=True); p.wait(); quiet = 0
                print(time.strftime("%m-%d %H:%M"), "stopped: the user's game", flush=True); break
            time.sleep(5)
        else:
            if p.returncode: 
                failed = failed + 1 if time.time() - began < 1800 else 0; print("ended with", p.returncode, "- see train.log", flush=True)
                if failed > 1: sys.exit(1)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:]) if len(sys.argv) > 2 else print(__doc__)
