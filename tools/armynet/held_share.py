#!/usr/bin/env python3
"""How much of a model seat's army the model actually commands, by game minute (Fable 12-03, for the v0.5.24 notes).

    python tools/armynet/held_share.py runtime/armynet/rel524-d24-turn.log [more logs] [--blitz]

Each log line: "seed <s> model t<team> faction <f> <match dir>" (rel524.sh). Per game and pooled, for minutes 0-5,
5-10, 10-20, 20+:
  held   the share of the seat's army metal in types the bridge hands to the model, over every periodic [BARAI_STATS] census
         (unitCount = built so far, every 2 min, less the [BARAI_DEATH] of each type by then).
         Army = mobile, armed (or radar/jammer), not a builder, not a commander. Handed = not a scout by role or
         attribute in the AI's behaviour config (the shipped scout-attr rule keeps raiders such as Grunts) and not a
         flyer (rules-air). Unit metal from the game's own defs dump (runtime/armynet/defs.json; --blitz: defs-blitz.json).
  check  the bridge's own held count over this reader's handed count at the bridge's status lines (1.0 = they agree;
         lower = units handed by type but released or not yet taken).
  refused the share of the helper's orders the bridge refused (units it does not hold), from the status counters.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
from expected_units import strip_comments  # noqa: E402


def load_json(p):
    txt = re.sub(r"/\*.*?\*/", "", p.read_text(encoding="utf-8"), flags=re.S)
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", strip_comments(txt)))

CFG = REPO / "ai/v0.5.24/game-side/config/standard"
BINS = ((0, 5), (5, 10), (10, 20), (20, 999))
STATS = re.compile(r"\[BARAI_STATS\] team=(\d+) .*?reason=periodic frame=(\d+) .*?unitCount=(\S+)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) .*?built=1")
STATUS = r"apex: armynet t=%d f=(\d+) held=(\d+) applied=(\d+) .* refused=(\d+)"
COM = re.compile(r"^(arm|cor|leg)com")


def scouts():
    out = set()
    for f in CFG.glob("behaviour*.json"):
        for blk in load_json(f).values():
            if not isinstance(blk, dict):
                continue
            for name, d in blk.items():
                if isinstance(d, dict) and "scout" in str(d.get("role", "")) + " " + str(d.get("attribute", "")):
                    out.add(name)
    return out


def classes(units, sc):
    cls = {}
    for n, u in units.items():
        armed = any(max(w.get("damages") or [0]) > 0 for w in u.get("weapons", []))
        if u["speed"] <= 0 or u["building"] or u["builder"] or u["buildspeed"] > 0 or COM.match(n):
            continue
        if not (armed or u["radar"] > 0 or u["jammer"] > 0):
            continue
        cls[n] = (u["metal"], not (n in sc or u["fly"]))
    return cls


def bin_of(minute):
    return next(i for i, (a, b) in enumerate(BINS) if a <= minute < b)


def game(d, team, cls):
    text = (d / "infolog.txt").read_text(encoding="utf-8", errors="replace")
    snap = defaultdict(lambda: [0.0, 0.0, 0])   # frame -> army metal, handed metal, handed count
    deaths = [(int(f), n) for f, t, n in DEATH.findall(text) if int(t) == team]
    for m in STATS.finditer(text):
        if int(m.group(1)) != team:
            continue
        fr = int(m.group(2))
        s = snap[fr]
        dead = defaultdict(int)
        for f, n in deaths:
            if f <= fr:
                dead[n] += 1
        for e in m.group(3).split(","):
            p = e.split(":")
            if len(p) < 2 or p[0] not in cls:
                continue
            metal, handed = cls[p[0]]
            k = max(0, int(p[1]) - dead[p[0]])
            s[0] += metal * k
            if handed:
                s[1] += metal * k
                s[2] += k
    arm = [[0.0, 0.0] for _ in BINS]
    for f, (a, h, _) in snap.items():
        arm[bin_of(f / 1800.0)][0] += a
        arm[bin_of(f / 1800.0)][1] += h
    st = [tuple(map(int, x)) for x in re.findall(STATUS % team, text)]
    chk = [[0, 0] for _ in BINS]
    frames = sorted(snap)
    for f, held, _, _ in st:
        near = [x for x in frames if abs(x - f) <= 1800]
        if near:
            x = min(near, key=lambda y: abs(y - f))
            chk[bin_of(f / 1800.0)][0] += held
            chk[bin_of(f / 1800.0)][1] += snap[x][2]
    ref = [[0, 0] for _ in BINS]
    prev = (0, 0)
    for f, _, applied, refused in st:
        i = bin_of(f / 1800.0)
        ref[i][0] += refused - prev[1]
        ref[i][1] += applied - prev[0] + refused - prev[1]
        prev = (applied, refused)
    return arm, chk, ref


def fmt(num, den):
    return "%.2f" % (num / den) if den > 0 else "-"


def main(a):
    blitz = "--blitz" in a
    logs = [x for x in a if not x.startswith("--")]
    units = json.loads((REPO / "runtime/armynet" / ("defs-blitz.json" if blitz else "defs.json")).read_text())["units"]
    cls = classes(units, scouts())
    tot = [[[0.0, 0.0] for _ in BINS] for _ in range(3)]
    hdr = "  ".join("%-17s" % ("%d-%s" % (b[0], b[1] if b[1] < 999 else "")) for b in BINS)
    print("%-26s %s" % ("game (held/check/refused)", hdr))
    for lg in logs:
        for ln in open(lg, encoding="utf-8"):
            p = ln.split()
            if len(p) < 7 or p[0] != "seed":
                continue
            d = REPO / p[6]
            if not (d / "infolog.txt").exists():
                continue
            parts = game(d, int(p[3].lstrip("t")), cls)
            for k in range(3):
                for i in range(len(BINS)):
                    tot[k][i][0] += parts[k][i][0]
                    tot[k][i][1] += parts[k][i][1]
            print("%-26s %s" % (d.name, "  ".join(
                "%-17s" % ("%s/%s/%s" % (fmt(parts[0][i][1], parts[0][i][0]), fmt(*parts[1][i]), fmt(*parts[2][i])))
                for i in range(len(BINS)))))
    print("%-26s %s" % ("pooled", "  ".join(
        "%-17s" % ("%s/%s/%s" % (fmt(tot[0][i][1], tot[0][i][0]), fmt(*tot[1][i]), fmt(*tot[2][i])))
        for i in range(len(BINS)))))


if __name__ == "__main__":
    main(sys.argv[1:])
