#!/usr/bin/env python3
"""How often the army model replaces a unit's order soon after giving it (Fable 12-03, his report from the alpha:
orders cancelled almost at once). Reads a folder of the model's answers, orders-<frame>.txt (serve_replay.py,
state_capture.py --orders, or anything in the orders-file layout), one per decision.

A unit's order is FLIPPED when the next order the model gives that same unit comes within 1 s (or 3 s) and differs:
another command (stop/move/fight/attack/patrol), another attack target, or a point more than --far elmos away.
Re-giving the same order (same command, point within --far) is not a flip. Per game minute and in all:
orders, flipped within 1 s, within 3 s, re-given unchanged within 3 s.

    python tools/armynet/order_flips.py <orders dir> [--far 256] [--reasons <file>]

--states <capture dir>: positions for the far-then-near pair, and the engine command columns.
--reasons: the helper's per-order reason log (frame uid reason, ARMYNET_ORDER_LOG) to split the flips by what gave
the replacing order.
"""
import bisect
import collections
import math
import re
import sys
from pathlib import Path

NAMES = {0: "stop", 10: "move", 16: "fight", 20: "attack", 15: "patrol"}


def read(d):
    out = []
    for p in sorted(Path(d).glob("orders-*.txt")):
        lines = p.read_text(errors="replace").splitlines()
        if not lines or not lines[0].startswith("O "):
            continue
        f = int(lines[0].split()[1])
        for ln in lines[1:]:
            if ln == "E" or not ln.strip():
                continue
            v = ln.split(",")
            uid, cmd = int(float(v[0])), int(float(v[1]))
            if cmd == -1:
                continue
            tgt = int(float(v[2])) if cmd == 20 and len(v) == 3 else None
            x, z = (float(v[2]), float(v[3])) if len(v) >= 4 else (None, None)
            out.append((f, uid, cmd, tgt, x, z))
    return out


def far_near(states, by_u, reasons, far=600.0, near=150.0):
    """His pattern (Fable 12-03): order A to a point over `far` from the unit, then within 1 s a move or fight B to a
    point within `near` of where the unit stands. Positions from the captured states (U frame uid def team x z ...).
    Also, from the states' own command columns, how often the unit's engine command changed to one no model order
    explains (another source ordering a unit the model holds)."""
    want = set(by_u)
    pos, cmd = {}, collections.defaultdict(list)
    for p in sorted(states.glob("state-*.txt")):
        for ln in p.read_text(errors="replace").splitlines():
            if not ln.startswith("U "):
                continue
            v = ln.split()
            uid = int(v[2])
            if uid not in want:
                continue
            f = int(v[1])
            pos[(f, uid)] = (float(v[5]), float(v[6]))
            if len(v) >= 15:
                cmd[uid].append((f, int(float(v[12])), float(v[13]), float(v[14])))
    frames = sorted({f for f, _ in pos})

    def at(f, uid):
        i = bisect.bisect_right(frames, f) - 1
        while i >= 0 and frames[i] >= f - 30:
            q = pos.get((frames[i], uid))
            if q:
                return q
            i -= 1
        return None

    # marches reversed (Fable 12-03): a march (A's point over `far` from the unit), then the unit's next order points
    # more than 90 degrees from A's direction while the unit is still over `near_t` from A's point
    near_t = 200.0
    marches, rev, rev_why, rev_gap = 0, 0, collections.Counter(), []
    for uid, seq in by_u.items():
        for o, nx in zip(seq, seq[1:]):
            if o[4] is None or nx[4] is None:
                continue
            pa = at(o[0], uid)
            if pa is None or math.hypot(o[4] - pa[0], o[5] - pa[1]) <= far:
                continue
            marches += 1
            pb = at(nx[0], uid)
            if pb is None or math.hypot(o[4] - pb[0], o[5] - pb[1]) <= near_t:
                continue
            ax, az = o[4] - pa[0], o[5] - pa[1]
            bx, bz = nx[4] - pb[0], nx[5] - pb[1]
            if ax * bx + az * bz < 0:
                rev += 1
                rev_why[reasons.get((nx[0], uid), "?")] += 1
                rev_gap.append((nx[0] - o[0]) / 30.0)
    rev_gap.sort()
    print("marches reversed: %d marches (> %.0f out), %d reversed before reaching (%.1f%%), after median %.1f s; "
          "by %s" % (marches, far, rev, 100.0 * rev / max(marches, 1), rev_gap[len(rev_gap) // 2] if rev_gap else 0,
                     ", ".join("%s %d" % kv for kv in rev_why.most_common())))
    pairs, why = 0, collections.Counter()
    seen_a = 0
    for uid, seq in by_u.items():
        for o, nx in zip(seq, seq[1:]):
            if o[4] is None:
                continue
            pa = at(o[0], uid)
            if pa is None or math.hypot(o[4] - pa[0], o[5] - pa[1]) <= far:
                continue
            seen_a += 1
            if nx[0] - o[0] > 30 or nx[2] not in (10, 16) or nx[4] is None:
                continue
            pb = at(nx[0], uid)
            if pb is not None and math.hypot(nx[4] - pb[0], nx[5] - pb[1]) <= near:
                pairs += 1
                why[reasons.get((nx[0], uid), "?")] += 1
    print("far-then-near: %d far orders (> %.0f from the unit), %d replaced within 1 s by a move/fight within %.0f of "
          "the unit (%.1f%%); B's reason: %s" % (seen_a, far, pairs, near, 100.0 * pairs / max(seen_a, 1),
                                                ", ".join("%s %d" % kv for kv in why.most_common())))
    # the engine's command on a model-ordered unit changing to a target no model order gave
    given = collections.defaultdict(list)
    for uid, seq in by_u.items():
        for o in seq:
            if o[4] is not None:
                given[uid].append((o[0], o[4], o[5]))
    alien = checked = 0
    for uid, cs in cmd.items():
        gs = given.get(uid)
        if not gs:
            continue
        for (f0, c0, x0, z0), (f1, c1, x1, z1) in zip(cs, cs[1:]):
            if c1 not in (10, 16, 15) or (c1 == c0 and math.hypot(x1 - x0, z1 - z0) < 32):
                continue
            checked += 1
            if not any(f0 - 30 <= g[0] <= f1 and math.hypot(g[1] - x1, g[2] - z1) < 64 for g in gs):
                alien += 1
    print("engine command changes on model-ordered units: %d, matching no model order given just before: %d (%.1f%%)"
          % (checked, alien, 100.0 * alien / max(checked, 1)))


def spread_point(by_u, reasons, shapes):
    """His arc-then-spot (Fable 12-03): a unit's spread order (arc or line) followed within 3 s by a point order or a
    rally/rally-join, and the reverse; per unit, per click (decision, force), and how far apart the two targets are."""
    out = {"spread>point": [], "point>spread": []}
    clicks = {"spread>point": set(), "point>spread": set()}
    n_spread = 0
    for uid, seq in by_u.items():
        for o, nx in zip(seq, seq[1:]):
            sa = shapes.get((o[0], uid))
            if sa is None:
                continue
            spread_a = sa[0] in ("arc", "line")
            n_spread += spread_a
            if nx[0] - o[0] > 90 or o[4] is None or nx[4] is None:
                continue
            sb = shapes.get((nx[0], uid))
            rb = reasons.get((nx[0], uid), "?")
            point_b = (sb is not None and sb[0] == "point") or rb in ("rally", "rally-join")
            spread_b = sb is not None and sb[0] in ("arc", "line") and rb not in ("rally", "rally-join")
            d = math.hypot(nx[4] - o[4], nx[5] - o[5])
            if spread_a and point_b:
                out["spread>point"].append((d, rb))
                clicks["spread>point"].add((o[0], sa[1]))
            elif not spread_a and spread_b:
                out["point>spread"].append((d, rb))
                clicks["point>spread"].add((o[0], sa[1]))
    print("spread orders (arc/line): %d" % n_spread)
    for k, v in out.items():
        if not v:
            print("%s within 3 s: 0" % k)
            continue
        ds = sorted(x[0] for x in v)
        print("%s within 3 s: %d unit orders in %d clicks; target moved median %.0f, 90th %.0f elmos; B by %s" % (
            k, len(v), len(clicks[k]), ds[len(ds) // 2], ds[int(len(ds) * 0.9)],
            ", ".join("%s %d" % kv for kv in collections.Counter(x[1] for x in v).most_common())))


def main(a):
    d = Path(a[0])
    far = float(a[a.index("--far") + 1]) if "--far" in a else 256.0
    reasons, shapes = {}, {}
    if "--reasons" in a:
        for ln in Path(a[a.index("--reasons") + 1]).read_text(errors="replace").splitlines():
            p = ln.split()
            if len(p) >= 3 and p[0].isdigit():
                reasons[(int(p[0]), int(p[1]))] = p[2]
                if len(p) >= 7:
                    shapes[(int(p[0]), int(p[1]))] = (p[6], p[3])
    orders = read(d)
    by_u = collections.defaultdict(list)
    for o in orders:
        by_u[o[1]].append(o)
    mins = collections.defaultdict(lambda: [0, 0, 0, 0])
    why1, why3 = collections.Counter(), collections.Counter()
    pair1 = collections.Counter()
    for uid, seq in by_u.items():
        seq.sort()
        for o, nx in zip(seq, seq[1:] + [None]):
            m = mins[o[0] // 1800]
            m[0] += 1
            if nx is None:
                continue
            gap = nx[0] - o[0]
            if gap > 90:
                continue
            if nx[2] != o[2]:
                diff = True
            elif o[2] == 20:
                diff = nx[3] != o[3]
            elif o[4] is not None and nx[4] is not None:
                diff = math.hypot(nx[4] - o[4], nx[5] - o[5]) > far
            else:
                diff = False
            if not diff:
                m[3] += 1
                continue
            r = reasons.get((nx[0], uid), "?")
            m[2] += 1
            why3[r] += 1
            if gap <= 30:
                m[1] += 1
                why1[r] += 1
                pair1["%s>%s" % (NAMES.get(o[2], o[2]), NAMES.get(nx[2], nx[2]))] += 1
    if "--states" in a:
        far_near(Path(a[a.index("--states") + 1]), by_u, reasons)
    tot = [sum(m[i] for m in mins.values()) for i in range(4)]
    print("%s: %d orders to %d units, far = %.0f elmos" % (d, tot[0], len(by_u), far))
    print("minute  orders  flipped<=1s  flipped<=3s  same-again<=3s")
    for k in sorted(mins):
        m = mins[k]
        print("%6d %7d  %5d %5.1f%%  %5d %5.1f%%  %5d %5.1f%%" % (k, m[0], m[1], 100.0 * m[1] / max(m[0], 1), m[2],
                                                               100.0 * m[2] / max(m[0], 1), m[3],
                                                               100.0 * m[3] / max(m[0], 1)))
    print("   all %7d  %5d %5.1f%%  %5d %5.1f%%  %5d %5.1f%%" % (tot[0], tot[1], 100.0 * tot[1] / max(tot[0], 1),
                                                            tot[2], 100.0 * tot[2] / max(tot[0], 1), tot[3],
                                                            100.0 * tot[3] / max(tot[0], 1)))
    print("flips within 1 s by command pair: " + ", ".join("%s %d" % kv for kv in pair1.most_common(8)))
    if shapes:
        spread_point(by_u, reasons, shapes)
    if reasons:
        print("replacing order's reason, within 1 s: " + ", ".join("%s %d" % kv for kv in why1.most_common()))
        print("replacing order's reason, within 3 s: " + ", ".join("%s %d" % kv for kv in why3.most_common()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
