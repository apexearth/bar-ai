#!/usr/bin/env python3
"""Drift (Fable 12-06, the move-state arms): how far the model's held ground units move AWAY from their order point
while no new order comes. From a game run with ARMYNET_ORDER_LOG=1 (the helper's order-reasons log of our seat names
the units the model ordered) and its recording.

Stretches are cut from the recording, not the order log: the engine shows a logged order one or two samples late, so
a stretch cut at the logged frame measured from the previous order's point (12-06: the target changed inside 72-82%
of such stretches). A stretch starts when a unit's engine command takes a new point (move, fight, patrol) and runs
until the next new point; a re-sent order to the same point does not cut it, and idle samples (no command) and attack
samples stay in it, measured from the point the unit was sent to. Guard ends a stretch. Only samples between the
unit's first logged order and 20 s after its last (while the model held it).

Per stretch: excursion = the largest distance it reached back away from its closest approach to the point (jostling in
a blob adds only its amplitude); "walked off" = excursion over WALKED; net = the distance at the stretch's end minus
the closest approach. With the share of stretch time spent idle and under an attack command. By class: reach (range
above the DLL's ground field mean, as armynet_movestate=1 splits them) and short, and by type.

    python tools/armynet/drift.py <match dir> [--npz <recording>] [--team N] [--types 8] [--mean 536]
"""
import collections
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from death_read import find_npz, seat_of, unit_facts  # noqa: E402
from unit_trace import KEEP  # noqa: E402

WALKED = 200.0
POINT_CMDS = (10, 15, 16)
HELD_TAIL = 600


def ordered_spans(match, team):
    """{uid: (first order frame, last order frame)} from the order-reasons log."""
    eng = match.parent / ("_engine-" + match.name)
    out = {}
    for p in eng.glob("AI/Skirmish/*/*/armynet-t%d/order-reasons.txt" % team):
        for ln in open(p, encoding="utf-8", errors="replace"):
            v = ln.split()
            if len(v) >= 2:
                f, x = int(v[0]), int(v[1])
                a, b = out.get(x, (f, f))
                out[x] = (min(a, f), max(b, f))
    return out


def stretches(fr, px, pz, cmd, tx, tz):
    """Yield (frames, excursion, net, idle frames, attack frames) per stretch of one unit's samples."""
    cur = None
    i0 = 0

    def close(a, b):
        if cur is None or b - a < 2:
            return None
        d = np.hypot(px[a:b] - cur[0], pz[a:b] - cur[1])
        run_min = np.minimum.accumulate(d)
        step = np.diff(fr[a:b], append=fr[b - 1])
        return (fr[b - 1] - fr[a], float((d - run_min).max()), float(d[-1] - d.min()),
                float(step[cmd[a:b] < 0].sum()), float(step[cmd[a:b] == 20].sum()))

    for i in range(len(fr)):
        c = cmd[i]
        new = None
        if c in POINT_CMDS and tx[i] >= 0:
            p = (float(tx[i]), float(tz[i]))
            if cur is None or abs(p[0] - cur[0]) > 1 or abs(p[1] - cur[1]) > 1:
                new = p
        gap = i > 0 and fr[i] - fr[i - 1] > 30
        if new is not None or c == 25 or gap:
            r = close(i0, i)
            if r:
                yield r
            cur = new
            i0 = i
    r = close(i0, len(fr))
    if r:
        yield r


def main(a):
    match = Path(a[0])
    team = seat_of(match, int(a[a.index("--team") + 1]) if "--team" in a else None)
    npz = Path(a[a.index("--npz") + 1]) if "--npz" in a else find_npz(match)
    ntypes = int(a[a.index("--types") + 1]) if "--types" in a else 8
    spans = ordered_spans(match, team)
    if not spans:
        print("%s: no order-reasons log for team %d" % (match.name, team))
        return 1
    facts = unit_facts("tweakunits" in (match / "result.json").read_text(encoding="utf-8"))
    z = np.load(npz, allow_pickle=True)
    names = {int(r[0]): str(n) for r, n in zip(z["defs"], z["def_names"])}
    u = z["units"]
    # the reach form's split: the DLL's own ground field mean (logged once per seat); --mean for games without that line
    mean_r = float(a[a.index("--mean") + 1]) if "--mean" in a else float("nan")
    eng = match.parent / ("_engine-" + match.name)
    for lg in eng.glob("AI/Skirmish/*/*/apex-t%d.log" % team):
        for ln in open(lg, encoding="utf-8", errors="replace"):
            if "movestate reach: ground field mean range" in ln:
                mean_r = float(ln.split("mean range")[1].split()[0])
                break
    if not np.isfinite(mean_r):
        print("%s: no ground field mean in the log; give --mean" % match.name)
        return 1
    uid = u[:, 1].astype(np.int64)
    order = np.lexsort((u[:, 0], uid))
    us = uid[order]
    # key -> frames, excursion sum, walked off, net sum, idle frames, attack frames, stretches
    acc = collections.defaultdict(lambda: np.zeros(7))
    for x, (f_a, f_b) in spans.items():
        lo, hi = np.searchsorted(us, [x, x + 1])
        if hi - lo < 2:
            continue
        rows = order[lo:hi]
        name = names.get(int(u[rows[0], 2]), "?")
        f_ = facts.get(name)
        if f_ is None or f_["range"] <= 0 or f_["fly"] or f_["building"] or name in KEEP or name.endswith("com"):
            continue
        fr = u[rows, 0].astype(np.int64)
        keep = (fr >= f_a) & (fr <= f_b + HELD_TAIL)
        rows, fr = rows[keep], fr[keep]
        cls = "reach" if f_["range"] > mean_r else "short"
        for fl, exc, net, idle, att in stretches(fr, u[rows, 4], u[rows, 5], u[rows, 11].astype(np.int64),
                                                 u[rows, 12], u[rows, 13]):
            for key in (("all", cls), ("type", name)):
                c = acc[key]
                c += (fl, exc, exc > WALKED, net, idle, att, 1)
    print("%s, team %d: drift from the order point while no new point came (ground field mean range %.0f)" % (
        match.name, team, mean_r))
    print("  %-12s %8s %9s %10s %11s %9s %6s %7s" % ("class", "unit-min", "stretches", "excursion", "walked off",
                                                   "net/str", "idle", "attack"))

    def row(lbl, c):
        n = max(c[6], 1)
        print("  %-12s %8.1f %9d %10.1f %10.1f%% %9.1f %5.0f%% %6.0f%%" % (
            lbl, c[0] / 1800.0, c[6], c[1] / n, 100 * c[2] / n, c[3] / n, 100 * c[4] / max(c[0], 1),
            100 * c[5] / max(c[0], 1)))
    tot = sum((v for k, v in acc.items() if k[0] == "all"), np.zeros(7))
    row("all", tot)
    for cl in ("reach", "short"):
        if ("all", cl) in acc:
            row(cl, acc[("all", cl)])
    for (_, n), c in sorted(((k, v) for k, v in acc.items() if k[0] == "type"), key=lambda kv: -kv[1][0])[:ntypes]:
        row(n, c)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
