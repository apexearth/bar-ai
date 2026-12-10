#!/usr/bin/env python3
"""Where an army goes in a late collapse (the Fable session 11-29: C2 stands with a larger army than the mirror's seat
at minute 18, then loses far more in 18-24). Per game and side, from the infolog's [BARAI_ARMY] snapshots (every 10
s, every unit of both our AIs) and [BARAI_DEATH] lines, and the model seat's serve log when given:
  - the largest loss burst: the WINDOW_S window in [FROM_MIN, TO_MIN] where the side lost the most armed mobile
    metal to the other side; its minute and centre (metal-weighted death positions);
  - local metal: the most of each side's army within LOCAL_R of the centre in any snapshot from 10 s before the
    burst to its end;
  - where: the centre's place on the axis from the side's start (0) to the other's (1);
  - spread: of the side's army within 2 x LOCAL_R of the centre, the share within CLOSE_R;
  - who owned the units that died (serve --fight-guards ids in the 10 s before each death): held in a fight,
    gathering, broke off, else free;
  - what killed them: army, commander or static;
  - and each side's army centre on the axis at minutes 18, 21 and 24 (is one side kept back?).
    python tools/armynet/burst_read.py <infolog> --model-team N [--serve-log FILE] [--defs runtime/armynet/defs-blitz.json]
"""
import argparse
import json
import re
from collections import defaultdict

import numpy as np

FROM_MIN, TO_MIN = 18.0, 24.0
WINDOW_S = 30.0
LOCAL_R = 1000.0
CLOSE_R = 600.0
ARMY = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (.*)$")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\S+) cost=([\d.]+) x=(-?[\d.]+) z=(-?[\d.]+) .*?"
                   r"mob=(\d) atkteam=(-?\d+) atk=(\S+) .*?uid=(\d+)")
DEC = re.compile(r"^frame (\d+) fight-guards: (.*)$")


def ids_after(text, key):
    m = re.search(r"\| %s ([\d ]+)" % re.escape(key), text)
    return set(int(v) for v in m.group(1).split()) if m else set()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("infolog")
    ap.add_argument("--model-team", type=int, required=True)
    ap.add_argument("--serve-log")
    ap.add_argument("--defs", default="runtime/armynet/defs-blitz.json")
    a = ap.parse_args()
    units = json.load(open(a.defs, encoding="utf-8", errors="replace")).get("units", {})
    metal = {n: float(u.get("metal") or 0) for n, u in units.items()}
    speed = {n: float(u.get("speed") or 0) for n, u in units.items()}
    snaps = defaultdict(lambda: defaultdict(list))   # frame -> team -> [(uid, name, x, z)]
    deaths = []
    for ln in open(a.infolog, encoding="utf-8", errors="replace"):
        m = ARMY.search(ln)
        if m:
            f, t = int(m.group(1)), int(m.group(2))
            for it in m.group(3).strip().split(","):    # the units are comma-separated
                p = it.strip().split(":")
                if len(p) >= 4 and p[0].isdigit():
                    snaps[f][t].append((int(p[0]), p[1], float(p[2]), float(p[3])))
            continue
        m = DEATH.search(ln)
        if m:
            deaths.append((int(m.group(1)), int(m.group(2)), m.group(3), float(m.group(4)), float(m.group(5)),
                           float(m.group(6)), int(m.group(7)), int(m.group(8)), m.group(9), int(m.group(10))))
    frames = sorted(snaps)
    teams = sorted({t for f in frames for t in snaps[f]})
    if len(teams) != 2 or a.model_team not in teams:
        print("need two teams with snapshots; found %s" % teams)
        return
    start = {}
    for t in teams:
        f0 = next(f for f in frames if t in snaps[f])
        com = [u for u in snaps[f0][t] if "com" in u[1]] or snaps[f0][t]
        start[t] = (float(np.mean([u[2] for u in com])), float(np.mean([u[3] for u in com])))

    def axis(t, x, z):
        o, e = start[t], start[1 - t if set(teams) == {0, 1} else [v for v in teams if v != t][0]]
        ax, az = e[0] - o[0], e[1] - o[1]
        return ((x - o[0]) * ax + (z - o[1]) * az) / max(ax * ax + az * az, 1.0)

    def snap_at(f):
        k = max([v for v in frames if v <= f], default=frames[0])
        return snaps[k]

    owners = {}
    if a.serve_log:
        for ln in open(a.serve_log, encoding="utf-8", errors="replace"):
            m = DEC.match(ln)
            if m:
                owners[int(m.group(1))] = (ids_after(m.group(2), "held ids"), ids_after(m.group(2), "gathering ids"),
                                           ids_after(m.group(2), "broke off ids"))
    own_frames = sorted(owners)

    def owner(uid, f):
        lo = f - 300
        held = gath = broke = False
        for fr in own_frames:
            if fr < lo:
                continue
            if fr > f:
                break
            h, g, b = owners[fr]
            held |= uid in h
            gath |= uid in g
            broke |= uid in b
        return "broke off" if broke else "gathering" if gath else "held" if held else "free"

    for t in teams:
        other = [v for v in teams if v != t][0]
        lost = [d for d in deaths if d[1] == t and d[6] == 1 and d[7] == other
                and FROM_MIN * 1800 <= d[0] <= TO_MIN * 1800 and speed.get(d[2], 1) > 0]
        if not lost:
            print("team %d%s: no armed mobile losses to the other side in minutes %g-%g" % (
                t, " (model)" if t == a.model_team else "", FROM_MIN, TO_MIN))
            continue
        best, bw = None, -1.0
        w = int(WINDOW_S * 30)
        for s in range(int(FROM_MIN * 1800), int(TO_MIN * 1800) - w + 1, 150):
            m_ = sum(d[3] for d in lost if s <= d[0] < s + w)
            if m_ > bw:
                best, bw = s, m_
        inw = [d for d in lost if best <= d[0] < best + w]
        cx = sum(d[3] * d[4] for d in inw) / bw
        cz = sum(d[3] * d[5] for d in inw) / bw
        sn = snap_at(best)
        in_snaps = [snaps[f] for f in frames if best - 300 <= f <= best + w] or [sn]

        def local(team, r):
            # the most each side had there in any snapshot from 10 s before the burst to its end (units arrive into
            # a fight during it; the snapshot at its start alone missed them)
            return max(sum(metal.get(u[1], 0.0) for u in s_.get(team, []) if np.hypot(u[2] - cx, u[3] - cz) <= r)
                       for s_ in in_snaps)
        near2 = [u for u in sn.get(t, []) if np.hypot(u[2] - cx, u[3] - cz) <= 2 * LOCAL_R]
        close = [u for u in near2 if np.hypot(u[2] - cx, u[3] - cz) <= CLOSE_R]
        spread = (sum(metal.get(u[1], 0) for u in close) / max(sum(metal.get(u[1], 0) for u in near2), 1.0))
        kills = defaultdict(float)
        for d in inw:
            k = "commander" if "com" in d[8] else "static" if speed.get(d[8], 1) <= 0 else "army"
            kills[k] += d[3]
        own = defaultdict(float)
        if t == a.model_team and owners:
            for d in inw:
                own[owner(d[9], d[0])] += d[3]
        army_ax = []
        for mn in (18, 21, 24):
            s2 = snap_at(mn * 1800).get(t, [])
            mm = [metal.get(u[1], 0.0) for u in s2]
            if sum(mm) > 0:
                army_ax.append("%d: %.2f (%.0f m)" % (mn, sum(m_ * axis(t, u[2], u[3]) for m_, u in zip(mm, s2))
                                                      / sum(mm), sum(mm)))
        print("team %d%s: largest loss burst at minute %.1f-%.1f, %.0f metal lost (of %.0f in %g-%g), at %.0f,%.0f, "
              "axis %.2f (%s) | local within %.0f, most in the burst: ours %.0f vs theirs %.0f | ours within %.0f of it: %.2f "
              "of those within %.0f | killed by %s%s | army centre on the axis at minute %s" % (
                  t, " (model)" if t == a.model_team else "", best / 1800, (best + w) / 1800, bw,
                  sum(d[3] for d in lost), FROM_MIN, TO_MIN, cx, cz, axis(t, cx, cz),
                  "their side" if axis(t, cx, cz) > 0.5 else "our half", LOCAL_R, local(t, LOCAL_R),
                  local(other, LOCAL_R), CLOSE_R, spread, 2 * LOCAL_R,
                  ", ".join("%s %.0f" % kv for kv in sorted(kills.items(), key=lambda kv: -kv[1])),
                  (" | owned by " + ", ".join("%s %.0f" % kv for kv in sorted(own.items(), key=lambda kv: -kv[1])))
                  if own else "", "; ".join(army_ax)))


if __name__ == "__main__":
    main()
