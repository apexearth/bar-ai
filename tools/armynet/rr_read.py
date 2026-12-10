#!/usr/bin/env python3
"""The round robin's page tables (runtime/armynet/rr_judge.sh): per game the result from result.json (a win 1, a
40-min cap 0.5 each), length, and per model its exchange after minute 5 (enemy metal killed in sight over our metal
lost, mobile plus buildings, minutes 5 to the end) and its attacks by weight with the share whose net is negative,
both read as judge_read.py reads them (own-games replays through history.series_replay). Then: the six pairs by
seat, each model's total of 12 split by faction and by bonus, mean length, and the exchange / negative-attack columns.

    BARAI_ABSENT=1 ARMYNET_DEFS=runtime/armynet/defs-blitz.json python tools/armynet/rr_read.py \
        [--dir runtime/armynet/rrg2] [--json out.jsonl]
With every first model a candidate and no candidate on the second seat (runtime/armynet/rr_g2.sh: each candidate
against G2), a pooled row sums the candidates.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import Game  # noqa: E402
from judge_read import side  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
MODELS = ("g2", "h", "h0", "htg2")
NAME = {"g2": "G2", "h": "H", "h0": "H0", "htg2": "HTG2"}
FACTIONS = ("Armada", "Cortex", "Legion")
BONUS = ("0", "50", "100", "200")


def games(rr):
    seen = {}
    for ln in (REPO / rr / "played.txt").read_text().splitlines():
        i, st, s, fac, bonus, a, b, _seat = ln.split()
        seen[int(i)] = (st, int(s), fac, bonus, a, b)
    return [(i,) + seen[i] for i in sorted(seen)]


def one(i, st, s, fac, bonus, a, b):
    seats = {}
    for ln in (REPO / "runtime" / "armynet" / ("mvr-%s.log" % st)).read_text().splitlines():
        m = re.match(r"seed (\d+) model t(\d)", ln)
        if m:
            seats[int(m.group(1))] = int(m.group(2))
    ta = seats[s]
    team = {a: ta, b: 1 - ta}
    match = "mvr-%s-s%d" % (st, s)
    rj = REPO / "matches" / match / "result.json"
    r = {"i": i, "set": st, "seed": s, "faction": fac, "bonus": bonus, "a": a, "b": b, "seat_a": ta}
    if not rj.exists():
        r["error"] = "no result.json"
        return r
    res = json.loads(rj.read_text())["result"]
    w = res.get("winners") or []
    r["minutes"] = res.get("game_minutes")
    r["reason"] = res.get("reason")
    r["score"] = {m: (0.5 if not w else (1.0 if team[m] in w else 0.0)) for m in (a, b)}
    p = REPO / "runtime" / "armynet" / "own-games" / st / match / (match + ".npz")
    if p.exists():
        g = Game(p)
        for m in (a, b):
            bands, att = side(g, team[m])
            k = sum(x[0] for x in bands[1:] if x is not None)
            lo = sum(x[1] for x in bands[1:] if x is not None)
            r.setdefault("read", {})[m] = {"killed5": float(k), "lost5": float(lo),
                                          "attacks": [(float(x), float(y)) for x, y in att]}
    else:
        r["missing_npz"] = str(p.relative_to(REPO))
    return r


def tables(rows):
    out = []
    ok = [r for r in rows if "score" in r]
    out.append("| pair | game | seed | faction | bonus | %s seat | result (first model) | minutes |" % "first model")
    out.append("|---|---|---|---|---|---|---|---|")
    for r in ok:
        sa = r["score"][r["a"]]
        res = "win" if sa == 1 else ("loss" if sa == 0 else "cap")
        out.append("| %s vs %s | %d | %d | %s | +%s | t%d | %s | %.1f |" % (
            NAME[r["a"]], NAME[r["b"]], r["i"], r["seed"], r["faction"], r["bonus"], r["seat_a"], res, r["minutes"]))
    out.append("")
    out.append("| pair | first model's score from t0 | from t1 | first model's total | second model's total |")
    out.append("|---|---|---|---|---|")
    pairs = []
    for r in ok:
        if (r["a"], r["b"]) not in pairs:
            pairs.append((r["a"], r["b"]))
    for a, b in pairs:
        rr = [r for r in ok if (r["a"], r["b"]) == (a, b)]
        t0 = [r["score"][a] for r in rr if r["seat_a"] == 0]
        t1 = [r["score"][a] for r in rr if r["seat_a"] == 1]
        out.append("| %s vs %s | %.1f of %d | %.1f of %d | %.1f of %d | %.1f of %d |" % (
            NAME[a], NAME[b], sum(t0), len(t0), sum(t1), len(t1), sum(t0) + sum(t1), len(rr),
            sum(r["score"][b] for r in rr), len(rr)))
    out.append("")
    hdr = " | ".join(FACTIONS) + " | " + " | ".join("+" + x for x in BONUS)
    out.append("| model | total | %s | mean minutes | exchange after min 5 | attacks (by weight) | negative net share |" % hdr)
    out.append("|---|---|" + "---|" * (len(FACTIONS) + len(BONUS)) + "---|---|---|---|")
    groups = [(NAME[m], (m,)) for m in MODELS]
    firsts = sorted({r["a"] for r in ok}, key=MODELS.index)
    if len(firsts) > 1 and not {r["b"] for r in ok} & set(firsts):
        groups.append(("candidates pooled", tuple(firsts)))
    for label, ms in groups:
        mine = [(r, m) for r in ok for m in ms if m in (r["a"], r["b"])]
        if not mine:
            continue
        out.append(row(label, mine))
    bad = [r for r in rows if "score" not in r or "missing_npz" in r]
    for r in bad:
        out.append("")
        out.append("- game %d %s: %s" % (r["i"], r["set"], r.get("error") or ("no replay read: " + r["missing_npz"])))
    return "\n".join(out)


def row(label, mine):
    """One model (or a pool of models) over its games: [(game row, model key)]."""
    cells = []
    for f in FACTIONS:
        x = [r["score"][m] for r, m in mine if r["faction"] == f]
        cells.append("%.1f/%d" % (sum(x), len(x)))
    for bo in BONUS:
        x = [r["score"][m] for r, m in mine if r["bonus"] == bo]
        cells.append("%.1f/%d" % (sum(x), len(x)))
    rd = [r["read"][m] for r, m in mine if m in r.get("read", {})]
    k = sum(x["killed5"] for x in rd)
    lo = sum(x["lost5"] for x in rd)
    att = [a for x in rd for a in x["attacks"]]
    w = np.array([a[0] for a in att]) if att else np.zeros(0)
    n = np.array([a[1] for a in att]) if att else np.zeros(0)
    neg = (w * (n < 0)).sum() / w.sum() if w.sum() > 0 else float("nan")
    return "| %s | %.1f of %d | %s | %.1f | %.2f (%.0fk/%.0fk, %d games) | %.1f | %.2f |" % (
        label, sum(r["score"][m] for r, m in mine), len(mine), " | ".join(cells),
        np.mean([r["minutes"] for r, m in mine]), k / max(lo, 1.0), k / 1000, lo / 1000, len(rd), w.sum(), neg)


def main(a):
    yield_guard.set_priority(0x4000)
    rows = []
    rr = a[a.index("--dir") + 1] if "--dir" in a else "runtime/armynet/rrg2"
    for g in games(rr):
        rows.append(one(*g))
        print("read game %d" % g[0], file=sys.stderr, flush=True)
    if "--json" in a:
        with open(a[a.index("--json") + 1], "w") as f:
            for r in rows:
                f.write(json.dumps(r) + "\n")
    print(tables(rows))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
