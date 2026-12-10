#!/usr/bin/env python3
"""One replay_dataset build into <out dir>, renamed to <dest> if that differs, then one line: the result and this
process's peak working set and peak commit (Windows). rebuild_gated.py runs it.

    python tools/rebuild_one.py <orders.txt.gz> <out dir> <dest npz>
"""
import ctypes
import ctypes.wintypes as wt
import os
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))


class PMC(ctypes.Structure):
    _fields_ = [("cb", wt.DWORD), ("PageFaultCount", wt.DWORD), ("PeakWorkingSetSize", ctypes.c_size_t),
                ("WorkingSetSize", ctypes.c_size_t), ("QuotaPeakPagedPoolUsage", ctypes.c_size_t),
                ("QuotaPagedPoolUsage", ctypes.c_size_t), ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t),
                ("QuotaNonPagedPoolUsage", ctypes.c_size_t), ("PagefileUsage", ctypes.c_size_t),
                ("PeakPagefileUsage", ctypes.c_size_t)]


def peak_gb():
    c = PMC()
    c.cb = ctypes.sizeof(PMC)
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = wt.HANDLE
    k.K32GetProcessMemoryInfo.argtypes = [wt.HANDLE, ctypes.POINTER(PMC), wt.DWORD]
    k.K32GetProcessMemoryInfo(k.GetCurrentProcess(), ctypes.byref(c), c.cb)
    return c.PeakWorkingSetSize / 2 ** 30, c.PeakPagefileUsage / 2 ** 30


def main(a):
    import replay_dataset
    orders, out, dest = Path(a[0]), Path(a[1]), Path(a[2])
    t0 = time.time()
    try:
        built, n, g, att = replay_dataset.build(orders, out)
        if Path(built) != dest:
            os.replace(built, dest)
        r = "%s decisions %d groups %d" % (dest.name, n, g)
    except Exception as e:
        r = "FAILED %s: %r" % (orders, e)
    ws, cm = peak_gb()
    print("%s; %.0f s, orders %.2f GB, peak working set %.2f GB, peak commit %.2f GB" % (
        r, time.time() - t0, orders.stat().st_size / 2 ** 30, ws, cm), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
