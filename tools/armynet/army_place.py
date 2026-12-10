#!/usr/bin/env python3
"""Where a rule leaves the army (the Fable session 11-29, for every arm's page beside the fight numbers): three rules
(the breach answer held for the life of the breach, the commit guard, the fix's 'instead') each looked right in fight
numbers and each kept the army home. Per arm, against the mirror's same seed and seat:
  - the share of our army metal a rule claims, per minute, at each 10-s [BARAI_ARMY] snapshot: breach answers (the
    metal on the latest breach line), the commit guard's held units, the arrive guard's gathering units, units breaking
    off, and the hold's units (ids on the serve's decision lines), and all of them together;
  - our army's metal-weighted centre on the base axis (0 our start, 1 theirs) at minutes 10, 14 and 18, per seed and
    paired against the mirror's same seat; the mirror's own spread is the sd of its centre over the seeds;
  - the score from result.json where the folders have one (win 1, no winner 0.5, loss 0).
A rule whose centre sits homeward of the mirror's by more than the mirror's own spread is flagged: it keeps its place
only with a score gain over the mirror's same seat.
    python tools/armynet/army_place.py --arm <dirs> --mirror <dirs> [--swap] [--from 6] [--to 24]
Each folder holds infolog.txt (and serve.log for the arm) and ends in -sNN; the model seat is t1 on odd seeds and t0 on
even ones (the 9a seating), flipped with --swap; the mirror is read at the same team number.
"""
import argparse
import json
import re
from collections import defaultdict
from pathlib import Path

import numpy as np

MINUTES = (10, 14, 18, 21, 24)
ARMY = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (.*)$")
BREACH = re.compile(r"^frame (\d+) breach: .*?sent \d+ units from \d+ forces, ([\d.]+) metal")
GUARD = re.compile(r"^frame (\d+) fight-guards: (.*)$")
HOLD = re.compile(r"^frame (\d+) hold: (.*)$")
RULES = ("breach", "commit-held", "gathering", "breaking-off", "hold")
COM_DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=\S*com\S* ")


def ids_after(text, key):
    m = re.search(r"\| %s ([\d ]+)" % re.escape(key), text)
    return set(int(v) for v in m.group(1).split()) if m else set()


def read(d, team, metal, lo, hi, serve):
    snaps = defaultdict(lambda: defaultdict(list))
    com_dead = None
    with open(d / "infolog.txt", encoding="utf-8", errors="replace") as fh:
        for ln in fh:
            m = ARMY.search(ln)
            if not m:
                if com_dead is None and "[BARAI_DEATH]" in ln:
                    c = COM_DEATH.search(ln)
                    if c:
                        com_dead = int(c.group(2))
                continue
            f, t = int(m.group(1)), int(m.group(2))
            for it in m.group(3).strip().split(","):
                p = it.strip().split(":")
                if len(p) >= 4 and p[0].isdigit():
                    snaps[f][t].append((int(p[0]), p[1], float(p[2]), float(p[3])))
    frames = sorted(snaps)
    teams = sorted({t for f in frames for t in snaps[f]})
    if team not in teams or len(teams) != 2:
        return None
    other = [t for t in teams if t != team][0]
    start = {}
    for t in teams:
        f0 = next(f for f in frames if t in snaps[f])
        com = [u for u in snaps[f0][t] if "com" in u[1]] or snaps[f0][t]
        start[t] = (float(np.mean([u[2] for u in com])), float(np.mean([u[3] for u in com])))
    o, e = start[team], start[other]
    ax, az = e[0] - o[0], e[1] - o[1]
    g = {"centre": {}, "share": defaultdict(lambda: defaultdict(list)), "score": None}
    for mt in MINUTES:
        k = max([v for v in frames if v <= mt * 1800], default=None)
        if k is None or mt * 1800 - k > 600:
            continue
        us = [u for u in snaps[k].get(team, []) if "com" not in u[1] and metal.get(u[1], 0) > 0]
        w = np.array([metal[u[1]] for u in us], float)
        if w.sum() > 0:
            a = np.array([((u[2] - o[0]) * ax + (u[3] - o[1]) * az) / max(ax * ax + az * az, 1.0) for u in us])
            g["centre"][mt] = float((w * a).sum() / w.sum())
    r = d / "result.json"
    if r.exists():
        try:
            res = json.load(open(r, encoding="utf-8")).get("result", {})
            win = res.get("winners") or []
            g["score"] = 0.5 if not win else (1.0 if team in win else 0.0)
        except (ValueError, OSError):
            pass
    if g["score"] is None:
        # no result.json: a 1v1 ends on a commander's death; none dead is the time limit
        g["score"] = 0.5 if com_dead is None else (0.0 if com_dead == team else 1.0)
    if not serve or not (d / "serve.log").exists():
        return g
    br, gd, hd = [], [], []
    with open(d / "serve.log", encoding="utf-8", errors="replace") as fh:
        for ln in fh:
            m = BREACH.match(ln)
            if m:
                br.append((int(m.group(1)), float(m.group(2))))
                continue
            m = GUARD.match(ln)
            if m:
                s = m.group(2)
                gd.append((int(m.group(1)), ids_after(s, "held ids"), ids_after(s, "gathering ids"),
                           ids_after(s, "broke off ids")))
                continue
            m = HOLD.match(ln)
            if m:
                hd.append((int(m.group(1)), ids_after(m.group(2), "holding ids")))
    bf = np.array([x[0] for x in br], int)
    gf = np.array([x[0] for x in gd], int)
    hf = np.array([x[0] for x in hd], int)

    def last(arr, f, w):
        j = np.nonzero((arr > f - w) & (arr <= f))[0]
        return int(j[-1]) if len(j) else None

    for f in frames:
        mn = f / 1800.0
        if not (lo <= mn < hi):
            continue
        us = {u[0]: metal.get(u[1], 0.0) for u in snaps[f].get(team, []) if "com" not in u[1]}
        am = sum(us.values())
        if am <= 0:
            continue
        j = last(bf, f, 10)
        b_m = br[j][1] if j is not None else 0.0
        claim = {"breach": set(), "commit-held": set(), "gathering": set(), "breaking-off": set(), "hold": set()}
        j = last(gf, f, 30)
        if j is not None:
            claim["commit-held"], claim["gathering"], claim["breaking-off"] = gd[j][1], gd[j][2], gd[j][3]
        j = last(hf, f, 30)
        if j is not None:
            claim["hold"] = hd[j][1]
        sh = g["share"][int(mn)]
        sh["breach"].append(min(b_m / am, 1.0))
        allu = set()
        for k_ in RULES[1:]:
            sh[k_].append(sum(us.get(u, 0.0) for u in claim[k_]) / am)
            allu |= claim[k_]
        sh["all"].append(min((b_m + sum(us.get(u, 0.0) for u in allu)) / am, 1.0))
    return g


def load(dirs, swap, metal, lo, hi, serve):
    out = {}
    for d in dirs:
        d = Path(d)
        s = re.search(r"-s(\d+)$", d.name)
        if not s:
            print("%s: no -sNN seed suffix, skipped" % d.name)
            continue
        seed = int(s.group(1))
        team = (1 if seed % 2 else 0) ^ (1 if swap else 0)
        g = read(d, team, metal, lo, hi, serve)
        if g is None:
            print("%s: no snapshots for both teams, skipped" % d.name)
            continue
        out[seed] = (team, g)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--arm", nargs="+", required=True)
    ap.add_argument("--mirror", nargs="+", required=True)
    ap.add_argument("--swap", action="store_true", help="the arm ran the swapped seating")
    ap.add_argument("--from", dest="lo", type=float, default=6.0)
    ap.add_argument("--to", dest="hi", type=float, default=24.0)
    ap.add_argument("--defs", default="runtime/armynet/defs-blitz.json")
    a = ap.parse_args()
    units = json.load(open(a.defs, encoding="utf-8", errors="replace")).get("units", {})
    metal = {n: float(u.get("metal") or 0) for n, u in units.items()}
    arm = load(a.arm, a.swap, metal, a.lo, a.hi, True)
    mir = {}
    for d in a.mirror:
        d = Path(d)
        s = re.search(r"-s(\d+)$", d.name)
        if s and int(s.group(1)) in arm:
            g = read(d, arm[int(s.group(1))][0], metal, a.lo, a.hi, False)
            if g is not None:
                mir[int(s.group(1))] = g
    seeds = sorted(set(arm) & set(mir))
    if not seeds:
        print("no seed in both the arm and the mirror")
        return
    print("### Where the army stands (army_place.py; %d seeds, %s seating, vs the mirror's same seed and seat)" % (
        len(seeds), "swapped" if a.swap else "9a"))
    print()
    print("Share of our army metal claimed by a rule, mean over 10-s snapshots:")
    print()
    print("| minute | %s | all |" % " | ".join(RULES))
    print("|---|%s---|" % ("---|" * len(RULES)))
    sh = defaultdict(lambda: defaultdict(list))
    for s in seeds:
        for mn, v in arm[s][1]["share"].items():
            for k, x in v.items():
                sh[mn][k] += x
    for mn in sorted(sh):
        print("| %d | %s | %.3f |" % (mn, " | ".join("%.3f" % np.mean(sh[mn][k]) if sh[mn][k] else "-" for k in RULES),
                                      np.mean(sh[mn]["all"]) if sh[mn]["all"] else 0.0))
    print()
    print("Army centre on the base axis (0 our start, 1 theirs), arm / mirror's same seat / difference:")
    print()
    print("| seed | seat | score (arm / mirror) | %s |" % " | ".join("minute %d" % m for m in MINUTES))
    print("|---|---|---|%s" % ("---|" * len(MINUTES)))

    def sc(v):
        return "-" if v is None else {1.0: "W", 0.5: "cap", 0.0: "L"}[v]

    for s in seeds:
        t, g = arm[s]
        cells = []
        for m in MINUTES:
            x, y = g["centre"].get(m), mir[s]["centre"].get(m)
            cells.append("-" if x is None or y is None else "%.2f / %.2f / %+.2f" % (x, y, x - y))
        print("| %d | t%d | %s / %s | %s |" % (s, t, sc(g["score"]), sc(mir[s]["score"]), " | ".join(cells)))
    flags = []
    cells = []
    for m in MINUTES:
        d = [arm[s][1]["centre"][m] - mir[s]["centre"][m] for s in seeds
             if m in arm[s][1]["centre"] and m in mir[s]["centre"]]
        sp = [mir[s]["centre"][m] for s in seeds if m in mir[s]["centre"]]
        if len(d) < 2 or len(sp) < 2:
            cells.append("-")
            continue
        md, sd = float(np.mean(d)), float(np.std(sp, ddof=1))
        cells.append("diff %+.3f, mirror spread %.3f" % (md, sd))
        if md < -sd:
            flags.append(m)
    sa = [arm[s][1]["score"] for s in seeds if arm[s][1]["score"] is not None and mir[s]["score"] is not None]
    sm = [mir[s]["score"] for s in seeds if arm[s][1]["score"] is not None and mir[s]["score"] is not None]
    score = "%.1f / %.1f (%d seeds)" % (sum(sa), sum(sm), len(sa)) if sa else "- (no result.json)"
    print("| mean | | %s | %s |" % (score, " | ".join(cells)))
    print()
    # won and lost apart: if the mirror's losses sit as far back as the arm's, sitting home is what losing looks like
    print("Army centre by result (mean over the games still running at that minute; n in brackets):")
    print()
    print("| games | n | %s |" % " | ".join("minute %d" % m for m in MINUTES))
    print("|---|---|%s" % ("---|" * len(MINUTES)))
    for who, src in (("arm", {s: arm[s][1] for s in seeds}), ("mirror, same seat", {s: mir[s] for s in seeds})):
        for lab, v in (("won", 1.0), ("capped", 0.5), ("lost", 0.0)):
            gs = [g for g in src.values() if g["score"] == v]
            if not gs:
                continue
            row = []
            for m in MINUTES:
                c = [g["centre"][m] for g in gs if m in g["centre"]]
                row.append("%.3f (%d)" % (np.mean(c), len(c)) if c else "-")
            print("| %s %s | %d | %s |" % (who, lab, len(gs), " | ".join(row)))
    print()
    print("Share of our army metal claimed by all rules, by the arm's result (mean over 10-s snapshots, minutes 6-9, "
          "10-13, 14-17, 18-21, 22-24):")
    print()
    spans = ((6, 10), (10, 14), (14, 18), (18, 22), (22, 25))
    print("| arm games | n | %s |" % " | ".join("%d-%d" % (a_, b_ - 1) for a_, b_ in spans))
    print("|---|---|%s" % ("---|" * len(spans)))
    for lab, v in (("won", 1.0), ("capped", 0.5), ("lost", 0.0)):
        gs = [arm[s][1] for s in seeds if arm[s][1]["score"] == v]
        if not gs:
            continue
        row = []
        for a_, b_ in spans:
            x = [y for g in gs for mn, sh_ in g["share"].items() if a_ <= mn < b_ for y in sh_["all"]]
            row.append("%.3f" % np.mean(x) if x else "-")
        print("| %s | %d | %s |" % (lab, len(gs), " | ".join(row)))
    print()
    if flags:
        gain = None if not sa else sum(sa) - sum(sm)
        print("FLAG: the centre sits homeward of the mirror's same seat by more than the mirror's own spread at minute "
              "%s. A rule that does this keeps its place only with a score gain over the mirror's same seat; score "
              "difference here %s." % (", ".join(str(m) for m in flags), "unknown" if gain is None else "%+.1f" % gain))
    else:
        print("No flag: the centre is within the mirror's own spread of the mirror's same seat at minutes %s." % (
            ", ".join(str(m) for m in MINUTES)))


if __name__ == "__main__":
    main()
