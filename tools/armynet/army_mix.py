#!/usr/bin/env python3
"""One seat's army by unit type at a minute, from the [BARAI_ARMY] snapshots of a set of games: the unit mix a gym
scenario copies (s5, the field fight at Blitz mixes).
    python tools/armynet/army_mix.py runtime/armynet/mvr-blitz-g2b.log --side rules [--minute 8]
The run log's "seed s model tN" lines name each game's folder and the model seat; --side rules takes the other."""
import argparse
import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from battles import load_cost_table  # noqa: E402

ARMY_RE = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (\S*)")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("runlog")
    ap.add_argument("--side", choices=("model", "rules"), default="rules")
    ap.add_argument("--minute", type=float, default=8.0)
    a = ap.parse_args()
    costs = load_cost_table()
    tot, games, metal = Counter(), 0, 0.0
    for ln in Path(a.runlog).read_text().splitlines():
        m = re.match(r"seed (\d+) model t(\d) \S+ \S+ (\S+)", ln)
        if not m:
            continue
        md = Path(m.group(3))
        log = md / "barai-gadgets.log"
        log = log if log.exists() else md / "infolog.txt"
        if not log.exists():
            continue
        team = int(m.group(2)) if a.side == "model" else 1 - int(m.group(2))
        want = int(a.minute * 1800)
        snaps = {}
        for f, t, data in ARMY_RE.findall(log.read_text(errors="replace")):
            if int(t) == team:
                snaps.setdefault(int(f), []).extend(x.split(":")[1] for x in data.split(",") if x.count(":") >= 3)
        if not snaps:
            continue
        f = min(snaps, key=lambda k: abs(k - want))
        c = Counter(n for n in snaps[f] if not n.endswith("com"))
        tot.update(c)
        games += 1
        metal += sum(float(costs.get(n, 0) or 0) * k for n, k in c.items())
        print("seed %s t%d frame %d: %d units, %.0f metal: %s" % (m.group(1), team, f, sum(c.values()),
              sum(float(costs.get(n, 0) or 0) * k for n, k in c.items()),
              ", ".join("%s %d" % kv for kv in c.most_common())))
    if games:
        print("mean of %d games: %.1f units, %.0f metal" % (games, sum(tot.values()) / games, metal / games))
        for n, k in tot.most_common():
            print("  %-12s %5.1f per game  cost %5.0f  metal share %4.1f%%" % (
                n, k / games, float(costs.get(n, 0) or 0), 100 * float(costs.get(n, 0) or 0) * k / max(metal, 1)))


if __name__ == "__main__":
    main()
