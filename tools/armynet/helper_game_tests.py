#!/usr/bin/env python3
"""The bot's own helper handling in real games (Fable 12-02, release blockers), lane armynet with the built DLL and the
package beside it (armynet-launch.txt in the lane's AI folder for the test only, removed after):
  A  launch: both seats start a helper with the lobby's model; relaunch: one helper killed, the bot starts another
     ("helper relaunch 1 of 3"); game end: no helper left once the game is over
  B  stand-aside: a server already holding seat 1 at the start keeps it, the bot launches none there;
     crash: the engine killed mid-game takes its helper with it (the job object)
Each ends with the process list. Do not run while his game is on.

    python tools/armynet/helper_game_tests.py <package dir> [--size 1.6M]
"""
import os
import re
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
sys.path.insert(0, str(REPO / "tools" / "armynet"))
AIDIR = REPO / "matches" / "_engine-armynet" / "AI" / "Skirmish" / "Apexarmynet" / "lane-armynet"
KEEP = ("armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy,legaspy,"
        "legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper")
FLAGS = ["--threads", "1", "--keep", KEEP, "--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19",
         "--cluster-fight", "--force-idle", "--absent"]


def helpers():
    """armynet.exe processes whose seat folder is under the lane: [(pid, seat, parent)]"""
    out = subprocess.run(["powershell", "-NoProfile", "-Command",
                          "Get-CimInstance Win32_Process -Filter \"Name='armynet.exe'\" | ForEach-Object { \"$($_.ProcessId)|$($_.CommandLine)\" }"],
                         capture_output=True, text=True).stdout
    rows = []
    for ln in out.splitlines():
        if "|" not in ln or "lane-armynet" not in ln:
            continue
        pid, cmd = ln.split("|", 1)
        seat = re.search(r"armynet-t(\d+)", cmd)
        par = re.search(r"--parent (\d+)", cmd)
        rows.append((int(pid), int(seat.group(1)) if seat else -1, int(par.group(1)) if par else -1))
    return rows


def wait_for(cond, s, step=0.5):
    t = time.time()
    while time.time() - t < s:
        v = cond()
        if v:
            return v
        time.sleep(step)
    return None


def game(tag, size, minutes):
    out = REPO / "matches" / ("helper-test-" + tag)
    env = dict(os.environ, BARAI_LANE="armynet", BARAI_ABSENT="1")
    env.pop("BARAI_ARMYNET_WAIT", None)
    log = open(str(out) + ".log", "w")
    return subprocess.Popen([sys.executable, str(REPO / "tools" / "run_match.py"), "--a", "Apexarmynet:lane-armynet",
                             "--b", "Apexarmynet:lane-armynet", "--map", "Comet Catcher Remake 1.8", "--minutes",
                             str(minutes), "--seed", "1", "--speed", "4", "--handicap", "50,50", "--sides",
                             "Armada,Armada", "--ai-option", "armynet=" + size, "--ai-option-b", "armynet=" + size,
                             "--out", str(out)], cwd=str(REPO), env=env, stdout=log, stderr=subprocess.STDOUT), out


def infolog(out):
    """the game's infolog and the bots' own logs, read right after the game (the lane reuses its log names)"""
    text = ""
    for p in list(out.rglob("infolog.txt")) + list(out.rglob("apex-t*.log")) + sorted(AIDIR.glob("apex-t*.log")):
        text += p.read_text(errors="replace")
    return text


def main(a):
    import mp_archive
    from seatlock import take_seat
    pkg = Path(a[0]).resolve()
    size = a[a.index("--size") + 1] if "--size" in a else "1.6M"
    if mp_archive.his_game_running():
        print("his game is running: not testing")
        return 2
    if helpers():
        print("a helper is already running for this lane: not testing over it")
        return 2
    launch = AIDIR / "armynet-launch.txt"
    AIDIR.mkdir(parents=True, exist_ok=True)
    launch.write_text("\n".join([str(pkg / "armynet.exe"), "--models", str(pkg / "models.txt")] + FLAGS) + "\n")
    res = {}
    try:
        # A: launch, relaunch, game end
        p, out = game("a", size, 5)
        two = wait_for(lambda: len(helpers()) == 2 and helpers(), 240)
        res["launch: both seats start a helper"] = bool(two)
        if two:
            pid, seat, _ = two[0]
            time.sleep(20)
            subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True)
            back = wait_for(lambda: [h for h in helpers() if h[1] == seat and h[0] != pid], 60)
            res["relaunch: seat %d gets a new helper after its helper is killed" % seat] = bool(back)
        p.wait()
        t_end = time.time()
        gone = wait_for(lambda: not helpers() or None, 15) is None and not helpers()
        res["game end: no helper left (%.1f s after the match ended)" % (time.time() - t_end)] = not helpers()
        log = infolog(out)
        res["log: 2 launches started"] = len(re.findall(r"armynet t=\d+ launch started", log)) >= 2
        res["log: relaunch line"] = "helper relaunch 1 of 3" in log
        logs = sorted(out.rglob("serve*.log")) or sorted(AIDIR.glob("armynet-t*/serve*.log"))
        res["helper logs name the model %s" % size] = any(("model %s" % size) in f.read_text(errors="replace")
                                                          for f in logs)

        # B: stand-aside, then the engine killed
        seat1 = AIDIR / "armynet-t1"
        seat1.mkdir(parents=True, exist_ok=True)
        hold = take_seat(seat1)
        p, out = game("b", size, 5)
        one = wait_for(lambda: len(helpers()) >= 1 and helpers(), 240)
        time.sleep(15)
        hs = helpers()
        res["stand-aside: only seat 0 has a helper (%s)" % [h[1] for h in hs]] = [h[1] for h in hs] == [0]
        if hs:
            engine = hs[0][2]
            subprocess.run(["taskkill", "/PID", str(engine), "/F"], capture_output=True)
            t0 = time.time()
            wait_for(lambda: not helpers() or None, 10)
            res["crash: engine killed, its helper gone in %.1f s" % (time.time() - t0)] = not helpers()
        p.wait()
        import ctypes
        ctypes.windll.kernel32.CloseHandle(hold)
        log = infolog(out)
        res["log: seat 1 stood aside"] = "already holds this seat: no helper launched" in log
    finally:
        launch.unlink(missing_ok=True)
    left = helpers()
    res["no helper left at the end (%d)" % len(left)] = not left
    for k, v in res.items():
        print("%s  %s" % ("PASS" if v else "FAIL", k), flush=True)
    return 0 if all(res.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
