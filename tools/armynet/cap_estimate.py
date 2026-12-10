#!/usr/bin/env python3
"""How much of our army the commit guard holds against how much enemy (the Fable session 11-29: C2's army never leaves
home). From an infolog ([BARAI_ARMY] snapshots of both seats every 10 s) and the model seat's serve --fight-guards
log ('| held ids' on each decision line), minutes FROM_MIN-TO_MIN, every 30 s:
  - our army metal, and the metal held in fights by the guard;
  - the held units in fights (single link FIGHT_LINK), each against the enemy metal within FIGHT_R of its units
    (the true positions: an upper bound on what the guard could see);
  - a cap: a fight needs PARITY x that enemy metal, its held units taken nearest the enemy first; the rest would be
    freed. Freed metal at minutes 12, 15 and 18, and how often a held group of BIG+ metal faces an enemy under SMALL.
    python tools/armynet/cap_estimate.py <infolog> <serve log> --model-team N [--defs runtime/armynet/defs-blitz.json]
"""
import argparse
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from breach import groups  # noqa: E402

FROM_MIN, TO_MIN = 10.0, 18.0
FIGHT_LINK = 600.0
FIGHT_R = 800.0
PARITY = 1.2
BIG, SMALL = 4000.0, 500.0
ARMY = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (.*)$")
DEC = re.compile(r"^frame (\d+) fight-guards: (.*)$")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("infolog")
    ap.add_argument("serve_log")
    ap.add_argument("--model-team", type=int, required=True)
    ap.add_argument("--defs", default="runtime/armynet/defs-blitz.json")
    a = ap.parse_args()
    units = json.load(open(a.defs, encoding="utf-8", errors="replace")).get("units", {})
    metal = {n: float(u.get("metal") or 0) for n, u in units.items()}
    snaps = defaultdict(lambda: defaultdict(list))
    for ln in open(a.infolog, encoding="utf-8", errors="replace"):
        m = ARMY.search(ln)
        if not m:
            continue
        f, t = int(m.group(1)), int(m.group(2))
        for it in m.group(3).strip().split(","):
            p = it.strip().split(":")
            if len(p) >= 4 and p[0].isdigit():
                snaps[f][t].append((int(p[0]), p[1], float(p[2]), float(p[3])))
    held = {}
    for ln in open(a.serve_log, encoding="utf-8", errors="replace"):
        m = DEC.match(ln)
        if m:
            h = re.search(r"\| held ids ([\d ]+)", m.group(2))
            held[int(m.group(1))] = set(int(v) for v in h.group(1).split()) if h else set()
    frames = sorted(snaps)
    hf = sorted(held)
    other = [t for f in frames for t in snaps[f] if t != a.model_team]
    if not other or not hf:
        print("no other seat or no fight-guards lines")
        return
    ot = other[0]
    rows = []
    for f in range(int(FROM_MIN * 1800), int(TO_MIN * 1800) + 1, 900):
        sf = max([v for v in frames if v <= f], default=None)
        df = max([v for v in hf if v <= f], default=None)
        if sf is None or df is None:
            continue
        ours = snaps[sf][a.model_team]
        theirs = snaps[sf][ot]
        army = sum(metal.get(u[1], 0) for u in ours if "com" not in u[1])
        h = [u for u in ours if u[0] in held[df]]
        hm = sum(metal.get(u[1], 0) for u in h)
        ex = np.array([u[2] for u in theirs], float)
        ez = np.array([u[3] for u in theirs], float)
        em = np.array([metal.get(u[1], 0) for u in theirs], float)
        freed = 0.0
        fights = []
        if h:
            hx = np.array([u[2] for u in h], float)
            hz = np.array([u[3] for u in h], float)
            hm_ = np.array([metal.get(u[1], 0) for u in h], float)
            for idx in groups(hx, hz, FIGHT_LINK):
                if len(ex):
                    d = np.hypot(hx[idx][:, None] - ex[None], hz[idx][:, None] - ez[None])
                    near = (d <= FIGHT_R).any(0)
                    e = float(em[near].sum())
                    if e > 0:
                        cx, cz = float((ex[near] * em[near]).sum() / e), float((ez[near] * em[near]).sum() / e)
                    else:
                        cx, cz = float(hx[idx].mean()), float(hz[idx].mean())
                else:
                    e, cx, cz = 0.0, float(hx[idx].mean()), float(hz[idx].mean())
                order = idx[np.argsort(np.hypot(hx[idx] - cx, hz[idx] - cz))]
                need, got, keep = PARITY * e, 0.0, 0.0
                for j in order:
                    if got >= need:
                        break
                    got += hm_[j]
                freed += float(hm_[idx].sum()) - got
                fights.append((float(hm_[idx].sum()), e))
        rows.append((f / 1800, army, hm, freed, fights))
    for mn, army, hm, freed, fights in rows:
        print("min %4.1f: army %6.0f, held in fights %6.0f (%.2f), a %.1fx cap frees %6.0f (%.2f of the army) | fights "
              "(held / enemy there): %s" % (mn, army, hm, hm / max(army, 1), PARITY, freed, freed / max(army, 1),
                                            ", ".join("%.0f/%.0f" % fe for fe in fights) or "none"))
    allf = [fe for r in rows for fe in r[4]]
    big = [fe for fe in allf if fe[0] >= BIG]
    pinned = [fe for fe in big if fe[1] < SMALL]
    print("fights over minutes %g-%g (every 30 s): %d; with %.0f+ held: %d, of them against under %.0f: %d | held metal "
          "%.0f, freed by the cap %.0f (%.2f)" % (FROM_MIN, TO_MIN, len(allf), BIG, len(big), SMALL, len(pinned),
                                                   sum(r[2] for r in rows), sum(r[3] for r in rows),
                                                   sum(r[3] for r in rows) / max(sum(r[2] for r in rows), 1)))


if __name__ == "__main__":
    main()
