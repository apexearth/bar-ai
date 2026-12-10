#!/usr/bin/env python3
"""Every model seat of his games on a version, from the bot logs and helper logs (Fable 12-02: the first real
multi-seat run). Per seat: mode, launches, relaunches, helper ends, the last status (applied, lastOrders), hand-backs
to the rules army, the live E-line count, a missing launch file; per helper log: the model, minutes, decision cost.

    python tools/armynet/hosted_read.py [--version v0.5.24] [--since HH:MM] [dir ...]

Default dirs: BAR's writable Apex/<version>/ and this repo's matches/_engine/AI/Skirmish/Apex/<version>/ (his watch
games). Frame cost needs apex_perf, which his games do not set: the helper logs' decision times are what there is.
"""
import datetime as dt
import os
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]


def last(pat, text, default=None):
    m = re.findall(pat, text)
    return m[-1] if m else default


def seat_line(log):
    text = log.read_text(errors="replace")
    t = re.search(r"apex-t(\d+)", log.name).group(1)
    mode = last(r"armynet t=%s bridge on dir=\S+ wait=\d (?:focus=\S+ )?mode=(\w+)" % t, text, "off")
    st = re.findall(r"armynet t=%s f=(\d+) held=(\d+) applied=(\d+) lastOrders=(-?\d+)" % t, text)
    f, held, applied, lo = st[-1] if st else ("-", "-", "-", "-")
    stale = sum(1 for s in st if int(s[0]) > 1800 and int(s[3]) < int(s[0]) - 600)
    return ("t%-2s mode=%-8s launches=%d relaunches=%d ended=%d handbacks=%d E-types=%s nofile=%d "
            "last f=%s applied=%s lastOrders=%s stale-statuses=%d/%d"
            % (t, mode, len(re.findall(r"armynet t=%s launch started" % t, text)),
               len(re.findall(r"armynet t=%s helper relaunch" % t, text)),
               len(re.findall(r"armynet t=%s helper ended" % t, text)),
               len(re.findall(r"armynet t=%s f=\d+ no orders for 20 s" % t, text)),
               last(r"armynet t=%s unit stats for (\d+) types" % t, text, "0"),
               text.count("armynet t=%s no armynet-launch.txt" % t), f, applied, lo, stale, len(st)))


def helper_line(log):
    text = log.read_text(errors="replace")
    model = last(r"^model (\S+ \(\S+\))", text + "\n", "?") if re.search(r"^model ", text, re.M) else "?"
    mins = re.findall(r"^minute \d+: (\d+) decisions, native ([\d.]+) ms mean \(max ([\d.]+)\), model ([\d.]+) ms mean "
                      r"\(max ([\d.]+)\).*retries (\d+)", text, re.M)
    if not mins:
        return "%s: model %s, no minutes logged; last line: %s" % (log.parent.name + "/" + log.name, model,
                                                                  (text.strip().splitlines() or ["(empty)"])[-1][:120])
    n = sum(int(m[0]) for m in mins)
    mean = sum(float(m[3]) * int(m[0]) for m in mins) / max(n, 1)
    return ("%s: model %s, %d minutes, %d decisions, model %.1f ms mean (worst minute max %.1f), native max %.1f, "
            "rename retries %d; last: %s" % (log.parent.name + "/" + log.name, model, len(mins), n, mean,
                                             max(float(m[4]) for m in mins), max(float(m[2]) for m in mins),
                                             sum(int(m[5]) for m in mins), text.strip().splitlines()[-1][:100]))


def main(a):
    ver = a[a.index("--version") + 1] if "--version" in a else "v0.5.24"
    since = a[a.index("--since") + 1] if "--since" in a else None
    dirs = [Path(x) for x in a if not x.startswith("--") and x not in (ver, since)]
    if not dirs:
        data = Path(os.environ["LOCALAPPDATA"]) / "Programs" / "Beyond-All-Reason" / "data"
        dirs = [data / "AI" / "Skirmish" / "Apex" / ver, REPO / "matches" / "_engine" / "AI" / "Skirmish" / "Apex" / ver]
    cut = None
    if since:
        h, m = since.split(":")
        cut = dt.datetime.now().replace(hour=int(h), minute=int(m), second=0).timestamp()
    for d in dirs:
        print("== %s" % d)
        if not d.is_dir():
            print("   (none)")
            continue
        logs = sorted(d.glob("apex-t*.log"), key=lambda p: int(re.search(r"t(\d+)", p.name).group(1)))
        for log in logs:
            if cut and log.stat().st_mtime < cut:
                continue
            print("   " + seat_line(log) + "   [%s]" % dt.datetime.fromtimestamp(log.stat().st_mtime).strftime("%H:%M"))
        for hl in sorted(d.glob("armynet-t*/serve*.log")):
            if cut and hl.stat().st_mtime < cut:
                continue
            print("   " + helper_line(hl))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
