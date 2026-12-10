#!/usr/bin/env python3
"""The defend rule's measured tables (defend.py --defend-grid; the Fable session 11-30): from the defend scenario's paired
tries, what answering gains over holding on a real attack, by ratio (our arriving metal over the group's), delay (our
arrival after theirs, s) and size (the group's metal over the building's cost); and what it costs on a feint with a task
left behind, by ratio and size.

Gain (s6_defend, real attacks): net(arm) - net(held) per try, averaged per cell; the sent arm gives ratio = ours (0.5,
1, 2), the matched arm at ours 2 gives ratio about 1 (pooled with ratio 1). Cost (s6_task, every try a feint):
net(held) - net(arm), ratio 0 costs 0, matched about 1, sent 2; averaged over the timings. P(real) by distance and size:
feint_rate.json. Writes runtime/armynet/defend-grid.json.

    python tools/armynet/defend_grid.py
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from defend_table import load, net  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
R_AX = [0.5, 1.0, 2.0]
D_AX = [-30.0, 0.0, 30.0, 60.0]
S_AX = [0.5, 1.0, 2.0, 3.0]


def pairs(scen):
    by = defaultdict(dict)
    for (s, t, arm), r in load(scen).items():
        by[(s, t)][arm] = r
    return [p for p in by.values() if "held" in p]


def ratio_of(r, arm):
    return (r["sentM"] if arm == "matched" else r["oursM"]) / max(r["foesM"], 1.0)


def main():
    gain = defaultdict(list)
    for p in pairs("s6_defend"):
        h = p["held"]
        if h["feint"] != 0:
            continue
        for arm in ("sent", "matched"):
            if arm not in p:
                continue
            r = ratio_of(p[arm], arm)
            ri = int(np.argmin([abs(np.log(r / x)) for x in R_AX]))
            gain[(ri, D_AX.index(h["timing"]), S_AX.index(h["size"]))].append(net(p[arm]) - net(h))
    G = np.full((len(R_AX), len(D_AX), len(S_AX)), np.nan)
    N = np.zeros_like(G)
    for k, v in gain.items():
        G[k], N[k] = np.mean(v), len(v)
    cost = defaultdict(list)
    for p in pairs("s6_task"):
        h = p["held"]
        for arm in ("sent", "matched"):
            if arm in p:
                r = ratio_of(p[arm], arm)
                if r < 0.25:   # nothing sent: that is holding, ratio 0, cost 0 by definition
                    continue
                cost[(round(r * 2) / 2, h["size"])].append(net(h) - net(p[arm]))
    c_pts = sorted({k[0] for k in cost})
    c_sz = sorted({k[1] for k in cost})
    C = [[float(np.mean(cost[(r, s)])) if (r, s) in cost else None for s in c_sz] for r in c_pts]
    out = {"r": R_AX, "delay": D_AX, "size": S_AX, "gain": np.where(np.isnan(G), None, G).tolist(), "n": N.tolist(),
           "cost_r": [0.0] + c_pts, "cost_size": c_sz, "cost": [[0.0] * len(c_sz)] + C}
    # the price of leaving a fight (s6_engrid, the sent arm, ours 2x): the idle gain at ratio 2 minus the engaged gain,
    # by the post fight's size e (its metal over ours), delay and size; e 0 (no fight) costs nothing
    eng = defaultdict(list)
    for p in pairs("s6_engrid"):
        h = p["held"]
        if "sent" in p and h["feint"] == 0:
            eng[(h["eng_mult"], h["timing"], h["size"])].append(net(p["sent"]) - net(h))
    if eng:
        e_ax = sorted({k[0] for k in eng})
        ld = sorted({k[1] for k in eng})
        ls = sorted({k[2] for k in eng})
        L = np.zeros((len(e_ax) + 1, len(ld), len(ls)))
        for i, e in enumerate(e_ax):
            for j, dl in enumerate(ld):
                for k, s in enumerate(ls):
                    idle = G[R_AX.index(2.0), D_AX.index(dl), S_AX.index(s)]
                    v = eng.get((e, dl, s))
                    L[i + 1, j, k] = max(idle - np.mean(v), 0.0) if v and not np.isnan(idle) else np.nan
        out["leave"] = {"e": [0.0] + e_ax, "delay": ld, "size": ls, "L": np.where(np.isnan(L), None, L).tolist()}
        print("price of leaving a fight (idle gain at ratio 2 minus engaged sent gain), rows e %s; columns delay %s; "
              "per size %s:" % ([0.0] + e_ax, ld, ls))
        for k, s in enumerate(ls):
            print("  size %.1f: " % s + " | ".join(" ".join("%6.0f" % L[i, j, k] for j in range(len(ld)))
                                                  for i in range(len(e_ax) + 1)))
    (REPO / "runtime" / "armynet" / "defend-grid.json").write_text(json.dumps(out))
    print("gain (rows ratio 0.5 / 1 / 2; columns delay -30 / 0 / 30 / 60), per size:")
    for k, s in enumerate(S_AX):
        print(" size %.1f" % s)
        for i, r in enumerate(R_AX):
            print("  r %.1f " % r + " ".join("%7s" % ("-" if np.isnan(G[i, j, k]) else "%+.0f" % G[i, j, k])
                                          for j in range(len(D_AX))) + "   n " + " ".join("%d" % N[i, j, k] for j in range(len(D_AX))))
    print("cost on a feint with a task (rows ratio %s; columns size %s):" % ([0.0] + c_pts, c_sz))
    for r, row in zip([0.0] + c_pts, out["cost"]):
        print("  r %.1f " % r + " ".join("%7s" % ("-" if v is None else "%+.0f" % v) for v in row))


if __name__ == "__main__":
    main()
