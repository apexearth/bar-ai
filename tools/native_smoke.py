#!/usr/bin/env python3
"""One short headless game with the native AI, to see it load, read, give orders and not crash.

    python tools/native_smoke.py [--minutes 7] [--map "Comet Catcher Remake 1.8"] [--no-test-orders] [--speed 1] [--duel]
        -> G:/bar-ai-archive/native-smoke/<stamp>/ : script.txt, infolog.txt, the demo, dumps/team<t>_f<frame>.bla

Teams: 0 and 1 BARLearned on ally team 0 (test orders on, View dumps every minute), 2 NullAI on ally team 1 (idle).
--duel: BARLearned against BARLearned instead, the network giving every order on both sides (no test orders).
--duel runs only on a common 1v1 map (ONE_V_ONE) unless --any-map is given.
The game runs at normal speed and does not wait for the AI (sync=0), as in a game he plays. With sync=1 every order
reached the units about 29 frames late at any speed (12-22), so the AI saw an idle commander and an empty queue.
Watch it after with bar-ai's viewer: python ../bar-ai/tools/gameview.py --root G:/bar-ai-archive/native-smoke --port 8770
Runs one engine, only when his game is not running and more than 14 GB is free; stops only the engine it started.
"""
import gzip
import struct
import json
import os
import re
import shutil
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import machine  # noqa: E402

TOOLS = Path(__file__).resolve().parent
ROOT = Path("G:/bar-ai-archive/native-smoke")
GAME = "Beyond All Reason $VERSION"     # the install's BAR.sdd checkout
# 1v1 maps most played in the recorded 1v1 games (views, 12-21); a duel runs on one of these unless --any-map
SIDE = "Armada"      # memo_test (12-22): the faction of the game it replays
STARTS = None        # and [(x, z) per team]: its start positions (StartPosType 3), else start boxes
FOE = None           # a duel's other side: None itself, else a BARb difficulty, "easy" / "medium" / "hard" (vs_barb.py, 12-23)
SEAT = 0             # with FOE: the side ours plays, 0 or 1
EACH = 1             # with FOE: players a side, every one its own AI (12-24: 2 and up are team games, no dumps)
AI_VERSION = "0.1"    # --version: a BARLearned version folder (native_deploy --version), e.g. one under test
ONE_V_ONE = ["Comet Catcher Remake 1.8", "Isidis crack 1.1", "Feast of Hades 1.0.1", "Canis River v1.4"]
FREE_GB = 14.0


# a test game's speed, and the processor threads per decision that keep the AI's thinking, in game time, near a
# real-time game's (about 5 frames from look to order at speed 1 on one thread). Checked in every game: think_note
SPEED, CORES, LATE = 2, 4, 7


def think_note(text):
    """How long the AI's looks took in game frames, and a warning if it thought later than in a real-time game."""
    got = [(float(a), int(b)) for a, b in re.findall(r"look to answer ([\d.]+) frames, most (\d+)", text)]
    if not got:
        return "look to answer: not in the log (an older AI build)"
    mean = max(a for a, _ in got[-2:])
    return "look to answer %.1f frames, most %d%s" % (mean, max(b for _, b in got),
                                                      "  WARNING: too late, the game ran too fast for the AI" if mean > LATE else "")


def script(map_name, minutes, dumps, dump_dir, test_orders, speed, duel=False):
    def section(name, body, pad="\t"):
        lines = [pad + "[%s]" % name, pad + "{"]
        for k, v in body.items():
            lines += section(k, v, pad + "\t") if isinstance(v, dict) else [pad + "\t%s=%s;" % (k, v)]
        return lines + [pad + "}"]
    opts = {"dump_frames": ",".join(str(f) for f in dumps), "dump_dir": dump_dir.as_posix(),
            "test_orders": 1 if test_orders else 0, "sync": 0, "pace": os.environ.get("BL_PACE", "2"), "think_cores": CORES}
    body = ["\tMapName=%s;" % map_name, "\tGameType=%s;" % GAME, "\tStartPosType=%d;" % (3 if STARTS else 2), "\tGameStartDelay=0;",
            "\tIsHost=1;", "\tHostIP=127.0.0.1;", "\tHostPort=0;", "\tNumPlayers=1;", "\tNumUsers=1;",
            "\tMyPlayerName=SmokeHost;", "\tRecordDemo=1;", "\tFixedRNGSeed=1;"]
    body += section("PLAYER0", {"Name": "SmokeHost", "Spectator": 1})
    seats = [("BARLearned", AI_VERSION, 0, opts), ("BARLearned", AI_VERSION, 0, opts), ("NullAI", "0.1", 1, None)]
    if duel:
        seats = [("BARLearned", AI_VERSION, 0, opts), ("BARLearned", AI_VERSION, 1, opts)]
        if FOE:
            seats[1 - SEAT] = ("BARb", "stable", 1 - SEAT, {"profile": FOE})
            seats = [s for s in seats for _ in range(EACH)]
    for t, (short, ver, ally, o) in enumerate(seats):
        ai = {"Name": "%s_%d" % (short, t), "ShortName": short, "Version": ver, "Team": t, "Host": 0}
        if o:
            ai["OPTIONS"] = o
        body += section("AI%d" % t, ai)
        body += section("TEAM%d" % t, {"TeamLeader": 0, "AllyTeam": ally, "RGBColor": "0.9 0.2 0.2" if ally else
                                       "0.2 0.4 0.9", "Side": SIDE, "Handicap": 0,
                                       **({"StartPosX": int(STARTS[t][0]), "StartPosZ": int(STARTS[t][1])} if STARTS else {})})
    for a, (l, r) in enumerate(((0.0, 0.25), (0.75, 1.0))):
        body += section("ALLYTEAM%d" % a, {"NumAllies": 0, "StartRectTop": 0.0, "StartRectBottom": 1.0,
                                           "StartRectLeft": l, "StartRectRight": r})
    # dev_combatlog / dev_stats: the installed game's dev gadgets log units, builds and deaths for the game viewer
    # (bar-ai's tools/gameview.py); without those gadgets the keys do nothing
    body += section("MODOPTIONS", {"MinSpeed": speed, "MaxSpeed": speed, "maxunits": 2000,
                                   "debugcommands": "%d:quitforce" % (minutes * 60 * 30),
                                   "dev_combatlog": 1, "dev_stats": 1})
    return "[GAME]\n{\n" + "\n".join(body) + "\n}\n"


CUT = []      # engines stopped because his game started: those games are played again (train_watch)


def gate():
    """None when one engine may start now, else why not."""
    if machine.his_game_running():
        return "his game is running"
    free, commit = machine.memory_gb()
    if free < FREE_GB or commit < 12:     # 12-23: 7 let a test game start beside his watch game; memory ran out and training died
        return "memory: %.1f GB free, %.1f GB commit left" % (free, commit)
    return None


def outcome(demo):
    """(winning sides, last frame) from the replay file: its header, then the winners after the recorded packets.
    No winners: the game stopped on time. (12-22: every game was written down as a draw.)"""
    with gzip.open(demo, "rb") as fh:
        b = fh.read()
    head = struct.unpack_from("<i", b, 20)[0]
    script_n, stream_n = struct.unpack_from("<2i", b, 304)
    seconds, n = struct.unpack_from("<i", b, 312)[0], struct.unpack_from("<i", b, 348)[0]
    at = head + script_n + stream_n
    return [w for w in b[at:at + n]] if 0 < n < 32 else [], seconds * 30


def check(log_text, dumps_dir, dumps, test_orders=True):
    """(ok, notes) from the infolog and the dump files."""
    notes, ok = [], True
    starts = re.findall(r"\[BARLearned\] start at frame (\d+)[^\n]*", log_text)
    notes.append("AI start lines: %d %s" % (len(starts), starts[:2]))
    ok &= len(starts) == (EACH if FOE else 2)
    for pat in (r"Error[^\n]*Skirmish[^\n]*", r"[^\n]*BARLearned[^\n]*fail[^\n]*", r"[^\n]*[Ee]xception[^\n]*",
                r"\[ExitSpringProcess\][^\n]*", r"[^\n]*SkirmishAI[^\n]*(?:died|disabled)[^\n]*",
                r"[^\n]*Unhandled net msg[^\n]*"):     # a command the server dropped after the AI was told 0
        hits = re.findall(pat, log_text)
        if hits:
            ok = False
            notes.append("found: %s" % hits[:3])
    frames = [int(f) for f in re.findall(r"\[f=(\d{7})\]", log_text)]
    notes.append("last frame logged: %s" % (max(frames) if frames else None))
    notes.append("clean exit: %s" % ("SpringApp::Kill" in log_text))
    tests = re.findall(r"\[BARLearned\] test order[^\n]*", log_text)
    # code -100: the writer saw the game blocks that build type here (the wind turbine on a low-wind map), expected
    blocked = sum("code -100" in t for t in tests)
    lost = sum("taken 0" in t and "code -100" not in t for t in tests)
    notes.append("test orders logged: %d, not taken: %d, blocked by the game: %d" % (len(tests), lost, blocked))
    ok &= (len(tests) > 0 or not test_orders) and lost == 0
    orders = re.findall(r"\[BARLearned\] order f[^\n]*", log_text)
    notes.append("network orders: %d taken, %d refused" % (sum("taken" in o for o in orders),
                                                          sum("refused" in o for o in orders)))
    notes += re.findall(r"\[BARLearned\] (?:release|NETWORK NOT LOADED)[^\n]*", log_text)
    have = sorted(p.name for p in dumps_dir.glob("*.bla"))
    want = ["team%d_f%d.bla" % (t, f) for t in ((SEAT,) if FOE else (0, 1)) for f in dumps]
    lost = [w for w in want if w not in have]
    notes.append("dumps: %d of %d%s" % (len(want) - len(lost), len(want), (" missing %s" % lost) if lost else ""))
    ok &= not lost
    return ok, notes


def run(minutes=7, map_name="Comet Catcher Remake 1.8", test_orders=True, speed=SPEED, out=None, duel=False):
    test_orders = test_orders and not duel
    why = gate()
    if why:
        raise SystemExit("not starting: " + why)
    env = bar_env.load()
    out = Path(out) if out else ROOT / datetime.now().strftime("%Y%m%d-%H%M%S")
    wd, dumps_dir = out / "wd", out / "dumps"
    wd.mkdir(parents=True, exist_ok=True)
    dumps_dir.mkdir(parents=True, exist_ok=True)
    dumps = [f for f in range(1800, minutes * 1800 + 1, 1800)] if EACH == 1 else []
    (out / "script.txt").write_text(script(map_name, minutes, dumps, dumps_dir, test_orders, speed, duel))
    shutil.copy2(TOOLS / "headless.cfg", wd / "run.cfg")
    cmd = [str(env.headless), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(out / "script.txt")]
    print("engines running before:", machine.engines_running(), flush=True)
    t0 = time.time()
    with open(out / "stdout.txt", "w") as so:
        proc = subprocess.Popen(cmd, cwd=str(env.engine_dir), stdout=so, stderr=subprocess.STDOUT,
                                env={**os.environ, "SPRING_DATADIR": str(env.data)},
                                creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
        print("engine pid", proc.pid, "->", out, flush=True)
        while proc.poll() is None:
            time.sleep(5)
            if time.time() - t0 > max(1800, minutes * 90):      # 12-24: a 60 minute game was cut at 53
                print("timeout: stopping pid", proc.pid, flush=True)
                proc.kill()
            elif machine.his_game_running():
                print("his game started: stopping pid", proc.pid, flush=True)
                CUT.append(proc.pid)
                proc.kill()
        proc.wait()
    log = wd / "infolog.txt"
    text = log.read_text("utf-8", errors="replace") if log.exists() else ""
    shutil.copy2(log, out / "infolog.txt") if log.exists() else None
    gl = wd / "barai-gadgets.log"     # the dev gadgets' lines, folded into the infolog as the game viewer expects
    if log.exists() and gl.exists():
        with open(out / "infolog.txt", "a", encoding="utf-8") as fh:
            fh.write(gl.read_text("utf-8", errors="replace"))
    demos = sorted((wd / "demos").glob("*.sdfz")) if (wd / "demos").exists() else []
    for d in demos:
        shutil.copy2(d, out / d.name)
    winners, last = outcome(demos[-1]) if demos and demos[-1].stat().st_size > 400 else ([], 0)     # cut off: an empty recording
    if winners:         # a game won early has no dumps after its end
        dumps = [f for f in dumps if f <= last]
        minutes = round(last / 1800, 1)
    ok, notes = check(text, dumps_dir, dumps, test_orders)
    stopped = not winners and proc.returncode != 0      # cut off (his game, the wall limit, a crash): not a game that ran its time (12-25: one stopped at minute 11 was reported as 30 minutes)
    if stopped:
        ok, minutes = False, round(max(map(int, re.findall(r"\]\[f=0*(\d+)\]", text)), default=0) / 1800, 1)
        notes.insert(0, "STOPPED at minute %s: %s" % (minutes, "his game started" if proc.pid in CUT else "wall limit or crash"))
    if not test_orders and "network loaded" in text and "] order f" not in text:      # 12-23: three games of nobody moving passed
        ok = False
        notes.insert(0, "NO ORDERS: the network never answered; do the model and the AI build fit?")
    notes.insert(0, think_note(text))
    notes.insert(0, "wall %.0f s, exit code %s, demo %s" % (time.time() - t0, proc.returncode,
                                                            demos[-1].name if demos else None))
    seats = [{"shortName": "BARLearned", "version": AI_VERSION}] + [{"shortName": "BARLearned" if duel else "NullAI",
                                                                "version": AI_VERSION if duel else "0.1"}]
    if FOE and duel:
        seats[1 - SEAT] = {"shortName": "BARb", "version": "stable", "profile": FOE}
        seats[SEAT] = {"shortName": "BARLearned", "version": AI_VERSION}
        seats = [s for s in seats for _ in range(EACH)]
    (out / "result.json").write_text(json.dumps({"map": map_name, "teams": seats, "result": {
        "winners": winners, "reason": "gameover" if winners else "stopped" if stopped else "time", "game_minutes": minutes, "valid": ok, "crashed": proc.returncode not in (0,)}}))
    (out / "smoke.txt").write_text(("PASS" if ok else "FAIL") + "\n" + "\n".join(notes) + "\n")
    print("PASS" if ok else "FAIL")
    print("\n".join(notes))
    return out, ok


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    if "-h" in a or "--help" in a:
        print(__doc__)
    elif "--duel" in a and opt("--map", ONE_V_ONE[0]) not in ONE_V_ONE and "--any-map" not in a:
        # 12-21: a duel was run on a big team map; a 1v1 is judged on a map people play 1v1
        raise SystemExit("--duel is a 1v1: use a map common in the 1v1 data (%s), or --any-map"
                         % ", ".join(ONE_V_ONE))
    else:
        AI_VERSION = opt("--version", AI_VERSION)
        run(opt("--minutes", 7), opt("--map", "Comet Catcher Remake 1.8"), "--no-test-orders" not in a,
            opt("--speed", SPEED), opt("--out", "") or None, "--duel" in a)
