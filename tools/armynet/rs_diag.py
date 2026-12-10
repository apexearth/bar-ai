#!/usr/bin/env python3
"""Why design (m) did not stop a death (Fable 12-05). For each ground unit of the seat that died to something it
outranges (a unit or a turret), every reading in the WINDOW_S before the death, from the recording:

  the unit's order then (kind; 'new' when its command or point changed since the reading before), what serve's rule
  gives for that order against the threats the side knew then (serve.range_threats / range_stop: clear, short,
  outranged, inside; 'not evaluated' for kinds the rule does not take: attack, stop, none, guard), whether the killer
  was known then (seen or on radar within serve's RS_MOBILE_S; a building once seen), and the distance to it.

The rule runs only when the model orders the unit; the recording shows a new order only when the command or its
point changed, so a re-issue of the same order reads as held. Orders are as recorded, after the rule.

Each death is put in the first gap that fits, at its last new order before the death (or its standing order if none
came in the window):
  (3) attack/stop/none   the order is one the rule does not take
  (1) killer unknown     the killer was not known at that order and became known before the death
  (2) already inside     the rule's answer to that order was 'inside' (it starts within the killer's reach)
  (4) stopped, still died the rule cut the order short (or the unit had already stopped short) and it died anyway
  (5) clear, killer came the path did not enter the reach: the killer closed on the unit after the order
Then the metal per gap.

    python tools/armynet/rs_diag.py <match dir> [--team N] [--out file]
"""
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import death_read as dr  # noqa: E402
import serve  # noqa: E402
from data import Game  # noqa: E402

WINDOW_S = 20
STATUS = {0: "clear", 1: "short", 2: "outranged", 3: "inside"}
RULE_KINDS = (10, 16, 15)   # move, fight, patrol: the model's kinds 1, 2, 4 as the engine records them


def main(a):
    match = Path(a[0])
    team = dr.seat_of(match, int(a[a.index("--team") + 1]) if "--team" in a else None)
    out = open(a[a.index("--out") + 1], "w", encoding="utf-8") if "--out" in a else sys.stdout
    blitz = "tweakunits" in (match / "result.json").read_text(encoding="utf-8")
    facts = dr.unit_facts(blitz)
    g = Game(str(dr.find_npz(match)), neg_share=0.0)
    ally = g.ally_of[team]
    k = g.allies.index(ally)
    gaps = defaultdict(lambda: [0, 0.0])
    end_f = max((int(kv["frame"]) for kv in dr.deaths(match, None)), default=0)
    for kv in dr.deaths(match, team):
        f, vn, kn = int(kv["frame"]), kv["unit"], kv.get("atk", "?")
        vf = facts.get(vn)
        uid, kid = int(kv.get("uid", -1)), int(kv.get("atkid", -1))
        if vf is None or vf["range"] <= 0 or vf["fly"]:
            continue
        if kn == "?":
            if f >= end_f - dr.WIPE_S * 30:
                continue
            kid, kn, _, _ = dr.last_hitter(g, uid, f)
        kf = facts.get(kn)
        if kf is None or kf["fly"] or not vf["range"] > kf["range"]:
            continue
        vrows = np.flatnonzero(g.uid == uid)
        vrows = vrows[(g.frames[vrows] >= f - WINDOW_S * 30) & (g.frames[vrows] <= f)]
        if not len(vrows):
            continue
        own_r = float(g.d_range[g.udef[vrows[-1]]])
        kr = float(g.d_range[g.udef[np.flatnonzero(g.uid == kid)[-1]]]) if (g.uid == kid).any() else kf["range"]
        krows = np.flatnonzero(g.uid == kid)
        lines, prev, last_new = [], None, None
        for j in vrows:
            s = int(g.frames[j])
            c, tx, tz = int(g.units[j, 11]), float(g.units[j, 12]), float(g.units[j, 13])
            new = prev is None or c != prev[0] or np.hypot(tx - prev[1], tz - prev[2]) > 1.0
            prev = (c, tx, tz)
            seen_rows = krows[(g.frames[krows] <= s) & (g.frames[krows] >= (0 if kf["building"] else s - 60 * 30))]
            known = bool(len(seen_rows)) and bool(np.any(((g.units[seen_rows, 10].astype(np.int64) >> (2 * k)) & 3) > 0))
            kp = krows[g.frames[krows] <= s]
            dist = float(np.hypot(*(g.units[j, 4:6] - g.units[kp[-1], 4:6]))) if len(kp) else float("nan")
            if c in RULE_KINDS and tx >= 0:
                cx, cz, cr = serve.range_threats(g, team, s)
                _, _, st = serve.range_stop(np.array([g.units[j, 4]], np.float64), np.array([g.units[j, 5]], np.float64),
                                            np.array([tx]), np.array([tz]), np.array([own_r]), cx, cz, cr)
                verdict = STATUS[int(st[0])]
            else:
                verdict = "not evaluated"
            row = (s, dr.CMD.get(c, str(c)), new, verdict, known, dist)
            lines.append(row)
            if new:
                last_new = row
        # the moment it came within the killer's reach (or the window's start, if it was already there), and the
        # order in force then
        e = next((i for i, r in enumerate(lines) if r[5] == r[5] and r[5] <= kr + serve.RS_PAD), 0)
        ref = next((lines[i] for i in range(e, -1, -1) if lines[i][2]), lines[0])
        after = [r for r in lines[e + 1:] if r[2]]
        if not lines[e][4]:
            gap = "(1) killer unknown when it came into reach"
        elif ref[1] not in ("move", "fight", "patrol"):
            gap = "(3) attack/stop/none in force"
        elif ref[3] == "inside":
            gap = "(2) already inside at the order"
        elif ref[3] == "short":
            gap = "(4) cut short, still died"
        else:
            gap = "(5) clear at its order, not re-checked as they closed"
        n_after = len(after)
        n_after_in = sum(1 for r in after if r[3] == "inside")
        n_after_att = sum(1 for r in after if r[1] not in ("move", "fight", "patrol"))
        metal = float(kv.get("cost", vf["metal"]))
        gaps[gap][0] += 1
        gaps[gap][1] += metal
        print("\n%.1f min %s (%.0f metal, range %.0f, speed %.0f) killed by %s (range %.0f, speed %.0f%s): %s; came "
              "into reach %.1fs before; new orders after %d (rule inside %d, kinds it does not take %d)" % (
            f / 1800, vn, metal, own_r, vf["speed"], kn, kr, kf["speed"], ", static" if kf["building"] else "", gap,
            (f - lines[e][0]) / 30, n_after, n_after_in, n_after_att),
            file=out)
        for s, kind, new, verdict, known, dist in lines:
            print("   t-%4.1fs  %-7s %-4s rule %-13s killer %-7s %5.0f apart" % (
                (f - s) / 30, kind, "new" if new else "held", verdict, "known" if known else "unknown", dist), file=out)
    tot = sum(v[1] for v in gaps.values()) or 1.0
    print("\n%s, team %d: deaths to something it outranges, by gap (count, metal, share)" % (match.name, team), file=out)
    for gp, (n, m) in sorted(gaps.items()):
        print("  %-42s %3d %7.0f %5.1f%%" % (gp, n, m, 100 * m / tot), file=out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
