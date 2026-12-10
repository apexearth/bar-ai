#!/usr/bin/env python3
"""Does a side fight concentrated or in pieces (his point, via Fable 12-03: the rules army concentrates its forces and
the model may lose to that alone)? From the gadget's [BARAI_ARMY] census (every armed mobile unit of each side, every
10 s) and [BARAI_DEATH].

    python tools/armynet/concentration.py <set log> [more logs] [--blitz] [--label NAME]

Each log line: "seed <s> model t<team> faction <f> <match dir>". Sides: "model" = that team, "other" = the opponent.
Army = armed, mobile, not a builder, not a commander, not a flyer (unit metal from runtime/armynet/defs*.json).

- Fights: in-contact deaths (the killer an army unit within 600 of its victim), chained into one fight while each
  death is within 20 s of the fight's last and within 1,000 of its centre. Each fight is cut into 10-s windows, one
  per census; per window and side: own army metal within 1,000 of the window's deaths centre (at the census before
  them) against the enemy's, and both whole armies. A window weighs the metal that died in it.
    local<0.8      share of a side's fight weight at under 0.8 of the enemy's metal there
    ...big army    the part of that taken while its whole army was at least the enemy's
    local ratio    the weight-weighted median of own / enemy metal there
- Arrival: per fight and side, each unit that stood within 1,000 of the fight at a census during it arrives at its
  first census there (looking back to 60 s before the first death). Wave = the most metal arriving within 10 s (two
  adjacent censuses) over all that took part; 1 - wave is the metal that trickled in.
- Pieces at minutes 8, 12, 16, 20: single-link clusters (700) holding at least 10% of the army metal; blob = the
  largest cluster's share.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
CONTACT_R, FIGHT_R, LINK, GAP = 600.0, 1000.0, 700.0, 600
ARMY = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (\S*)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) cost=(\d+) x=(-?\d+) z=(-?\d+) .*?built=1 mob=(\d) "
                   r"atkteam=(-?\d+) atk=(\S+) atkx=(-?[\d.]+) atkz=(-?[\d.]+)")
COM = re.compile(r"^(arm|cor|leg)com")
MINUTES = (8, 12, 16, 20)


def army_defs(blitz):
    u = json.loads((REPO / "runtime/armynet" / ("defs-blitz.json" if blitz else "defs.json")).read_text())["units"]
    out = {}
    for n, d in u.items():
        armed = any(max(w.get("damages") or [0]) > 0 for w in d.get("weapons", []))
        if armed and d["speed"] > 0 and not d["building"] and not d["builder"] and d["buildspeed"] <= 0 \
                and not d["fly"] and not COM.match(n):
            out[n] = float(d["metal"])
    return out


def near(units, cx, cz, r=FIGHT_R):
    return [u for u in units if (u[2] - cx) ** 2 + (u[3] - cz) ** 2 <= r * r]


def pieces(units):
    pts = [(u[2], u[3], u[4]) for u in units]
    tot = sum(p[2] for p in pts)
    if tot <= 0:
        return None
    cell = defaultdict(list)
    for i, (x, z, _) in enumerate(pts):
        cell[(int(x // LINK), int(z // LINK))].append(i)
    seen, sizes = [False] * len(pts), []
    for s in range(len(pts)):
        if seen[s]:
            continue
        seen[s], stack, m = True, [s], 0.0
        while stack:
            i = stack.pop()
            x, z, mi = pts[i]
            m += mi
            for dx in (-1, 0, 1):
                for dz in (-1, 0, 1):
                    for j in cell[(int(x // LINK) + dx, int(z // LINK) + dz)]:
                        if not seen[j] and (pts[j][0] - x) ** 2 + (pts[j][1] - z) ** 2 <= LINK * LINK:
                            seen[j] = True
                            stack.append(j)
        sizes.append(m)
    return sum(1 for m in sizes if m >= 0.1 * tot), max(sizes) / tot


def game(d, sides, cost):
    text = (d / "infolog.txt").read_text(encoding="utf-8", errors="replace")
    snap = defaultdict(lambda: defaultdict(list))   # frame -> team -> [(uid, def, x, z, metal)]
    for f, t, body in ARMY.findall(text):
        for e in body.split(","):
            p = e.split(":")
            if len(p) >= 4 and p[1] in cost:
                snap[int(f)][int(t)].append((p[0], p[1], float(p[2]), float(p[3]), cost[p[1]]))
    if not snap:
        return None
    r = json.loads((d / "result.json").read_text()).get("result") or {}
    end = int(r.get("game_minutes", 0) * 1800)
    deaths = []
    for f, t, n, c, x, z, mob, at, a, ax, az in DEATH.findall(text):
        f, t, at = int(f), int(t), int(at)
        if mob != "1" or f > end - 60 or at not in sides.values() or t not in sides.values() or at == t:
            continue
        if a in cost and (float(x) - float(ax)) ** 2 + (float(z) - float(az)) ** 2 <= CONTACT_R ** 2:
            deaths.append((f, t, float(c), float(x), float(z)))
    return measure(snap, deaths, sides, end)


def measure(snap, deaths, sides, end):
    """snap: frame -> side key -> [(uid, def, x, z, metal)]; deaths: in-contact (frame, victim side key, metal, x, z)."""
    frames = sorted(snap)

    def census(f):
        k = next((x for x in reversed(frames) if x <= f), frames[0])
        return snap[k]

    fights = []
    for dth in sorted(deaths):
        f, t, c, x, z = dth
        for fi in reversed(fights):
            if f - fi["last"] > GAP:
                continue
            cx, cz = fi["sx"] / fi["n"], fi["sz"] / fi["n"]
            if (x - cx) ** 2 + (z - cz) ** 2 <= FIGHT_R ** 2:
                break
        else:
            fi = {"d": [], "sx": 0.0, "sz": 0.0, "n": 0, "last": f}
            fights.append(fi)
        fi["d"].append(dth)
        fi["sx"] += x
        fi["sz"] += z
        fi["n"] += 1
        fi["last"] = f
    out = {s: {"w": 0.0, "lo": 0.0, "lobig": 0.0, "ratios": [], "wave": 0.0, "took": 0.0} for s in sides}
    for fi in fights:
        win = defaultdict(list)
        for dth in fi["d"]:
            win[dth[0] // 300].append(dth)
        for k, ds in win.items():
            w = sum(x[2] for x in ds)
            cx, cz = sum(x[3] for x in ds) / len(ds), sum(x[4] for x in ds) / len(ds)
            cs = census(k * 300)
            for s, t in sides.items():
                o = sides["other" if s == "model" else "model"]
                mine = sum(u[4] for u in near(cs[t], cx, cz))
                theirs = sum(u[4] for u in near(cs[o], cx, cz))
                whole, whole_o = sum(u[4] for u in cs[t]), sum(u[4] for u in cs[o])
                ratio = mine / theirs if theirs > 0 else 9.0
                out[s]["w"] += w
                out[s]["ratios"].append((ratio, w))
                if ratio < 0.8:
                    out[s]["lo"] += w
                    if whole >= whole_o:
                        out[s]["lobig"] += w
        f0, f1 = fi["d"][0][0], fi["d"][-1][0]
        cx, cz = fi["sx"] / fi["n"], fi["sz"] / fi["n"]
        for s, t in sides.items():
            first = {}
            for fr in frames:
                if f0 - 1800 <= fr <= f1:
                    for u in near(snap[fr][t], cx, cz):
                        first.setdefault(u[0], (fr, u[4]))
            took = {}
            for uid, (fr, m) in first.items():
                if fr >= f0 - 300:
                    took[uid] = (max(fr, f0 - 300), m)
                else:
                    took[uid] = (f0 - 300, m)
            if not took:
                continue
            by = defaultdict(float)
            for fr, m in took.values():
                by[fr] += m
            tot = sum(by.values())
            if tot <= 0:
                continue
            wave = max(by[fr] + by.get(fr + 300, 0.0) for fr in by)
            wfi = sum(x[2] for x in fi["d"])
            out[s]["wave"] += wfi * wave / tot
            out[s]["took"] += wfi
    pc = {s: {} for s in sides}
    for mnt in MINUTES:
        f = mnt * 1800
        if f > end:
            continue
        k = next((x for x in reversed(frames) if x <= f), None)
        if k is None:
            continue
        for s, t in sides.items():
            p = pieces(snap[k][t])
            if p:
                pc[s][mnt] = p
    return out, pc


def wmedian(pairs):
    if not pairs:
        return None
    pairs = sorted(pairs)
    half, acc = sum(w for _, w in pairs) / 2, 0.0
    for r, w in pairs:
        acc += w
        if acc >= half:
            return r
    return pairs[-1][0]


def main(a):
    blitz = "--blitz" in a
    label = a[a.index("--label") + 1] if "--label" in a else ""
    logs = [x for i, x in enumerate(a) if not x.startswith("--") and (i == 0 or a[i - 1] != "--label")]
    cost = army_defs(blitz)
    tot = {s: {"w": 0.0, "lo": 0.0, "lobig": 0.0, "ratios": [], "wave": 0.0, "took": 0.0} for s in ("model", "other")}
    pcs = {s: defaultdict(list) for s in ("model", "other")}
    games = 0
    for lg in logs:
        for ln in open(lg, encoding="utf-8"):
            p = ln.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            d = REPO / p[6]
            if not (d / "result.json").exists():
                continue
            mt = int(p[3].lstrip("t"))
            res = game(d, {"model": mt, "other": 1 - mt}, cost)
            if res is None:
                continue
            games += 1
            out, pc = res
            for s in out:
                for k in ("w", "lo", "lobig", "wave", "took"):
                    tot[s][k] += out[s][k]
                tot[s]["ratios"] += out[s]["ratios"]
                for mnt, v in pc[s].items():
                    pcs[s][mnt].append(v)
    print("%s (%d games)" % (label, games))
    print("side   local<0.8  ..big army  local ratio  wave  trickle  " +
          "  ".join("pieces/blob@%d" % m for m in MINUTES))
    for s in ("model", "other"):
        t = tot[s]
        med = wmedian(t["ratios"])
        cells = []
        for m in MINUTES:
            v = pcs[s][m]
            cells.append("%.1f/%.2f (%d)" % (sum(x[0] for x in v) / len(v), sum(x[1] for x in v) / len(v), len(v))
                         if v else "-")
        print("%-6s %8.2f  %10.2f  %11s  %4.2f  %7.2f  %s" % (
            s, t["lo"] / t["w"] if t["w"] else 0, t["lobig"] / t["w"] if t["w"] else 0,
            "%.2f" % med if med is not None else "-", t["wave"] / t["took"] if t["took"] else 0,
            1 - t["wave"] / t["took"] if t["took"] else 0, "  ".join("%-16s" % c for c in cells)))


if __name__ == "__main__":
    main(sys.argv[1:])
