#!/usr/bin/env python3
"""How chosen unit types fare under each seat of a head-to-head set (Fable 12-03: the raiders the bridge kept from the
model, armpw / corak / corgator, under the fix vs the old rule). Per type and seat: built, metal built, died, metal
their kills took (BARAI_DEATH atk=), kill metal per metal built, and the frames they lived (median, deaths only).

    python tools/armynet/raider_owner.py <mvr run log> [<mvr run log> ...] [--types armpw,corak,corgator]

The candidate seat is the run log's "model tN"; the other seat is the other team of the 1v1.
"""
import re
import statistics
import sys
from collections import defaultdict
from pathlib import Path


def main(a):
    types = "armpw,corak,corgator"
    if "--types" in a:
        i = a.index("--types")
        types = a[i + 1]
        a = a[:i] + a[i + 2:]
    want = set(types.split(","))
    built = defaultdict(lambda: [0, 0.0])
    died = defaultdict(int)
    killed = defaultdict(float)
    life = defaultdict(list)
    games = 0
    for log in a:
        for ln in Path(log).read_text(errors="replace").splitlines():
            m = re.match(r"seed (\S+) model t(\d+) faction \S+ (\S+)", ln)
            if not m:
                continue
            info = Path(m.group(3)) / "infolog.txt"
            if not info.exists():
                continue
            games += 1
            cand = int(m.group(2))
            seat = lambda t: "fix" if int(t) == cand else "old"
            born = {}
            for row in info.read_text(errors="replace").splitlines():
                p = re.search(r"\[BARAI_PROD\] team=(\d+) .* frame=(\d+) .* unit=(\S+) cost=([\d.]+) .* uid=(\d+)", row)
                if p and p.group(3) in want:
                    k = (seat(p.group(1)), p.group(3))
                    built[k][0] += 1
                    built[k][1] += float(p.group(4))
                    born[p.group(5)] = int(p.group(2))
                    continue
                d = re.search(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\S+) cost=([\d.]+) .* atkteam=(-?\d+) "
                              r"atk=(\S+) .* uid=(\d+)", row)
                if not d:
                    continue
                if d.group(3) in want:
                    k = (seat(d.group(2)), d.group(3))
                    died[k] += 1
                    if d.group(7) in born:
                        life[k].append(int(d.group(1)) - born[d.group(7)])
                if d.group(6) in want and d.group(5) != d.group(2) and int(d.group(5)) >= 0:
                    killed[(seat(d.group(5)), d.group(6))] += float(d.group(4))
    print("%d games; per type and owner (fix = candidate seat, old = the other)" % games)
    print("%-9s %-4s %6s %8s %6s %9s %10s %9s" % ("type", "seat", "built", "metal", "died", "kill m", "kill/metal",
                                                  "life med s"))
    for t in sorted(want):
        for s in ("fix", "old"):
            k = (s, t)
            n, m = built[k]
            lv = statistics.median(life[k]) / 30.0 if life[k] else 0.0
            print("%-9s %-4s %6d %8.0f %6d %9.0f %10.2f %9.0f" % (t, s, n, m, died[k], killed[k],
                                                                  killed[k] / m if m else 0.0, lv))


if __name__ == "__main__":
    main(sys.argv[1:])
