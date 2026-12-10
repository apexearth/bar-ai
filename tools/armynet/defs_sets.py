#!/usr/bin/env python3
"""The distinct unit-definition sets among the recorded public games: one per (game version, every modoption the
game's def code reads, tweakdefs*/tweakunits*), with the games that use it. One defs dump per set covers them all.

    python tools/armynet/defs_sets.py [--out runtime/armynet/defs-sets.json]

The key list is read from today's BAR.sdd (gamedata/, units/): every modOptions.<key> the def code touches. An older
game version may read a key today's does not; such a key is missed here.
"""
import collections
import gzip
import json
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import bar_env  # noqa: E402

ROOT = Path("G:/bar-ai-archive/public-replays")
IGNORE = {"png"}


def def_keys(sdd):
    keys = set()
    pat = re.compile(r'(?:modOptions|GetModOptions\(\)|modoptions)\.([a-z][A-Za-z_0-9]+)|(?:modOptions|modoptions)\["([A-Za-z_0-9]+)"\]')
    for sub in ("gamedata", "units"):
        for p in (sdd / sub).rglob("*.lua"):
            for a, b in pat.findall(p.read_text(errors="replace")):
                keys.add((a or b).lower())
    return keys - IGNORE


def main(a):
    out = Path(a[a.index("--out") + 1]) if "--out" in a else REPO / "runtime" / "armynet" / "defs-sets.json"
    keys = def_keys(bar_env.load().game_sdd)
    demos = {p.stem: p for p in (ROOT / "demos").rglob("*.sdfz")}
    recs = sorted(d.name for d in (ROOT / "recordings").iterdir() if d.is_dir() and list(d.glob("*.npz")))
    sets = collections.OrderedDict()
    missing = []
    for name in recs:
        p = demos.get(name)
        if p is None:
            missing.append(name)
            continue
        with gzip.open(p, "rb") as f:
            head = f.read(400000).decode("latin-1")
        m = re.search(r"\[modoptions\]\s*\{(.*?)\}", head, re.S | re.I)
        opts = dict((k.strip().lower(), v.strip()) for k, v in re.findall(r"(\w+)\s*=\s*([^;]*);", m.group(1) if m else ""))
        g = re.search(r"gametype\s*=\s*([^;]*);", head, re.I)
        version = g.group(1).strip() if g else "?"
        eng = re.search(r"_(\d{4}\.\d{2}\.\d{2})$", name)
        chosen = {k: v for k, v in opts.items()
                  if k in keys or ((k.startswith("tweakdefs") or k.startswith("tweakunits")) and v not in ("", "0", "nil"))}
        sig = json.dumps([version, sorted(chosen.items())])
        s = sets.setdefault(sig, {"version": version, "modoptions": chosen, "engines": set(), "games": []})
        s["games"].append(name)
        if eng:
            s["engines"].add(eng.group(1))
    rows = sorted(sets.values(), key=lambda s: -len(s["games"]))
    for i, s in enumerate(rows):
        s["set"] = i
        s["engines"] = sorted(s["engines"])
    out.write_text(json.dumps({"keys": sorted(keys), "games": len(recs), "missing_demo": missing,
                               "sets": [{k: s[k] for k in ("set", "version", "engines", "modoptions", "games")}
                                        for s in rows]}, indent=1))
    legion = sum(1 for s in rows if s["modoptions"].get("experimentallegionfaction") in ("1", "true"))
    print("%d games, %d sets (%d with Legion on), %d games without a demo -> %s"
          % (len(recs), len(rows), legion, len(missing), out))
    for s in rows[:8]:
        print("  set %d: %d games, %s, %s" % (s["set"], len(s["games"]), s["version"],
              {k: v for k, v in s["modoptions"].items() if v not in ("0", "", "disabled")}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
