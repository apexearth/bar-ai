#!/usr/bin/env python3
"""One game read closely, one seat (his direction 12-05: judge the model by reading one game, not by win/loss). Every
armed unit of the seat that died, in order, one line each:

  minute, unit and metal, killer; victim range/speed against the killer's; distance between them at death; the verdict
  from those facts; our army metal within ARMY_R of the victim (alone or not); the unit's last order (kind), how far
  its order point lay inside its own range of the killer (positive: sent closer than it needed to be), and seconds
  from that order to the death (orders of the same kind to within SAME_ORDER_R of the same point count as one). An
  attack order reads attack@N: its target stood N elmos from the killer (0: it was attacking its killer).

Verdicts, first that applies:
  turret it outranges      killed by a building with a shorter ground range than the victim's
  turret outranged it      killed by a building that outranges it
  killed by air            the killer flies
  killer unseen            our side neither saw nor had radar on the killer in the KILLER_SEEN_S before
  outranged it, died inside its reach   the victim's ground range clears the killer's real reach (range + the victim's hull
                           + SEND_S of the killer's walk); a thinner margin is read under the verdicts after
  outclassed in range, went in with the army   the killer outranges it, its last order was an attack or fight, and
                           our army stood within ARMY_R: the model's choice to go, not the range rule's (it should close
                           fast with the army or not go)
  could have outrun it     the victim is faster than the killer (by SPEED_EDGE)
  outclassed, no escape    the killer outranges it and is at least as fast
Avoidable: the first, the outranged and the outrun ones. Then the metal by verdict, the reach units (ground range over
REACH_R) by type, and the AVOID_TOP most expensive avoidable deaths.

Sources: the infolog's [BARAI_DEATH] lines (victim, killer type and id, both positions at the death) and the
recording's unit samples (orders, sight, our army; 1-s samples, so an order's time is to the second and only the
unit's current command is known, not its queue). Ranges and speeds are the unit types' (runtime/armynet/defs.json):
longest weapon that hurts ground (standard armour), speed in elmos/s.

    python tools/armynet/death_read.py <match dir> [--team N] [--npz <recording>]
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import Game  # noqa: E402

ARMY_R, KILLER_SEEN_S, SPEED_EDGE, REACH_R, AVOID_TOP = 600.0, 10, 1.05, 450.0, 10
SEND_S = 1.0   # serve.RS_SEND_S: a killer's reach on the victim is its range + the victim's hull + this long of its walk
WIPE_S = 10   # deaths with no attacker in the last WIPE_S seconds of the game: the end's wipe, set apart
MEMORY_S = 60   # the range rule remembers enemy armed units seen in the last MEMORY_S
SAME_ORDER_R = 200.0   # an AI re-gives an order every second or so: one to within this of the same point is the same order
CMD = {-1: "none", 0: "stop", 10: "move", 15: "patrol", 16: "fight", 20: "attack", 25: "guard"}
AVOIDABLE = ("turret it outranges", "outranged it, died inside its reach", "could have outrun it")
KV = re.compile(r"(\w+)=(\S+)")


def unit_facts(blitz=False):
    """Unit facts from the defs dump; a Battle Blitz game (tweakunits) reads the blitz dump, its tweaked stats."""
    d = json.loads((REPO / "runtime" / "armynet" / ("defs-blitz.json" if blitz else "defs.json")).read_text(encoding="utf-8"))
    ia = int(d["armor"].get("standard", d["armor"].get("default", 0)))
    out = {}
    for n, u in d["units"].items():
        rng = max((float(w.get("range", 0)) for w in u.get("weapons", []) if not w.get("interceptor")
                   and len(w.get("damages", [])) > ia and float(w["damages"][ia]) > 1.0), default=0.0)
        out[n] = {"range": rng, "speed": float(u.get("speed", 0.0)), "metal": float(u.get("metal", 0.0)),
                  "fly": bool(u.get("fly")), "building": bool(u.get("building")) or float(u.get("speed", 0)) <= 0,
                  "builder": bool(u.get("builder")),
                  "hull": (float(u.get("fx", 0) or 0) * float(u.get("fz", 0) or 0)) ** 0.5 * 8.0}
    return out


def seat_of(match, want):
    if want is not None:
        return want
    r = json.loads((match / "result.json").read_text(encoding="utf-8"))
    for t in r["teams"]:
        if str(t.get("version", "")).startswith("lane-"):
            return int(t["team"])
    return int(r["teams"][0]["team"])


def deaths(match, team):
    out = []
    with open(match / "infolog.txt", encoding="utf-8", errors="replace") as fh:
        for raw in fh:
            if "[BARAI_DEATH]" not in raw:
                continue
            kv = dict(KV.findall(raw.split("[BARAI_DEATH]", 1)[1]))
            if team is not None and (int(kv.get("team", -9)) != team or kv.get("built") != "1" or kv.get("mob") != "1"):
                continue
            out.append(kv)
    return out


def find_npz(match):
    for root in (REPO / "runtime" / "armynet" / "own-games-heldout", REPO / "runtime" / "armynet" / "own-games"):
        hit = list(root.glob("*/%s/%s.npz" % (match.name, match.name)))
        if hit:
            return hit[0]
    return None


def main(a):
    match = Path(a[0])
    team = seat_of(match, int(a[a.index("--team") + 1]) if "--team" in a else None)
    npz = Path(a[a.index("--npz") + 1]) if "--npz" in a else find_npz(match)
    blitz = "tweakunits" in (match / "result.json").read_text(encoding="utf-8")
    facts = unit_facts(blitz)
    g = Game(str(npz), neg_share=0.0) if npz else None
    names = g.d_names if g is not None else None
    missing = []
    if g is None:
        missing.append("no recording found: orders, sight and army nearby are blank")
    rows, air, from_hits, wipe = [], [0, 0.0], 0, [0, 0.0]
    dl = deaths(match, team)
    end_f = max((int(kv["frame"]) for kv in deaths(match, None)), default=0)
    for kv in dl:
        f, vn, kn = int(kv["frame"]), kv["unit"], kv.get("atk", "?")
        vf = facts.get(vn)
        if vf is None or vf["range"] <= 0:
            continue   # unarmed (builders, scouts without guns)
        if vf["fly"]:
            air[0] += 1
            air[1] += float(kv.get("cost", vf["metal"]))
            continue
        if kn == "?" and f >= end_f - WIPE_S * 30:   # the loser's units destroyed at the game's end
            wipe[0] += 1
            wipe[1] += float(kv.get("cost", vf["metal"]))
            continue
        vx, vz = float(kv["x"]), float(kv["z"])
        ax, az = float(kv.get("atkx", "nan")), float(kv.get("atkz", "nan"))
        if kn == "?" and g is not None:   # no attacker on the death (a wreck's blast, a crash): the last hit's
            kid, kn, ax, az = last_hitter(g, int(kv.get("uid", -1)), f)
            kv["atkid"] = str(kid)
            from_hits += kn != "?"
        kf = facts.get(kn)
        dist = float(np.hypot(vx - ax, vz - az)) if kn != "?" and np.isfinite(ax) else float("nan")
        vr, vs = vf["range"], vf["speed"]
        kr, ks = (kf["range"], kf["speed"]) if kf else (float("nan"), float("nan"))
        seen = order = None
        army = float("nan")
        if g is not None:
            seen, order, army = sample_facts(g, team, int(kv.get("uid", -1)), int(kv.get("atkid", -1)), f, vx, vz,
                                             facts, names, ax, az, vr)
        if kf is None:
            verdict = "killer unknown"
        elif kf["building"]:
            verdict = "turret it outranges" if vr > kr + vf["hull"] else "turret outranged it"
        elif kf["fly"]:
            verdict = "killed by air"
        elif seen is False:
            verdict = "killer unseen"
        elif vr > kr + vf["hull"] + ks * SEND_S:   # the real reach, as serve.range_place
            verdict = "outranged it, died inside its reach"
        elif order is not None and (order[0].startswith("attack") or order[0] == "fight") and army > 0:
            verdict = "outclassed in range, went in with the army"
        elif vs > ks * SPEED_EDGE:
            verdict = "could have outrun it"
        else:
            verdict = "outclassed, no escape"
        rows.append(dict(f=f, vn=vn, vm=float(kv.get("cost", vf["metal"])), kn=kn, vr=vr, vs=vs, kr=kr, ks=ks,
                         dist=dist, verdict=verdict, army=army, order=order))
    print("%s, team %d: %d armed ground units of ours died (finished; %d with the killer from the last hit, the "
          "death line naming none); aircraft lost %d, %.0f metal, not read here; %d (%.0f metal) removed at the "
          "game's end%s" % (
              match.name, team, len(rows), from_hits, air[0], air[1], wipe[0], wipe[1],
              "" if g is not None else "; " + missing[0]))
    print(" min  unit (metal)          killer             range/speed vs killer   dist  verdict                     "
          "army@600  order (inside own range, s before; K killer known at the order, k? not)")
    for r in rows:
        o = r["order"]
        os_ = "-" if o is None else "%s %s %s%s" % (o[0], "-" if o[1] is None else "%+.0f" % o[1],
                                                   "-" if o[2] is None else "%.0fs" % o[2], {True: " K", False: " k?"}.get(o[3], ""))
        print("%4.1f  %-21s %-18s %4.0f/%-3.0f vs %4.0f/%-3.0f      %5.0f  %-27s %8.0f  %s" % (
            r["f"] / 1800, "%s (%.0f)" % (r["vn"], r["vm"]), r["kn"], r["vr"], r["vs"], r["kr"], r["ks"], r["dist"],
            r["verdict"], r["army"], os_))
    by = defaultdict(lambda: [0, 0.0])
    for r in rows:
        by[r["verdict"]][0] += 1
        by[r["verdict"]][1] += r["vm"]
    tot = sum(v[1] for v in by.values()) or 1.0
    print("\nby verdict (count, metal, share of metal):")
    for k, (n, m) in sorted(by.items(), key=lambda kv_: -kv_[1][1]):
        print("  %-44s %4d %8.0f %5.1f%%%s" % (k, n, m, 100 * m / tot, "  avoidable" if k in AVOIDABLE else ""))
    reach = [r for r in rows if r["vr"] > REACH_R]
    if reach:
        print("\nreach units (ground range over %.0f), by type:" % REACH_R)
        t = defaultdict(list)
        for r in reach:
            t[r["vn"]].append(r)
        for vn, rs in sorted(t.items(), key=lambda kv_: -sum(r["vm"] for r in kv_[1])):
            mix = defaultdict(int)
            for r in rs:
                mix[r["verdict"]] += 1
            alone = sum(1 for r in rs if r["army"] == r["army"] and r["army"] < r["vm"])
            print("  %-12s %3d died, %6.0f metal; %s; alone (less army near than itself) %d" % (
                vn, len(rs), sum(r["vm"] for r in rs), ", ".join("%s %d" % kv_ for kv_ in sorted(mix.items(),
                                                                                                key=lambda x: -x[1])),
                alone))
    avo = [r for r in rows if r["verdict"] in AVOIDABLE and r["order"] is not None and r["order"][3] is not None]
    kn_ = [r for r in avo if r["order"][3]]
    print("\navoidable deaths with an order: %d, %.0f metal; the killer known at the order %d, %.0f metal" % (
        len(avo), sum(r["vm"] for r in avo), len(kn_), sum(r["vm"] for r in kn_)))
    rs_ = [r for r in kn_ if r["verdict"] == "outranged it, died inside its reach" and r["order"][4] is not None]
    ins = [r for r in rs_ if r["order"][4] <= r["kr"] + 50]
    print("  of those outranged-it deaths with both units sampled at the order: %d; already inside the killer's reach "
          "(range + 50) when ordered %d (%.0f metal), outside it %d (%.0f metal)" % (
              len(rs_), len(ins), sum(r["vm"] for r in ins), len(rs_) - len(ins),
              sum(r["vm"] for r in rs_ if r not in ins)))
    av = sorted((r for r in rows if r["verdict"] in AVOIDABLE), key=lambda r: -r["vm"])[:AVOID_TOP]
    print("\nthe %d most expensive avoidable deaths:" % len(av))
    for r in av:
        o = r["order"]
        print("  %4.1f min %-10s (%4.0f) by %-10s %s; %.0f apart, its range %.0f, killer's %.0f; army near %.0f; order %s" % (
            r["f"] / 1800, r["vn"], r["vm"], r["kn"], r["verdict"], r["dist"], r["vr"], r["kr"], r["army"],
            "-" if o is None else "%s, point %s inside its own range of the killer, %s before" % (
                o[0], "-" if o[1] is None else "%.0f" % o[1], "-" if o[2] is None else "%.0fs" % o[2]) + (
                "; killer known at the order" if o[3] else "; killer not known at the order" if o[3] is False else "")))
    print("\nnot in the data: the order queue beyond the current command; which decision gave the order (model or "
          "rule); the killer's own order; positions between 1-s samples.")
    return 0


def last_hitter(g, uid, f):
    """The attacker of the victim's last hit in the KILLER_SEEN_S before its death, its type and last sampled place."""
    h = g.hits
    lo, hi = np.searchsorted(h[:, 0], [f - KILLER_SEEN_S * 30, f + 1])
    sel = np.flatnonzero((h[lo:hi, 2].astype(np.int64) == uid) & (h[lo:hi, 1] >= 0)) + lo
    if not len(sel):
        return -1, "?", float("nan"), float("nan")
    kid = int(h[sel[-1], 1])
    rows = np.flatnonzero(g.uid[:np.searchsorted(g.frames, f + 1)] == kid)
    if not len(rows):
        return kid, "?", float("nan"), float("nan")
    j = rows[-1]
    return kid, g.d_names.get(int(g.udef[j]), "?"), float(g.units[j, 4]), float(g.units[j, 5])


def sample_facts(g, team, uid, kid, f, vx, vz, facts, names, ax, az, vr):
    """From the recording: whether our side saw the killer (sight or radar) in the KILLER_SEEN_S before; the victim's
    last order (kind, how far its point lay inside its own range of the killer, seconds before the death); our army
    metal within ARMY_R of the victim at its last sample."""
    ally = g.ally_of.get(team, -9)
    k = g.allies.index(ally) if ally in g.allies else 0
    lo, hi = np.searchsorted(g.frames, [f - KILLER_SEEN_S * 30, f + 1])
    seen = None
    if kid >= 0:
        sel = np.flatnonzero(g.uid[lo:hi] == kid) + lo
        if len(sel):
            bits = (g.units[sel, 10].astype(np.int64) >> (2 * k)) & 3
            seen = bool(np.any(bits > 0))
    order = None
    sel = np.flatnonzero(g.uid[:hi] == uid)
    if len(sel):
        last = sel[-1]
        c, tx, tz = int(g.units[last, 11]), float(g.units[last, 12]), float(g.units[last, 13])
        t0 = g.frames[last]
        for j in sel[::-1]:
            u = g.units[j]
            if int(u[11]) != c or np.hypot(u[12] - tx, u[13] - tz) > SAME_ORDER_R:
                break
            t0 = g.frames[j]
        inside = vr - float(np.hypot(tx - ax, tz - az)) if tx >= 0 and np.isfinite(ax) else None
        kind = CMD.get(c, str(c))
        if kind == "attack" and inside is not None:   # its point is the target unit: say how far that was from the killer
            kind, inside = "attack@%.0f" % (vr - inside), None
        known = None
        if kid >= 0:   # the range rule's threats: enemy armed units our side saw in the MEMORY_S before the order
            s0, s1 = np.searchsorted(g.frames, [t0 - MEMORY_S * 30, t0 + 1])
            ks = np.flatnonzero(g.uid[s0:s1] == kid) + s0
            known = bool(len(ks)) and bool(np.any(((g.units[ks, 10].astype(np.int64) >> (2 * k)) & 3) > 0))
        gap = None   # victim to killer at the order, from both units' samples at its start
        if kid >= 0:
            a0_, a1_ = np.searchsorted(g.frames, [t0, t0 + 1])
            pv = np.flatnonzero(g.uid[a0_:a1_] == uid) + a0_
            pk = np.flatnonzero(g.uid[a0_:a1_] == kid) + a0_
            if len(pv) and len(pk):
                gap = float(np.hypot(*(g.units[pv[0], 4:6] - g.units[pk[0], 4:6])))
        order = (kind, inside, (f - t0) / 30.0 if c not in (-1, 0) else None, known, gap)
    army = 0.0
    lf = g.frames[hi - 1] if hi > 0 else 0
    a0, a1 = np.searchsorted(g.frames, [lf, lf + 1])
    for j in range(a0, a1):
        if g.ually[j] != ally or g.uid[j] == uid or g.units[j, 9] < 1.0:
            continue
        nm = names.get(int(g.udef[j])) if names else None
        fu = facts.get(nm) if nm else None
        if fu is None or fu["range"] <= 0 or fu["building"]:
            continue
        if np.hypot(g.units[j, 4] - vx, g.units[j, 5] - vz) <= ARMY_R:
            army += fu["metal"]
    return seen, order, army


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
