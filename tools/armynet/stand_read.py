#!/usr/bin/env python3
"""Two reads of a model-vs-other set run with apex_order_trace=1 (Fable 12-03, stand-head games).

    python tools/armynet/stand_read.py runtime/armynet/mvr-standA-16M-stock.log [more logs] [--blitz]

Each log line: "seed <s> model t<team> faction <f> <match dir>" (lobby_games.sh). Per game, both sides:

1. Trade split by contact. Every mobile death ([BARAI_DEATH] built=1 mob=1, the end-of-game wipe in the last 2 s
   left out) is in contact when its killer is a mobile armed unit within CONTACT_R (600, data._contact's radius) of
   the victim, else out of contact (towers, long guns, aircraft from afar, anything beyond 600). Per side: metal
   killed and lost in each class, and the trade killed/lost.
2. The model seat's commander death, if any: where it died along its own start -> their start (0 = home, 1 = theirs),
   from the gadget's army census before the death ([BARAI_ARMY], every 10 s): its own army metal within AWAY_R
   (1,500) of it against its whole army, and the enemy army metal within 1,500. Cause: forward (died past the
   middle), army spent (its whole army under a quarter of the enemy's there), army away (under a quarter of its army
   metal within 1,500), else outgunned at home.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
CONTACT_R = 600.0
AWAY_R = 1500.0
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) cost=(\d+) x=(-?\d+) z=(-?\d+) .*?built=1 mob=(\d) "
                   r"atkteam=(-?\d+) atk=(\S+) atkx=(-?[\d.]+) atkz=(-?[\d.]+)")
START = re.compile(r"\[BARAI_START\] team=(\d+) x=(-?\d+) z=(-?\d+)")
CENSUS = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (\S*)")
COM = re.compile(r"^(arm|cor|leg)com")


def defs(blitz):
    u = json.loads((REPO / "runtime/armynet" / ("defs-blitz.json" if blitz else "defs.json")).read_text())["units"]
    army = {}
    for n, d in u.items():
        armed = any(max(w.get("damages") or [0]) > 0 for w in d.get("weapons", []))
        if armed and d["speed"] > 0 and not d["building"] and not d["builder"] and d["buildspeed"] <= 0 \
                and not COM.match(n):
            army[n] = float(d["metal"])
    return army


def game(d, model, army):
    text = (d / "infolog.txt").read_text(encoding="utf-8", errors="replace")
    r = json.loads((d / "result.json").read_text()).get("result") or {}
    end = int(r.get("game_minutes", 0) * 1800)
    starts = {int(t): (float(x), float(z)) for t, x, z in START.findall(text)}
    deaths = [(int(f), int(t), n, int(c), float(x), float(z), int(m), int(at), a, float(ax), float(az))
              for f, t, n, c, x, z, m, at, a, ax, az in DEATH.findall(text)]
    tr = {t: {"in": [0, 0], "out": [0, 0]} for t in (0, 1)}   # killed, lost
    for f, t, n, c, x, z, mob, at, a, ax, az in deaths:
        if not mob or f > end - 60 or at not in (0, 1) or at == t:
            continue
        near = a in army and ((x - ax) ** 2 + (z - az) ** 2) ** 0.5 <= CONTACT_R
        k = "in" if near else "out"
        tr[at][k][0] += c
        tr[t][k][1] += c
    com = None
    for f, t, n, c, x, z, mob, at, a, ax, az in deaths:
        if t == model and COM.match(n):
            home, far = starts.get(model), starts.get(1 - model)
            axis = 0.0
            if home and far:
                vx, vz = far[0] - home[0], far[1] - home[1]
                axis = ((x - home[0]) * vx + (z - home[1]) * vz) / max(1.0, vx * vx + vz * vz)
            cen = {}   # the last [BARAI_ARMY] census at or before the death: team -> [(def, x, z)]
            for m in CENSUS.finditer(text):
                fc = int(m.group(1))
                if fc > f:
                    break
                if fc not in cen:
                    cen = {fc: defaultdict(list)}
                for e in m.group(3).split(","):
                    p = e.split(":")
                    if len(p) >= 4 and p[1] in army:
                        cen[fc][int(m.group(2))].append((p[1], float(p[2]), float(p[3])))
            snap = next(iter(cen.values()), {})

            def metal(t, near_only):
                return sum(army[d] for d, ux, uz in snap.get(t, ())
                           if not near_only or (ux - x) ** 2 + (uz - z) ** 2 <= AWAY_R ** 2)
            own, own_all, foe = metal(model, True), metal(model, False), metal(1 - model, True)
            cause = "forward" if axis > 0.5 else "no census" if not snap else \
                "army spent" if own_all < 0.25 * foe else \
                "army away" if own < 0.25 * own_all else "outgunned at home"
            com = dict(minute=f / 1800.0, axis=axis, killer=a, near=own, counted=own_all, foe_kills=foe, cause=cause)
            break
    return r, tr, com


def ratio(k, l):
    return "%.2f" % (k / l) if l else "-"


def main(a):
    blitz = "--blitz" in a
    army = defs(blitz)
    tot = {s: {"in": [0, 0], "out": [0, 0]} for s in ("model", "other")}
    causes = defaultdict(int)
    for lg in (x for x in a if not x.startswith("--")):
        for ln in open(lg, encoding="utf-8"):
            p = ln.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            d = REPO / p[6]
            if not (d / "result.json").exists():
                continue
            model = int(p[3].lstrip("t"))
            r, tr, com = game(d, model, army)
            w = r.get("winners")
            res = "draw" if not w else ("W" if (model == 0) == (w[0] == 0) else "L")
            for side, t in (("model", model), ("other", 1 - model)):
                for k in ("in", "out"):
                    tot[side][k][0] += tr[t][k][0]
                    tot[side][k][1] += tr[t][k][1]
            m, o = tr[model], tr[1 - model]
            line = "%-34s %-4s %5.1f  model in %s (%dk/%dk) out %s (%dk/%dk) | other in %s out %s" % (
                d.name, res, r.get("game_minutes", 0), ratio(*m["in"]), m["in"][0] // 1000, m["in"][1] // 1000,
                ratio(*m["out"]), m["out"][0] // 1000, m["out"][1] // 1000, ratio(*o["in"]), ratio(*o["out"]))
            if com:
                causes[com["cause"]] += 1
                line += "\n%38s commander died %.1f min at %.2f of the axis, killer %s, own army within 1,500 %dm of %dm, " \
                        "enemy army within 1,500 %dm: %s" % ("", com["minute"], com["axis"], com["killer"], com["near"],
                                                      com["counted"], com["foe_kills"], com["cause"])
            print(line)
    for side in ("model", "other"):
        t = tot[side]
        print("%-6s in contact: killed %dk lost %dk trade %s | out of contact: killed %dk lost %dk trade %s" % (
            side, t["in"][0] // 1000, t["in"][1] // 1000, ratio(*t["in"]), t["out"][0] // 1000,
            t["out"][1] // 1000, ratio(*t["out"])))
    print("model commander deaths:", dict(causes))


if __name__ == "__main__":
    main(sys.argv[1:])
