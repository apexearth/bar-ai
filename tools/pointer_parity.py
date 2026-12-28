#!/usr/bin/env python3
"""Does the game draw the pointer network the same maps the lessons were drawn with?   python tools/pointer_parity.py [games 3]
Recorded games through native/src/pointer.cpp (native\\build_pointer_test.cmd) against tools/pointer_data.py, layer by layer."""
import subprocess, sys       # noqa: E401
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import native_view, pointer_data as pd      # noqa: E401,E402
EXE, TMP = Path(__file__).resolve().parents[1] / "native/build/pointer_parity.exe", Path("G:/bar-ai-archive/pointer/parity")


def main(k):
    TMP.mkdir(parents=True, exist_ok=True)
    L = sorted(pd.V.glob("*.npz"), key=lambda p: p.stat().st_size); L = [L[int(len(L) * f)] for f in np.linspace(.3, .97, k)]
    more, less = np.zeros(len(pd.CHANNELS)), np.zeros(len(pd.CHANNELS)); bad, tot = np.zeros(len(pd.CHANNELS)), np.zeros(len(pd.CHANNELS)); D = []
    for g in L:
        r = pd.lessons(g, 30, np.random.default_rng(1))
        if r is None: continue
        x, _, s, m = r; native_view.save(TMP / "v.bla", native_view.view_arrays(g))
        for t in np.unique(m[:, 1])[:3]:
            i = np.flatnonzero(m[:, 1] == t)[:25]
            p = subprocess.run([str(EXE), str(TMP / "v.bla"), str(int(t)), str(TMP / "o.bin")] + [str(int(q)) for q in m[i, 0]], capture_output=True, text=True)
            o = np.fromfile(TMP / "o.bin", np.float32).reshape(len(i), -1); c = len(pd.CHANNELS) * pd.N ** 2
            a, b = o[:, :c].reshape(-1, len(pd.CHANNELS), pd.N, pd.N) * 255, x[i].astype(float)
            more += (a - b > 1.5).sum((0, 2, 3)); less += (b - a > 1.5).sum((0, 2, 3)); bad += (np.abs(a - b) > 1.5).sum((0, 2, 3)); tot += (np.maximum(a, b) > 0).sum((0, 2, 3)); D.append(np.abs(o[:, c:] - s[i]).max(0))
            print(g.name[:60], "team", int(t), p.stdout.strip(), flush=True)
    for n, a, b, u, d in zip(pd.CHANNELS, bad, tot, more, less): print("%-12s cells off %6d of %7d filled  %.2f%%  (the game has more in %d, less in %d)" % (n, a, b, 100 * a / max(b, 1), u, d))
    print("numbers, largest difference:", dict(zip(pd.SCALARS, np.max(D, 0).round(3).tolist())))


main(int(sys.argv[1]) if len(sys.argv) > 1 else 3)
