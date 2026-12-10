#!/usr/bin/env python3
"""Where his lag comes from (Fable 12-07 L4/L5/L7): the same 30-minute 4v4 (Comet Catcher Remake 1.8, Armada mirror, +50, seed 1,
lane rsoff both sides) per arm, one engine at a time, the engine's and the model processes' CPU sampled every 10 s
(cpu_sample.py), frametime.py on each.

  base    no served seats (Army = BARb), speed 1
  stubN   N seats served by stub_serve.py: state written, units held, no orders, no torch            (arm A')
  gpuN    N seats served by the online frozen serve on the card; every answer recorded for repN      (arm C)
  repN    N seats served by stub_serve.py replaying gpuN's recorded answers by frame, no serve alive (arm B)
  cpuN    gpuN with --cpu                                                                             (arm D)
  oneN    N seats from one serve_multi.py (the repo serve, one model under a lock) on the card
  basemax / eN   no served seats at the engine's top speed; eN with N serve_replay processes computing beside it
                 on gpu4's captured states of minutes 20-30 (on G:), the whole game: process load only, bridge off (E)

Serves run as online_watch runs them: 2 threads each, OMP passive, below-normal priority.

    python tools/armynet/lag_sweep.py [arms...]     default: the list in ARMS; results in matches/lagsweep-<arm>*
    python tools/armynet/lag_sweep.py --read        one table over every arm run so far
"""
import os
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
ARMS = ["gpu4", "basemax", "e4", "e8", "stub4", "rep4", "cpu4", "base", "gpu8", "stub8", "rep8", "cpu8", "one8"]
MINUTES = "30"
CAPS = Path("G:/bar-ai-archive/lagsweep")   # state captures, off C:
ONLINE = REPO / "runtime/armynet/online" / (REPO / "runtime/armynet/online/current.txt").read_text().strip()
SERVE = ONLINE / "tools/armynet/serve.py"
MODEL = REPO / "runtime/armynet/arms/arm-next-r/model-015000.pt"
FLAGS = ["--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19", "--cluster-fight", "--absent",
         "--sample-place", "--group-head", str(REPO / "runtime/armynet/arms/group-head/head109.pt"),
         "--air-commit", "0.5"]
LATE = 20 * 1800   # E feeds the states of minutes 20-30 of gpu4
BELOW = 0x4000


def env():
    e = dict(os.environ)
    for k in [k for k in e if k.startswith(("BARAI_", "ARMYNET_"))]:
        del e[k]
    for ln in (REPO / "runtime/armynet/arms/arm-next-r/env.txt").read_text().splitlines():
        if "=" in ln:
            k, v = ln.strip().split("=", 1)
            e[k] = v
    e["ARMYNET_DEFS"] = str(REPO / e["ARMYNET_DEFS"])
    e["BARAI_ATTN_TABLE"] = str(REPO / e["BARAI_ATTN_TABLE"])
    for k in ("OMP_NUM_THREADS", "MKL_NUM_THREADS", "OPENBLAS_NUM_THREADS", "NUMEXPR_NUM_THREADS"):
        e[k] = "2"
    e["OMP_WAIT_POLICY"] = "PASSIVE"
    return e


def busy():
    t = subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower()
    w = subprocess.run(["wmic", "process", "where", "name like 'python%'", "get", "commandline"],
                       capture_output=True, text=True, errors="replace").stdout
    return ("spring.exe" in t or "spring-headless.exe" in t
            or any(s in w for s in ("pred_batches.py", "train.py", "multi_smoke.py", "serve_replay.py", "reach_orders.py", "trickle.py")))


def keep():
    sys.path.insert(0, str(REPO / "tools"))
    import bar_env
    t = (bar_env.load().skirmish_dir("Apexrsoff", "lane-rsoff") / "armynet-launch.txt").read_text().split()
    return t[t.index("--keep") + 1]


def run(arm, e, kp):
    kind, n = arm.rstrip("0123456789"), int("".join(c for c in arm if c.isdigit()) or 0)
    name = "lagsweep-" + arm
    w = REPO / "matches" / ("_engine-" + name)
    out = REPO / "matches" / name
    seats = w / "AI/Skirmish/Apexrsoff/lane-rsoff"
    served = kind in ("stub", "gpu", "rep", "cpu", "one")
    a_opt = "external" if served else "barb"
    b_opt = "external" if served and n == 8 else "barb"
    speed = "0" if kind in ("basemax", "e") else "1"
    log = open(str(out) + ".log", "w")
    match = subprocess.Popen([sys.executable, "tools/run_match.py", "--a", "Apexrsoff:lane-rsoff", "--b",
                              "Apexrsoff:lane-rsoff", "--per-side", "4", "--map", "Comet Catcher Remake 1.8",
                              "--minutes", MINUTES, "--seed", "1", "--speed", speed, "--handicap", "50,50", "--sides",
                              "Armada,Armada", "--ai-option", "armynet=" + a_opt, "--ai-option-b", "armynet=" + b_opt,
                              "--mem-game-gb", "9", "--write-dir", str(w), "--out", str(out)],
                             cwd=str(REPO), env=e, stdout=log, stderr=subprocess.STDOUT)
    side = []
    t0 = time.time()
    while not (seats / "apex-t0.log").exists() and match.poll() is None and time.time() - t0 < 600:
        time.sleep(1)
    side.append(subprocess.Popen([sys.executable, "tools/armynet/cpu_sample.py", str(seats / "apex-t0.log"),
                                  str(out) + "-cpu.csv", str(seats)], cwd=str(REPO)))
    if kind == "one":
        side.append(subprocess.Popen(
            [sys.executable, "-u", "tools/armynet/serve_multi.py", "--root", str(seats), "--now", "--logs", str(out) + "-one",
             "--model", str(MODEL), "--keep", kp, "--seed", "1"] + FLAGS, cwd=str(REPO), env=e,
            stdout=open(str(out) + "-one.log", "w"), stderr=subprocess.STDOUT, creationflags=BELOW))
    if kind == "e":
        for i in range(n):
            o = REPO / "matches" / ("%s-replay%d" % (name, i))
            side.append(subprocess.Popen(
                [sys.executable, "tools/armynet/lag_sweep.py", "--loop-replay", str(late_caps()[i % 4]), str(o),
                 kp], cwd=str(REPO), env=e, stdout=open(str(o) + ".log", "w"), stderr=subprocess.STDOUT,
                creationflags=BELOW))
    started = set()
    last_check = 0.0
    while match.poll() is None:
        if time.time() - last_check > 20:
            last_check = time.time()
            if "spring.exe" in subprocess.run(["tasklist"], capture_output=True, text=True).stdout.lower():
                # his client started: no headless engines while he plays
                for p in [match] + side:
                    subprocess.run(["taskkill", "/T", "/F", "/PID", str(p.pid)], capture_output=True)
                (REPO / "runtime/armynet/lag_sweep.stop").write_text("his game %s during %s\n" % (time.ctime(), arm))
                print("%s his game started: %s killed, sweep stopped" % (time.strftime("%H:%M"), arm), flush=True)
                return
        if served and kind != "one":
            for s in sorted(seats.glob("armynet-t*")):
                if s.name in started or not (s / "armynet_static.txt").exists():
                    continue
                started.add(s.name)
                lg = open("%s-%s.log" % (out, s.name), "w")
                if kind in ("stub", "rep"):
                    cmd = [sys.executable, "-u", "tools/armynet/stub_serve.py", "--dir", str(s)]
                    if kind == "rep":
                        cmd += ["--orders", str(CAPS / ("gpu%d" % n) / s.name / "orders")]
                    side.append(subprocess.Popen(cmd, cwd=str(REPO), env=e, stdout=lg, stderr=subprocess.STDOUT,
                                                 creationflags=BELOW))
                else:
                    cmd = [sys.executable, "-u", str(SERVE), "--dir", str(s), "--model", str(MODEL), "--keep", kp,
                           "--seed", "1"] + FLAGS + (["--cpu"] if kind == "cpu" else [])
                    side.append(subprocess.Popen(cmd, cwd=str(ONLINE), env=e, stdout=lg, stderr=subprocess.STDOUT,
                                                 creationflags=BELOW))
                    if kind == "gpu":
                        c = CAPS / ("gpu%d" % n) / s.name
                        side.append(subprocess.Popen([sys.executable, "tools/armynet/state_capture.py", str(s), str(c),
                                                      "--n", "100000", "--orders"], cwd=str(REPO),
                                                     stdout=subprocess.DEVNULL, stderr=subprocess.STDOUT))
        time.sleep(1)
    log.close()
    time.sleep(70)
    for p in side:
        if p.poll() is None:
            subprocess.run(["taskkill", "/T", "/F", "/PID", str(p.pid)], capture_output=True)
    ft = subprocess.run([sys.executable, "tools/frametime.py", str(out)], cwd=str(REPO), capture_output=True,
                        text=True, errors="replace").stdout
    Path(str(out) + "-frametime.out").write_text(ft)
    print("%s %s done (%d served seats)" % (time.strftime("%H:%M"), arm, len(started)), flush=True)


def late_caps():
    """gpu4's captured seats cut to the states from LATE on (static file kept), built once."""
    import shutil
    out = []
    for src in sorted((CAPS / "gpu4").glob("armynet-t*")):
        dst = CAPS / "gpu4-late" / src.name
        if not dst.exists():
            dst.mkdir(parents=True)
            shutil.copy2(src / "armynet_static.txt", dst / "armynet_static.txt")
            for p in src.glob("state-*.txt"):
                if int(p.stem.split("-")[1]) >= LATE:
                    shutil.copy2(p, dst / p.name)
        out.append(dst)
    if not out:
        raise SystemExit("no gpu4 capture: run gpu4 before eN")
    return out


def loop_replay(a):
    caps, o, kp = Path(a[0]), Path(a[1]), a[2]
    k = 0
    while True:
        k += 1
        subprocess.run([sys.executable, "tools/armynet/serve_replay.py", "--serve", str(SERVE), "--states", str(caps),
                        "--out", "%s-%d" % (o, k), "--no-profile", "--model", str(MODEL), "--keep", kp, "--seed", "1"]
                       + FLAGS, cwd=str(REPO))


def read():
    for arm in ARMS:
        c = REPO / "matches" / ("lagsweep-%s-cpu.csv" % arm)
        if c.exists():
            print("== " + arm)
            subprocess.run([sys.executable, "tools/armynet/cpu_sample.py", "--read", str(c)], cwd=str(REPO))


def main(a):
    if a and a[0] == "--loop-replay":
        return loop_replay(a[1:])
    if a and a[0] == "--read":
        return read()
    e, kp = env(), keep()
    for arm in a or ARMS:
        while busy():
            time.sleep(30)
        if (REPO / "runtime/armynet/lag_sweep.stop").exists():
            print("stop file: ending before " + arm, flush=True)
            return
        run(arm, e, kp)


if __name__ == "__main__":
    main(sys.argv[1:])
