#!/usr/bin/env python3
"""Play captured states to the native army helper (runtime/armynet/native/armynet.exe) through its files, as the game
does: each state written whole into a work folder, the next as soon as the helper answers it; each answer kept as
orders-<frame>.txt (the layout serve_replay.py writes, so --compare and the order counts read both).

    python tools/armynet/native_replay.py --states <capture dir> --out <dir> [--exe <armynet.exe>]
        <the helper's arguments: --model ... --seed 1 and the flags>
    python tools/armynet/native_replay.py --dist <out dir> ... -- <out dir> ...
        (order kind and target-cell frequencies of two sets of runs, and a chi-square test of each)
"""
import os
import shutil
import subprocess
import sys
import time
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def play(a):
    def opt(k, d=None):
        return a[a.index(k) + 1] if k in a else d
    states, out = Path(opt("--states")), Path(opt("--out"))
    exe = Path(opt("--exe", str(ROOT / "runtime/armynet/native/armynet.exe")))
    rest, skip = [], {"--states", "--out", "--exe"}
    i = 0
    while i < len(a):
        if a[i] in skip:
            i += 2
            continue
        rest.append(a[i])
        i += 1
    work = out / "work"
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    shutil.copy(states / "armynet_static.txt", work / "armynet_static.txt")
    files = sorted(states.glob("state-*.txt"))
    p = subprocess.Popen([str(exe), *rest, "--dir", str(work), "--log", str(out / "helper.log")])
    t0, waits = time.time(), []
    try:
        for f in files:
            frame = int(f.stem.split("-")[1])
            # in place, as the bot writes it (ArmyNetBridge: truncate and write); the helper skips a partial read
            (work / "armynet_state.txt").write_bytes(f.read_bytes())
            ts = time.time()
            while True:
                if p.poll() is not None:
                    raise SystemExit("helper exited %s at frame %d" % (p.returncode, frame))
                try:
                    text = (work / "armynet_orders.txt").read_text()
                except OSError:
                    text = ""
                if text.startswith("O ") and int(text.split()[1]) >= frame and text.rstrip().endswith("E"):
                    break
                time.sleep(0.001)
            waits.append(time.time() - ts)
            (out / ("orders-%07d.txt" % frame)).write_text(text, encoding="utf-8")
    finally:
        p.kill()
    waits.sort()
    print("%d states in %.1f s; answer wait median %.1f ms, 95th %.1f ms" % (
        len(files), time.time() - t0, 1000 * waits[len(waits) // 2], 1000 * waits[int(len(waits) * 0.95)]))


def counts(dirs, mapx, mapz):
    kinds, cells, n = Counter(), Counter(), 0
    for d in dirs:
        for f in sorted(Path(d).glob("orders-*.txt")):
            for ln in f.read_text().splitlines():
                p = ln.split(",")
                if len(p) < 2 or ln[0] in "OE":
                    continue
                n += 1
                kinds[p[1]] += 1
                if len(p) == 4:
                    cx = min(max(int(float(p[2]) / mapx * 8), 0), 7)
                    cz = min(max(int(float(p[3]) / mapz * 8), 0), 7)
                    cells[(cx, cz)] += 1
    return n, kinds, cells


def chi2(ca, cb):
    """Two-sample chi-square over the categories both share with an expected count of 5 or more (others pooled)."""
    from scipy.stats import chi2_contingency
    keys = sorted(set(ca) | set(cb))
    na, nb = sum(ca.values()), sum(cb.values())
    big, pa, pb = [], 0, 0
    for k in keys:
        if (ca[k] + cb[k]) * min(na, nb) / (na + nb) >= 5:
            big.append(k)
        else:
            pa, pb = pa + ca[k], pb + cb[k]
    rows = [[ca[k] for k in big] + ([pa] if pa + pb else []), [cb[k] for k in big] + ([pb] if pa + pb else [])]
    if len(rows[0]) < 2:
        return 1.0, len(rows[0])
    return chi2_contingency(rows)[1], len(rows[0])


def dist(a):
    cut = a.index("--")
    A, B = a[:cut], a[cut + 1:]
    static = Path(A[0]) / "work" / "armynet_static.txt"
    v = [ln.split() for ln in static.read_text().splitlines() if ln.startswith("V ")][0]
    mapx, mapz = int(v[2]), int(v[3])
    na, ka, ca = counts(A, mapx, mapz)
    nb, kb, cb = counts(B, mapx, mapz)
    print("orders: A %d over %d runs, B %d over %d runs" % (na, len(A), nb, len(B)))
    for k in sorted(set(ka) | set(kb)):
        print("  command %s: A %.3f  B %.3f" % (k, ka[k] / max(na, 1), kb[k] / max(nb, 1)))
    p, m = chi2(ka, kb)
    print("command mix: chi-square p %.3f over %d categories" % (p, m))
    p, m = chi2(ca, cb)
    print("target cells (8x8): chi-square p %.3f over %d categories" % (p, m))


if __name__ == "__main__":
    args = sys.argv[1:]
    raise SystemExit(dist(args[1:]) if args[:1] == ["--dist"] else play(args))
