"""What is in an opening: the numbers behind results/data/. Run through `python tools/openings.py stats`.

Names appear here only for people reading the output; nothing learned uses them.
"""
import collections
import math
import statistics as st

import openings


def entropy(counter):
    n = sum(counter.values())
    return -sum(c / n * math.log2(c / n) for c in counter.values() if c)


def cond_entropy(pairs):
    """H(Y | X) for (x, y) pairs, and H(Y)."""
    by = collections.defaultdict(collections.Counter)
    for x, y in pairs:
        by[x][y] += 1
    n = len(pairs)
    return sum(sum(c.values()) / n * entropy(c) for c in by.values()), entropy(collections.Counter(y for _, y in pairs))


def player_openings(g, last):
    """Per human team: its building orders (mobile builders), factory orders, matched to what was finished."""
    defs = g["defs"]
    out = {}
    fins = collections.defaultdict(list)
    for fr, team, uid, d, x, z in g["fin"]:
        fins[(team, d)].append([fr, x, z, False])
    for team, t in g["teams"].items():
        if t["ai"] or team not in g["start"]:
            continue
        out[team] = {"orders": 0, "unique": 0, "built": 0, "factory_orders": 0, "pregame": 0, "shift": 0,
                     "builders": set(), "seq": [], "first_lab": None}
    seen_place = set()
    for fr, team, uid, bd, d, mods, x, z, face in g["builds"]:
        o = out.get(team)
        if o is None or fr > last:
            continue
        bdef = defs.get(bd, ["?", "?", 0, 0])
        if x is None or bdef[3] == 0:     # a factory's unit order
            o["factory_orders"] += 1
            continue
        o["orders"] += 1
        o["builders"].add(uid)
        o["pregame"] += fr <= 30
        o["shift"] += "s" in mods
        key = (team, d, x, z)
        if key in seen_place:
            continue
        seen_place.add(key)
        o["unique"] += 1
        for f in fins.get((team, d), ()):
            if not f[3] and f[0] >= fr and abs(f[1] - x) <= 24 and abs(f[2] - z) <= 24:
                f[3] = True
                o["built"] += 1
                o["seq"].append((f[0], plain(defs[d][0])))
                break
    for o in out.values():
        o["seq"] = [n for _, n in sorted(o["seq"])]
        o["builders"] = len(o["builders"])
    return out


LABS = ("lab", "vp", "ap", "hp", "sy", "fhp", "amsub", "plat")


def plain(name):
    """The name without its faction (arm/cor/leg), so the same building in two factions counts once."""
    return name[3:] if name[:3] in ("arm", "cor", "leg") else name


def is_lab(name):
    return name in LABS


def main(minutes):
    last = int(minutes * 60 * 30)
    games = list(openings.load_all())
    print("games", len(games))
    print("preset", collections.Counter(g["preset"] for g in games).most_common())
    print("engine", collections.Counter(g["engine"] for g in games).most_common())
    print("no manifest row", sum(g["map"] is None for g in games))
    short = [g for g in games if (g["game_minutes"] or 99) < minutes]
    print("games shorter than %.0f min" % minutes, len(short))
    maps = collections.Counter(g["map"] for g in games)
    print("maps", len(maps), "top", maps.most_common(15))
    print("games per map: >=10:", sum(c >= 10 for c in maps.values()), ">=30:", sum(c >= 30 for c in maps.values()),
          "1:", sum(c == 1 for c in maps.values()))
    humans = collections.Counter(sum(not t["ai"] and "name" in t for t in g["teams"].values()) for g in games)
    print("human players per game", sorted(humans.items()))
    print("games with an AI team", sum(any(t["ai"] for t in g["teams"].values()) for g in games))
    names = collections.Counter(t.get("name") for g in games for t in g["teams"].values() if not t["ai"] and t.get("name"))
    print("distinct players", len(names), "most games", names.most_common(8))
    skill = [t["os"] for g in games for t in g["teams"].values() if t.get("os") is not None]
    print("skill (OS) quartiles", [round(q, 1) for q in st.quantiles(skill, n=4)], "n", len(skill))
    fac = collections.Counter(t.get("faction") for g in games for t in g["teams"].values() if not t["ai"])
    print("faction", fac.most_common())

    rows = []
    for g in games:
        for team, o in player_openings(g, last).items():
            o["map"], o["game"], o["preset"], o["team"] = g["map"], g["stem"], g["preset"], team
            o["n_players"] = sum(not t["ai"] for t in g["teams"].values() if "name" in t)
            rows.append(o)
    print("\nplayer openings", len(rows))

    def q(key, sel=rows):
        v = [r[key] for r in sel]
        return "median %s  p10 %s  p90 %s" % (st.median(v), st.quantiles(v, n=10)[0], st.quantiles(v, n=10)[-1])
    for k in ("orders", "unique", "built", "factory_orders", "builders", "pregame", "shift"):
        print("%-15s" % k, q(k))
    for p in ("duel", "team", "ffa"):
        sel = [r for r in rows if r["preset"] == p]
        if len(sel) > 10:
            print("  %s (%d): building orders %s | built %s" % (p, len(sel), q("orders", sel), q("built", sel)))
    tot_u = sum(r["unique"] for r in rows)
    print("re-issued orders (same building, same spot again): %.0f%% of orders" %
          (100 * (1 - tot_u / sum(r["orders"] for r in rows))))
    print("distinct placements finished by %.0f min: %.0f%%" % (openings_minutes(games), 100 * sum(r["built"] for r in rows) / tot_u))

    # variation: the k-th finished building, and the first lab
    print("\nk-th finished building: most common name, its share, entropy bits, H given map")
    for k in range(12):
        pairs = [(r["map"], r["seq"][k]) for r in rows if len(r["seq"]) > k]
        c = collections.Counter(y for _, y in pairs)
        hm, h = cond_entropy(pairs)
        top = c.most_common(1)[0]
        print("  %2d  n %4d  %-12s %3.0f%%  H %.2f  H|map %.2f" % (k + 1, len(pairs), top[0], 100 * top[1] / len(pairs), h, hm))
    labs = [(r["map"], next((n for n in r["seq"] if is_lab(n)), "none")) for r in rows]
    c = collections.Counter(y for _, y in labs)
    hm, h = cond_entropy(labs)
    print("\nfirst lab", c.most_common(12), "H %.2f H|map %.2f" % (h, hm))
    # map effect beyond small-sample: shuffle the map labels
    import random
    rnd = random.Random(1)
    ys = [y for _, y in labs]
    shuf = []
    for _ in range(20):
        rnd.shuffle(ys)
        shuf.append(cond_entropy(list(zip([m for m, _ in labs], ys)))[0])
    print("  H|map with the maps shuffled (what small samples alone give): %.2f" % st.mean(shuf))
    per_map = collections.defaultdict(collections.Counter)
    for m, y in labs:
        per_map[m][y] += 1
    print("first lab on the biggest maps:")
    for m, _ in maps.most_common(10):
        c = per_map[m]
        n = sum(c.values())
        print("  %-28s n %3d  %s" % (m, n, ", ".join("%s %.0f%%" % (y, 100 * v / n) for y, v in c.most_common(4))))
    duel = [r for r in rows if r["preset"] == "duel"]
    dl = [(r["map"], next((n for n in r["seq"] if is_lab(n)), "none")) for r in duel]
    hm, h = cond_entropy(dl)
    print("duel first lab", collections.Counter(y for _, y in dl).most_common(6), "H %.2f H|map %.2f" % (h, hm))
    ys = [y for _, y in dl]
    shuf = []
    for _ in range(20):
        rnd.shuffle(ys)
        shuf.append(cond_entropy(list(zip([m for m, _ in dl], ys)))[0])
    print("  shuffled maps %.2f" % st.mean(shuf))
    # the same player across games: how often their first lab is their own usual one
    by_player = collections.defaultdict(list)
    for g in games:
        for team, t in g["teams"].items():
            if t.get("name"):
                by_player[t["name"]].append((g["stem"], team))
    first_lab = {(r["game"], r["team"]): next((n for n in r["seq"] if is_lab(n)), "none") for r in rows}
    own, n_own = 0, 0
    for name, gs in by_player.items():
        labs_p = [first_lab[k] for k in gs if k in first_lab]
        if len(labs_p) >= 10:
            own += collections.Counter(labs_p).most_common(1)[0][1]
            n_own += len(labs_p)
    print("players with 10+ games: their usual first lab in %.0f%% of their games (%d openings)" % (100 * own / n_own, n_own))
    seq5 = collections.Counter(tuple(r["seq"][:5]) for r in rows if len(r["seq"]) >= 5)
    n5 = sum(seq5.values())
    print("\nfirst 5 buildings: %d distinct among %d; top: %s" % (len(seq5), n5,
          [(" ".join(s), v) for s, v in seq5.most_common(5)]))
    sets8 = collections.Counter(tuple(sorted(collections.Counter(r["seq"]).items())) for r in rows)
    print("whole 8-min building mix (as a multiset): %d distinct among %d" % (len(sets8), len(rows)))

    # scouting: when each human's ally team first saw an enemy unit, and an enemy building
    first_any, first_bld = [], []
    for g in games:
        if g["preset"] != "duel":
            continue
        defs = g["defs"]
        allies = {t["ally"] for tm, t in g["teams"].items() if not t["ai"] and tm in g["start"]}
        for a in allies:
            s = [x for x in g["seen"] if x[1] == a and x[0] <= last]
            first_any.append(min((x[0] for x in s), default=None))
            first_bld.append(min((x[0] for x in s if defs.get(x[3], [0, 0, 0, 1])[3] == 0), default=None))
    for label, v in (("any enemy unit", first_any), ("an enemy building", first_bld)):
        got = sorted(x / 30 for x in v if x is not None)
        print("duel: first sight of %s by %.0f min: %d of %d ally teams; median %.0f s, p10 %.0f s, p90 %.0f s" % (
            label, minutes, len(got), len(v), st.median(got), st.quantiles(got, n=10)[0], st.quantiles(got, n=10)[-1]))


def openings_minutes(games):
    return min(g["minutes"] for g in games)
