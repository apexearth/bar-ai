#!/usr/bin/env python3
"""One cell of the commitment games (runtime/armynet/commit_games.sh): the head-to-head read with the commit seat
named, flips per arm from the order trace (trace_flips.py), and aircraft home moves split return/aborted per arm
(air_trace.py).

    python tools/armynet/commit_cell.py commit10-16M-blitz
"""
import collections
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
R = ROOT / "runtime/armynet"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import trace_flips  # noqa: E402

STATIC = R / "kd/states-late-t0/armynet_static.txt"
HOME = re.compile(r"^(t\d+) .*|^\s+home moves: return (\d+), aborted (\d+), unknown (\d+)")


def main(a):
    cell = a[0]
    on = cell.split("-")[0]
    games = []
    for log in (R / f"mvr-{cell}.log", R / f"mvr-{cell}swap.log"):
        if log.exists():
            for ln in log.read_text().splitlines():
                p = ln.split()
                if p and p[0] == "seed" and (ROOT / p[-1] / "infolog.txt").exists():
                    games.append((int(p[1]) + (10 if "swap" in log.name else 0), int(p[3][1:]), ROOT / p[-1]))
    h2h = R / f"h2h-{cell}.log"
    h2h.write_text("".join(f"seed {s} t0 {on if mt == 0 else 'off'} t1 {on if mt == 1 else 'off'} {d}\n"
                           for s, mt, d in games))
    print(subprocess.run([sys.executable, str(ROOT / "tools/armynet/h2h_report.py"), str(h2h)],
                         capture_output=True, text=True).stdout or "h2h_report failed")
    flips = {on: collections.Counter(), "off": collections.Counter()}
    air = {on: collections.Counter(), "off": collections.Counter()}
    for s, mt, d in games:
        for t, k in trace_flips.count(trace_flips.read(d)).items():
            flips[on if t == mt else "off"].update(k)
        out = subprocess.run([sys.executable, str(ROOT / "tools/armynet/air_trace.py"), str(d), str(STATIC)],
                             capture_output=True, text=True).stdout
        seat = None
        for ln in out.splitlines():
            m = HOME.match(ln)
            if not m:
                continue
            if m.group(1):
                seat = int(m.group(1)[1:])
            elif seat is not None:
                arm = on if seat == mt else "off"
                air[arm].update({"return": int(m.group(2)), "aborted": int(m.group(3)), "unknown": int(m.group(4))})
    print(f"{len(games)} games; model orders to held units, summed per arm:")
    for arm in (on, "off"):
        k = flips[arm]
        n, mm = max(k["orders"], 1), max(k["marches"], 1)
        h = air[arm]
        hn = max(h["return"] + h["aborted"], 1)
        print(f"  {arm:9} orders {k['orders']}, flip 1 s {100 * k['flip1'] / n:.1f}%, 3 s {100 * k['flip3'] / n:.1f}%; "
              f"marches {k['marches']}, reversed {100 * k['reversed'] / mm:.1f}%, far-near {100 * k['farnear'] / mm:.1f}%; "
              f"air home after attack: return {h['return']}, aborted {h['aborted']} ({100 * h['aborted'] / hn:.0f}%)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
