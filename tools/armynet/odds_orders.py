"""Groups ordered into fights they cannot win (Fable L134; his 12-09 report from the BARb watch game: units sent
against much larger armies, lost for nothing). From a game's replay recording (tools/replay_orders.py) and the helper's
`zone-order` lines (the match's *-armynet-t*-serve.log):

(a) an order is OUTMATCHED when the enemy our side knew within one zone (Chebyshev, 512-elmo zones) of its
    destination, armed units only, by metal, is at least twice the group's metal plus our side's other armed units
    already there or ordered there at the same frame. "Known" is the model's own memory: seen in sight, its last
    known place, kept 300 s for mobile units and until it died for buildings (a building's death unseen by us is
    a small leak against the model's own absence marks).
(b) for those orders, the group's metal dead within 120 s against the enemy metal the group killed (killing blow).

Layers: "zone" = a zone-order line; "close" = a move/fight order the recording shows for a model unit that no zone
order explains (within 15 frames), grouped by team and frame; "en route" = a model unit that died within 120 s of a
zone order, outside one zone of its destination, where the known enemy there was at least twice what we had there.
Raider groups: mean speed at least 1.25x the game's median armed ground speed and under 300 metal a unit.

    python tools/armynet/odds_orders.py <match dir> <recording dir> [--us <serve-log prefix, e.g. Apexr1->] [--json out.json]
"""
import bisect
import collections
import gzip
import json
import re
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

ZONE, MEM_F, WIN_F, RAIDER_SPEED, RAIDER_METAL = 512, 300 * 30, 120 * 30, 1.25, 300.0
ZO = re.compile(r"^zone-order t=(\d+) f=(\d+) g=\d+ idle=\d+ d=\d+ src=\S+ dst=(\d+),(\d+) .* ids=(\S+)")
RD = re.compile(r"apex: armynet t=(\d+) f=(\d+) held=\d+ applied=\d+ lastOrders=(-?\d+)")


def load(rec):
    D, ally_of, allies = {}, {}, []
    U = collections.defaultdict(list)   # frame -> rows (uid, def, team, x, z, hp_frac, sight)
    K, C = [], []
    with gzip.open(Path(rec) / "orders.txt.gz", "rt", errors="replace") as fh:
        for ln in fh:
            t = ln.split()
            if not t:
                continue
            h = t[0]
            if h == "U":
                U[int(t[1])].append((int(t[2]), int(t[3]), int(t[4]), float(t[5]), float(t[6]), float(t[9]),
                                     int(t[11])))
            elif h == "C":
                r = t[6:] if len(t) > 6 and not t[6].isalpha() else t[7:]
                if len(r) >= 2 and "," not in r[0] and "," not in r[1]:
                    C.append((int(t[1]), int(t[2]), int(t[3]), int(t[5]), float(r[0]), float(r[1])))
            elif h == "K":
                K.append((int(t[1]), int(t[2]), int(t[3]), int(t[4]), float(t[5]), float(t[6]),
                          int(t[7]) if t[7].lstrip("-").isdigit() else -1))
            elif h == "D":
                D[int(t[1])] = {"name": t[2], "cls": t[3], "metal": float(t[4]), "hp": float(t[5]),
                                "speed": float(t[6]), "g": float(t[8]), "a": float(t[9])}
            elif h == "A":
                allies = [int(x) for x in t[1:]]
            elif h == "T":
                ally_of[int(t[1])] = int(t[2])
    return D, ally_of, allies, U, K, C


def zone(x, z):
    return int(z // ZONE), int(x // ZONE)


def base_front(D, ally_of, allies, U, K, orders, ours):
    """Fable L135, his 12-09 report: the army does not hold the enemy-facing edge of its own base. Base zones are the
    zones holding our side's buildings; the front ones are those whose position along the line from our buildings'
    centre to theirs is past the median of our base zones. Building metal we lost in the front zones while our armed
    mobile metal within two zones of the death was under the enemy's armed metal there (ground truth: the outcome),
    with where the rest of our army stood then: out (in the enemy's half), field (our half, outside the base), back
    (base zones behind the front) or none. Incursions: an enemy armed unit inside a front zone after a minute with
    none; the time to the first zone order with a destination within one zone of it (None: no order before it ended)."""
    frames = sorted(U)
    ours_b, theirs_b = [], []
    for fr in frames[::30]:
        for uid, d, team, x, z, hp, sight in U[fr]:
            if D.get(d, {}).get("cls") == "static":
                (ours_b if ally_of.get(team) in ours else theirs_b).append((x, z))
    if not ours_b or not theirs_b:
        return None
    ox, oz = sum(p[0] for p in ours_b) / len(ours_b), sum(p[1] for p in ours_b) / len(ours_b)
    tx, tz = sum(p[0] for p in theirs_b) / len(theirs_b), sum(p[1] for p in theirs_b) / len(theirs_b)
    ax, az = tx - ox, tz - oz
    norm = (ax * ax + az * az) ** 0.5 or 1.0
    ax, az = ax / norm, az / norm
    zones = {zone(x, z) for x, z in ours_b}

    def along(zz, zx):
        return ((zx + 0.5) * ZONE - ox) * ax + ((zz + 0.5) * ZONE - oz) * az
    cut = statistics.median(along(*q) for q in zones)
    front = {q for q in zones if along(*q) >= cut}
    half = norm / 2

    def armed(d):
        dd = D.get(d, {})
        return dd.get("metal", 0.0) if dd.get("g", 0) > 0 and dd.get("cls") not in ("static", "air") else 0.0
    lost = bad = 0.0
    where = collections.Counter()
    for f, uid, d, team, x, z, att in K:
        if ally_of.get(team) not in ours or D.get(d, {}).get("cls") != "static" or zone(x, z) not in front:
            continue
        m = D.get(d, {}).get("metal", 0.0)
        lost += m
        i = bisect.bisect_right(frames, f) - 1
        rows = U[frames[i]] if i >= 0 else []
        dz, dx = zone(x, z)
        mine = theirs = 0.0
        rest = collections.Counter()
        for _u, d2, t2, x2, z2, _h, _s in rows:
            a = armed(d2)
            if not a:
                continue
            q = zone(x2, z2)
            near = abs(q[0] - dz) <= 2 and abs(q[1] - dx) <= 2
            if ally_of.get(t2) in ours:
                if near:
                    mine += a
                else:
                    s = (x2 - ox) * ax + (z2 - oz) * az
                    rest["out" if s > half else ("back" if q in zones and q not in front else "field")] += a
            elif near:
                theirs += a
        if mine < theirs:
            bad += m
            where[max(rest, key=rest.get) if rest else "none"] += m
    inc = []
    zo = sorted((o["f"], o["cz"], o["cx"]) for o in orders if o["layer"] == "zone")
    last_in = -10 ** 9
    for fr in frames:
        hit = [zone(x, z) for _u, d, t, x, z, _h, _s in U[fr] if ally_of.get(t) not in ours and armed(d)
               and zone(x, z) in front]
        if not hit:
            continue
        if fr - last_in > 60 * 30:
            q = hit[0]
            resp = next((f - fr for f, cz, cx in zo if f >= fr and abs(cz - q[0]) <= 1 and abs(cx - q[1]) <= 1
                         and f - fr <= 180 * 30), None)
            inc.append({"f": fr, "zone": q, "first_order_s": None if resp is None else resp / 30.0})
        last_in = fr
    return {"front_zones": len(front), "base_zones": len(zones), "front_lost_metal": lost,
            "front_lost_outnumbered_metal": bad, "rest_of_army_then": dict(where), "incursions": inc}


def analyse(match, rec, us=""):
    match, rec = Path(match), Path(rec)
    D, ally_of, allies, U, K, C = load(rec)
    frames = sorted(U)
    orders = []
    model_units = set()
    for p in sorted(match.glob("*-armynet-t*-serve.log")):
        if us not in p.name:
            continue
        for ln in open(p, errors="replace"):
            m = ZO.match(ln)
            if m:
                ids = [int(i) for i in m[5].split(",") if i]
                orders.append({"layer": "zone", "t": int(m[1]), "f": int(m[2]), "cz": int(m[4]), "cx": int(m[3]),
                               "ids": ids})
                model_units.update(ids)
    if not orders:
        return None
    our_teams = {o["t"] for o in orders}
    ours = {ally_of[t] for t in our_teams}
    zone_at = collections.defaultdict(list)
    for o in orders:
        for u in o["ids"]:
            zone_at[u].append(o["f"])
    for v in zone_at.values():
        v.sort()
    close = collections.defaultdict(list)
    for f, team, uid, cmd, x, z in C:
        if team in our_teams and uid in model_units and cmd in (10, 16):
            zf = zone_at.get(uid, [])
            i = bisect.bisect_left(zf, f - 15)
            if i < len(zf) and zf[i] <= f + 15:
                continue
            close[(team, f)].append((uid, x, z))
    for (team, f), us in close.items():
        groups = []
        for uid, x, z in us:
            cz, cx = zone(x, z)
            for g in groups:
                if abs(g["cz"] - cz) <= 1 and abs(g["cx"] - cx) <= 1:
                    g["ids"].append(uid)
                    break
            else:
                groups.append({"layer": "close", "t": team, "f": f, "cz": cz, "cx": cx, "ids": [uid]})
        orders += groups
    gspeed = [d["speed"] for d in D.values() if d["g"] > 0 and d["cls"] not in ("static", "air") and d["speed"] > 0]
    med_speed = statistics.median(gspeed) if gspeed else 1.0
    death = {}
    kills_by = collections.defaultdict(list)
    for f, uid, d, team, x, z, att in K:
        death.setdefault(uid, (f, d, team, x, z))
        if att >= 0:
            kills_by[att].append((f, D.get(d, {}).get("metal", 0.0), team))
    delay = collections.defaultdict(list)
    for ln in open(match / "infolog.txt", errors="replace"):
        m = RD.search(ln)
        if m and int(m[3]) >= 0:
            delay[int(m[1])].append((int(m[2]), int(m[2]) - int(m[3])))

    last_seen = {}   # ally index -> uid -> (frame, x, z, def, static)
    rows_at = {}

    def snap(f):
        """Rows at the recording's sample at or before f, and every side's memory updated to it."""
        i = bisect.bisect_right(frames, f) - 1
        return frames[i] if i >= 0 else None

    mem = {k: {} for k in range(len(allies))}
    fi = 0
    orders.sort(key=lambda o: o["f"])
    seen_static = {}
    for o in orders:
        while fi < len(frames) and frames[fi] <= o["f"]:
            fr = frames[fi]
            for uid, d, team, x, z, hp, sight in U[fr]:
                st = D.get(d, {}).get("cls") == "static"
                for k, a in enumerate(allies):
                    if a == ally_of.get(team):
                        continue
                    b = (sight >> (2 * k)) & 3
                    if (b & 1) or (b and uid in mem[k]):
                        mem[k][uid] = (fr, x, z, d, st)
            rows_at[fr] = U[fr]
            fi += 1
        f = o["f"]
        a = ally_of[o["t"]]
        k = allies.index(a)
        fr = snap(f)
        cur = {r[0]: r for r in (rows_at.get(fr) or [])}
        for fr2 in [x for x in frames if fr - 300 < x <= fr][::-1] if fr is not None else []:
            for r in rows_at.get(fr2, []):
                cur.setdefault(r[0], r)

        def armed_m(d):
            dd = D.get(d, {})
            return dd.get("metal", 0.0) if dd.get("g", 0) > 0 else 0.0
        enemy = 0.0
        for uid, (lf, x, z, d, st) in mem[k].items():
            dead = death.get(uid)
            if dead and dead[0] <= f and st:
                continue
            if not st and f - lf > MEM_F:
                continue
            if dead and dead[0] <= lf:
                continue
            ez, ex = zone(x, z)
            if abs(ez - o["cz"]) <= 1 and abs(ex - o["cx"]) <= 1:
                enemy += armed_m(d)
        grp = sum(armed_m(cur[u][1]) for u in o["ids"] if u in cur)
        others = set()
        for o2 in orders:
            if o2 is not o and o2["f"] == f and ally_of[o2["t"]] == a and abs(o2["cz"] - o["cz"]) <= 1 \
                    and abs(o2["cx"] - o["cx"]) <= 1:
                others.update(o2["ids"])
        for uid, r in cur.items():
            if ally_of.get(r[2]) == a and uid not in o["ids"] and D.get(r[1], {}).get("cls", "static") not in ("static", "air"):
                rz, rx = zone(r[3], r[4])
                if abs(rz - o["cz"]) <= 1 and abs(rx - o["cx"]) <= 1:
                    others.add(uid)
        oth = sum(armed_m(cur[u][1]) for u in others if u in cur and u not in o["ids"])
        hp = sum(cur[u][5] * D.get(cur[u][1], {}).get("hp", 0.0) for u in o["ids"] if u in cur)
        sp = [D.get(cur[u][1], {}).get("speed", 0.0) for u in o["ids"] if u in cur]
        mm = [D.get(cur[u][1], {}).get("metal", 0.0) for u in o["ids"] if u in cur]
        o.update(grpM=grp, otherM=oth, enemyM=enemy, grpHp=hp,
                 raider=bool(sp) and statistics.mean(sp) >= RAIDER_SPEED * med_speed and max(mm) < RAIDER_METAL,
                 outmatched=grp > 0 and enemy >= 2 * (grp + oth))
        dl = delay.get(o["t"], [])
        j = bisect.bisect_right(dl, (f, 1 << 30)) - 1
        o["delay"] = dl[j][1] if j >= 0 else None
        lost = sum(D.get(death[u][1], {}).get("metal", 0.0) for u in o["ids"] if u in death and f < death[u][0] <= f + WIN_F)
        killed = sum(m for u in o["ids"] for kf, m, kt in kills_by.get(u, []) if f < kf <= f + WIN_F and ally_of.get(kt) != a)
        o.update(lost120=lost, killed120=killed)
    out = {}
    for name, sel in (("all", lambda o: True), ("raider", lambda o: o["raider"]), ("rest", lambda o: not o["raider"]),
                      ("zone", lambda o: o["layer"] == "zone"), ("close", lambda o: o["layer"] == "close")):
        os_ = [o for o in orders if sel(o) and o["grpM"] > 0]
        bad = [o for o in os_ if o["outmatched"]]
        out[name] = {"orders": len(os_), "outmatched": len(bad),
                     "share_orders": len(bad) / len(os_) if os_ else None,
                     "share_metal": sum(o["grpM"] for o in bad) / sum(o["grpM"] for o in os_) if os_ else None,
                     "lost120": sum(o["lost120"] for o in bad), "killed120": sum(o["killed120"] for o in bad),
                     "lost120_all": sum(o["lost120"] for o in os_), "killed120_all": sum(o["killed120"] for o in os_)}
    enr = enr_m = 0.0
    for o in orders:
        if o["layer"] != "zone":
            continue
        for u in o["ids"]:
            dd = death.get(u)
            if not dd or not (o["f"] < dd[0] <= o["f"] + WIN_F):
                continue
            dz, dx = zone(dd[3], dd[4])
            if abs(dz - o["cz"]) > 1 or abs(dx - o["cx"]) > 1:
                enr += 1
                enr_m += D.get(dd[1], {}).get("metal", 0.0)
    out["en_route_deaths"] = {"units": enr, "metal": enr_m,
                              "note": "died outside one zone of the destination within 120 s (no strength test)"}
    out["base_front"] = {"ally%d" % a: base_front(D, ally_of, allies, U, K, [o for o in orders if ally_of[o["t"]] == a], {a})
                         for a in sorted(ours)}
    out["defence"] = {"ally%d" % a: defence_replace(D, ally_of, U, K, a) for a in sorted(ours)}
    bad = sorted((o for o in orders if o.get("outmatched")), key=lambda o: -o["grpM"])
    out["worst"] = [{k: o[k] for k in ("layer", "t", "f", "cz", "cx", "grpM", "otherM", "enemyM", "grpHp", "raider",
                                       "delay", "lost120", "killed120")} | {"n": len(o["ids"])} for o in bad[:15]]
    per = {}
    for t in sorted(our_teams):
        os_ = [o for o in orders if o["t"] == t and o["layer"] == "zone" and o["grpM"] > 0]
        bad = [o for o in os_ if o["outmatched"]]
        a = ally_of[t]
        bf, de = out["base_front"]["ally%d" % a] or {}, out["defence"]["ally%d" % a] or {}
        resp = [i["first_order_s"] for i in bf.get("incursions", [])]
        per[t] = {"orders": len(os_),
                  "outmatched_order_share": len(bad) / len(os_) if os_ else None,
                  "outmatched_metal_share": sum(o["grpM"] for o in bad) / sum(o["grpM"] for o in os_) if os_ else None,
                  "outmatched_lost120": sum(o["lost120"] for o in bad),
                  "outmatched_killed120": sum(o["killed120"] for o in bad),
                  "front_lost_outnumbered_metal": bf.get("front_lost_outnumbered_metal"),
                  "front_answer_s": [None if r is None else round(r) for r in resp],
                  "defence_lost": de.get("lost"), "defence_unanswered_3min": de.get("unanswered_3min"),
                  "defence_answer_s": de.get("answer_s")}
    out["per_team"] = per
    return out


def defence_replace(D, ally_of, U, K, a):
    """Fable L138, his 12-09 report: lost defences are not replaced. Each of our side's armed buildings lost: the time
    until the side's armed building metal standing within its zone or one zone toward home (the zones of our
    buildings' centre side) is back to what stood there less half the loss; unanswered when that takes over 3 min."""
    frames = sorted(U)
    bfr = [fr for fr in frames if any(D.get(r[1], {}).get("cls") == "static" for r in U[fr][:50])]
    pts = [(r[3], r[4]) for fr in bfr[::10] for r in U[fr] if ally_of.get(r[2]) == a and D.get(r[1], {}).get("cls") == "static"]
    if not pts:
        return None
    hx, hz = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
    hq = zone(hx, hz)

    def standing(fr, cells):
        return sum(D[r[1]]["metal"] for r in U[fr] if ally_of.get(r[2]) == a and D.get(r[1], {}).get("cls") == "static"
                   and D[r[1]]["g"] > 0 and zone(r[3], r[4]) in cells)
    events = []
    for f, uid, d, team, x, z, att in K:
        dd = D.get(d, {})
        if ally_of.get(team) != a or dd.get("cls") != "static" or dd.get("g", 0) <= 0 or att < 0:
            continue
        q = zone(x, z)
        step = (q[0] + (hq[0] > q[0]) - (hq[0] < q[0]), q[1] + (hq[1] > q[1]) - (hq[1] < q[1]))
        cells = {q, step}
        i = bisect.bisect_right(bfr, f) - 1
        if i < 0:
            continue
        before = standing(bfr[i], cells)
        need = before - dd["metal"] / 2
        t_ans = None
        for fr in bfr[i + 1:]:
            if fr - f > 600 * 30:
                break
            if fr > f and standing(fr, cells) >= need:
                t_ans = (fr - f) / 30.0
                break
        events.append((dd["metal"], t_ans))
    lost = sum(m for m, _ in events)
    ans = sorted(t for _, t in events if t is not None)
    return {"losses": len(events), "lost": lost,
            "unanswered_3min": sum(m for m, t in events if t is None or t > 180) / lost if lost else None,
            "answer_s": ans[len(ans) // 2] if ans else None}


def cached(match):
    """analyse() once per match, kept beside it as odds_orders.json; None without a recording or zone orders."""
    from army_orders import recording_for
    m = Path(match)
    rec = recording_for(m)
    if rec is None:
        return None
    c = m / "odds_orders.json"
    if c.is_file() and c.stat().st_mtime >= rec.stat().st_mtime:
        return {int(k): v for k, v in json.loads(c.read_text()).items()}
    out = analyse(m, rec.parent)
    r = out["per_team"] if out else {}
    if m.is_dir():
        c.write_text(json.dumps(r))
    return r


def main(argv):
    out = analyse(argv[0], argv[1], argv[argv.index("--us") + 1] if "--us" in argv else "")
    if out is None:
        print("no zone-order lines")
        return 1
    print(json.dumps(out, indent=1))
    if "--json" in argv:
        Path(argv[argv.index("--json") + 1]).write_text(json.dumps(out, indent=1))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
