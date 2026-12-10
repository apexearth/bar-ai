#!/usr/bin/env python3
"""How much of the army the breach rule claims, and for how long (the Fable session 11-29: breach 6915da88 scores 8.0,
5058ac68 4.5 on the same 16 seeds). From match folders (infolog.txt with [BARAI_ARMY], serve.log with the breach
lines), no engine:
  - answers per game: runs of breach lines one breach long (a gap over GAP_F frames, or the breach point moving more than
    LATCH_R, starts a new one); per answer its length in s, units and metal claimed (mean and peak), metal over the
    breach's, and for the gather version the share of its decisions spent gathering and how it committed;
  - how answers end: re-picked (another breach answered within GAP_F), ended with enemy still within END_R of the point
    at the next army snapshot, or ended clear; re-opened (a new answer within REOPEN_S and LATCH_R of an ended one);
  - per minute FROM-TO: the share of our army metal under the breach rule at each 10-s snapshot;
  - our army's metal-weighted centre on the base axis (0 our start, 1 theirs) at minutes 10, 14 and 18.
    python tools/armynet/breach_read.py <match dir> [...] [--from 6] [--to 24] [--defs runtime/armynet/defs-blitz.json]
The model seat is t1 on odd seeds and t0 on even ones (the 9a seating) unless --model-team is given; --swap flips it.
"""
import argparse
import json
import re
from collections import defaultdict
from pathlib import Path

import numpy as np

GAP_F = 30
LATCH_R = 1000.0
END_R = 800.0
REOPEN_S = 30.0
ARMY = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (.*)$")
LINE = re.compile(r"^frame (\d+) breach: (?:(bare|met) )?([\d.]+) metal at (-?[\d.]+),(-?[\d.]+) \(ours meeting it "
                  r"([\d.]+)\); (?:(committed \([^)]*\)|gathering at [^;]*); )?sent (\d+) units from (\d+) forces, "
                  r"([\d.]+) metal")


def read_game(d, model_team, metal, lo, hi):
    snaps = defaultdict(lambda: defaultdict(list))
    with open(d / "infolog.txt", encoding="utf-8", errors="replace") as fh:
        for ln in fh:
            m = ARMY.search(ln)
            if not m:
                continue
            f, t = int(m.group(1)), int(m.group(2))
            for it in m.group(3).strip().split(","):
                p = it.strip().split(":")
                if len(p) >= 4 and p[0].isdigit():
                    snaps[f][t].append((p[1], float(p[2]), float(p[3])))
    frames = sorted(snaps)
    teams = sorted({t for f in frames for t in snaps[f]})
    if model_team not in teams or len(teams) != 2:
        return None
    other = [t for t in teams if t != model_team][0]
    start = {}
    for t in teams:
        f0 = next(f for f in frames if t in snaps[f])
        com = [u for u in snaps[f0][t] if "com" in u[0]] or snaps[f0][t]
        start[t] = (float(np.mean([u[1] for u in com])), float(np.mean([u[2] for u in com])))
    o, e = start[model_team], start[other]
    ax, az = e[0] - o[0], e[1] - o[1]

    def axis(x, z):
        return ((x - o[0]) * ax + (z - o[1]) * az) / max(ax * ax + az * az, 1.0)

    lines = []
    with open(d / "serve.log", encoding="utf-8", errors="replace") as fh:
        for ln in fh:
            m = LINE.match(ln)
            if m:
                lines.append((int(m.group(1)), float(m.group(3)), float(m.group(4)), float(m.group(5)),
                              m.group(7) or "", int(m.group(8)), float(m.group(10))))
    answers, cur = [], None
    for ln in lines:
        f, bm, gx, gz = ln[:4]
        if cur is not None and (f - cur["f1"] > GAP_F or np.hypot(gx - cur["gx"], gz - cur["gz"]) > LATCH_R):
            cur["next"] = (f, gx, gz)
            answers.append(cur)
            cur = None
        if cur is None:
            cur = {"f0": f, "f1": f, "gx": gx, "gz": gz, "rows": []}
        cur["f1"], cur["gx"], cur["gz"] = f, gx, gz
        cur["rows"].append(ln)
    if cur is not None:
        cur["next"] = None
        answers.append(cur)

    def snap_after(f):
        k = min([v for v in frames if v >= f], default=frames[-1])
        return snaps[k]

    def army_metal(units):
        return sum(metal.get(u[0], 0.0) for u in units if "com" not in u[0])

    out = {"answers": [], "share": defaultdict(list), "centre": {}}
    ended = []
    for a in answers:
        rows = a["rows"]
        n = np.array([r[5] for r in rows], float)
        sm = np.array([r[6] for r in rows], float)
        bm = np.array([r[1] for r in rows], float)
        phase = [r[4] for r in rows]
        gath = sum(1 for p in phase if p.startswith("gathering"))
        why = next((p for p in phase if p.startswith("committed")), "")
        nx = a["next"]
        if nx is not None and nx[0] - a["f1"] <= GAP_F:
            end = "re-picked"
        else:
            th = snap_after(a["f1"] + 1).get(other, [])
            left = sum(metal.get(u[0], 0.0) for u in th if np.hypot(u[1] - a["gx"], u[2] - a["gz"]) <= END_R)
            end = "enemy still there" if left > 0 else "clear"
        reopen = any(a["f0"] - f1 <= REOPEN_S * 30 and np.hypot(a["gx"] - x, a["gz"] - z) <= LATCH_R
                     for f1, x, z in ended)
        ended.append((a["f1"], a["gx"], a["gz"]))
        out["answers"].append({"f0": a["f0"], "f1": a["f1"], "gx": a["gx"], "gz": a["gz"], "min": a["f0"] / 1800.0, "s": (a["f1"] - a["f0"] + 10) / 30.0, "n_mean": float(n.mean()),
                               "n_max": float(n.max()), "m_mean": float(sm.mean()), "m_max": float(sm.max()),
                               "over": float((sm / np.maximum(bm, 1.0)).mean()), "gath": gath / len(rows),
                               "why": why, "end": end, "reopen": reopen})
    lf = np.array([r[0] for r in lines], int) if lines else np.zeros(0, int)
    for f in frames:
        mn = f / 1800.0
        if not (lo <= mn < hi):
            continue
        am = army_metal(snaps[f].get(model_team, []))
        if am <= 0:
            continue
        j = np.nonzero((lf > f - 10) & (lf <= f + 10))[0]
        claimed = lines[j[-1]][6] if len(j) else 0.0
        out["share"][int(mn)].append(min(claimed / am, 1.0))
    for mt in (10, 14, 18):
        f = mt * 1800
        k = max([v for v in frames if v <= f], default=None)
        if k is None or f - k > 600:
            continue
        us = [u for u in snaps[k].get(model_team, []) if "com" not in u[0] and metal.get(u[0], 0) > 0]
        w = np.array([metal[u[0]] for u in us], float)
        if w.sum() > 0:
            out["centre"][mt] = float((w * np.array([axis(u[1], u[2]) for u in us])).sum() / w.sum())
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dirs", nargs="+")
    ap.add_argument("--from", dest="lo", type=float, default=6.0)
    ap.add_argument("--to", dest="hi", type=float, default=24.0)
    ap.add_argument("--defs", default="runtime/armynet/defs-blitz.json")
    ap.add_argument("--model-team", type=int)
    ap.add_argument("--swap", action="store_true")
    a = ap.parse_args()
    units = json.load(open(a.defs, encoding="utf-8", errors="replace")).get("units", {})
    metal = {n: float(u.get("metal") or 0) for n, u in units.items()}
    games = []
    for d in a.dirs:
        d = Path(d)
        if a.model_team is not None:
            mt = a.model_team
        else:
            s = re.search(r"-s(\d+)$", d.name)
            if not s:
                print("%s: no seed in the name; pass --model-team" % d.name)
                continue
            mt = (1 if int(s.group(1)) % 2 else 0) ^ (1 if a.swap else 0)
        g = read_game(d, mt, metal, a.lo, a.hi)
        if g is None:
            print("%s: no snapshots for both teams" % d.name)
            continue
        games.append((d.name, g))
    if not games:
        return
    ans = [x for _, g in games for x in g["answers"]]
    print("%d games, %d answers (%.1f per game)" % (len(games), len(ans), len(ans) / len(games)))
    for name, g in games:
        aa = g["answers"]
        print("  %-28s answers %3d, mean %4.1f s, units %4.1f, metal %5.0f | centre 10/14/18 %s" % (
            name, len(aa), np.mean([x["s"] for x in aa]) if aa else 0, np.mean([x["n_mean"] for x in aa]) if aa else 0,
            np.mean([x["m_mean"] for x in aa]) if aa else 0,
            " ".join("%.2f" % g["centre"][m] if m in g["centre"] else "-" for m in (10, 14, 18))))
    if ans:
        s = np.array([x["s"] for x in ans])
        print("per answer: length mean %.1f s, median %.1f, 90th %.1f; units mean %.1f (peak mean %.1f); metal mean %.0f "
              "(peak mean %.0f); metal / breach mean %.2f" % (
                  s.mean(), np.median(s), np.percentile(s, 90), np.mean([x["n_mean"] for x in ans]),
                  np.mean([x["n_max"] for x in ans]), np.mean([x["m_mean"] for x in ans]),
                  np.mean([x["m_max"] for x in ans]), np.mean([x["over"] for x in ans])))
        print("unit-seconds claimed per game %.0f, metal-seconds per game %.0f" % (
            sum(x["s"] * x["n_mean"] for x in ans) / len(games), sum(x["s"] * x["m_mean"] for x in ans) / len(games)))
        ends = defaultdict(int)
        for x in ans:
            ends[x["end"]] += 1
        print("ends: %s; re-opened within %.0f s %d" % (", ".join("%s %d" % kv for kv in sorted(ends.items())),
                                                       REOPEN_S, sum(x["reopen"] for x in ans)))
        g_ = [x for x in ans if x["gath"] > 0 or x["why"]]
        if g_:
            whys = defaultdict(int)
            for x in g_:
                whys[x["why"] or "never committed"] += 1
            print("gather version: answers that gathered %d of %d, decisions gathering mean %.2f of an answer; "
                  "commits: %s" % (sum(1 for x in ans if x["gath"] > 0), len(ans), np.mean([x["gath"] for x in ans]),
                                   ", ".join("%s %d" % kv for kv in sorted(whys.items()))))
        eps = []
        for _, g in games:
            cur = None
            for x in g["answers"]:
                if cur is not None and x["f0"] - cur[1] <= REOPEN_S * 30 and np.hypot(x["gx"] - cur[2],
                                                                                     x["gz"] - cur[3]) <= LATCH_R:
                    cur[1], cur[2], cur[3] = x["f1"], x["gx"], x["gz"]
                    cur[4] += 1
                    cur[5] += x["s"]
                    continue
                if cur is not None:
                    eps.append(cur)
                cur = [x["f0"], x["f1"], x["gx"], x["gz"], 1, x["s"]]
            if cur is not None:
                eps.append(cur)
        el = np.array([(e[1] - e[0] + 10) / 30.0 for e in eps])
        print("episodes (answers on one breach with gaps under %.0f s merged): %.1f per game, span mean %.0f s, median "
              "%.0f, 90th %.0f; answers per episode %.1f; claimed share of the span %.2f" % (
                  REOPEN_S, len(eps) / len(games), el.mean(), np.median(el), np.percentile(el, 90),
                  np.mean([e[4] for e in eps]), sum(e[5] for e in eps) / max(el.sum(), 1)))
        bym = defaultdict(list)
        for x in ans:
            bym[int(x["min"])].append(x["s"])
        print("answers by start minute (count, mean s): %s" % " ".join(
            "%d:%d/%.0f" % (m, len(v), np.mean(v)) for m, v in sorted(bym.items()) if a.lo <= m < a.hi))
    sh = defaultdict(list)
    for _, g in games:
        for m, v in g["share"].items():
            sh[m] += v
    print("share of our army metal under the breach rule (mean over 10-s snapshots): %s" % " ".join(
        "%d:%.3f" % (m, np.mean(v)) for m, v in sorted(sh.items())))
    for mt in (10, 14, 18):
        v = [g["centre"][mt] for _, g in games if mt in g["centre"]]
        if v:
            print("army centre on the axis at minute %d: mean %.3f (n %d, sd %.3f)" % (mt, np.mean(v), len(v),
                                                                                    np.std(v)))


if __name__ == "__main__":
    main()
