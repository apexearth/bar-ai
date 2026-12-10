#!/usr/bin/env python3
"""The defend measurement's table (s6_defend, the Fable session 11-30), from every matches/gym-s6_defend-*/infolog.txt.

Tries are paired by (seed, try) across the arms held / sent / matched (the same cell, bearing, jitter and feint draw).
Net metal per try = killed - lost - the building's cost if it died (the building's metal kept plus the trade).
Per cell, real attacks only: survival per arm, net per arm, and sent/matched minus held (paired mean, 90% bootstrap
interval over pairs). Feints apart, pooled per timing: what answering a feint cost, and the walk back. Then the line
where sending stops paying: per attacker size x our size, the timings at which the gain's interval stays above zero.

    python tools/armynet/defend_table.py [--min-pairs 5]
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "runtime" / "armynet" / "defend-table.txt"
ARMS = ("held", "sent", "matched")


def load(scen):
    rec = {}
    for inf in sorted((REPO / "matches").glob("gym-%s-*/infolog.txt" % scen)):
        for ln in inf.read_text(encoding="utf-8", errors="replace").splitlines():
            if "[BARAI_DEFEND] try=" not in ln:
                continue
            kv = dict(p.split("=", 1) for p in ln.split("[BARAI_DEFEND]")[1].split() if "=" in p)
            if kv.get("clean") != "1":
                continue
            k = (int(kv["seed"]), int(kv["try"]), kv["arm"])
            if k not in rec:
                rec[k] = {x: (float(v) if re.fullmatch(r"-?[0-9.]+", v) else v) for x, v in kv.items()}
    return rec


def eng_of(r):
    """The post fight's size over our metal (s6_engaged, s6_engrid); lines from before the gadget logged eng_mult carry
    only eng_m, so it is inferred from it. 0 when there is no post fight."""
    e = r.get("eng_mult")
    if not e and r.get("eng_m"):
        e = round(r["eng_m"] / max(r["oursM"], 1.0) * 4) / 4
    return float(e or 0.0)


def cell_of(r):
    """(timing, size, ours or the post fight's size): the engaged grid's third axis is the post fight."""
    e = eng_of(r)
    return (r["timing"], r["size"], e if e > 0 else r["ours"])


def net(r):
    """Trade (the raid's kills in it) minus the building if lost and the task's outpost metal lost (s6_task)."""
    return (r["killed"] + r.get("raid_killed", 0.0) + r.get("eng_killed", 0.0) - r["lost"]
            - (1 - r["survived"]) * r["bcost"] - r.get("task_lost", 0.0))


def ci(d, rng):
    d = np.asarray(d, float)
    if len(d) < 2:
        return float("nan"), float("nan")
    bs = [d[rng.integers(0, len(d), len(d))].mean() for _ in range(1000)]
    return float(np.percentile(bs, 5)), float(np.percentile(bs, 95))


def main(a):
    min_pairs = int(a[a.index("--min-pairs") + 1]) if "--min-pairs" in a else 5
    scen = a[a.index("--scenario") + 1] if "--scenario" in a else "s6_defend"
    global OUT, ARMS
    OUT = REPO / "runtime" / "armynet" / ("defend-table-%s.txt" % scen)
    if "--arms" in a:   # the triple's arms, held first (s6_engrid: held,sent,split; the cell's third number is the post fight)
        ARMS = tuple(a[a.index("--arms") + 1].split(","))
    rec = load(scen)
    pairs = defaultdict(dict)
    for (s, t, arm), r in rec.items():
        pairs[(s, t)][arm] = r
    full = [p for p in pairs.values() if all(x in p for x in ARMS)]
    rng = np.random.default_rng(0)
    out = ["defend table: %d tries, %d complete triples (held, sent, matched) over %d seeds" % (
        len(rec), len(full), len({k[0] for k in pairs}))]
    out.append("net = killed - lost - building cost if it died; gain = arm minus held on the same try (90% interval)")
    real = [p for p in full if p["held"]["feint"] == 0]
    fake = [p for p in full if p["held"]["feint"] == 1]
    cells = defaultdict(list)
    for p in real:
        h = p["held"]
        cells[cell_of(h)].append(p)
    out.append("\nreal attacks, per cell (timing s after the attacker's arrival, attacker metal / building cost, ours / "
               "attacker)")
    out.append("%6s %5s %5s %4s | %-17s | %-23s | %-23s | %-23s | %s" % (
        "timing", "size", "ours", "n", "survived h/s/m", "net held / sent / match", "sent - held [90%]",
        "matched - held [90%]", "back s (s/m)"))
    gain = {}
    for key in sorted(cells):
        ps = cells[key]
        if len(ps) < min_pairs:
            continue
        sv = [np.mean([p[a_]["survived"] for p in ps]) for a_ in ARMS]
        nt = [np.mean([net(p[a_]) for p in ps]) for a_ in ARMS]
        ds = [net(p[ARMS[1]]) - net(p["held"]) for p in ps]
        dm = [net(p[ARMS[2]]) - net(p["held"]) for p in ps]
        cs, cm = ci(ds, rng), ci(dm, rng)
        back = [np.mean([p[a_]["ret_s"] for p in ps if p[a_]["ret_s"] >= 0] or [np.nan]) for a_ in ARMS[1:]]
        gain[key] = (np.mean(ds), cs, np.mean(dm), cm)
        out.append("%+6.0f %5.1f %5.1f %4d | %.2f / %.2f / %.2f  | %6.0f / %6.0f / %6.0f | %+6.0f [%+6.0f, %+6.0f] | "
                   "%+6.0f [%+6.0f, %+6.0f] | %4.0f / %4.0f" % (
                       key[0], key[1], key[2], len(ps), sv[0], sv[1], sv[2], nt[0], nt[1], nt[2], np.mean(ds), cs[0],
                       cs[1], np.mean(dm), cm[0], cm[1], back[0], back[1]))
    out.append("\nfeints (turn back at 800), per cell (timing, size, ours): what answering cost; task = the outpost "
               "metal lost while the army was away (s6_task)")
    by_t = defaultdict(list)
    for p in fake:
        h = p["held"]
        by_t[(h["timing"], h["size"], h["ours"])].append(p)
    for t in sorted(by_t):
        ps = by_t[t]
        ds = [net(p[ARMS[1]]) - net(p["held"]) for p in ps]
        dm = [net(p[ARMS[2]]) - net(p["held"]) for p in ps]
        cs, cm = ci(ds, rng), ci(dm, rng)
        out.append("  %+4.0f %4.1f %4.1f n %3d: sent - held %+6.0f [%+6.0f, %+6.0f], matched - held %+6.0f [%+6.0f, "
                   "%+6.0f]; back sent %.0f s, matched %.0f s; building lost h/s/m %.2f/%.2f/%.2f; task lost h/s/m "
                   "%.0f/%.0f/%.0f" % (
                       t[0], t[1], t[2], len(ps), np.mean(ds), cs[0], cs[1], np.mean(dm), cm[0], cm[1],
                       np.mean([p[ARMS[1]]["ret_s"] for p in ps if p[ARMS[1]]["ret_s"] >= 0] or [np.nan]),
                       np.mean([p[ARMS[2]]["ret_s"] for p in ps if p[ARMS[2]]["ret_s"] >= 0] or [np.nan]),
                       *[1 - np.mean([p[a_]["survived"] for p in ps]) for a_ in ARMS],
                       *[np.mean([p[a_].get("task_lost", 0.0) for p in ps]) for a_ in ARMS]))
    # a scenario run without the full scripted triple (s6_engaged: held, sent, models) lists its scripted arms here too
    extra = sorted({arm for p in pairs.values() for arm in p} - ({"held"} if not full else set(ARMS)))
    if extra:
        out.append("\nother arms (G2, G2 with the defend rule, our AI's own army) against held on the same seed and "
                   "try: survival, net minus held [90%%], n; real attacks and feints apart")
        for arm in extra:
            by_c = defaultdict(list)
            for p in pairs.values():
                if arm in p and "held" in p:
                    h = p["held"]
                    by_c[(h["feint"],) + cell_of(h)].append(p)
            out.append("  %s" % arm)
            for key in sorted(by_c):
                ps = by_c[key]
                d = [net(p[arm]) - net(p["held"]) for p in ps]
                c = ci(d, rng)
                out.append("    %-5s %+4.0f %4.1f %4.1f n %3d: survived %.2f (held %.2f), net - held %+6.0f [%+6.0f, %+6.0f]"
                           % ("feint" if key[0] else "real", key[1], key[2], key[3], len(ps),
                              np.mean([p[arm]["survived"] for p in ps]), np.mean([p["held"]["survived"] for p in ps]),
                              np.mean(d), c[0], c[1]))
    out.append("\nwhere sending stops paying (real attacks): per attacker size x our size, the timings at which the "
               "gain's 90% interval is above zero (S sent, M matched, - neither)")
    sizes = sorted({k[1] for k in gain})
    ours = sorted({k[2] for k in gain})
    timings = sorted({k[0] for k in gain})
    out.append("  %5s %5s  " % ("size", "ours") + "  ".join("%+5.0f" % t for t in timings))
    for s in sizes:
        for o in ours:
            row = []
            for t in timings:
                g = gain.get((t, s, o))
                if g is None:
                    row.append("    .")
                    continue
                tag = ("S" if g[1][0] > 0 else "") + ("M" if g[3][0] > 0 else "")
                row.append("%5s" % (tag or "-"))
            out.append("  %5.1f %5.1f  " % (s, o) + "  ".join(row))
    OUT.write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main(sys.argv[1:])
