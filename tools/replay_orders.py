#!/usr/bin/env python3
"""Play a replay headless and record every order, every unit, what each side could see.

    python tools/replay_orders.py one <demo.sdfz> <out_dir> [max_game_minutes]
    python tools/replay_orders.py batch [--workers 2] [--minutes 10] [--limit N] [--list names.txt] [--count]
        the downloaded public demos with no recording yet, into the recordings folder, newest first

On the Mac set BAR_DATA (its BAR data folder), BAR_PUBLIC (demos/, data/, manifest.jsonl, recordings/), RECORD_ENGINES.

The widget (tools/replay_orders_widget.lua) writes orders.txt, gzipped to orders.txt.gz:
    V 4 mapX mapZ
    M wind_min wind_max tidal water_damage gravity max_units   (an order aimed at a feature: max_units + its id)
    O frame fid name x z metal energy    a feature (tree, rock, wreck) and what reclaiming it gives; map ones at 0 (V 4)
    P frame fid                          that feature is gone                                              (V 4)
    DH id name class <stat names>    the field names of the D lines (V 3; V 2 had: metal hp speed range ground_dps
                                     aa_dps sight radar jam)
    D defid name class <stats>       every unit type's stats as this game has them (mods and randomized stats too)
    B defid opt opt ...              what each builder can build
    A allyteam...            (the order of the sight bits in U)
    T team allyteam isAI
    S i x z                  (metal spots)
    H step h h h ...         (ground height every `step` elmos, rows of x)
    C frame team uid defid cmdid mods x z p1,p2,...(up to 8; 4 before 12-20 15:00)   mods: s shift c ctrl a alt m meta r right-click
         a build order has cmdid = -defid of what to build and p = x,y,z,facing
    U frame uid defid team x z vx vz health_frac build sight cmdid tx tz
         every 10 frames for mobile units, every 300 for buildings; sight: 2 bits per allyteam in A order
         (1 in sight, 2 on radar); cmdid/tx/tz: the unit's current order and where it points
    K frame uid defid team x z attacker attackerdef attackerteam    (death)
    F frame uid defid team x z   (finished)   G frame uid newteam oldteam   (given)
    X frame attacker victim damage   (summed over the 10 frames before frame)
    N frame uid defid team x z progress      every building under construction, every second
    R frame team  metal: current storage pull income expense, energy: the same    every second
    Q frame uid n item...    a builder's or lab's queue when it changed (n its length; items cmdid,x,z for a place,
                             cmdid,u<uid> for a unit target, cmdid alone otherwise; at most 40)    (V 4)
    QR frame uid item...     what a remove order took out of that unit's queue                     (V 4)
    W frame winners

Only a clean engine shutdown keeps a recording. Batch waits while his game runs and stops an engine when one starts.
"""
import gzip
import json
import os
import shutil
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import machine  # noqa: E402

TOOLS = Path(__file__).resolve().parent
PUBLIC = Path(os.environ.get("BAR_PUBLIC", "G:/bar-ai-archive/public-replays"))   # the Mac sets its own
ENGINE_LIMIT = int(os.environ.get("RECORD_ENGINES", 4))   # every headless engine on the machine counts
GAME_GB = 7.0        # one engine at its worst
RESERVE_GB = float(os.environ.get("RECORD_RESERVE_GB", 12))   # left for him
EXE = "spring-headless.exe" if os.name == "nt" else "spring-headless"
_launch = threading.Lock()
_port_lock = threading.Lock()
_port = [8600 + os.getpid() % 50 * 4]


def demo_engine(demo):
    """The engine version in the demo's header (a replay plays only on its own engine)."""
    with gzip.open(demo, "rb") as f:
        head = f.read(16 + 8 + 256)
    return head[24:24 + 256].split(b"\x00", 1)[0].decode("ascii", "replace").split()[0]


def headless_for(env, demo):
    exes = sorted((env.data / "engine").glob("*%s*/%s" % (demo_engine(demo), EXE)))
    return exes[0] if exes else None


def run(demo, out, max_min=1e6, timeout=5400, yield_to_him=True, on_start=None):
    """Returns (wall seconds, gz bytes or None)."""
    env = bar_env.load()
    extra = PUBLIC / "data"
    datadir = str(env.data) + (os.pathsep + str(extra) if extra.exists() else "")
    out = Path(out).resolve()   # the engine runs in wd: a relative write dir would resolve inside itself
    exe = headless_for(env, demo)
    if exe is None:
        print("no engine %s for %s" % (demo_engine(demo), demo), flush=True)
        return 0, None
    wd = out / "wd"
    shutil.rmtree(wd, ignore_errors=True)    # a killed run leaves its work dir
    (wd / "LuaUI" / "Widgets").mkdir(parents=True, exist_ok=True)
    cfg = wd / "LuaUI" / "Config"
    cfg.mkdir(parents=True, exist_ok=True)
    shutil.copy2(TOOLS / "replay_orders_widget.lua", wd / "LuaUI" / "Widgets" / "replay_orders_widget.lua")
    shutil.copy2(TOOLS / "headless.cfg", wd / "run.cfg")
    with _port_lock:
        _port[0] += 1
        port = 8600 + _port[0] % 200
    with open(wd / "run.cfg", "a") as c:
        c.write("\nHostPortDefault = %d\n" % port)
    (cfg / "orders_maxframe.txt").write_text(str(int(max_min * 60 * 30)))
    cmd = [str(exe), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(Path(demo).resolve())]
    t0 = time.time()
    stopped = False
    with open(wd / "stdout.txt", "w") as so:
        # below normal: it still uses whatever is idle, and gives way to anything else
        proc = subprocess.Popen(cmd, cwd=str(wd), stdout=so, stderr=subprocess.STDOUT,
                                env={**os.environ, "SPRING_DATADIR": datadir},
                                creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0),
                                preexec_fn=(lambda: os.nice(10)) if os.name != "nt" else None)
        if on_start is not None:
            on_start()
        checked = t0
        while proc.poll() is None:
            time.sleep(3)
            if time.time() - t0 > timeout:
                print("timeout", demo, flush=True)
                proc.kill()
            elif yield_to_him and time.time() - checked > 30:
                checked = time.time()
                if machine.his_game_running():
                    print("his game started: stopped", demo, flush=True)
                    proc.kill()
                    stopped = True
        proc.wait()
    src = cfg / "orders.txt"
    size = None
    text = (wd / "stdout.txt").read_text(encoding="utf-8", errors="replace") if (wd / "stdout.txt").exists() else ""
    # an engine killed from outside, or one that stopped on an error, leaves half a game that reads as done
    clean = "SpringApp::Kill" in text and "[ExitSpringProcess]" not in text
    if "Turned off the user widget" in text:     # the game stopped the recorder: only the start is there (12-23)
        clean = False
        print("the game turned the recorder off", flush=True)
    if not clean and not stopped:
        print("not a clean end: not kept", demo, flush=True)
    if not stopped and clean and src.exists() and src.stat().st_size > 0:
        with open(src, "rb") as fi, gzip.open(out / "orders.txt.gz", "wb", compresslevel=6) as fo:
            shutil.copyfileobj(fi, fo)
        size = (out / "orders.txt.gz").stat().st_size
    (out / "stdout.log").write_text(
        "\n".join(ln for ln in text.splitlines() if "replay_orders_widget" in ln or "order capture" in ln or "DESYNC" in ln)
        + "\n----\n" + text[-100000:], encoding="utf-8")
    shutil.rmtree(wd, ignore_errors=True)
    return round(time.time() - t0), size


VERSION = 4    # the widget's V line; an older recording is made again


def version(path):
    try:
        with gzip.open(path, "rt") as f:
            v = f.readline().split()
        return int(v[1]) if v and v[0] == "V" else 0
    except (OSError, ValueError, IndexError):
        return 0


def todo_demos(only=None):
    """Downloaded demos of games in the manifest with no current recording, on an engine we have: team games
    first (the AI plays mostly team games), newest first within each."""
    env = bar_env.load()
    keep = {}
    with open(PUBLIC / "manifest.jsonl", encoding="utf-8") as f:
        for ln in f:
            try:
                r = json.loads(ln)
            except ValueError:
                continue
            if r.get("file") and r.get("keep", True):
                keep[r["file"]] = r.get("preset")
    rec = PUBLIC / "recordings"
    demos = [d for d in (PUBLIC / "demos").glob("*.sdfz") if d.name in keep and (only is None or d.name in only)
             and version(rec / d.stem / "orders.txt.gz") < VERSION and headless_for(env, d)]
    demos.sort(key=lambda d: d.name, reverse=True)
    return sorted(demos, key=lambda d: keep[d.name] != "team")


def gate():
    """Wait until his game is not running, memory fits one more engine, and fewer than ENGINE_LIMIT run."""
    said = ""
    while True:
        free, commit = machine.memory_gb()
        why = ("his game is running" if machine.his_game_running() else
               "memory %.1f GB free" % free if free < GAME_GB + RESERVE_GB else
               "commit %.1f GB left" % commit if commit < GAME_GB + RESERVE_GB else
               "engines at the limit" if machine.engines_running() >= ENGINE_LIMIT else "")
        if not why:
            return
        if why != said:
            print("waiting:", why, flush=True)
            said = why
        time.sleep(60 if "his game" in why else 10)


def batch(todo, workers, minutes):
    rec = PUBLIC / "recordings"
    print("%d demos to record, %d workers, first %s minutes" % (len(todo), workers, minutes), flush=True)

    def one(demo):
        if version(rec / demo.stem / "orders.txt.gz") >= VERSION:   # the other machine got to it first
            return
        for _ in range(20):
            _launch.acquire()
            held = [True]

            def started():
                if held[0]:     # the engine exists now, so the next worker's count sees it
                    held[0] = False
                    _launch.release()
            try:
                gate()
                wall, size = run(demo, rec / demo.stem, max_min=minutes, on_start=started)
            finally:
                started()
            print("%s wall %ss gz %s" % (demo.stem, wall, size), flush=True)
            if size or not machine.his_game_running():
                return

    with ThreadPoolExecutor(workers) as ex:
        list(ex.map(one, todo))


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    if a[:1] == ["one"] and len(a) >= 3:
        print("wall_s %s gz bytes %s" % run(a[1], a[2], float(a[3]) if len(a) > 3 else 1e6))
    elif a[:1] == ["batch"]:
        only = set(Path(opt("--list", "")).read_text().splitlines()) - {""} if "--list" in a else None
        todo = todo_demos(only)
        if "--limit" in a:
            todo = todo[:opt("--limit", 0)]
        if "--count" in a:
            print(len(todo), "demos to record")
        else:
            batch(todo, opt("--workers", 2), opt("--minutes", 1e6))
    else:
        print(__doc__)
        raise SystemExit(1)
