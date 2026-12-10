#!/usr/bin/env python3
"""The E2 head against what the rules AI did (the Fable session 11-30), from serve_guards --e2-log lines in our games
(runtime/armynet/mvr-<set>-s<seed>.log). Each decision: the head's wanted army spend share and next-build mix; then
what our AI did: its army spend share over the next 60 s (the bridge's army spend over its metal pull, B lines) and the
class of the first building it started within 120 s. By game minute: wanted vs real spend, the head's mix vs the real
starts, and around each lab start whether the head's lab share rose before it or after.

    python tools/armynet/e2_vs_rules.py [--set e2log-g2]
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
sys.path.insert(0, str(REPO / "tools" / "armynet"))
NEXT = ("lab", "energy", "defence", "metal", "other")
LINE = re.compile(r"frame (\d+) e2 t(\d+) rate \S+ spend (\S+) next lab (\S+) energy (\S+) defence (\S+) metal (\S+) "
                  r"other (\S+) \| B (.*?) \| started (.*)$")
BANDS = ((0, 5), (5, 10), (10, 15), (15, 25), (25, 99))


def classifier():
    from economy import income
    from unitstats import UnitStats
    kinds = json.loads((REPO / "runtime" / "armynet" / "def_kinds.json").read_text())
    st = UnitStats.load()

    def cls(name):
        fac, en = kinds.get(name, (False, False))
        if fac:
            return 0
        if en:
            return 1
        v = st.vector(name) if st and name in st.units else None
        if v is not None and (v[13] > 0 or v[24] > 0):
            return 2
        return 3 if income(name) > 0 else 4
    return cls


def main(a):
    st = a[a.index("--set") + 1] if "--set" in a else "e2log-g2"
    cls = classifier()
    rows = []   # (seed, frame, wanted spend, mix[5], mInc, mPull, armySpend, [started classes])
    for log in sorted((REPO / "runtime" / "armynet").glob("mvr-%s-s*.log" % st)):
        sm = re.search(r"-s(\d+)\.log$", log.name)
        if sm is None:   # the other seat's log (-other.log): plain G2, no head
            continue
        seed = int(sm.group(1))
        for ln in log.read_text(errors="replace").splitlines():
            m = LINE.search(ln)
            if not m:
                continue
            b = m.group(9).split()
            if len(b) < 9:
                continue
            started = [cls(n) for n in m.group(10).split(",") if n and n != "-"]
            rows.append((seed, int(m.group(1)), float(m.group(3)), [float(m.group(i)) for i in range(4, 9)],
                         float(b[1]), float(b[2]), float(b[8]), started, float(b[0]), float(b[3])))
    if not rows:
        print("no e2 lines for set %s" % st)
        return
    by_seed = defaultdict(list)
    for r in rows:
        by_seed[r[0]].append(r)
    out_rows = []
    lab_win = defaultdict(list)   # window (s) -> head lab shares around a lab start
    for seed, rs in by_seed.items():
        rs.sort(key=lambda r: r[1])
        fr = np.array([r[1] for r in rs])
        for i, r in enumerate(rs):
            w = [x for x in rs[i + 1:] if x[1] <= r[1] + 1800]
            pull = np.mean([x[5] for x in w]) if w else np.nan
            real = (np.mean([x[6] for x in w]) / pull) if w and pull > 0 else np.nan
            # the label's denominator is metal spent, not pulled: spent = income - the change in stored metal
            real_x = np.nan
            if len(w) >= 2 and w[-1][8] > w[0][8]:
                spent = np.mean([x[4] for x in w]) - (w[-1][9] - w[0][9]) / ((w[-1][8] - w[0][8]) / 30.0)
                if spent > 0.5:
                    real_x = np.mean([x[6] for x in w]) / spent
            nxt = next((c[0] for x in rs[i + 1:] if x[1] <= r[1] + 3600 for c in [x[7]] if c), -1)
            out_rows.append((r[1] / 1800.0, r[2], real, r[3], nxt, real_x))
        for r in rs:
            if 0 in r[7]:
                t = r[1]
                for lo in (-180, -120, -60, 0):
                    sel = (fr >= t + lo * 30) & (fr < t + (lo + 60) * 30)
                    if sel.any():
                        lab_win[lo].append(np.mean([rs[j][3][0] for j in np.flatnonzero(sel)]))
    out = ["E2 head (E2h 5,000, G2 frozen) against what our AI did, set %s: %d decisions, %d games" % (
        st, len(out_rows), len(by_seed)),
           "\nspend share by minute: wanted (head) vs real (army spend / metal pull, next 60 s), mean |gap|"]
    for lo, hi in BANDS:
        v = [r for r in out_rows if lo <= r[0] < hi and not np.isnan(r[2])]
        if v:
            out.append("  min %2d-%-2d n %5d: wanted %.2f, real over pull %.2f, real over spent (income - stored change) "
                       "%.2f, |gap| %.2f" % (
                           lo, hi, len(v), np.mean([r[1] for r in v]), np.mean([r[2] for r in v]),
                           np.nanmean([min(r[5], 2.0) for r in v]), np.mean([abs(r[1] - r[2]) for r in v])))
    out.append("\nnext build (120 s): head's mean mix vs the real first start's class; head's prob of the real class")
    for lo, hi in BANDS:
        v = [r for r in out_rows if lo <= r[0] < hi and r[4] >= 0]
        if v:
            mix = np.mean([r[3] for r in v], 0)
            real = np.bincount([r[4] for r in v], minlength=5) / len(v)
            out.append("  min %2d-%-2d n %5d: head %s | real %s | p(real) %.2f, top-1 agree %.2f" % (
                lo, hi, len(v), " ".join("%s %.2f" % (n, x) for n, x in zip(NEXT, mix)),
                " ".join("%s %.2f" % (n, x) for n, x in zip(NEXT, real)),
                np.mean([r[3][r[4]] for r in v]), np.mean([int(np.argmax(r[3]) == r[4]) for r in v])))
    out.append("\naround each lab start: the head's mean lab share in the minute windows before / after it")
    for lo in (-180, -120, -60, 0):
        v = lab_win.get(lo)
        out.append("  %+4d to %+4d s: %s" % (lo, lo + 60, "%.3f (n %d)" % (np.mean(v), len(v)) if v else "-"))
    txt = "\n".join(out)
    (REPO / "runtime" / "armynet" / ("e2-vs-rules-%s.txt" % st)).write_text(txt + "\n")
    print(txt)


if __name__ == "__main__":
    main(sys.argv[1:])
