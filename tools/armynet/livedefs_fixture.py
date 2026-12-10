#!/usr/bin/env python3
"""A parity fixture: an old armynet_static.txt (D lines only) given C/E/W lines built from a defs.json dump plus
movement.json and economy.json, so serve.py and the native helper can be compared on recorded states with the live
definitions path. Not a source of play values: the bot writes its own lines (ArmyNetWriteDefs).

    python tools/armynet/livedefs_fixture.py <in static> <out static> [--defs defs-blitz.json]
"""
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from economy import _data as income_data  # noqa: E402
from movement import _data as movement_data  # noqa: E402

R = Path(__file__).resolve().parents[2] / "runtime" / "armynet"


def raw_slope(deg):
    return 1.0 - math.cos(math.radians(min(max(deg, 0.0), 90.0)))   # BAR /1.5 then the engine x1.5, at most 90


def main(a):
    src, out = Path(a[0]), Path(a[1])
    dp = Path(a[a.index("--defs") + 1]) if "--defs" in a else R / "defs-blitz.json"
    dump = json.loads(dp.read_text(encoding="utf-8"))
    units, armor = dump["units"], {k.lower(): int(v) for k, v in dump.get("armor", {}).items()}
    mv, inc = movement_data(), income_data()
    cats = sorted({s.lower() for u in units.values() for w in u.get("weapons") or () for s in w.get("only") or ()})
    bit = {c: i for i, c in enumerate(cats[:32])}
    lines = [ln.rstrip("\n") for ln in open(src, encoding="utf-8", errors="replace")]
    extra = ["C %d %s" % (b, c) for c, b in bit.items()]
    for ln in lines:
        p = ln.split()
        if not p or p[0] != "D":
            continue
        d, name = int(p[1]), p[2]
        u = units.get(name, {})
        m = mv["units"].get(name.lower())
        mclass, sub, slope, depth = -1, 0, 0.0, 0.0
        if m and m.get("class"):
            c = mv["classes"].get(m["class"], {})
            mclass = 3 if ("boat" in m["class"] or "ship" in m["class"] or (c.get("minwaterdepth") or 0) > 0) \
                else 2 if "hover" in m["class"] else 0
            sub = int(bool(c.get("sub")))
            slope = raw_slope(c.get("maxslope") or 60.0)
            depth = c.get("maxwaterdepth") if c.get("maxwaterdepth") is not None else 1e6
        fly = bool(u.get("fly") or (m and m.get("fly")))
        ws = u.get("weapons") or []
        e = [u.get("metal", 0), u.get("health", 0), u.get("speed", 0), u.get("turn", 0), u.get("accel", 0),
             u.get("sight", 0), u.get("radar", 0), u.get("jammer", 0), int(bool(u.get("cloak"))),
             int(bool(u.get("stealth"))), u.get("shield", 0), int(fly), u.get("fx", 0), u.get("fz", 0),
             int(u.get("armor") or 0), mclass, sub, repr(slope), depth, 0, inc.get(name.lower(), 0.0) * 60.0,
             0, 0, 0, 0, 0, len(ws)]
        extra.append("E %d %s" % (d, " ".join(str(v) for v in e)))
        for w in ws:
            only = [s.lower() for s in w.get("only") or ()]
            mask = sum(1 << bit[s] for s in only if s in bit)
            dm = w.get("damages") or []
            vals = [w.get("type") or "x", w.get("range") or 0, w.get("reload") or 0, w.get("salvo") or 0,
                    w.get("projectiles") or 0, w.get("aoe") or 0, w.get("speed") or 0, w.get("high") or 0,
                    int(bool(w.get("paralyzer"))), int(bool(w.get("stockpile"))), int(bool(w.get("interceptor"))),
                    mask, 0, len(dm)] + list(dm)
            extra.append("W %d %s" % (d, " ".join(str(v).replace(" ", "_") for v in vals)))
    out.parent.mkdir(parents=True, exist_ok=True)
    with open(out, "w", encoding="utf-8", newline="\n") as fh:
        for ln in lines:
            fh.write(ln + "\n")
        for ln in extra:
            fh.write(ln + "\n")
    print("%s: %d C/E/W lines added -> %s" % (src, len(extra), out))


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
