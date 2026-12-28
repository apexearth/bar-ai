#!/usr/bin/env python3
"""Size-test runs one after another, each unbroken: his game stops the run outright, and that run starts again from nothing once no game has run for ten minutes.

    python tools/size_queue.py <name>:<width>:<games>:<hours>:<learning rate>[:<steps, instead of the hours>] ...

A run that was stopped is kept as <name>-cut<n>; one that finished is skipped, so the same command can be given again."""
import json, os, shutil, subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine   # noqa: E402

T = Path(__file__).resolve().parent; S = Path("G:/bar-ai-archive/models/size")


def by_steps(p, steps):
    """The rate curve, the four checks and the end by steps, not minutes (12-28: a slow start took 16 minutes of a run's curve, and 1,300 steps with it)."""
    s = p.read_text(encoding="utf-8")
    for a, b in (("min(t / total, 1.0)", "min(s / %d, 1.0)" % steps), ("done = time.time() - t0 > total", "done = step >= %d" % steps),
                 ("if time.time() - t0 >= next_check or done:", "if step %% %d == 0 or done:" % (steps // 4))):
        assert s.count(a) == 1, (s.count(a), a); s = s.replace(a, b)
    p.write_text(s, encoding="utf-8")


def one(name, width, games, hours, lr, steps="0"):
    out = S / name
    while not (out / "done.txt").exists():
        if out.exists():
            k = 1
            while (S / ("%s-cut%d" % (name, k))).exists(): k += 1
            out.rename(S / ("%s-cut%d" % (name, k)))
        quiet = room = 0            # ten minutes with no game of his; three with the memory for it (12-28: x5 with 3 loaders should take about 31 GB of commit)
        while quiet < 10 or room < 3:
            quiet = 0 if machine.his_game_running() else quiet + 1
            room = 0 if machine.memory_gb()[1] < (34 if int(width) > 256 else 22) else room + 1
            time.sleep(60)
        # the code of the run it is compared with, not today's
        out.mkdir(); shutil.copytree(S / "quarter-x5/frozen", out / "frozen", ignore=shutil.ignore_patterns("__pycache__"))
        if int(steps): by_steps(out / "frozen/tools/opening_net.py", int(steps))
        (out / "about.txt").write_text("size test, learning rate: width %s, %s of the games, from nothing, %s hours, rate %s" % (width, games, hours, lr))
        print(time.strftime("%H:%M"), "start", name, flush=True)
        with open(out / "train.log", "w") as fh:
            p = subprocess.Popen([sys.executable, "-u", str(out / "frozen/tools/opening_net.py"), "train", "--hours", hours, "--minutes", "0", "--out", str(out), "--games", str(S / (games + ".txt")),
                                  "--workers", "3", "--every", "24", "--save", "0", "--lr", lr, "--no-pause"], stdout=fh, stderr=subprocess.STDOUT, env={**os.environ, "BL_WIDTH": width})
        stopped = False
        while p.poll() is None:
            if machine.his_game_running():
                subprocess.run(["taskkill", "/F", "/T", "/PID", str(p.pid)], capture_output=True); p.wait(); stopped = True
                print(time.strftime("%H:%M"), "stopped", name, "- his game", flush=True)
            time.sleep(5)
        if stopped: continue
        L = [json.loads(x) for x in (out / "snaps.jsonl").read_text().splitlines()] if (out / "snaps.jsonl").exists() else []
        if p.returncode or not L: print(name, "ended with", p.returncode, "- see its train.log", flush=True); return False
        (out / "done.txt").write_text(time.strftime("%Y-%m-%d %H:%M"))
        print(time.strftime("%H:%M"), name, " ".join("%d:%.3f" % (x["minutes"], x["val"]) for x in L), "steps", L[-1]["step"], flush=True)
    return True


if __name__ == "__main__":
    for a in sys.argv[1:]:
        if not one(*a.split(":")): sys.exit(1)
    if len(sys.argv) < 2: print(__doc__)
