"""Our aircraft sent at heavy enemy ground units, from an orders recording (tools/replay_orders.py).

Per seat: armed aircraft built, lost (metal), enemy metal our aircraft killed; and the attack-unit orders that sent one
of our aircraft at an enemy mobile ground unit of `--heavy` metal or more (a Behemoth and its kind): planes, the
order's depth (0 at our side's buildings, 1 at theirs), how many of those planes died within 90 s and the damage they
did to that target. By minute, so a model-held span can be read apart from the cap overflow (the bridge's minute lines).
    python tools/armynet/air_heavy.py <orders.txt.gz> --teams 12,14,15,16 [--heavy 3000]"""
import argparse
import collections
import gzip

import numpy as np


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rec")
    ap.add_argument("--teams", required=True)
    ap.add_argument("--heavy", type=float, default=3000.0)
    a = ap.parse_args()
    ours = {int(t) for t in a.teams.split(",")}
    D, ally, udef, uteam, pos = {}, {}, {}, {}, {}
    orders, kills, dmg, built, bld = [], [], collections.defaultdict(float), [], collections.defaultdict(list)
    with gzip.open(a.rec, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            p = line.split()
            if not p:
                continue
            k = p[0]
            if k == "D" and len(p) >= 10:
                D[int(p[1])] = dict(name=p[2], cls=p[3], m=float(p[4]), spd=float(p[6]), gdps=float(p[8]), aa=float(p[9]))
            elif k == "T":
                ally[int(p[1])] = int(p[2])
            elif k == "U" and len(p) >= 15:
                uid, d, t = int(p[2]), int(p[3]), int(p[4])
                udef[uid], uteam[uid] = d, t
                pos[uid] = (int(p[1]), float(p[5]), float(p[6]))
                if D.get(d, {}).get("spd", 1) == 0 and int(p[1]) % 9000 == 0:
                    bld[(int(p[1]) // 9000, ally.get(t))].append((float(p[5]), float(p[6])))
            elif k == "C" and len(p) >= 9 and p[5] == "20":
                prm = p[9].split(",") if len(p) > 9 else []
                if len(prm) == 1:
                    orders.append((int(p[1]), int(p[2]), int(p[3]), int(p[4]), int(float(prm[0])), float(p[7]), float(p[8])))
            elif k == "K" and len(p) >= 10:
                kills.append((int(p[1]), int(p[2]), int(p[3]), int(p[4]), int(p[8]), int(p[9])))
            elif k == "X" and len(p) >= 5:
                dmg[(int(p[2]), int(p[3]))] += float(p[4])
            elif k == "F" and len(p) >= 4:
                built.append((int(p[1]), int(p[2]), int(p[3]), int(p[4])))
    air = {d for d, x in D.items() if x["cls"] == "air" and (x["gdps"] > 0 or x["aa"] > 0)}
    our_ally = {ally[t] for t in ours if t in ally}
    died = {uid: (f, t) for f, uid, d, t, ad, at in kills}

    def depth(x, z, f):
        b = f // 9000
        mine = [q for (bb, al), v in bld.items() if bb <= b and al in our_ally for q in v]
        theirs = [q for (bb, al), v in bld.items() if bb <= b and al not in our_ally and al is not None for q in v]
        if not mine or not theirs:
            return float("nan")
        m, e = np.mean(mine, 0), np.mean(theirs, 0)
        ax = e - m
        return float(np.dot(np.array([x, z]) - m, ax) / max(np.dot(ax, ax), 1e-9))

    for t in sorted(ours):
        b = [u for f, u, d, tt in built if tt == t and d in air]
        lost = sum(D[d]["m"] for f, u, d, tt, ad, at in kills if tt == t and d in air)
        nlost = sum(1 for f, u, d, tt, ad, at in kills if tt == t and d in air)
        killed = sum(D.get(d, {}).get("m", 0) for f, u, d, tt, ad, at in kills if at == t and ad in air and tt not in ours)
        print(f"t{t}: armed aircraft built {len(b)}, lost {nlost} ({lost:.0f} metal), enemy metal killed by our aircraft {killed:.0f}")
        by_min = collections.defaultdict(lambda: [set(), 0, 0.0, [], 0.0])
        for f, tt, uid, d, tgt, x, z in orders:
            if tt != t or d not in air:
                continue
            td = udef.get(tgt)
            if td is None or uteam.get(tgt) in ours or ally.get(uteam.get(tgt)) in our_ally:
                continue
            x_ = D.get(td, {})
            if x_.get("cls") != "army" or x_.get("m", 0) < a.heavy:
                continue
            r = by_min[f // 1800]
            if uid in r[0]:
                continue
            r[0].add(uid)
            r[2] += D[d]["m"]
            dd = died.get(uid)
            if dd and f <= dd[0] <= f + 2700:
                r[1] += 1
                r[4] += D[d]["m"]
            r[3].append(depth(x, z, f))
        tot = [0, 0, 0.0, 0.0]
        for mnt in sorted(by_min):
            n, dead, sent, dps_, lostm = len(by_min[mnt][0]), by_min[mnt][1], by_min[mnt][2], by_min[mnt][3], by_min[mnt][4]
            hit = sum(v for (att, vic), v in dmg.items() if att in by_min[mnt][0])
            print(f"   min {mnt:2d}: {n:3d} planes at heavies, depth median {np.nanmedian(dps_):.2f}, died within 90 s {dead}"
                  f" ({lostm:.0f} of {sent:.0f} metal), their damage this game {hit:.0f}")
            tot[0] += n; tot[1] += dead; tot[2] += sent; tot[3] += lostm
        if tot[0]:
            print(f"   all: {tot[0]} plane-orders at heavies, {tot[1]} died within 90 s ({tot[3]:.0f} of {tot[2]:.0f} metal)")


if __name__ == "__main__":
    main()
