#!/usr/bin/env python3
"""The air ownership measure (Fable 12-03): per game and per side, model-air (the army model holds aircraft) against
rules-air (armynet_air_rules=1, the rules air layer owns them). From the match infolog (BARAI_PROD / BARAI_DEATH,
the order trace apex_order_trace=1, the air lines) and one seat's static file for which types fly.

    python tools/armynet/air_arm_read.py <match dir> --rules-ally <0|1> [--static <armynet_static.txt>]

Per side: aircraft built (and metal), aircraft lost (and metal), enemy metal killed by aircraft, rules strikes
launched ("air strike --") and finished ("air strike over"; "air run scored" counts the scored runs), traced orders
per aircraft a minute alive (model sources other/attack/patrol, the rest rules), and the share of aircraft time
within 1,500 of the seat's base (the commander's first traced position), each aircraft's time between two traced
orders counted at the earlier order's position (a plane never ordered is not counted).
"""
import collections
import math
import re
import sys
from pathlib import Path

PROD = re.compile(r"\[BARAI_PROD\] team=(\d+) ally=(\d+) frame=(\d+) .*unit=(\S+) cost=([\d.]+) .*uid=(\d+)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) .*unit=(\S+) cost=([\d.]+) .*atkteam=(-?\d+) atk=(\S+) .*uid=(\d+)")
ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) (\S+) f=(\d+) src=(\S+) kind=\S+ to=\S+ .* task=(-?\d+)/\S+ dup=(\d) q=(\d) at=(-?\d+),(-?\d+)")
STRIKE = re.compile(r"\[[\d.]+m t(\d+)\] apex: air (strike --|strike over|run scored)")
FRAME = re.compile(r"\[f=(\d+)\]")
MODEL = {"other", "attack", "patrol"}


def main(a):
    m = Path(a[0])
    rules_ally = int(a[a.index("--rules-ally") + 1])
    st = Path(a[a.index("--static") + 1]) if "--static" in a else None
    if st is None:
        cands = sorted(Path("matches").glob("_engine-*/AI/Skirmish/*/*/armynet-t0/armynet_static.txt"))
        st = cands[0] if cands else None
    air = set()
    for ln in st.read_text(errors="replace").splitlines():
        v = ln.split()
        if v and v[0] == "D" and len(v) >= 4 and v[3] == "air":
            air.add(v[2])
    ally, born, cost = {}, {}, {}
    S = collections.defaultdict(collections.Counter)
    base, orders = {}, collections.defaultdict(list)
    died_at = {}
    last = 0
    for ln in (m / "infolog.txt").open(errors="replace"):
        f = FRAME.search(ln)
        if f:
            last = max(last, int(f.group(1)))
        p = PROD.search(ln)
        if p:
            t, al = int(p.group(1)), int(p.group(2))
            ally[t] = al
            if p.group(4) in air:
                S[al]["built"] += 1
                S[al]["built_m"] += float(p.group(5))
                born[p.group(6)] = (int(p.group(3)), al)
            continue
        d = DEATH.search(ln)
        if d:
            fr, t, unit, c, at, atk, uid = d.groups()
            if unit in air and int(t) in ally:
                S[ally[int(t)]]["lost"] += 1
                S[ally[int(t)]]["lost_m"] += float(c)
                died_at[uid] = int(fr)
            if atk in air and int(at) in ally and int(at) != int(t) and ally.get(int(t), -1) != ally[int(at)]:
                S[ally[int(at)]]["kill_m"] += float(c)
            continue
        o = ORD.search(ln)
        if o:
            t, uid, d_, fr, src, task, dup, q, x, z = o.groups()
            src = src if task == "1" else "rules"
            if d_.endswith("com") and int(t) not in base:
                base[int(t)] = (float(x), float(z))
            if d_ in air and dup == "0" and q == "0":
                orders[(int(t), uid)].append((int(fr), src, float(x), float(z)))
            continue
        s = STRIKE.search(ln)
        if s and int(s.group(1)) in ally:
            S[ally[int(s.group(1))]][s.group(2)] += 1
    life = collections.Counter()
    for uid, (b, al) in born.items():
        life[al] += (died_at.get(uid, last) - b) / 1800.0
    near, total = collections.Counter(), collections.Counter()
    for (t, uid), seq in orders.items():
        al = ally.get(t)
        if al is None:
            continue
        for o in seq:
            S[al]["ord_model" if o[1] in MODEL else "ord_rules"] += 1
        bx = base.get(t)
        if bx is None:
            continue
        seq.sort()
        for o, nx in zip(seq, seq[1:]):
            dt = nx[0] - o[0]
            total[al] += dt
            if math.hypot(o[2] - bx[0], o[3] - bx[1]) <= 1500:
                near[al] += dt
    print("%s (game end f=%d, min %.1f)" % (m.name, last, last / 1800.0))
    for al in sorted(S):
        c = S[al]
        lm = max(life[al], 1e-9)
        print("  %s (ally %d): built %d (%.0f m), lost %d (%.0f m), enemy metal killed by aircraft %.0f; strikes launched "
              "%d, finished %d, runs scored %d; orders per aircraft a minute %.2f model + %.2f rules; time within 1,500 "
              "of base %.0f%%" % ("rules-air" if al == rules_ally else "model-air", al, c["built"], c["built_m"],
                                   c["lost"], c["lost_m"], c["kill_m"], c["strike --"], c["strike over"],
                                   c["run scored"], c["ord_model"] / lm, c["ord_rules"] / lm,
                                   100.0 * near[al] / max(total[al], 1)))


if __name__ == "__main__":
    main(sys.argv[1:])
