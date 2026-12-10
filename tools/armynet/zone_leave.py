#!/usr/bin/env python3
"""When the zone model takes armed ground units out of their zone, per lane, from each game's recording
(orders.txt.gz) and the helper's zone-order lines (a unit is ordered out when it is in an order with d >= 1):

home      at each decision (every 10 s), units in a zone with a building of their own seat within one zone and no
          enemy their side sees in their zone: metal ordered out over metal standing there
contact   the same for units with an enemy their side sees in their zone
cleared   a zone where their side saw an enemy at second t and none at t+1: each unit that stood in it at both
          seconds starts an episode, closed by the first zone order that takes it out (seconds from t), by leaving
          on an earlier command, by a new sighting there, by its death, or by the game's end

    python tools/armynet/zone_leave.py <match> [...]
"""
import collections
import re
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import army_orders as ao

ZONE = 512


def zone(x, z):
    return int(x // ZONE), int(z // ZONE)


def lanes_of(match: Path) -> dict[int, str]:
    """team -> ShortName-Version of its AI, from script.txt, for the seats that have a helper serve log"""
    served = {int(f.name.split("armynet-t")[1].split("-")[0]) for f in match.glob("*armynet-t*-serve.log")}
    out = {}
    for blk in re.findall(r"\[AI\d+\]\s*\{(.*?)\}", (match / "script.txt").read_text(errors="replace"), re.S):
        kv = dict(re.findall(r"(\w+)=([^;]*);", blk))
        if int(kv.get("Team", -1)) in served:
            out[int(kv["Team"])] = "%s-%s" % (kv.get("ShortName"), kv.get("Version"))
    return out


def read(match: Path, acc):
    rec = ao.recording_for(match)
    if rec is None:
        print("%s: no recording" % match)
        return
    D, team_ally, allies, U, K = ao.parse(rec)
    lane = lanes_of(match)
    out_at = collections.defaultdict(set)
    for t, f, idle, dz, alone, ids in ao.logged_orders(match):
        if dz >= 1:
            out_at[(t, f // 30)].update(ids)
    armed = {d for d, x in D.items() if x[1] == "army" and x[5] > 0}
    static = {d for d, x in D.items() if x[1] == "static"}
    aidx = {a: i for i, a in enumerate(allies)}

    def seen(mask, ally):
        return (mask // 4 ** aidx[ally]) % 4 & 1

    secs = sorted(U)
    last_static = []
    prev_en = {}
    prev_pos = {}
    ep = {}  # uid -> [zone, t_last, metal, team]

    def close(uid, how, s):
        z, t0, m, t = ep.pop(uid)
        a = acc[lane[t]]
        a["ep_" + how] += m
        a["ep_n"] += 1
        if how == "ordered":
            a["delays"].append((s - t0, m))
        a["clear_ms"] += m * (s - t0)

    for s in secs:
        rows = U[s]
        if s % 10 == 0:
            last_static = [r for r in rows if r[1] in static]
        mob = [r for r in rows if r[1] not in static]
        en = collections.defaultdict(set)  # ally -> zones with a seen enemy
        for r in mob + last_static:
            ra = team_ally.get(r[2])
            for a in aidx:
                if a != ra and seen(r[5], a):
                    en[a].add(zone(r[3], r[4]))
        own_b = collections.defaultdict(set)
        for r in last_static:
            own_b[r[2]].add(zone(r[3], r[4]))
        pos = {}
        for r in mob:
            if r[1] not in armed or r[2] not in lane:
                continue
            uid, t = r[0], r[2]
            a_ = team_ally[t]
            z = zone(r[3], r[4])
            pos[uid] = (z, t, D[r[1]][2])
            m = D[r[1]][2]
            ordered = uid in out_at.get((t, s), ())
            if uid in ep:
                if ordered:
                    close(uid, "ordered", s)
                elif z != ep[uid][0]:
                    close(uid, "moved", s)
                elif z in en[a_]:
                    close(uid, "recontact", s)
            elif z not in en[a_] and z in prev_en.get(a_, ()) and prev_pos.get(uid, (None,))[0] == z:
                ep[uid] = [z, s - 1, m, t]
            if s % 10 == 0:
                acc_l = acc[lane[t]]
                if z in en[a_]:
                    acc_l["contact_m"] += m
                    acc_l["contact_out"] += m * ordered
                elif any(abs(z[0] - b[0]) <= 1 and abs(z[1] - b[1]) <= 1 for b in own_b[t]):
                    acc_l["home_m"] += m
                    acc_l["home_out"] += m * ordered
        for uid in [u for u in ep if u not in pos]:
            close(uid, "died", s)
        prev_en, prev_pos = en, pos
    for uid in list(ep):
        close(uid, "stayed", secs[-1])
    for t in set(lane.values()):
        acc[t]["games"] += 1
        acc[t]["minutes"] += (secs[-1] - secs[0]) / 60


def wq(pairs, q):
    pairs = sorted(pairs)
    tot = sum(m for _, m in pairs)
    acc_ = 0.0
    for v, m in pairs:
        acc_ += m
        if acc_ >= q * tot:
            return v
    return float("nan")


def main():
    acc = collections.defaultdict(lambda: collections.defaultdict(float, delays=[]))
    for m in sys.argv[1:]:
        read(Path(m), acc)
    print("lane          games  home out/dec  contact out/dec | cleared: metal  ordered  moved  recontact  died  stayed"
          "  delay med/p75 s  metal-s standing per min")
    for lane, a in sorted(acc.items()):
        ep = sum(a["ep_" + k] for k in ("ordered", "moved", "recontact", "died", "stayed")) or 1
        print("%-13s %5d  %12.3f  %15.3f | %14.0f  %7.2f  %5.2f  %9.2f  %4.2f  %6.2f  %7.0f/%-7.0f  %10.0f" % (
            lane, a["games"], a["home_out"] / max(a["home_m"], 1), a["contact_out"] / max(a["contact_m"], 1), ep,
            a["ep_ordered"] / ep, a["ep_moved"] / ep, a["ep_recontact"] / ep, a["ep_died"] / ep, a["ep_stayed"] / ep,
            wq(a["delays"], .5), wq(a["delays"], .75), a["clear_ms"] / max(a["minutes"], 1)))


if __name__ == "__main__":
    main()
