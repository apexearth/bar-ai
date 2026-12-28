#!/usr/bin/env python3
"""A training run that steps aside while his game is on: opening_net's own train, at the lowest priority, its batches in smaller pieces and a rest as long as the work after
each one while a game of his runs; at full speed within half a minute of its end.

    python tools/train_light.py <run folder> <opening_net train's arguments ...>"""
import sys
import threading
import time
from pathlib import Path

LIGHT = [True]


def watch(machine, on, whole):
    while True:
        try:
            LIGHT[0] = bool(machine.his_game_running())
            on.MICRO = whole // 4 if LIGHT[0] else whole
        except Exception as e:      # noqa: BLE001     not known: step aside
            LIGHT[0] = True
            print("train_light:", e, flush=True)
        time.sleep(20)


if __name__ == "__main__":
    import ctypes
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = ctypes.c_void_p
    k.SetPriorityClass.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
    k.SetPriorityClass(k.GetCurrentProcess(), 0x40)       # idle; the loader's processes take it over
    run = Path(sys.argv[1])
    sys.path.insert(0, str(run / "frozen/tools"))
    import machine
    import opening_net as on
    import torch
    threading.Thread(target=watch, args=(machine, on, on.MICRO), daemon=True).start()
    back, last = torch.Tensor.backward, [time.time()]

    def backward(self, *a, **kw):
        back(self, *a, **kw)
        if LIGHT[0]:
            torch.cuda.synchronize()
            time.sleep(min(2.0, 1.5 * (time.time() - last[0])))
        last[0] = time.time()
    torch.Tensor.backward = backward
    a = sys.argv[2:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    on.TIMES = on.Counter(ln.strip() for ln in open(opt("--games", ""), encoding="utf-8") if ln.strip())
    on.ONLY = set(on.TIMES)
    on.train(opt("--hours", 12.0), opt("--minutes", 8.0), opt("--out", ""), opt("--split", "game"), opt("--workers", 2), ctx=False, init=opt("--init", "") or None,
             every=opt("--every", 30.0), lr=opt("--lr", 3e-4), save=opt("--save", 10.0), pause=False, share=0.0, state=opt("--state", "") or None)
