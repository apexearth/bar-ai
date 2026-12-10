#!/usr/bin/env python3
"""CPU cost of one army-model decision step (Fable 12-02: a model anyone can run, CPU only). One live step's inputs
from a recording (export_onnx.example_inputs, as serve builds them), resized to the seat's unit count n and the
enemy count k by repeating rows; a step = main graph + force heads (a force per 5 units) + offset, as serve calls them.

    python tools/armynet/cpu_bench.py <model.pt> <dataset.npz> [--onnx <dir>] [--sizes 30:150,100:400,200:1000]
        [--threads 1,4] [--reps 15] [--procs 8 --size 30:150]   (--procs: that many processes at once, threads 1)

Prints parameters, file size, ms per step (median, p90) per runtime x threads x size, and the process's memory.
"""
import os
import statistics
import subprocess
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))


def rss_mb():
    """Peak working set of this process (Windows GetProcessMemoryInfo)."""
    try:
        import ctypes
        from ctypes import wintypes

        class PMC(ctypes.Structure):
            _fields_ = [("cb", wintypes.DWORD), ("PageFaultCount", wintypes.DWORD),
                        ("PeakWorkingSetSize", ctypes.c_size_t), ("WorkingSetSize", ctypes.c_size_t),
                        ("QuotaPeakPagedPoolUsage", ctypes.c_size_t), ("QuotaPagedPoolUsage", ctypes.c_size_t),
                        ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t), ("QuotaNonPagedPoolUsage", ctypes.c_size_t),
                        ("PagefileUsage", ctypes.c_size_t), ("PeakPagefileUsage", ctypes.c_size_t)]
        c = PMC()
        c.cb = ctypes.sizeof(PMC)
        k32 = ctypes.WinDLL("kernel32")
        k32.GetCurrentProcess.restype = wintypes.HANDLE
        k32.K32GetProcessMemoryInfo.argtypes = [wintypes.HANDLE, ctypes.POINTER(PMC), wintypes.DWORD]
        k32.K32GetProcessMemoryInfo(k32.GetCurrentProcess(), ctypes.byref(c), c.cb)
        return c.PeakWorkingSetSize / 2 ** 20
    except Exception:  # noqa: BLE001
        return float("nan")


def resize(x, n):
    reps = -(-n // x.shape[1])
    return np.ascontiguousarray(np.concatenate([x] * reps, 1)[:, :n])


def inputs(npz, n, k):
    from export_onnx import example_inputs
    g, s, t, m, e, em = (v.numpy() for v in example_inputs(npz))
    t, m = resize(t, n), np.ones((1, n), m.dtype)
    e, em = resize(e, k), np.ones((1, k), em.dtype)
    return {"grid": g, "scal": s, "tok": t, "mask": m, "etok": e, "emask": em}


def bench(net, b, reps):
    n = b["tok"].shape[1]
    force = np.array([[i // 5 for i in range(n)]], np.int64)
    ts = []
    for i in range(reps + 2):
        t0 = time.perf_counter()
        o = net.step(b)
        net.forces(o["h"], o["u64"], force)
        cell = np.asarray(o["cells"])[0].argmax(-1)[None]
        net.offset_at(o["h"], o["u64"], cell)
        if i >= 2:
            ts.append(1000 * (time.perf_counter() - t0))
    ts.sort()
    return statistics.median(ts), ts[int(0.9 * (len(ts) - 1))]


def main(a):
    import netrun
    src, npz = a[0], a[1]
    reps = int(a[a.index("--reps") + 1]) if "--reps" in a else 15
    if "--procs" in a:
        procs, size = int(a[a.index("--procs") + 1]), a[a.index("--size") + 1]
        rt = a[a.index("--onnx") + 1] if "--onnx" in a else src
        cmd = [sys.executable, "-u", __file__, rt if rt != src else src, npz, "--one", size, "--reps", str(reps)]
        if rt != src:
            cmd += ["--onnx", rt]
        ps = [subprocess.Popen(cmd, stdout=subprocess.PIPE, text=True) for _ in range(procs)]
        outs = [p.communicate()[0].strip().splitlines()[-1] for p in ps]
        print("%d processes at once, %s, threads 1:" % (procs, size))
        for o in outs:
            print("  ", o)
        return 0
    if "--one" in a:
        n, k = (int(v) for v in a[a.index("--one") + 1].split(":"))
        net = netrun.load(a[a.index("--onnx") + 1], threads=1) if "--onnx" in a else netrun.load(src, cpu=True, threads=1)
        med, p90 = bench(net, inputs(npz, n, k), reps)
        print("%s n%d k%d: median %.1f ms p90 %.1f ms rss %.0f MB" % (net.name, n, k, med, p90, rss_mb()))
        return 0
    if "--parity" in a:
        pt = netrun.load(src, cpu=True, threads=4)
        ox = netrun.load(a[a.index("--onnx") + 1], threads=4)
        for minute in (8.0, 14.0, 20.0, 26.0):
            from export_onnx import example_inputs
            b = {k: v.numpy() for k, v in zip(("grid", "scal", "tok", "mask", "etok", "emask"), example_inputs(npz, minute))}
            o1, o2 = pt.step(b), ox.step(b)
            d = {k: float(np.abs(np.asarray(o1[k], np.float32) - np.asarray(o2[k], np.float32)).max())
                 for k in ("act", "kind", "cells", "value")}
            agree = float(np.mean(np.asarray(o1["cells"]).argmax(-1) == np.asarray(o2["cells"]).argmax(-1)))
            print("minute %.0f units %d enemies %d: max diff %s, cell argmax agree %.3f" % (
                minute, b["tok"].shape[1], b["etok"].shape[1], {k: "%.1e" % v for k, v in d.items()}, agree))
        return 0
    import torch
    sd = torch.load(src, map_location="cpu")
    print("parameters %d, file %.1f MB" % (sum(v.numel() for v in sd.values() if hasattr(v, "numel")),
                                          os.path.getsize(src) / 2 ** 20))
    if "--onnx" in a:
        od = Path(a[a.index("--onnx") + 1])
        print("onnx files %.1f MB" % (sum(p.stat().st_size for p in od.iterdir() if ".onnx" in p.name) / 2 ** 20))
    sizes = [tuple(int(v) for v in s.split(":")) for s in
             (a[a.index("--sizes") + 1] if "--sizes" in a else "30:150,100:400,200:1000").split(",")]
    threads = [int(v) for v in (a[a.index("--threads") + 1] if "--threads" in a else "1,4").split(",")]
    runtimes = [("torch", None)] + ([("onnx", a[a.index("--onnx") + 1])] if "--onnx" in a else [])
    for name, path in runtimes:
        for th in threads:
            net = netrun.load(path, threads=th) if path else netrun.load(src, cpu=True, threads=th)
            for n, k in sizes:
                med, p90 = bench(net, inputs(npz, n, k), reps)
                print("%s threads %d n%d k%d: median %.1f ms p90 %.1f ms rss %.0f MB" % (
                    name, th, n, k, med, p90, rss_mb()), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
