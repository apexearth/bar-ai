#!/usr/bin/env python3
"""What the army model's bridge costs the game's frame (Fable 12-02, a release blocker): the bot's own timers on the
sim thread (anet.write = the state, anet.read = the orders, anet.hold = handing units, from `apex: perf jobs`), per
seat, as ms per game second and the worst single call. The helper runs in its own process; this is what stays inside.

    python tools/armynet/anet_cost.py <match dir> [more...]
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

JOBS = re.compile(r"apex-t(\d+)|perf jobs \(ms/calls/maxMs\)(.*)$")
JOB = re.compile(r"(anet\.\w+)=([\d.]+)/(\d+)/([\d.]+)")
FRAME = re.compile(r"\[f=(\d+)\]")
TEAM = re.compile(r"Skirmish AI <([^>]+)>")


def cost(d):
    tot = defaultdict(lambda: defaultdict(lambda: [0.0, 0, 0.0]))
    last_f = 0
    files = list(Path(d).rglob("infolog.txt"))
    for f in files:
        for ln in f.read_text(errors="replace").splitlines():
            m = FRAME.search(ln)
            if m:
                last_f = max(last_f, int(m.group(1)))
            if "perf jobs" not in ln:
                continue
            t = TEAM.search(ln)
            team = t.group(1) if t else "?"
            for name, ms, calls, mx in JOB.findall(ln):
                e = tot[team][name]
                e[0] += float(ms)
                e[1] += int(calls)
                e[2] = max(e[2], float(mx))
    secs = max(last_f / 30.0, 1)
    rows = []
    for team in sorted(tot):
        parts = " ".join("%s %.2f ms/s (max %.2f)" % (n, v[0] / secs, v[2]) for n, v in sorted(tot[team].items()))
        all_ms = sum(v[0] for v in tot[team].values()) / secs
        rows.append("%s: %.2f ms per game second | %s" % (team, all_ms, parts))
    return "%s, %.0f game s; seats sharing an AI name are summed\n  " % (d, secs) + "\n  ".join(rows)


if __name__ == "__main__":
    for d in sys.argv[1:]:
        print(cost(d))
