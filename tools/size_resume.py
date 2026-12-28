#!/usr/bin/env python3
"""Goes on with a size-test run from its last snapshot as if it had not stopped: weights, their average, the optimiser, the step and the place in the
learning-rate curve. Stops outright when his game runs (no memory, no GPU held), waits until none has run for ten minutes, and goes on again.

    python tools/size_resume.py quarter-x5 --width 576 --games quarter --hours 6.6

Each part is a folder of its own beside the run (<name>-p2, -p3 ...); the snapshots' lines and files are put into the run's own folder as they come.
What is not the same as an unbroken run: the order of the examples after the break, and the work since the last snapshot."""
import json, os, shutil, subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine   # noqa: E402

S = Path("G:/bar-ai-archive/models/size")


def patched(run, part, seed, minutes, step):
    shutil.copytree(run / "frozen", part / "frozen", ignore=shutil.ignore_patterns("__pycache__"))
    p = part / "frozen/tools/opening_net.py"; s = p.read_text(encoding="utf-8")
    def r(a, b):
        nonlocal s
        assert s.count(a) == 1, (s.count(a), a); s = s.replace(a, b)
    r("    t0, step, run, checked = time.time(), 0, {}, 0.0\n", "    ema.load_state_dict(torch.load(%r, map_location=dev)[\"net\"])\n    t0, step, run, checked = time.time() - %d * 60, %d, {}, 0.0\n" % (str(run / "model.pt"), minutes, step))
    r("next_check = hours * 3600, 0, every * 60\n", "next_check = hours * 3600, 0, (%d + every) * 60\n" % minutes)
    r("workers=6, seed=0,", "workers=6, seed=%d," % seed)
    p.write_text(s, encoding="utf-8")


def main(name, width, games, hours):
    run = S / name; quiet = 0
    while True:
        last = json.loads((run / "snaps.jsonl").read_text().splitlines()[-1])
        if last["minutes"] >= hours * 60 - 5: print("done"); return
        while quiet < 10:           # ten minutes with no game of his, and memory for it
            busy = machine.his_game_running() or machine.memory_gb()[1] < 36
            quiet = 0 if busy else quiet + 1
            time.sleep(60)
        k = 2
        while (S / ("%s-p%d" % (name, k))).exists(): k += 1
        part = S / ("%s-p%d" % (name, k)); part.mkdir(); patched(run, part, k, last["minutes"], last["step"])
        (part / "about.txt").write_text("size test: %s going on from minute %d after a break" % (name, last["minutes"]))
        print(time.strftime("%H:%M"), part.name, "from minute", last["minutes"], "step", last["step"], flush=True)
        with open(part / "train.log", "w") as fh:
            p = subprocess.Popen([sys.executable, "-u", str(part / "frozen/tools/opening_net.py"), "train", "--hours", str(hours), "--minutes", "0", "--out", str(part), "--games", str(S / (games + ".txt")),
                                  "--workers", "4", "--every", "30", "--save", "0", "--state", str(run / "state.pt"), "--no-pause"], stdout=fh, stderr=subprocess.STDOUT, env={**os.environ, "BL_WIDTH": str(width)})
        n = 0
        while True:
            over = p.poll() is not None
            L = (part / "snaps.jsonl").read_text().splitlines() if (part / "snaps.jsonl").exists() else []
            for x in L[n:]:
                time.sleep(20)      # the files beside the line are written
                for f in (json.loads(x)["name"] + ".pt", "model.pt", "state.pt"): shutil.copy2(part / f, run / f)
                with open(run / "snaps.jsonl", "a") as fh: fh.write(x + "\n")
            n = len(L)
            if over: break
            if machine.his_game_running():
                subprocess.run(["taskkill", "/F", "/T", "/PID", str(p.pid)], capture_output=True); print(time.strftime("%H:%M"), "stopped: his game", flush=True); quiet = 0; break
            time.sleep(5)
        else: continue
        if p.poll() not in (None, 0) and not machine.his_game_running() and n == 0 and over: print("ended with", p.returncode, "- see", part / "train.log"); return


if __name__ == "__main__":
    a = sys.argv[1:]; o = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    main(a[0], o("--width", 576), o("--games", "quarter"), o("--hours", 6.6)) if a else print(__doc__)
