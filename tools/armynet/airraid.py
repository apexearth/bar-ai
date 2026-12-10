"""How bombers, all armed aircraft and raiders trade, our seat against the other, paired per game, from an h2h list.

python tools/armynet/airraid.py <h2h.log>... [--ours rc5,rc6,v0.5.24]

Per seat and class: metal lost (finished units) and metal those units killed, from [BARAI_DEATH]. Raiders are the
units behaviour.json gives the raider role; bombers carry an AircraftBomb weapon. Ratios are pooled over the games
(sum lost / sum killed), with per-game counts of where ours was lower.
"""
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
UNITS = json.loads((REPO / "runtime/armynet/defs.json").read_text())["units"]
DEATH = re.compile(r"\[BARAI_DEATH\] frame=\d+ team=(\d+) unit=(\w+) cost=(\d+) [^\n]*?built=(\d) mob=\d atkteam=(-?\d+) atk=(\S+)")


def raiders():
    txt = (REPO / "ai/v0.5.24/game-side/config/standard/behaviour.json").read_text()
    body = json.loads("\n".join(l for l in txt.splitlines() if not l.lstrip().startswith("//")))
    units = body.get("behaviour", {})
    return {u for u, v in units.items() if isinstance(v, dict) and "raider" in v.get("role", [])}


RAID = raiders()


def armed(u):
    return bool(UNITS.get(u, {}).get("weapons"))


def classes(u):
    d = UNITS.get(u, {})
    out = []
    if d.get("fly") and not d.get("builder") and armed(u):
        out.append("air")
        if any(w.get("type") == "AircraftBomb" for w in d.get("weapons", [])):
            out.append("bomber")
    if u in RAID and not d.get("fly"):
        out.append("raider")
    return out


def game(path):
    t = (REPO / path / "infolog.txt").read_text(encoding="utf-8", errors="replace")
    acc = {tm: {c: [0.0, 0.0] for c in ("air", "bomber", "raider")} for tm in (0, 1)}
    for vt, u, cost, built, at, atk in DEATH.findall(t):
        vt, at = int(vt), int(at)
        if built != "1":
            continue
        for c in classes(u):
            if vt in acc:
                acc[vt][c][0] += float(cost)
        if at in acc and at != vt:
            for c in classes(atk):
                acc[at][c][1] += float(cost)
    return acc


def main():
    args = sys.argv[1:]
    ours = {"rc5", "rc6", "v0.5.24"}
    if "--ours" in args:
        i = args.index("--ours")
        ours = set(args[i + 1].split(","))
        del args[i:i + 2]
    rows = []
    for lst in args:
        for line in Path(lst).read_text().splitlines():
            p = line.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            us = 0 if p[3] in ours else 1
            rows.append((us, game(p[6])))
    print("%d games; lost / killed, ours vs theirs, pooled; games where ours lost less per killed" % len(rows))
    for c in ("air", "bomber", "raider"):
        tot = {"o": [0.0, 0.0], "t": [0.0, 0.0]}
        better = n = 0
        for us, a in rows:
            o, th = a[us][c], a[1 - us][c]
            tot["o"][0] += o[0]; tot["o"][1] += o[1]
            tot["t"][0] += th[0]; tot["t"][1] += th[1]
            if o[1] > 0 and th[1] > 0:
                n += 1
                better += (o[0] / o[1]) < (th[0] / th[1])
        r = lambda x: (x[0] / x[1]) if x[1] else float("nan")
        print("  %-7s ours lost %7.0f killed %7.0f  ratio %5.2f | theirs lost %7.0f killed %7.0f  ratio %5.2f | %d/%d"
              % (c, tot["o"][0], tot["o"][1], r(tot["o"]), tot["t"][0], tot["t"][1], r(tot["t"]), better, n))


if __name__ == "__main__":
    main()
