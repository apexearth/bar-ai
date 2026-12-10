#!/usr/bin/env python3
"""Unit stats from the live game: the C/E/W lines the bot writes into armynet_static.txt at game start
(ArmyNetBridge.inc ArmyNetWriteDefs), after the lobby's tweaks. His ruling (12-02): nothing per unit comes from a
shipped file or a unit's name. serve.py and the native helper (cpp/armynet/state.cpp) derive the same features from
these lines with the formulas of unitstats.py, movement.py and economy.py.

    live = LiveDefs.read(path)          # None when the file has no E lines (an older bot)
    live.stats                          # a UnitStats over the live defs, keyed by the D lines' names
    live.movement(name), live.income(name), live.eco(name, cls)

    python tools/armynet/livedefs.py <armynet_static.txt> [--defs defs.json]    print, or compare field by field
"""
import json
import math
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from unitstats import UnitStats  # noqa: E402

AMPHIBIOUS = 5000.0   # movement.py
SPOT, WIND, TIDE, E_PER_M = 2000.0, 0.5, 18.0, 60.0   # economy.py
E_KEYS = ("metal", "health", "speed", "turn", "accel", "sight", "radar", "jammer", "cloak", "stealth", "shield", "fly",
          "fx", "fz", "armor", "mclass", "sub", "maxslope", "depth", "extracts", "emake", "eupkeep", "wind", "tidal",
          "conv_cap", "conv_eff", "n_weapons")
W_KEYS = ("type", "range", "reload", "salvo", "projectiles", "aoe", "speed", "high", "paralyzer", "stockpile",
          "interceptor", "only_mask", "bad_mask", "n_damages")
TANK, KBOT, HOVER, SHIP = 0, 1, 2, 3


def slope_degrees(s):
    """The climbable angle in degrees. The engine keeps maxSlope as 1 - cos(1.5 * table value) (MoveDefHandler
    DegreesToMaxSlope), and BAR divides its movedefs' degrees by 1.5 before the engine reads them (movedefs.lua
    setMaxSlope), so acos(1 - maxSlope) is the angle the movedef names (54 for bots, 90 at most)."""
    return math.degrees(math.acos(min(max(1.0 - s, -1.0), 1.0)))


class LiveDefs:
    def __init__(self, names, cats, rows, weapons):
        self.names = names              # def id -> name (D lines)
        self.cats = cats                # bit -> category name
        self.rows = rows                # def id -> {E_KEYS}
        self.weapons = weapons          # def id -> [{W_KEYS, damages}]
        flyers = Counter(int(r["armor"]) for r in rows.values() if r["fly"])
        self.vtol = flyers.most_common(1)[0][0] if flyers else 0
        self.armor_note = "air armor index %d (%s)" % (self.vtol, ", ".join("%d: %d flying types" % kv
                                                                              for kv in flyers.most_common()))
        units = {}
        for d, r in rows.items():
            u = {k: r[k] for k in ("metal", "health", "speed", "turn", "accel", "sight", "radar", "jammer", "shield",
                                   "fx", "fz", "armor")}
            u["cloak"], u["stealth"], u["fly"] = bool(r["cloak"]), bool(r["stealth"]), bool(r["fly"])
            u["weapons"] = [dict(w, only=self.cat_names(w["only_mask"])) for w in weapons.get(d, [])]
            units[names.get(d, str(d))] = u
        self.by_name = {names.get(d, str(d)): d for d in rows}
        self.stats = UnitStats({"armor": {"default": 0, "vtol": self.vtol}, "units": units})

    def cat_names(self, mask):
        return [n for b, n in sorted(self.cats.items()) if mask & (1 << b)]

    @classmethod
    def read(cls, path):
        names, cats, rows, weapons = {}, {}, {}, {}
        for ln in open(path, encoding="utf-8", errors="replace"):
            p = ln.split()
            if not p:
                continue
            if p[0] == "D" and len(p) >= 3:
                names[int(p[1])] = p[2]
            elif p[0] == "C" and len(p) >= 3:
                cats[int(p[1])] = p[2]
            elif p[0] == "E" and len(p) == 2 + len(E_KEYS):
                rows[int(p[1])] = dict(zip(E_KEYS, (float(v) for v in p[2:])))
            elif p[0] == "W" and len(p) >= 2 + len(W_KEYS):
                w = dict(zip(W_KEYS, [p[2]] + [float(v) for v in p[3:2 + len(W_KEYS)]]))
                w["only_mask"], w["bad_mask"] = int(w["only_mask"]), int(w["bad_mask"])
                w["damages"] = [float(v) for v in p[2 + len(W_KEYS):]]
                weapons.setdefault(int(p[1]), []).append(w)
        return cls(names, cats, rows, weapons) if rows else None

    def row(self, name):
        d = self.by_name.get(name)
        return None if d is None else self.rows[d]

    def movement(self, name):
        """movement.py's (land, water, under, slope, wade) from the live movedef."""
        r = self.row(name)
        if r is None:
            return (1.0, 0.0, 0.0, 0.5, 0.0)
        if r["fly"]:
            return (1.0, 1.0, 0.0, 1.0, 1.0)
        mc = int(r["mclass"])
        if mc < 0:
            return (0.0, 0.0, 0.0, 0.0, 0.0)
        if mc == SHIP:
            return (0.0, 1.0, float(r["sub"] > 0), 1.0, 1.0)
        slope = min(slope_degrees(r["maxslope"]) / 90.0, 1.0)
        if mc == HOVER:
            return (1.0, 1.0, 0.0, slope, 1.0)
        depth = min(r["depth"], AMPHIBIOUS)
        wade = math.log1p(max(depth, 0.0)) / math.log1p(AMPHIBIOUS)
        return (1.0, 0.0, float(depth >= AMPHIBIOUS), slope, wade)

    def group_class(self, name):
        """movement.group_class_of from the live movedef; the engine's own speed class says kbot."""
        from movement import group_class_of
        r = self.row(name)
        if r is None:
            return group_class_of(False, (1.0, 0.0, 0.0, 0.5, 0.0), False)
        return group_class_of(bool(r["fly"]), self.movement(name), int(r["mclass"]) == KBOT)

    def income(self, name):
        """economy.py's metal per second from the live economy fields."""
        r = self.row(name)
        if r is None:
            return 0.0
        e = r["emake"] + max(-r["eupkeep"], 0.0) + r["wind"] * WIND + r["tidal"] * TIDE
        v = r["extracts"] * SPOT + e / E_PER_M + r["conv_cap"] * r["conv_eff"]
        return round(v, 4) if v > 0 else 0.0

    def eco(self, name, cls):
        """An economy building: static, with income (the stats rule that replaced the name match, 12-02)."""
        return cls == "static" and self.income(name) > 0


def compare(live, defs_path):
    """Field by field against a defs.json dump: the largest relative difference per field, and where."""
    ref = json.loads(Path(defs_path).read_text(encoding="utf-8"))
    units = ref.get("units") or {}
    worst = {}

    def see(field, name, a, b):
        a, b = float(a or 0), float(b or 0)
        rel = abs(a - b) / max(abs(a), abs(b), 1e-9)
        if rel > worst.get(field, (0.0, ""))[0] or field not in worst:
            worst[field] = (rel, name, a, b)

    missing = [n for n in live.by_name if n not in units]
    for name, d in live.by_name.items():
        u = units.get(name)
        if u is None:
            continue
        r = live.rows[d]
        for k in ("metal", "health", "speed", "turn", "accel", "sight", "radar", "jammer", "shield", "fx", "fz", "armor"):
            see(k, name, r[k], u.get(k))
        for k in ("cloak", "stealth", "fly"):
            see(k, name, r[k], 1.0 if u.get(k) else 0.0)
        lw, rw = live.weapons.get(d, []), u.get("weapons") or []
        see("n_weapons", name, len(lw), len(rw))
        for a, b in zip(lw, rw):
            for k in ("range", "reload", "salvo", "projectiles", "aoe", "speed", "high", "interceptor"):
                see("w." + k, name, a[k], b.get(k))
            for k in ("paralyzer", "stockpile"):
                see("w." + k, name, a[k], 1.0 if b.get(k) else 0.0)
            see("w.type", name, 0.0 if a["type"] == b.get("type") else 1.0, 0.0)
            ref_only = {s.lower() for s in b.get("only") or ()}
            see("w.only", name, 0.0 if set(live.cat_names(a["only_mask"])) == ref_only else 1.0, 0.0)
            dm = b.get("damages") or []
            see("w.n_damages", name, len(a["damages"]), len(dm))
            for i, (x, y) in enumerate(zip(a["damages"], dm)):
                see("w.damage", name, x, y)
    return worst, missing


def main(a):
    live = LiveDefs.read(a[0])
    if live is None:
        print("no E lines in %s" % a[0])
        return 1
    print("%d types, %d weapons, %d categories; %s" % (len(live.rows), sum(map(len, live.weapons.values())),
                                                        len(live.cats), live.armor_note))
    if "--defs" in a:
        worst, missing = compare(live, a[a.index("--defs") + 1])
        print("types not in the dump: %d %s" % (len(missing), missing[:8]))
        for k, (rel, name, x, y) in sorted(worst.items()):
            print("%-14s max rel %.3g  (%s: live %r dump %r)" % (k, rel, name, x, y))
    if "--modules" in a:
        # against movement.json / economy.json (parsed from the unit .lua files, before the lobby's tweaks)
        from economy import _data as inc_data, income
        from movement import _data as mv_data, movement
        known_mv, known_inc = mv_data()["units"], inc_data()
        fields = ("land", "water", "under", "slope", "wade")
        bad = {f: [] for f in fields + ("income", "eco flag")}
        for n in live.by_name:
            if n.lower() in known_mv:
                for f, x, y in zip(fields, live.movement(n), movement(n)):
                    if abs(x - y) > 1e-4 * max(abs(x), abs(y), 1e-9):
                        bad[f].append((n, round(x, 4), round(y, 4)))
            x, y = live.income(n), income(n)
            if abs(x - y) > 1e-4 * max(abs(x), abs(y), 1e-9):
                bad["income"].append((n, x, y))
        print("movement types compared %d, economy types %d" % (sum(n.lower() in known_mv for n in live.by_name),
                                                               len(live.by_name)))
        for f, v in bad.items():
            print("%-9s %d differ %s" % (f, len(v), v[:6]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
