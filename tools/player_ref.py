#!/usr/bin/env python3
"""What players do in the first minutes of a 1v1, so the AI's games are read against it, not by eye.

    python tools/player_ref.py build [--games 150] [--workers 4]   recent 1v1 player recordings -> REF
    python tools/player_ref.py show [minute]                         the reference, one line per stat
    python tools/player_ref.py compare <orders.txt.gz> ...           an AI game's sides against the reference

count() reads one recording (line formats: tools/replay_orders.py) and gives per side, cumulative to each
minute mark: orders given and their share by command kind, buildings started / finished / gone unfinished
without an enemy killing them (left to decay), extractors and factories finished, mobile units finished,
units lost to the enemy, enemy units killed. Units are told apart by their stats in the D lines
(metal_extract > 0: extractor; factory > 0: factory; speed > 0: mobile), never by name.
tools/train_watch.py counts the AI's games with this same function and flags what falls outside p5..p95.
"""
import gzip
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

RECS = Path("G:/bar-ai-archive/public-replays/recordings")
REF = Path("G:/bar-ai-archive/player-ref.json")
MARKS = (5, 10, 15, 20)   # 15 and 20 since 12-21: the richer game, not only the opening
FPS_MIN = 30 * 60
SLACK = 30           # a recording ending within a second of a mark still covers it
PCTS = (5, 25, 50, 75, 95)
KINDS = {0: "stop", 1: "insert", 2: "remove", 5: "wait", 10: "move", 15: "patrol", 16: "fight", 20: "attack",
         25: "guard", 40: "repair", 45: "fire state", 50: "move state", 90: "reclaim"}
SHARES = ["build"] + list(KINDS.values()) + ["other"]
COUNTS = ["orders", "buildings started", "buildings finished", "left to decay", "extractors finished",
          "factories finished", "mobile units finished", "lost to enemy", "enemy killed",
          "attacks on own units", "killed by own side"]   # players: 0.04% of attack-a-unit orders hit their own (12-21)


def kind(cmdid):
    return "build" if cmdid < 0 else KINDS.get(cmdid, "other")


def header(rec):
    """(version, stat_names, {defid: stats}, {team: (ally, is_ai)}, allies) from the lines before play."""
    ver, names, stats, teams, allies = 0, [], {}, {}, []
    with gzip.open(rec, "rt", errors="replace") as fh:
        for ln in fh:
            k = ln[:2]
            if k in ("C ", "U ", "R ", "N ", "F "):
                break
            p = ln.split()
            if k == "V ":
                ver = int(p[1])
            elif k == "DH":
                names = p[4:]
            elif k == "D ":
                stats[int(p[1])] = [float(v) for v in p[4:]]
            elif k == "T ":
                teams[int(p[1])] = (int(p[2]), p[3] == "true")
            elif k == "A ":
                allies = [int(a) for a in p[1:]]
    return ver, names, stats, teams, allies


def sides_of(teams, allies):
    """The playing teams: those on an ally team in the A line (gaia is not)."""
    return {t: a for t, (a, _) in teams.items() if a in allies}


def is_1v1(rec):
    ver, names, _, teams, allies = header(rec)
    s = sides_of(teams, allies)
    return ver >= 4 and bool(names) and len(s) == 2 and len(set(s.values())) == 2 \
        and not any(teams[t][1] for t in s)


def count(rec, marks=MARKS):
    """{team: {str(minute): stats}} for every playing team, at each mark the recording reaches."""
    _, names, stats, teams, allies = header(rec)
    ix = {n: i for i, n in enumerate(names)}
    col = lambda d, n: stats.get(d, [0.0] * len(names))[ix[n]] if n in ix else 0.0  # noqa: E731
    mobile = lambda d: col(d, "speed") > 0  # noqa: E731
    ally = sides_of(teams, allies)
    c = {t: dict.fromkeys(COUNTS + SHARES, 0) for t in ally}
    started, fin = {}, set()          # building uid -> team; finished uids (uids are reused after a death)
    owner = {}                        # uid -> team, from the units given orders and the buildings seen
    out, todo, last = {t: {} for t in ally}, sorted(marks), 0

    def snap(m):
        for t, v in c.items():
            s = {k: v[k] for k in COUNTS}
            s.update({"share " + k: round(v[k] / max(1, v["orders"]), 4) for k in SHARES})
            out[t][str(m)] = s

    with gzip.open(rec, "rt", errors="replace") as fh:
        for ln in fh:
            k = ln[:2]
            if k not in ("C ", "N ", "F ", "K ", "R "):
                continue
            p = ln.split()
            fr = int(p[1])
            while todo and fr > todo[0] * FPS_MIN:
                snap(todo.pop(0))
            if not todo:
                break
            last = fr
            if k == "C ":
                t = int(p[2])
                if t in c:
                    c[t]["orders"] += 1
                    c[t][kind(int(p[5]))] += 1
                    owner[int(p[3])] = t
                    tgt = p[-1]
                    if int(p[5]) == 20 and "," not in tgt and tgt.lstrip("-").isdigit() and owner.get(int(tgt)) == t:
                        c[t]["attacks on own units"] += 1
            elif k == "N ":
                uid, t = int(p[2]), int(p[4])
                owner[uid] = t
                if t in c and uid not in started:
                    started[uid] = t
                    c[t]["buildings started"] += 1
            elif k == "F ":
                uid, d, t = int(p[2]), int(p[3]), int(p[4])
                if t not in c:
                    continue
                fin.add(uid)
                if mobile(d):
                    c[t]["mobile units finished"] += 1
                    continue
                if uid not in started:        # built inside a second: never seen under construction
                    started[uid] = t
                    c[t]["buildings started"] += 1
                c[t]["buildings finished"] += 1
                c[t]["extractors finished"] += col(d, "metal_extract") > 0
                c[t]["factories finished"] += col(d, "factory") > 0
            elif k == "K ":
                uid, t, by = int(p[2]), int(p[4]), int(p[9])
                enemy = by in ally and t in ally and ally[by] != ally[t]
                if t in c and by in ally and ally.get(by) == ally.get(t) and int(p[7]) >= 0 and int(p[7]) != uid:
                    c[t]["killed by own side"] += 1      # own or an ally's weapon or death explosion
                if enemy:
                    c[t]["lost to enemy"] += 1
                    c[by]["enemy killed"] += 1
                elif t in c and uid in started and uid not in fin:
                    c[t]["left to decay"] += 1
                started.pop(uid, None)
                fin.discard(uid)
    for m in todo:
        if last >= m * FPS_MIN - SLACK:
            snap(m)
    return out


def _one(rec):
    try:
        return str(rec), count(rec) if is_1v1(rec) else None
    except Exception as e:  # noqa: BLE001 -- a broken recording is skipped and named
        return str(rec), "error %s" % e


def pct(vals, q):
    v = sorted(vals)
    x = (len(v) - 1) * q / 100
    lo = int(x)
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (x - lo)


def build(n_games=150, workers=4):
    recs = []
    for d in sorted(RECS.iterdir(), reverse=True):      # folder names start with the date: newest first
        if len(recs) < n_games and (d / "orders.txt.gz").exists() and is_1v1(d / "orders.txt.gz"):
            recs.append(d / "orders.txt.gz")
    vals, used = {}, []
    with ProcessPoolExecutor(workers) as ex:
        for rec, res in ex.map(_one, recs):
            if not isinstance(res, dict):
                print("skip", Path(rec).parent.name, res, flush=True)
                continue
            used.append(Path(rec).parent.name)
            for t, by_m in res.items():
                for m, s in by_m.items():
                    for k, v in s.items():
                        vals.setdefault(m, {}).setdefault(k, []).append(v)
    ref = {"games": len(used), "stems": used,
           "marks": {m: {k: dict({"p%d" % q: round(pct(v, q), 4) for q in PCTS}, n=len(v)) for k, v in st.items()}
                     for m, st in vals.items()}}
    REF.write_text(json.dumps(ref, indent=1))
    print("%d games -> %s; sides per minute: %s" % (len(used), REF,
          {m: st["orders"]["n"] for m, st in ref["marks"].items()}), flush=True)
    return ref


_ref = {}


def load_ref():
    if "r" not in _ref:
        _ref["r"] = json.loads(REF.read_text()) if REF.exists() else {"marks": {}}
    return _ref["r"]


def band(v, r):
    if v < r["p5"]:
        return "<p5"
    for a, b in zip(PCTS, PCTS[1:]):
        if v <= r["p%d" % b]:
            return "p%d-p%d" % (a, b)
    return ">p95"


def compare(sides_stats):
    """{side: {minute: {stat: {"value", "band", "flag"}}}}: where each stat falls among players; flag outside p5..p95."""
    marks = load_ref()["marks"]
    out = {}
    for t, by_m in sides_stats.items():
        for m, s in by_m.items():
            for k, v in s.items():
                r = marks.get(str(m), {}).get(k)
                if r:
                    b = band(v, r)
                    out.setdefault(t, {}).setdefault(str(m), {})[k] = {"value": v, "band": b, "flag": b in ("<p5", ">p95")}
    return out


def fmt(k, v):
    return "%.1f%%" % (100 * v) if k.startswith("share") else "%g" % round(v, 1)


def flags(cmp, most=None):
    """One line per stat outside the players' p5..p95, the sides that share it together, at the latest minute
    it is flagged: 'side 0,1: extractors finished by 10 min 2, 4; players p5 9.7'. Counts before order shares,
    each farthest outside first (distance over p5..p95). With most: that many lines, then '+N more'."""
    marks = load_ref()["marks"]
    hits = {}            # (stat, low/high) -> {minute: {side: value}}
    for t, by_m in cmp.items():
        for m, st in by_m.items():
            for k, e in st.items():
                if e["flag"]:
                    hits.setdefault((k, e["band"]), {}).setdefault(m, {})[t] = e["value"]
    rows = []
    for (k, b), by_m in hits.items():
        m = max(by_m, key=float)
        r, vals, q = marks[m][k], by_m[m], "p5" if b == "<p5" else "p95"
        far = max(abs(v - r[q]) for v in vals.values()) / max(r["p95"] - r["p5"], 1e-9)
        rows.append((k.startswith("share"), -far, "side %s: %s by %s min %s; players %s %s" % (
            ",".join(map(str, vals)), k, m, ", ".join(fmt(k, v) for v in vals.values()), q, fmt(k, r[q]))))
    lines = [s for _, _, s in sorted(rows)]
    if most is not None and len(lines) > most:
        lines = lines[:most] + ["+%d more" % (len(lines) - most)]
    return lines


def main(a):
    if a and a[0] == "build":
        build(int(a[a.index("--games") + 1]) if "--games" in a else 150,
              int(a[a.index("--workers") + 1]) if "--workers" in a else 4)
    elif a and a[0] == "show":
        ref = load_ref()
        for m, st in ref["marks"].items():
            if len(a) < 2 or a[1] == m:
                for k, r in st.items():
                    print("%3s min  %-24s n %3d  " % (m, k, r["n"]) + "  ".join("p%d %g" % (q, r["p%d" % q]) for q in PCTS))
    elif a and a[0] == "compare":
        for rec in a[1:]:
            print(rec)
            sides = count(rec)
            for t, by_m in sides.items():
                print("  side %s: %s" % (t, json.dumps(by_m.get("10") or by_m)))
            for f in flags(compare(sides), 12) or ["no flags"]:
                print("  " + f)
    else:
        print(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
