#!/usr/bin/env python3
"""Side-level loss score (Fable 12-05): per seat per game, the economy metal the enemy killed, and how much of it died
where the side's army could have stopped it.

Each economy building (replay_dataset.ECO, static) the enemy killed, at its death frame fd and place:
- in reach: at fd - LEAD_S, an own finished armed ground unit (class army) within its reach of the place, reach = its
  speed x LEAD_S, capped at CAP (it could have been there by the death);
- outweighed: the own armed metal in reach of the place, summed, exceeded the enemy metal (army, air, commander) within
  ATT_R of the place at the last snapshot at or before fd (the attackers). With no attacker seen there (long range,
  out of sight), any own metal in reach counts as outweighing; the share of loss with no attacker seen is reported.
Split at EARLY_MIN minutes. Seats as raid_answer.seat_kinds (model / rules / barbctl / human / ai).

    python tools/armynet/side_loss.py --list <npz list> [--list ...] [--seats model,rules,...] [--save rows.npz]
    python tools/armynet/side_loss.py --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
from data import Game  # noqa: E402

LEAD_S = 30
CAP = 1500.0
ATT_R = 1000.0
EARLY_MIN = 8
ARMY, AIR, COM = 3, 4, 2
COLS = ("seat", "game", "team", "frame", "value", "reach_any", "outweigh", "att_seen", "own_m", "att_m", "tot_m", "foe_m")


def snap(g, f):
    """rows of the last snapshot at or before f"""
    k = int(np.searchsorted(g.frames, f, "right")) - 1
    if k < 0:
        return slice(0, 0)
    fr = g.frames[k]
    a, b = np.searchsorted(g.frames, [fr, fr + 1])
    return slice(int(a), int(b))


def game(path):
    g = Game(path)
    z = np.load(path)
    if "kills" not in z.files or not len(z["kills"]):
        return []
    kills = z["kills"]
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    metal = g.d_metal[g.udef]
    speed = g.d_speed[g.udef]
    teams = sorted(t for t in set(g.uteam[g.ucls == COM].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, teams)
    ally = {t: g.ally_of.get(t, t) for t in set(g.uteam.tolist()) if t >= 0}
    eco = np.asarray(g.d_eco, bool)
    out = []
    for k in kills:
        f, d, t, v, by, kx, kz = int(k[0]), int(k[2]), int(k[3]), float(k[4]), float(k[5]), float(k[6]), float(k[7])
        if t not in kinds or by <= 0 or d < 0 or d >= len(eco) or not eco[d]:
            continue
        s0 = snap(g, f - LEAD_S * 30)
        own = (g.uteam[s0] == t) & (g.ucls[s0] == ARMY) & built[s0]
        dist = np.hypot(x[s0][own] - kx, zz[s0][own] - kz)
        reach = np.minimum(speed[s0][own] * LEAD_S, CAP)
        inr = dist <= reach
        own_m = float(metal[s0][own][inr].sum())
        foe0 = np.isin(g.ucls[s0], (ARMY, AIR)) & built[s0] & np.array(
            [int(w) in ally and ally[int(w)] != ally[t] for w in g.uteam[s0]], bool)
        foe_m = float(metal[s0][foe0].sum())
        s1 = snap(g, f)
        ut = g.uteam[s1]
        en = np.isin(g.ucls[s1], (ARMY, AIR, COM)) & built[s1] & np.array(
            [int(w) in ally and ally[int(w)] != ally[t] for w in ut], bool)
        att = en & (np.hypot(x[s1] - kx, zz[s1] - kz) <= ATT_R)
        att_m = float(metal[s1][att].sum())
        out.append({"seat": kinds[t], "game": Path(path).stem, "team": t, "frame": f, "value": v,
                    "reach_any": bool(inr.any()), "outweigh": own_m > att_m and inr.any(), "att_seen": bool(att.any()),
                    "own_m": own_m, "att_m": att_m, "tot_m": float(metal[s0][own].sum()), "foe_m": foe_m})
    return out


def parts(R):
    """the loss cut five ways: outweighed in reach; smaller force in reach, the seat's whole army over the attackers or
    not; nothing in reach, the whole army over the attackers or not (over: army exists elsewhere, a share-out failure;
    not: no army to send, a trade or production failure); and the strict cut beside the two 'army elsewhere' parts:
    our whole army over their whole army (ground and air) then, the lower bound on share-out"""
    inr, ow = R["reach_any"].astype(bool), R["outweigh"].astype(bool)
    big = R["tot_m"] > R["att_m"] if "tot_m" in R else np.zeros(len(inr), bool)
    return (("outweighed", ow), ("smaller, army elsewhere", inr & ~ow & big), ("smaller, no army", inr & ~ow & ~big),
            ("none, army elsewhere", ~inr & big), ("none, no army", ~inr & ~big),
            ("elsewhere strict", ~ow & big & (R["tot_m"] > R["foe_m"] if "foe_m" in R else np.zeros(len(inr), bool))))


def report(R, label=None):
    early = R["frame"] < EARLY_MIN * 1800
    seat_of = R["seat"] if label is None else label
    P = parts(R)
    print("economy metal the enemy killed, per seat (metal per seat-game); the not-outweighed loss split by what was in"
          " reach and whether the seat's whole army then outweighed the attackers")
    head = "%7s %7s | " % ("total", "reach") + " ".join("%12s" % n.split(",")[0][:12] for n, _ in P)
    print("  %-18s %5s | %-70s | %s" % ("seat", "seats", "first %d min: " % EARLY_MIN + head, "after: " + head))
    print("  %-18s %5s | %-70s |" % ("", "", "  (outweighed; smaller+army elsewhere; smaller+no army; none+army elsewhere;"
                                               " none+no army; strict: army elsewhere and our whole army over theirs)"))
    for seat in sorted(set(seat_of)):
        s = seat_of == seat
        n = max(len(set(zip(R["game"][s], R["team"][s]))), 1)
        cells = []
        for m in (s & early, s & ~early):
            v = R["value"]
            cells.append("%7.0f %7.0f | " % (v[m].sum() / n, v[m & R["reach_any"].astype(bool)].sum() / n) +
                         " ".join("%12.0f" % (v[m & c].sum() / n) for _, c in P))
        print("  %-18s %5d | %-70s | %s" % (seat, n, cells[0], cells[1]))
    print("  (seats counted only when they lost economy to the enemy)")


def main(a):
    if "--load" in a:
        z = np.load(a[a.index("--load") + 1], allow_pickle=True)
        report({c: z[c] for c in COLS if c in z.files})
        return 0
    paths = []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
    seats = set(a[a.index("--seats") + 1].split(",")) if "--seats" in a else None
    rows = []
    for p in paths:
        try:
            r = game(p)
        except Exception as e:
            print("skip %s: %r" % (p, e), file=sys.stderr)
            continue
        rows += [x for x in r if seats is None or x["seat"] in seats]
    R = {c: np.array([r[c] for r in rows]) for c in COLS}
    if "--save" in a:
        np.savez_compressed(a[a.index("--save") + 1], **R)
    report(R)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
