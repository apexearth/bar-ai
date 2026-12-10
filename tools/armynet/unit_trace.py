#!/usr/bin/env python3
"""Traces of single units in one game (Fable 12-05: judge the range rule by named units, not counts).

Deaths (default): for each unit, from the first reading our side saw its killer (at most TRACE_S before the death) to
the death, one line a second and one at every change of order: seconds before death, distance to the killer, whether
the killer was seen, the unit's command and how far its point lay from the killer, its health and speed, and what gave
the order (the helper's order-reasons log, ARMYNET_ORDER_LOG=1: place = the range rule; act-draw, force-idle,
cluster-fight, rally = the model's paths). Header: type, metal, range, speed, hull; the killer's; the killer's real
reach on it (range + hull + SEND_S of its walk, death_read / serve.range_place) and whether the unit clears it.

--placed N: the N units the range rule placed most often, dead or alive, from PRE_S before its first placing to POST_S
after its last (or its death): per second the nearest enemy armed unit our side sees (type, distance, its real reach
on the unit), the unit's order and its point's distance from that enemy, health, speed, and what gave the order.

    python tools/armynet/unit_trace.py <match dir> [--npz <recording>] [--team N] [--n 5] [--types a,b,c]
    python tools/armynet/unit_trace.py <match dir> --placed 5 [--npz ...] [--team N]
--types: the costliest death of each named type (to pair the same types across arms); otherwise the N costliest deaths
of armed ground units the model commands (not the kept types, not the commander) to a ground killer.
"""
import bisect
import sys
from collections import Counter
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from death_read import (CMD, SEND_S, Game, deaths, find_npz, last_hitter, seat_of, unit_facts)  # noqa: E402

TRACE_S, PRE_S, POST_S = 60.0, 20.0, 40.0
KEEP = set("armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy,legaspy,"
           "legnavyaaship,legnavyscout,legscout,legsnapper,legwhisper".split(","))


def reasons_of(match, team):
    """{uid: ([frames], [why])} from the helper's order-reasons log of this seat, if the game kept one."""
    eng = match.parent / ("_engine-" + match.name)
    out = {}
    for p in eng.glob("AI/Skirmish/*/*/armynet-t%d/order-reasons.txt" % team):
        for ln in open(p, encoding="utf-8", errors="replace"):
            v = ln.split()
            if len(v) >= 3:
                fr, ws = out.setdefault(int(v[1]), ([], []))
                fr.append(int(v[0]))
                ws.append(v[2])
    return out


def why_at(why, uid, lo, hi):
    """The reason of the last order issued to uid in (lo, hi]."""
    if uid not in why:
        return ""
    fr, ws = why[uid]
    k = bisect.bisect_right(fr, hi) - 1
    return ws[k] if k >= 0 and fr[k] > lo else ""


def pick(rows, n, types):
    if types:
        out = []
        for t in types:
            c = [r for r in rows if r["vn"] == t]
            if c:
                out.append(max(c, key=lambda r: r["vm"]))
        return out
    return sorted(rows, key=lambda r: -r["vm"])[:n]


def seen_bits(g, team):
    ally = g.ally_of.get(team, -9)
    return ally, (g.allies.index(ally) if ally in g.allies else 0)


def trace(g, team, r, why, facts):
    _, kk = seen_bits(g, team)
    uid, kid, f = r["uid"], r["kid"], r["f"]
    vf, kf = facts[r["vn"]], facts[r["kn"]]
    rr = kf["range"] + vf["hull"] + kf["speed"] * SEND_S
    print("\n%s #%d (%d metal; range %.0f, speed %.0f, hull %.0f) killed at %d:%02d by %s #%d (range %.0f, speed %.0f): "
          "its real reach on this unit %.0f; %s" % (
              r["vn"], uid, r["vm"], vf["range"], vf["speed"], vf["hull"], f // 1800, f // 30 % 60, r["kn"], kid,
              kf["range"], kf["speed"], rr,
              ("the unit clears it by %.0f, the rule may own it (stand %.0f)" % (vf["range"] - rr, min(rr + 50.0, vf["range"])))
              if vf["range"] > rr else "the unit does not clear it, the rule leaves it to the model"))
    lo, hi = np.searchsorted(g.frames, [f - int(TRACE_S * 30), f + 1])
    mine = np.flatnonzero(g.uid[lo:hi] == uid) + lo
    his = np.flatnonzero(g.uid[lo:hi] == kid) + lo
    kpos = {int(g.frames[j]): j for j in his}
    seen_at = [int(g.frames[j]) for j in his if ((int(g.units[j, 10]) >> (2 * kk)) & 3) > 0]
    start = min(seen_at) if seen_at else int(g.frames[mine[0]]) if len(mine) else f
    print("   s before  dist  seen  order (point to killer)  hp    speed  given by")
    last_key, last_t, last_fr = None, None, start - 30
    for j in mine:
        fr = int(g.frames[j])
        if fr < start:
            continue
        u = g.units[j]
        k = kpos.get(fr)
        d = float(np.hypot(u[4] - g.units[k, 4], u[5] - g.units[k, 5])) if k is not None else float("nan")
        seen = k is not None and ((int(g.units[k, 10]) >> (2 * kk)) & 3) > 0
        c = int(u[11])
        pt = (float(np.hypot(u[12] - g.units[k, 4], u[13] - g.units[k, 5])) if k is not None and u[12] >= 0
              else float("nan"))
        key = (c, round(float(u[12])), round(float(u[13])))
        t = (f - fr) / 30.0
        w = why_at(why, uid, last_fr, fr)
        if key == last_key and w == "" and last_t is not None and last_t - t < 1.0:
            continue
        print("   %7.1f  %5.0f  %-4s  %-8s %6s          %4.2f  %5.0f  %s" % (
            t, d, "yes" if seen else "no", CMD.get(c, str(c)), "-" if not np.isfinite(pt) else "%.0f" % pt,
            abs(float(u[8])), float(np.hypot(u[6], u[7])), w))
        last_key, last_t, last_fr = key, t, fr


def trace_placed(g, team, uid, why, facts, death):
    ally, kk = seen_bits(g, team)
    fr_, ws = why[uid]
    pf = [a for a, b in zip(fr_, ws) if b == "place"]
    j0 = np.flatnonzero(g.uid == uid)
    if not len(j0):
        return
    name = g.d_names.get(int(g.udef[j0[0]]), "?")
    vf = facts.get(name)
    if vf is None:
        return
    end = death.get(uid)
    f0, f1 = pf[0] - int(PRE_S * 30), min(pf[-1] + int(POST_S * 30), end if end is not None else 1 << 40)
    print("\n%s #%d (range %.0f, speed %.0f, hull %.0f): %d place orders %d:%02d-%d:%02d; %s" % (
        name, uid, vf["range"], vf["speed"], vf["hull"], len(pf), pf[0] // 1800, pf[0] // 30 % 60, pf[-1] // 1800,
        pf[-1] // 30 % 60, "killed at %d:%02d" % (end // 1800, end // 30 % 60) if end is not None else "survived"))
    print("   s from first  nearest seen enemy gun    dist  reach  order    point-to-it  hp    speed  given by")
    mine = j0[(g.frames[j0] >= f0) & (g.frames[j0] <= f1)]
    last_key, last_t, last_fr = None, None, f0 - 30
    for j in mine:
        fr = int(g.frames[j])
        u = g.units[j]
        lo, hi = np.searchsorted(g.frames, [fr, fr + 1])
        e = np.arange(lo, hi)
        ed = g.udef[e]
        ok = ((g.ually[e] != ally) & (g.ually[e] >= 0) & (g.d_g[ed] > 0) & (g.d_range[ed] > 0)
              & (((g.units[e, 10].astype(np.int64) >> (2 * kk)) & 3) > 0))
        e = e[ok]
        if len(e):
            dd = np.hypot(g.units[e, 4] - u[4], g.units[e, 5] - u[5])
            q = e[int(np.argmin(dd))]
            en = g.d_names.get(int(g.udef[q]), "?")
            ef = facts.get(en, {"range": float(g.d_range[g.udef[q]]), "speed": 0.0})
            reach = ef["range"] + vf["hull"] + ef["speed"] * SEND_S
            d, ex, ez = float(dd.min()), float(g.units[q, 4]), float(g.units[q, 5])
        else:
            en, reach, d, ex, ez = "-", float("nan"), float("nan"), float("nan"), float("nan")
        c = int(u[11])
        pt = float(np.hypot(u[12] - ex, u[13] - ez)) if u[12] >= 0 and np.isfinite(ex) else float("nan")
        key = (c, round(float(u[12])), round(float(u[13])))
        t = (fr - pf[0]) / 30.0
        w = why_at(why, uid, last_fr, fr)
        if key == last_key and w == "" and last_t is not None and t - last_t < 1.0:
            continue
        print("   %8.1f      %-22s %5.0f  %5.0f  %-8s %6s       %4.2f  %5.0f  %s" % (
            t, en, d, reach, CMD.get(c, str(c)), "-" if not np.isfinite(pt) else "%.0f" % pt, abs(float(u[8])),
            float(np.hypot(u[6], u[7])), w))
        last_key, last_t, last_fr = key, t, fr


def main(a):
    match = Path(a[0])
    team = seat_of(match, int(a[a.index("--team") + 1]) if "--team" in a else None)
    npz = Path(a[a.index("--npz") + 1]) if "--npz" in a else find_npz(match)
    if not npz:
        print("no recording for %s: a trace needs the unit samples" % match.name)
        return 1
    n = int(a[a.index("--n") + 1]) if "--n" in a else 5
    types = a[a.index("--types") + 1].split(",") if "--types" in a else None
    facts = unit_facts("tweakunits" in (match / "result.json").read_text(encoding="utf-8"))
    g = Game(str(npz), neg_share=0.0)
    why = reasons_of(match, team)
    if "--placed" in a:
        k = int(a[a.index("--placed") + 1])
        cnt = Counter({u: sum(1 for w in ws if w == "place") for u, (_, ws) in why.items()})
        death = {int(kv.get("uid", -1)): int(kv["frame"]) for kv in deaths(match, team)}
        top = [u for u, c in cnt.most_common(k) if c > 0]
        print("%s, team %d: %d units placed by the range rule, %d place orders; the %d placed most:" % (
            match.name, team, sum(1 for c in cnt.values() if c), sum(cnt.values()), len(top)))
        for u in top:
            trace_placed(g, team, u, why, facts, death)
        return 0
    rows = []
    for kv in deaths(match, team):
        vn, kn = kv["unit"], kv.get("atk", "?")
        vf = facts.get(vn)
        if vf is None or vf["range"] <= 0 or vf["fly"] or vn in KEEP or vn.endswith("com"):
            continue
        f, kid = int(kv["frame"]), int(kv.get("atkid", -1))
        if kn == "?":
            kid, kn, _, _ = last_hitter(g, int(kv.get("uid", -1)), f)
        kf = facts.get(kn)
        if kf is None or kf["fly"] or kid < 0:
            continue
        rows.append(dict(f=f, vn=vn, vm=float(kv.get("cost", vf["metal"])), uid=int(kv.get("uid", -1)), kn=kn, kid=kid))
    print("%s, team %d: %d deaths of the model's armed ground units to a ground killer; order reasons %s" % (
        match.name, team, len(rows), "logged" if why else "not logged (ARMYNET_ORDER_LOG unset in that game)"))
    for r in pick(rows, n, types):
        trace(g, team, r, why, facts)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
