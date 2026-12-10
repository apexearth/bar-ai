#!/usr/bin/env python3
"""Every Own-server seat from one process (his 12-06: eight serves, eight torch contexts on the card he plays on, cost
him most of his frame rate; his idea, one process for all of them). Each seat runs serve.py unchanged in its own thread,
as its own module instance (its own globals, rng, order log, memory), so a seat decides exactly as a separate serve
would; the model is loaded once (netrun._SHARED) and its calls are serialised by one lock.

    python tools/armynet/serve_multi.py --root <Apex version write folder> [--now] [--logs <dir>] <serve.py flags>
    python tools/armynet/serve_multi.py --dirs <seat folder>,<seat folder>,... [--logs <dir>] <serve.py flags>

--root: watch for armynet-t*/ seats whose static file is written after this started (a new game), or with --now whose
state was written in the last 30 s (a game already running). --dirs: exactly these seats (the smoke, serve_replay).
A seat whose serve.py raises is logged and started again while its game still writes states, after 10, 20, 40, 80,
160 s, at most 5 times a game; exit 4 (another server holds the seat) is final, exit 3 (the game ended) waits for the
next game. One log per seat, <logs>/<MMDD-HHMMSS>-<seat>.log, plus this process's own lines on stdout.
"""
import importlib.util
import sys
import threading
import time
import traceback
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
BACKOFF = (10, 20, 40, 80, 160)


class Router:
    """sys.stdout / sys.stderr for every thread: a seat thread's prints go to its own log."""

    def __init__(self, base):
        self.base, self.local = base, threading.local()

    def write(self, s):
        f = getattr(self.local, "f", None)
        return (f or self.base).write(s)

    def flush(self):
        f = getattr(self.local, "f", None)
        (f or self.base).flush()


class Seat:
    def __init__(self, folder, flags, logs):
        self.folder, self.flags, self.logs = folder, flags, logs
        self.thread, self.runs, self.code, self.ended_at, self.static_mt = None, 0, None, None, 0.0

    def start(self):
        self.runs += 1
        self.code, self.ended_at = None, None
        self.static_mt = (self.folder / "armynet_static.txt").stat().st_mtime
        self.thread = threading.Thread(target=self._run, name=self.folder.name, daemon=True)
        self.thread.start()

    def _run(self):
        log = open(self.logs / ("%s-%s.log" % (time.strftime("%m%d-%H%M%S"), self.folder.name)), "w",
                   encoding="utf-8", buffering=1)
        sys.stdout.local.f = log
        try:
            spec = importlib.util.spec_from_file_location("serve_%s_%d" % (self.folder.name.replace("-", "_"),
                                                                           self.runs), HERE / "serve.py")
            mod = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(mod)
            mod.main(["--dir", str(self.folder)] + self.flags)
            self.code = 0
        except SystemExit as e:
            self.code = e.code if isinstance(e.code, int) else 1
        except BaseException:   # one seat's failure stays that seat's
            traceback.print_exc()
            self.code = 1
        finally:
            print("serve_multi: %s ended, code %s" % (self.folder.name, self.code), flush=True)
            sys.stdout.local.f = None
            log.close()
            self.ended_at = time.time()

    def alive(self):
        return self.thread is not None and self.thread.is_alive()


def state_written(folder):
    p = folder / "armynet_state.txt"
    try:
        return p.stat().st_mtime
    except OSError:
        return 0.0


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    own = {"--root": 1, "--dirs": 1, "--logs": 1, "--now": 0}
    flags, i = [], 0
    while i < len(a):
        if a[i] in own:
            i += 1 + own[a[i]]
            continue
        flags.append(a[i])
        i += 1
    logs = Path(opt("--logs", str(HERE.parents[1] / "matches" / "online")))
    logs.mkdir(parents=True, exist_ok=True)
    sys.stdout = Router(sys.stdout)
    sys.stderr = sys.stdout
    fixed = [Path(p) for p in opt("--dirs", "").split(",") if p]
    root = Path(opt("--root", ".")) if not fixed else None
    now_ = "--now" in a
    start = time.time()
    seats = {}
    print("serve_multi: %s, flags %s" % (", ".join(str(p) for p in fixed) if fixed else "watching %s" % root,
                                          " ".join(flags)), flush=True)
    while True:
        for folder in (fixed or sorted(root.glob("armynet-t*"))):
            st = folder / "armynet_static.txt"
            try:
                mt = st.stat().st_mtime
            except OSError:
                continue
            s = seats.get(folder)
            if s is None:
                if not fixed and mt < start and not (now_ and time.time() - state_written(folder) < 30):
                    continue
                s = seats[folder] = Seat(folder, flags, logs)
                s.start()
                print("%s serving %s" % (time.strftime("%H:%M:%S"), folder.name), flush=True)
                continue
            if s.alive():
                continue
            if mt > s.static_mt:   # a new game in this seat folder
                s.runs = 0
                s.start()
                print("%s serving %s (new game)" % (time.strftime("%H:%M:%S"), folder.name), flush=True)
                continue
            if s.code in (0, 3, 4) or s.runs > len(BACKOFF):
                continue
            if state_written(folder) > s.ended_at and time.time() - s.ended_at >= BACKOFF[s.runs - 1]:
                s.start()
                print("%s %s restarted (run %d)" % (time.strftime("%H:%M:%S"), folder.name, s.runs), flush=True)
        if fixed and seats and not any(s.alive() for s in seats.values()):
            return 0
        time.sleep(1)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
