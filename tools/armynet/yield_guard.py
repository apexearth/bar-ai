"""Stop our work within 30 s of his online game starting (the Fable session 11-29: he lagged under our CPU scripts).

    import yield_guard
    yield_guard.start()                 # exit the process (and its pool's workers) when his game starts
    yield_guard.start(on_game=fn)       # or call fn instead (a trainer pauses)

A daemon thread polls mp_archive.his_game_running() every POLL_S; also lowers the process to below-normal priority,
which a multiprocessing pool's workers inherit.
"""
import os
import sys
import threading
import time
from pathlib import Path

POLL_S = 10
_pools = []


def _his_game():
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    import mp_archive
    return mp_archive.his_game_running()


def track(pool):
    """A multiprocessing pool to terminate when his game starts."""
    _pools.append(pool)
    return pool


def set_priority(cls):
    """This process's priority class (0x4000 below normal, 0x40 idle); a pool's workers started after inherit it. The
    handle types must be declared: as plain ints, ctypes passed GetCurrentProcess()'s -1 as a 32-bit value, an invalid
    handle on 64-bit Windows, and the call failed without a word (found 11-30: every job here ran at normal)."""
    if sys.platform != "win32":
        return
    import ctypes
    from ctypes import wintypes
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = wintypes.HANDLE
    k.SetPriorityClass.argtypes = (wintypes.HANDLE, wintypes.DWORD)
    k.SetPriorityClass.restype = wintypes.BOOL
    if not k.SetPriorityClass(k.GetCurrentProcess(), cls):
        print("yield_guard: priority not set (error %d)" % ctypes.GetLastError(), flush=True)


def start(on_game=None, priority=0x4000):
    set_priority(priority)

    def run():
        while True:
            try:
                playing = _his_game()
            except Exception:  # noqa: BLE001
                playing = False
            if playing:
                if on_game is not None:
                    on_game()
                else:
                    print("his game started: stopping", flush=True)
                    for p in _pools:
                        try:
                            p.terminate()
                        except Exception:  # noqa: BLE001
                            pass
                    os._exit(3)
            time.sleep(POLL_S)
    threading.Thread(target=run, daemon=True).start()
