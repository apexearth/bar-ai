#!/usr/bin/env python3
"""Where the main thread of a headless engine of ours spends its time: its place in the code, looked at some thousand times. (12-26; Windows)

    python tools/where_time.py <part of the engine's command line> [--seconds 15] [--top 25]

The thread that used the most processor time since the start is taken as the main one. Each look stops it for some microseconds, reads where it is and,
from the stack, the first places of other modules above it. Printed: share by module, the busiest spots (module + offset, 64 bytes each), and how much
processor time the thread had: a share near 1.0 of a core with a few busiest spots is waiting in a circle, not work.
Only engines whose command line has bar-ai-archive in it: never his game."""
import ctypes as C
import subprocess
import sys
import time
from collections import Counter
from ctypes import wintypes as W

K, P = C.WinDLL("kernel32", use_last_error=True), C.WinDLL("psapi", use_last_error=True)
K.OpenProcess.restype = K.OpenThread.restype = K.CreateToolhelp32Snapshot.restype = W.HANDLE
for f in (K.CloseHandle, K.SuspendThread, K.ResumeThread):
    f.argtypes = [W.HANDLE]
K.GetThreadContext.argtypes = [W.HANDLE, C.c_void_p]
K.ReadProcessMemory.argtypes = [W.HANDLE, C.c_void_p, C.c_void_p, C.c_size_t, C.c_void_p]
K.GetThreadTimes.argtypes = [W.HANDLE] + [C.c_void_p] * 4
K.Thread32First.argtypes = K.Thread32Next.argtypes = [W.HANDLE, C.c_void_p]
P.EnumProcessModulesEx.argtypes = [W.HANDLE, C.c_void_p, W.DWORD, C.c_void_p, W.DWORD]
P.GetModuleInformation.argtypes = [W.HANDLE, W.HMODULE, C.c_void_p, W.DWORD]
P.GetModuleBaseNameW.argtypes = [W.HANDLE, W.HMODULE, W.LPWSTR, W.DWORD]


class Entry(C.Structure):
    _fields_ = [("size", W.DWORD), ("usage", W.DWORD), ("tid", W.DWORD), ("pid", W.DWORD), ("a", W.LONG), ("b", W.LONG), ("c", W.DWORD)]


class Info(C.Structure):
    _fields_ = [("base", C.c_void_p), ("size", W.DWORD), ("entry", C.c_void_p)]


def engine(tag):
    q = ("Get-CimInstance Win32_Process -Filter \"Name='spring-headless.exe'\" | ForEach-Object { $_.ProcessId.ToString() + ' ' + $_.CommandLine }")
    for ln in subprocess.run(["powershell", "-NoProfile", "-Command", q], capture_output=True, text=True).stdout.splitlines():
        if tag in ln and "bar-ai-archive" in ln:
            return int(ln.split(" ", 1)[0])
    sys.exit("no engine of ours with %r in its command line" % tag)


def spent(h):
    t = [C.c_ulonglong() for _ in range(4)]
    K.GetThreadTimes(h, *[C.byref(x) for x in t])
    return (t[2].value + t[3].value) / 1e7


def main():
    a = sys.argv[1:]
    if not a:
        sys.exit(__doc__)
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    secs, top, pid = opt("--seconds", 15.0), opt("--top", 25), engine(a[0])
    proc = K.OpenProcess(0x0410, False, pid)
    snap, e, th = K.CreateToolhelp32Snapshot(4, 0), Entry(), []
    e.size = C.sizeof(Entry)
    ok = K.Thread32First(snap, C.byref(e))
    while ok:
        if e.pid == pid:
            h = K.OpenThread(0x0002 | 0x0008 | 0x0040, False, e.tid)      # suspend, read its context, read its times
            if h:
                th.append((spent(h), h))
        ok = K.Thread32Next(snap, C.byref(e))
    K.CloseHandle(snap)
    main_thread = max(th, key=lambda x: x[0])[1]
    mods, need = (W.HMODULE * 1024)(), W.DWORD()
    P.EnumProcessModulesEx(proc, mods, C.sizeof(mods), C.byref(need), 3)
    M = []
    for m in mods[:need.value // C.sizeof(W.HMODULE)]:
        i, name = Info(), C.create_unicode_buffer(260)
        P.GetModuleInformation(proc, m, C.byref(i), C.sizeof(i))
        P.GetModuleBaseNameW(proc, m, name, 260)
        M.append((i.base, i.base + i.size, name.value))

    def where(ip):
        for lo, hi, n in M:
            if lo <= ip < hi:
                return n, ip - lo
        return "?", 0
    raw = C.create_string_buffer(1232 + 16)      # CONTEXT of x64, on a 16-byte boundary
    ctx = (C.addressof(raw) + 15) & ~15
    stack = (C.c_ulonglong * 512)()
    by, spots, above, n = Counter(), Counter(), Counter(), 0
    t0, c0 = time.perf_counter(), spent(main_thread)
    while time.perf_counter() - t0 < secs:
        C.c_uint32.from_address(ctx + 0x30).value = 0x100001      # control registers only
        if K.SuspendThread(main_thread) == 0xFFFFFFFF:
            break
        good = K.GetThreadContext(main_thread, ctx)
        sp, ip = C.c_uint64.from_address(ctx + 0x98).value, C.c_uint64.from_address(ctx + 0xF8).value
        if good:
            K.ReadProcessMemory(proc, sp, stack, C.sizeof(stack), None)
        K.ResumeThread(main_thread)
        if good:
            m, o = where(ip)
            n += 1
            by[m] += 1
            spots[m, o & ~63] += 1
            up = [x for x in (where(v) for v in stack if v > 65536) if x[0] not in ("?", m)][:1]
            if up:
                above[m, up[0][0], up[0][1] & ~63] += 1
        time.sleep(0.002)
    wall = time.perf_counter() - t0
    print("%d looks in %.0f s; the main thread had %.2f of a core" % (n, wall, (spent(main_thread) - c0) / wall))
    print("by module: " + ", ".join("%s %.0f%%" % (k, 100 * v / n) for k, v in by.most_common(8)))
    print("busiest spots:")
    for (m, o), v in spots.most_common(top):
        print("  %5.1f%%  %s+0x%x" % (100 * v / n, m, o))
    print("first other module on the stack:")
    for (m, u, o), v in above.most_common(12):
        print("  %5.1f%%  %s from %s+0x%x" % (100 * v / n, m, u, o))


if __name__ == "__main__":
    main()
