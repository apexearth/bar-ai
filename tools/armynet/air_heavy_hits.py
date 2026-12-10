"""Our aircraft that DAMAGED a heavy enemy ground unit, from an orders recording's X (damage) lines: catches
ground-aimed bomb runs that air_heavy.py (attack-unit orders only) cannot see.

Per group of seats: planes that hit a heavy (cost >= --heavy), by plane type; the damage they did to heavies as metal
(damage / the heavy's health * its cost) against the metal of those planes that died within 90 s of their first hit
on one; and what the same planes did to everything else.
    python tools/armynet/air_heavy_hits.py <orders.txt.gz> --group model=12,14,15,16 --group rules=10,11,13,17
"""
import argparse
import collections
import gzip


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("rec")
    ap.add_argument("--group", action="append", required=True)
    ap.add_argument("--heavy", type=float, default=3000.0)
    a = ap.parse_args()
    groups = {}
    for g in a.group:
        name, teams = g.split("=")
        for t in teams.split(","):
            groups[int(t)] = name
    D, ally, udef, uteam = {}, {}, {}, {}
    hits, died = [], {}
    with gzip.open(a.rec, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            k = line[:2]
            if k == "X ":
                p = line.split()
                hits.append((int(p[1]), int(p[2]), int(p[3]), float(p[4])))
            elif k == "U ":
                p = line.split()
                if len(p) >= 5:
                    udef[int(p[2])], uteam[int(p[2])] = int(p[3]), int(p[4])
            elif k == "K ":
                p = line.split()
                if len(p) >= 4:
                    died.setdefault(int(p[2]), int(p[1]))
            elif k == "D ":
                p = line.split()
                if len(p) >= 10:
                    D[int(p[1])] = dict(name=p[2], cls=p[3], m=float(p[4]), hp=max(float(p[5]), 1.0))
            elif k == "T ":
                p = line.split()
                ally[int(p[1])] = int(p[2])
    our_ally = {ally.get(t) for t in groups}
    first = {}
    heavy_m = collections.defaultdict(float)
    other_m = collections.defaultdict(float)
    for f, att, vic, amt in hits:
        t = uteam.get(att)
        if t not in groups or D.get(udef.get(att), {}).get("cls") != "air":
            continue
        if ally.get(uteam.get(vic)) in our_ally:
            continue
        vd = D.get(udef.get(vic))
        if vd is None:
            continue
        mval = amt / vd["hp"] * vd["m"]
        if vd["cls"] == "army" and vd["m"] >= a.heavy:
            heavy_m[att] += mval
            first.setdefault(att, f)
        else:
            other_m[att] += mval
    vic_air = collections.defaultdict(lambda: collections.defaultdict(float))
    vic_all = collections.defaultdict(float)
    vic_last = {}
    for f, att, vic, amt in hits:
        vd = D.get(udef.get(vic))
        if vd is None or vd["cls"] != "army" or vd["m"] < a.heavy or ally.get(uteam.get(vic)) in our_ally:
            continue
        vic_all[vic] += amt
        t = uteam.get(att)
        if t in groups and D.get(udef.get(att), {}).get("cls") == "air":
            vic_air[vic][groups[t]] += amt
            vic_last[vic] = f
    for g in sorted(set(groups.values())):
        vs = [v for v in vic_air if vic_air[v].get(g, 0) > 0]
        dead = [v for v in vs if v in died and died[v] <= vic_last[v] + 3600]
        share = [vic_air[v][g] / max(vic_all[v], 1) for v in dead]
        print(f"{g}: heavies our planes hit {len(vs)} ({sum(D[udef[v]]['m'] for v in vs):.0f} metal); died within 120 s of the "
              f"last air hit {len(dead)} ({sum(D[udef[v]]['m'] for v in dead):.0f} metal); air share of their damage, "
              f"median {sorted(share)[len(share) // 2] if share else 0:.0%}; survivors' damage from our air "
              f"{sum(vic_air[v][g] / D[udef[v]]['hp'] * D[udef[v]]['m'] for v in vs if v not in dead):.0f} metal")
    out = collections.defaultdict(lambda: collections.defaultdict(lambda: [0, 0, 0.0, 0.0, 0.0, 0.0]))
    for att, f0 in first.items():
        g, dd = groups[uteam[att]], D[udef[att]]
        r = out[g][dd["name"]]
        r[0] += 1
        r[2] += heavy_m[att]
        r[3] += other_m[att]
        r[5] += dd["m"]
        df = died.get(att)
        if df is not None and f0 <= df <= f0 + 2700:
            r[1] += 1
            r[4] += dd["m"]
    for g in sorted(out):
        tot = [0, 0, 0.0, 0.0, 0.0, 0.0]
        print(g)
        for name, r in sorted(out[g].items(), key=lambda kv: -kv[1][0]):
            print(f"   {name:12s} planes {r[0]:4d}  died within 90 s {r[1]:4d} ({r[4]:7.0f} of {r[5]:7.0f} metal)  "
                  f"heavy metal damaged {r[2]:7.0f}  other metal damaged {r[3]:7.0f}")
            tot = [x + y for x, y in zip(tot, r)]
        print(f"   ALL          planes {tot[0]:4d}  died within 90 s {tot[1]:4d} ({tot[4]:7.0f} of {tot[5]:7.0f} metal)  "
              f"heavy metal damaged {tot[2]:7.0f}  other metal damaged {tot[3]:7.0f}")


if __name__ == "__main__":
    main()
