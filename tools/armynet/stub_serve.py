#!/usr/bin/env python3
"""A served seat with no model (Fable 12-07 L5, the lag sweep): answers every new state at once, so the bridge runs its
served path (state every 10 frames, units held) while no torch process computes. Arm A': empty answers. Arm B: each
answer is the recorded one (state_capture.py --orders) with the newest frame at or before this state's, so the order
stream reaches the engine with no serve alive; uids that do not exist in this game are counted at the end.

    python tools/armynet/stub_serve.py --dir <armynet-t<n>> [--orders <capture dir>/orders]
"""
import bisect
import os
import sys
import time
from pathlib import Path


def main(a):
    d = Path(a[a.index("--dir") + 1])
    rec, frames = {}, []
    if "--orders" in a:
        for p in Path(a[a.index("--orders") + 1]).glob("orders-*.txt"):
            rec[int(p.stem.split("-")[1])] = [ln for ln in p.read_text().splitlines()[1:] if ln and ln != "E"]
        frames = sorted(rec)
    last, used, seen, sent, cmds, miss, lastmt = -1, -1, set(), 0, 0, 0, None
    minute, cmds0, miss0 = -1, 0, 0
    while True:
        st = d / "armynet_state.txt"
        try:
            mt = st.stat().st_mtime
            if mt == lastmt and time.time() - mt <= 60:
                time.sleep(0.01)
                continue
            lines = st.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            time.sleep(0.02)
            continue
        if last >= 0 and time.time() - mt > 60:
            print("state still 60 s: done; answers %d, order lines sent %d, of them for a unit not in that state %d" % (sent, cmds, miss))
            raise SystemExit(3)
        if len(lines) < 2 or not lines[0].startswith("F ") or not lines[-1].startswith("E "):
            time.sleep(0.02)
            continue
        lastmt = mt
        f = int(lines[0].split()[1])
        if f <= last:
            time.sleep(0.02)
            continue
        last = f
        seen = {ln.split()[2] for ln in lines if ln.startswith("U ")}
        out = ["O %d" % f]
        k = bisect.bisect_right(frames, f) - 1
        if k >= 0 and frames[k] != used:
            used = frames[k]
            out += rec[used]
            cmds += len(rec[used])
            miss += sum(ln.split(",")[0] not in seen for ln in rec[used])
        if f // 1800 != minute:
            if minute >= 0:
                print("minute %d order lines %d missing units %d, rows %d" % (minute, cmds - cmds0, miss - miss0,
                                                                              len(seen)), flush=True)
            minute, cmds0, miss0 = f // 1800, cmds, miss
        out.append("E")
        tmp = d / "armynet_orders.tmp"
        tmp.write_text("\n".join(out) + "\n", encoding="utf-8")
        for _ in range(50):
            try:
                os.replace(tmp, d / "armynet_orders.txt")
                break
            except PermissionError:
                time.sleep(0.005)
        sent += 1


if __name__ == "__main__":
    main(sys.argv[1:])
