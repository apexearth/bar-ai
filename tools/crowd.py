#!/usr/bin/env python3
"""Does thinking beside the game slow the game, though it is not in it? The same replay, no AI, with thinking threads in another program. (12-26)

    python tools/crowd.py <demo.sdfz> <minutes> <onnx folder> <case> ...
        case: 0 (alone), think:3, think:10 (that many threads, each working out looks of encode_read + encode_back without pause), spin:10 (as many
        threads that only count: they take cores, not memory)
    python tools/crowd.py burn think|spin <threads> <onnx folder> [things on the map]      (what it runs beside the game)

Prints ms of wall time a frame for each minute and case. The threads have the lowest priority, as in the game. Nothing else may run."""
import re
import shutil
import subprocess
import sys
import threading
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))


def burn(kind, n, folder, tokens):
    import ctypes
    ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x40)      # idle: gives way to everything
    if kind == "spin":
        ps = [subprocess.Popen([sys.executable, "-c", "import ctypes\nctypes.windll.kernel32.SetPriorityClass(-1, 0x40)\nwhile True: pass"]) for _ in range(n)]
        print("ready", flush=True)
        try:
            sys.stdin.read()
        finally:
            [p.kill() for p in ps]
        return
    import net_speed as nsp
    a = nsp.session(Path(folder) / "encode.onnx")
    x = nsp.feed(a, tokens)
    done = [0] * n

    def go(k):
        while True:
            a.run(None, x)
            done[k] += 1
    for k in range(n):
        threading.Thread(target=go, args=(k,), daemon=True).start()
    time.sleep(3)
    print("ready", flush=True)
    t0, d0 = time.time(), sum(done)
    sys.stdin.read()
    print("%.1f looks a second" % ((sum(done) - d0) / max(time.time() - t0, 1)), flush=True)


def main():
    a = sys.argv[1:]
    if len(a) < 4:
        sys.exit(__doc__)
    if a[0] == "burn":
        return burn(a[1], int(a[2]), a[3], int(a[4]) if len(a) > 4 else 400)
    import machine
    import true_cost as tc
    demo, minutes, folder = Path(a[0]), int(a[1]), a[2]
    rows = {}
    for case in a[3:]:
        if machine.his_game_running():
            sys.exit("his game is running")
        side = None
        if case != "0":
            kind, n = case.split(":")
            side = subprocess.Popen([sys.executable, "-W", "ignore", __file__, "burn", kind, n, folder], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)
            while "ready" not in side.stdout.readline():
                pass
        out = tc.LAG / ("crowd-" + re.sub(r"\W", "", case))
        out.mkdir(parents=True, exist_ok=True)
        copy = out / demo.name
        shutil.copy2(demo, copy)
        m = tc.marks(tc.replay(copy, out, minutes))
        said = side.communicate("")[0].strip() if side else ""
        rows[case] = {k + 1: (m[k + 1] - m[k]) / 1.8 for k in m if k + 1 in m}
        print("%-9s %s  %s" % (case, "  ".join("%d: %.2f" % kv for kv in sorted(rows[case].items())), said), flush=True)
    base = rows.get("0")
    for case, r in rows.items():
        if base and case != "0":
            print("%-9s times slower: %s" % (case, "  ".join("%d: x%.2f" % (k, r[k] / base[k]) for k in sorted(r) if base.get(k))))


if __name__ == "__main__":
    main()
