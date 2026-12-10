#!/usr/bin/env python3
"""Copy a served bot's states as the game writes them (Fable 12-02: profile serve's own Python and prove a faster
version gives identical orders, on recorded states, without an engine). Reads only: the static file once, then each
complete armynet_state.txt whose frame is new, saved as state-<frame>.txt.

    python tools/armynet/state_capture.py <armynet-t<n> dir> <out dir> [--n 600] [--wait] [--orders]

--wait: wait for the static file (start before the game), and stop after 120 s without a new state.
--orders: also keep each new answer, armynet_orders.txt, as <out>/orders/orders-<frame>.txt (order_flips.py).
"""
import shutil
import sys
import time
from pathlib import Path


def main(a):
    src, out = Path(a[0]), Path(a[1])
    n = int(a[a.index("--n") + 1]) if "--n" in a else 600
    wait = "--wait" in a
    keep_orders = "--orders" in a
    if keep_orders:
        (out / "orders").mkdir(parents=True, exist_ok=True)
    last_o = -1
    out.mkdir(parents=True, exist_ok=True)
    t_start = time.time()
    while wait and not ((src / "armynet_static.txt").exists() and (src / "armynet_static.txt").stat().st_mtime > t_start):
        time.sleep(0.05)
        if time.time() - t_start > 1800:
            print("no static file in %s after 30 minutes" % src)
            return 1
    shutil.copy2(src / "armynet_static.txt", out / "armynet_static.txt")
    last, got, t_new = -1, 0, time.time()
    while got < n:
        if wait and time.time() - t_new > 120:
            break
        try:
            text = (src / "armynet_state.txt").read_text(encoding="utf-8", errors="replace")
        except OSError:
            time.sleep(0.01)
            continue
        lines = text.splitlines()
        if len(lines) >= 2 and lines[0].startswith("F ") and lines[-1].startswith("E "):
            frame = int(lines[0].split()[1])
            if frame != last:
                (out / ("state-%07d.txt" % frame)).write_text(text, encoding="utf-8")
                last, got, t_new = frame, got + 1, time.time()
        if keep_orders:
            try:
                ot = (src / "armynet_orders.txt").read_text(encoding="utf-8", errors="replace")
            except OSError:
                ot = ""
            if ot.startswith("O ") and ot.rstrip().endswith("E"):
                of = int(ot.split()[1])
                if of != last_o:
                    (out / "orders" / ("orders-%07d.txt" % of)).write_text(ot, encoding="utf-8")
                    last_o = of
        time.sleep(0.02)
    print("captured %d states to %s" % (got, out))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
