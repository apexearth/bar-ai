#!/usr/bin/env python3
"""Who orders the aircraft the army model holds (Fable 12-03: bombers sent out, start an attack, then sent home).
Reads a game run with apex_order_trace=1 (apex: ord lines; task 1 = PLAYER = held by the model) and a static file
for which unit types fly. Per seat: orders to held aircraft by call site (other, patrol, attack = the model's bridge;
script = the rules script), and every attack/fight order on an aircraft followed within 5 s by a move toward our base
(a point 500+ elmos nearer it than the attack's own), by the source of that move. Our base: the median point of the
seat's build orders.

With the unit's position on the trace line (at=, DLLs from 12-03 on), each home move is split: a RETURN when the
aircraft had reached its attack point (within 400) or got as far from base as it; ABORTED when it turned home short.

    python tools/armynet/air_trace.py <run dir or infolog> <armynet_static.txt> [--seats 0,1]
"""
import collections
import math
import re
import statistics
import sys
from pathlib import Path

ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) (\S+) f=(\d+) src=(\S+) kind=(\S+) to=(-?\d+),(-?\d+) tgt=(-?\d+) "
                 r"jump=\S+ gap=\S+ task=(-?\d+)/\S+ dup=\S+ q=\S+(?: at=(-?\d+),(-?\d+))?")
REACHED = 400.0


def main(a):
    p = Path(a[0])
    log = p / "infolog.txt" if p.is_dir() else p
    air = {ln.split()[2] for ln in Path(a[1]).read_text(errors="replace").splitlines()
           if ln.startswith("D ") and len(ln.split()) >= 4 and ln.split()[3] == "air"}
    orders = collections.defaultdict(list)
    builds = collections.defaultdict(list)
    for ln in log.open(errors="replace"):
        m = ORD.search(ln)
        if not m:
            continue
        t, u, name, f, src, kind, x, z, tgt, task, ax, az = m.groups()
        t, u, f, x, z, task = int(t), int(u), int(f), float(x), float(z), int(task)
        if src == "build":
            builds[t].append((x, z))
        if name in air:
            at = (float(ax), float(az)) if ax is not None else None
            orders[(t, u)].append((f, src, kind, x, z, task, name, at))
    by_seat = collections.defaultdict(collections.Counter)
    home = collections.defaultdict(collections.Counter)
    split = collections.defaultdict(collections.Counter)
    attacks = collections.Counter()
    for (t, u), seq in orders.items():
        seq.sort()
        for o in seq:
            by_seat[t]["%s%s" % (o[1], "" if o[5] == 1 else "(unheld)")] += 1
        if not builds[t]:
            continue
        bx = statistics.median(b[0] for b in builds[t])
        bz = statistics.median(b[1] for b in builds[t])
        for i, o in enumerate(seq):
            if o[2] not in ("attack", "fight"):
                continue
            attacks[t] += 1
            d0 = math.hypot(o[3] - bx, o[4] - bz)
            for nx in seq[i + 1:]:
                if nx[0] - o[0] > 150:
                    break
                if nx[2] == "move" and math.hypot(nx[3] - bx, nx[4] - bz) < d0 - 500:
                    who = "%s%s" % (nx[1], " (held)" if nx[5] == 1 else " (not held)")
                    home[t][who] += 1
                    if nx[7] is None:
                        split[t]["unknown"] += 1
                    else:
                        px, pz = nx[7]
                        reached = (math.hypot(px - o[3], pz - o[4]) <= REACHED
                                   or math.hypot(px - bx, pz - bz) >= d0 - REACHED)
                        split[t]["return" if reached else "aborted"] += 1
                        if not reached:
                            split[t]["aborted by " + who] += 1
                    break
    seats = sorted(by_seat)
    if "--seats" in a:
        want = {int(s) for s in a[a.index("--seats") + 1].split(",")}
        seats = [t for t in seats if t in want]
    for t in seats:
        print("t%d air orders by source (held unless marked): %s" % (t, ", ".join("%s %d" % kv for kv in
                                                                              by_seat[t].most_common())))
        print("    attack/fight orders %d; followed within 5 s by a move home: %d, by %s" % (
            attacks[t], sum(home[t].values()), ", ".join("%s %d" % kv for kv in home[t].most_common()) or "-"))
        if split[t]:
            print("    home moves: return %d, aborted %d, unknown %d; aborted by %s" % (
                split[t]["return"], split[t]["aborted"], split[t]["unknown"],
                ", ".join("%s %d" % (k[11:], v) for k, v in split[t].items() if k.startswith("aborted by ")) or "-"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
