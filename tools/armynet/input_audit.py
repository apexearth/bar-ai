"""Merge the live helper's input audit (--zone-audit <prefix>: one <prefix>-t<seat>.json per seat) into one JSON per game
and a table: per plane and per group feature, the share of decisions where it is all zero, and mean, std, min, max over
its non-zero values (planes: on-map cells; groups: live groups), split team / duel.

    python tools/armynet/input_audit.py <out.json> <seat json> [...]"""
import json
import math
import sys

PLANES = ["e_mob_hp", "e_mob_gdps", "e_mob_adps", "e_air_hp", "e_st_gdps", "e_st_hp", "e_eco_hp",
          "o_mob_hp", "o_mob_gdps", "o_mob_adps", "o_air_hp", "o_st_gdps", "o_st_hp", "o_eco_hp",
          "direct", "bombard", "closing10", "closing60", "sight", "radar", "since_seen", "own_lost", "enemy_lost",
          "unseen_dmg", "water", "minute", "income", "e_makers", "own_army", "enemy_army", "e_mex", "free_spots", "mask"]
GROUPS = ["log_count", "log_hp", "log_gdps", "log_adps", "range_mean", "range_max", "speed_min", "hp_share",
          "order_share", "order_dx", "order_dy", "order_same", "since_order", "zone_x", "zone_y"] + \
         ["class_%d" % i for i in range(8)] + ["log_minute", "pos_x", "pos_z", "spread_x", "spread_z"] + \
         ["zero_%d" % i for i in range(28, 32)]


def merge(files):
    acc = {}
    for fn in files:
        d = json.load(open(fn))
        kind = "team" if d["team"] else "duel"
        a = acc.setdefault(kind, {"seats": [], "planes": None, "groups": None, "f16": d["f16"], "model_planes": d["model_planes"]})
        a["seats"] += d["seats"]
        for key in ("planes", "groups"):
            if a[key] is None:
                a[key] = [dict(x) for x in d[key]]
                continue
            for x, y in zip(a[key], d[key]):
                had, has = x["nz"] > 0, y["nz"] > 0
                for f in ("dec", "zero", "cells", "nz", "s", "ss"):
                    x[f] += y[f]
                x["mn"] = min(x["mn"], y["mn"]) if had and has else (x["mn"] if had else y["mn"])
                x["mx"] = max(x["mx"], y["mx"]) if had and has else (x["mx"] if had else y["mx"])
    return acc


def stats(x):
    n = x["nz"]
    mean = x["s"] / n if n else 0.0
    var = max(x["ss"] / n - mean * mean, 0.0) if n else 0.0
    return {"decisions": int(x["dec"]), "zero_share": x["zero"] / x["dec"] if x["dec"] else None,
            "nonzero_cell_share": n / x["cells"] if x["cells"] else None,
            "mean": mean, "std": math.sqrt(var), "min": x["mn"] if n else 0.0, "max": x["mx"] if n else 0.0}


def main():
    out, files = sys.argv[1], sys.argv[2:]
    acc = merge(files)
    res = {}
    for kind, a in acc.items():
        res[kind] = {"seats": sorted(a["seats"]), "f16": a["f16"], "model_planes": a["model_planes"],
                     "planes": {PLANES[i] if i < len(PLANES) else "p%d" % i: dict(stats(x), index=i) for i, x in enumerate(a["planes"])},
                     "groups": {GROUPS[i]: dict(stats(x), index=i) for i, x in enumerate(a["groups"])}}
    json.dump(res, open(out, "w"), indent=1)
    for kind, r in res.items():
        print("== %s, seats %s, decisions per seat-input %d" % (kind, r["seats"], next(iter(r["planes"].values()))["decisions"]))
        print("%-4s %-12s %8s %8s %10s %10s %10s %10s" % ("idx", "input", "zero", "nz cells", "mean", "std", "min", "max"))
        for sect in ("planes", "groups"):
            for name, s in r[sect].items():
                print("%-4s %-12s %8.3f %8.3f %10.4g %10.4g %10.4g %10.4g" % (
                    ("p" if sect == "planes" else "g") + str(s["index"]), name, s["zero_share"], s["nonzero_cell_share"],
                    s["mean"], s["std"], s["min"], s["max"]))


if __name__ == "__main__":
    main()
