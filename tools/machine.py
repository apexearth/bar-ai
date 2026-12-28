"""The machine's gates: is his game running, is there memory for one more engine, how many engines run.

A lobby game runs inside the lobby's spring.exe, so no single process tells it apart. Any of these counts as his
game: a zero-byte demo under 3 h old (the demo is created at game start, written at its end), the install's
infolog showing game frames in the last 2 minutes, or a spring.exe that is not the menu. On any error: assume he is.
"""
from pathlib import Path
import ctypes
import re
import subprocess
import sys
import time

import bar_env


MAC = sys.platform == "darwin"   # the Mac records too; he does not play there


IGNORED = Path("G:/bar-ai-archive/ignored-games.txt")     # recordings of games he said to work through, one a line; only by his word, and only that game


def _open_demos():
    return [p.name for p in (bar_env.load().data / "demos").glob("*.sdfz") if p.stat().st_size == 0 and time.time() - p.stat().st_mtime < 3 * 3600]


def his_game_running(strict=False):
    """Seen twice, 3 s apart: a watch game's engine that is closing has lost its command line for a moment and looked
    like his online game (12-22, it stopped a test game)."""
    if MAC or not _his_game_seen():
        return False
    if not strict and IGNORED.exists():      # strict: for changing files his game may be using (lane latest)
        on = _open_demos()
        if on and set(on) <= set(IGNORED.read_text("utf-8").splitlines()):
            return False
    time.sleep(3)
    return _his_game_seen()


def _his_game_seen():
    try:
        env = bar_env.load()
        for p in (env.data / "demos").glob("*.sdfz"):
            s = p.stat()
            if s.st_size == 0 and time.time() - s.st_mtime < 3 * 3600:
                return True
        log = env.data / "infolog.txt"
        if log.exists() and time.time() - log.stat().st_mtime < 120:
            with open(log, "rb") as f:
                f.seek(max(0, log.stat().st_size - 8192))
                tags = re.findall(rb"\]\[f=(-?\d{6,7})\]", f.read())
            if tags and tags[-1] != b"-000001":
                return True
        out = subprocess.run(["powershell", "-NoProfile", "-Command",
                              "(Get-CimInstance Win32_Process -Filter \"Name='spring.exe'\" | "
                              "Where-Object { $_.CommandLine -notmatch '--menu' -and "
                              "$_.CommandLine -notmatch 'bar-ai[a-z0-9-]*.matches' } | Measure-Object).Count"],   # his watch games (bar-ai dashboard) are not online play
                             capture_output=True, text=True, timeout=30).stdout.strip()
        return out not in ("", "0")
    except (OSError, subprocess.SubprocessError):
        return True


class _MS(ctypes.Structure):
    _fields_ = [("len", ctypes.c_ulong), ("load", ctypes.c_ulong), ("totPhys", ctypes.c_ulonglong),
                ("availPhys", ctypes.c_ulonglong), ("totPage", ctypes.c_ulonglong),
                ("availPage", ctypes.c_ulonglong), ("totVirt", ctypes.c_ulonglong),
                ("availVirt", ctypes.c_ulonglong), ("availExt", ctypes.c_ulonglong)]


def memory_gb():
    """(free RAM, commit left: RAM + paging file) in GB. On the Mac both are free + inactive pages."""
    if MAC:
        out = subprocess.run(["vm_stat"], capture_output=True, text=True).stdout
        page = int(re.search(r"page size of (\d+)", out).group(1))
        pages = sum(int(n) for n in re.findall(r"Pages (?:free|inactive|speculative):\s+(\d+)", out))
        return (pages * page / 2 ** 30,) * 2
    m = _MS()
    m.len = ctypes.sizeof(_MS)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.availPhys / 2 ** 30, m.availPage / 2 ** 30


def engines_running():
    """Every headless engine on the machine, ours or anyone's."""
    if MAC:
        r = subprocess.run(["pgrep", "-x", "spring-headless"], capture_output=True, text=True)
        return len(r.stdout.split())
    r = subprocess.run(["tasklist", "/FI", "IMAGENAME eq spring-headless.exe", "/NH"], capture_output=True, text=True)
    return r.stdout.count("spring-headless.exe")


if __name__ == "__main__":
    print("his game:", his_game_running(), " memory free/commit GB: %.1f %.1f" % memory_gb(),
          " headless engines:", engines_running())
