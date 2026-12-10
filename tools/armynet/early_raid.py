#!/usr/bin/env python3
"""Early pressure and extractor cover per seat, from a game's recording (orders.txt.gz):

kills8, kills12      enemy extractors and constructors (not commanders) the seat's units killed before minute 8 / 12
enemy_min10          minutes of the seat's armed ground units inside enemy-held zones before minute 10: a 512-elmo
                     zone with an enemy building in it and none of the seat's side (buildings from the 10-s samples)
lost12, bare12       the seat's extractors an enemy killed before minute 12; of them, those with no armed ground unit
                     of the seat's own within one zone at that second

    python tools/armynet/early_raid.py <orders.txt.gz | match> [...]
"""
import collections
import gzip
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import army_orders as ao

ZONE = 512
END = 720  # seconds read
_EXTRACT: set[str] = set()


def extractors() -> set[str]:
    if not _EXTRACT:
        import bar_env
        from unitdef import trees
        game, _ = trees(bar_env.load())
        for p in game.files():
            try:
                t = p.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue
            m = re.search(r"\bextractsmetal\s*=\s*([\d.]+)", t, re.I)
            if m and float(m.group(1)) > 0:
                _EXTRACT.add(p.stem.lower())
    return _EXTRACT


def zone(x, z):
    return int(x // ZONE), int(z // ZONE)


def check(path: Path) -> dict[int, dict]:
    D, team_ally, ai = {}, {}, {}
    U = collections.defaultdict(list)  # second -> (uid, def, team, x, z)
    K = []  # (second, def, team, attacker team)
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            p = line.split()
            if not p:
                continue
            k = p[0]
            if k == "U" and len(p) >= 15:
                f = int(p[1])
                if f > END * 30:
                    break
                if f % 30 or float(p[10]) < 1:
                    continue
                U[f // 30].append((int(p[2]), int(p[3]), int(p[4]), float(p[5]), float(p[6])))
            elif k == "K" and len(p) >= 10:
                if int(p[1]) <= END * 30:
                    K.append((int(p[1]) // 30, int(p[3]), int(p[4]), int(p[9])))
            elif k == "D" and len(p) >= 10:
                D[int(p[1])] = (p[2].lower(), p[3], float(p[4]), float(p[8]))
            elif k == "T":
                team_ally[int(p[1])] = int(p[2])
                ai[int(p[1])] = p[3].lower() == "true"
    ext = extractors()
    is_ext = {d for d, x in D.items() if x[0] in ext}
    armed = {d for d, x in D.items() if x[1] == "army" and x[3] > 0}
    static = {d for d, x in D.items() if x[1] == "static"}
    res = {t: {"ai": ai.get(t, False), "ally": a, "kills8": 0, "kills12": 0, "enemy_min10": 0.0, "lost12": 0,
               "bare12": 0} for t, a in team_ally.items() if a >= 0}
    for s, d, team, at in K:
        x = D.get(d)
        if x is None or at not in res or team_ally.get(team) == team_ally.get(at):
            continue
        if d in is_ext or x[1] == "builder":
            res[at]["kills12"] += 1
            res[at]["kills8"] += s < 480
    held = {}  # ally -> zones holding its buildings, from the last 10-s sample
    secs = sorted(U)
    for s in secs:
        rows = U[s]
        if s % 10 == 0 or not held:
            held = collections.defaultdict(set)
            for r in rows:
                if r[1] in static:
                    held[team_ally.get(r[2])].add(zone(r[3], r[4]))
        if s >= 600:
            continue
        for r in rows:
            if r[1] not in armed or r[2] not in res:
                continue
            a = team_ally[r[2]]
            z = zone(r[3], r[4])
            if z not in held.get(a, ()) and any(z in zs for b, zs in held.items() if b != a and b is not None):
                res[r[2]]["enemy_min10"] += 1 / 60
    near = {}
    for s in secs:
        near[s] = collections.defaultdict(set)
        for r in U[s]:
            if r[1] in armed:
                near[s][r[2]].add(zone(r[3], r[4]))
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as fh:
        for line in fh:
            if not line.startswith("K "):
                continue
            p = line.split()
            f = int(p[1])
            if f > END * 30:
                break
            d, team, at = int(p[3]), int(p[4]), int(p[9])
            if d not in is_ext or team not in res or at < 0 or team_ally.get(at) == team_ally.get(team):
                continue
            z = zone(float(p[5]), float(p[6]))
            s = min(secs, key=lambda q: abs(q - f // 30)) if secs else 0
            res[team]["lost12"] += 1
            if not any(abs(z[0] - c[0]) <= 1 and abs(z[1] - c[1]) <= 1 for c in near.get(s, {}).get(team, ())):
                res[team]["bare12"] += 1
    return res


def cached(match) -> dict[int, dict] | None:
    m = Path(match)
    rec = m if m.is_file() else ao.recording_for(m)
    if rec is None:
        return None
    c = (m.parent if m.is_file() else m) / "early_raid.json"
    if c.is_file() and c.stat().st_mtime >= rec.stat().st_mtime:
        return {int(k): v for k, v in json.loads(c.read_text()).items()}
    r = check(rec)
    c.write_text(json.dumps(r))
    return r


def main():
    for a in sys.argv[1:]:
        r = cached(a)
        if r is None:
            print("%s: no recording" % a)
            continue
        print(a)
        print("  team ally ai  kills8 kills12 enemy_min10 lost12 bare12")
        for t, v in sorted(r.items()):
            print("  %4d %4d %-3s %6d %7d %11.1f %6d %6d" % (t, v["ally"], "ai" if v["ai"] else "-", v["kills8"],
                                                         v["kills12"], v["enemy_min10"], v["lost12"], v["bare12"]))


if __name__ == "__main__":
    main()
