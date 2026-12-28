#!/usr/bin/env python3
"""What the economy-only test can reach, computed from the game's own unit stats.

A model of the 1v1 economy test (Armada, no enemy, +0): banks, storage, build power, factories, extractor
spots with travel, converters at the game's conversion level. A build order is found by rollout: at every
decision each candidate is tried as the next item and the game is played to the end on a plain default
rule; the candidate with the best metal income at the horizon is taken. The result is a plan that is
feasible in the model, so the model's true best is at least this.

What the model leaves out, all in the AI's disfavour when comparing: ground to put buildings on, walking
between base jobs, the first trip to each field, unit collisions. What it leaves out in the AI's favour:
reclaim of old buildings, wind, energy storage buildings.

    python tools/eco_optimum.py                    # the plan and its minute table
    python tools/eco_optimum.py --minutes 20 --spots 78 --spot-m 2.295
    python tools/eco_optimum.py --compare <infolog.txt> [...]   # a game's BARAI_STATS beside the plan
"""
from __future__ import annotations

import argparse
import copy
import re
import sys

# metal, energy, buildtime, from the pinned game tree (tools/unitdef.py), Armada
U = {
    "mex":    (50, 500, 1800),
    "solar":  (155, 0, 2600),
    "advsol": (350, 5000, 7950),
    "makr":   (1, 1150, 2600),
    "nano":   (230, 3200, 5300),
    "lab":    (500, 950, 5000),
    "ap":     (650, 1100, 5450),
    "alab":   (2600, 15000, 25000),
    "aap":    (2900, 29000, 32000),
    "ck":     (110, 1600, 3450),
    "ca":     (110, 2100, 5000),
    "ack":    (430, 6900, 12500),
    "aca":    (340, 12000, 22000),
    "moho":   (640, 9000, 15000),
    "fus":    (3350, 18000, 54000),
    "afus":   (9700, 69000, 313000),
    "mmkr":   (380, 21000, 35000),
    "idle":   (0, 0, 1),
}
E_MAKE = {"solar": 20, "advsol": 80, "fus": 750, "afus": 3000, "ck": 7, "ca": 5, "ack": 14, "aca": 10, "mex": -3, "moho": -20}
E_STORE = {"solar": 50, "advsol": 100, "fus": 2500, "afus": 9000}
BP = {"com": 300, "ck": 80, "ca": 50, "ack": 210, "aca": 120, "nano": 200}
SPEED = {"com": 37.5, "ck": 36, "ca": 136, "ack": 33, "aca": 192}
FAC_BP = {"lab": 150, "ap": 150, "alab": 600, "aap": 600}
FAC_OF = {"ck": "lab", "ca": "ap", "ack": "alab", "aca": "aap"}
CONV = {"makr": (70, 1 / 70.0), "mmkr": (600, 1 / 58.0)}
BASE_ITEMS = ["solar", "advsol", "makr", "nano", "lab", "ap", "alab", "aap", "fus", "afus", "mmkr"]
T2_ITEMS = {"fus", "afus", "mmkr"}
HOP = 450.0          # elmos between one spot and the next
CONV_LEVEL = 0.75
BASE = (1000.0, 5400.0)      # our start on Comet Catcher Remake, from a game's first buildings
WALK = 1.3                   # a walker's road over a flier's straight line
GROUND_REACH = 12            # ground constructors that fit around one building site (build range 130-136)
SPOTS = []


def load_spots(path, n):
    pts = [tuple(float(v) for v in w.split(",")) for w in open(path).read().split()]
    pts.sort(key=lambda q: (q[0] - BASE[0]) ** 2 + (q[1] - BASE[1]) ** 2)
    SPOTS[:] = pts[:n]


class S:
    def __init__(self, a):
        self.t = 0.0
        self.m, self.e = 1000.0, 1000.0
        self.n = {k: 0 for k in U if k != "idle"}
        self.cons = [["com", 0.0, BASE[0], BASE[1]]]   # type, busy until, where it stands
        self.spot_st = [0] * len(SPOTS)       # 0 open, 2 extractor coming, 1 extractor, 3 upgrade coming, 4 upgraded
        self.com_done = 0
        self.base = None                      # [item, work left, share paid]
        self.fac = {}                         # factory name -> [unit, work left] or None
        self.trips = []                       # [done at, item]
        self.spots = a.spots
        self.spot_m = a.spot_m
        self.log = []
        self.spent_wait = 0.0
        self.waste_m = 0.0

    def minc(self):
        return 2.0 + self.spot_m * self.n["mex"] + 4 * self.spot_m * self.n["moho"]

    def einc(self):
        return 30.0 + sum(E_MAKE[k] * self.n[k] for k in E_MAKE)

    def stor(self):
        return (1000.0 + 50 * self.n["mex"] + 600 * self.n["moho"],
                1000.0 + sum(E_STORE[k] * self.n[k] for k in E_STORE))

    def t2(self):
        return self.n["ack"] + self.n["aca"] > 0

    def can(self, it):
        n = self.n
        if it in T2_ITEMS:
            return self.t2()
        if it == "alab":
            return n["ck"] > 0
        if it == "aap":
            return n["ca"] > 0
        return True


def free_cons(s):
    return [c for c in s.cons if c[1] <= s.t]


def expand(s):
    """Free constructors take the next open spot; advanced ones upgrade once the spots are taken."""
    st = s.spot_st
    for c in s.cons:
        if c[1] > s.t:
            continue
        kind = c[0]
        if kind == "com" and s.com_done >= getattr(s, "com_mex", 4):
            continue
        if kind in ("com", "ck", "ca"):
            need, item = 0, "mex"
        else:
            need, item = 1, "moho"
        best, bd = -1, 1e18
        cx, cz = c[2], c[3]
        for i in range(len(st)):
            if st[i] != need:
                continue
            d = (SPOTS[i][0] - cx) ** 2 + (SPOTS[i][1] - cz) ** 2
            if d < bd:
                best, bd = i, d
        if best < 0:
            continue
        # a walker's road is longer than the straight line a flier takes
        road = bd ** 0.5 * (1.0 if kind in ("ca", "aca") else WALK)
        dur = road / SPEED[kind] + U[item][2] / BP[kind]
        st[best] = need + 2          # 2 = extractor on the way, 3 = upgrade on the way
        c[1] = s.t + dur
        c[2], c[3] = SPOTS[best]
        s.trips.append([s.t + dur, item, dur, best])
        if kind == "com":
            s.com_done += 1


def step(s, dt):
    stM, stE = s.stor()
    # what the lanes want this step
    idle = [c[0] for c in s.cons if c[1] <= s.t]
    ground = sorted((BP[k] for k in idle if k not in ("ca", "aca")), reverse=True)[:GROUND_REACH]
    bp_base = 200.0 * s.n["nano"] + sum(ground) + sum(BP[k] for k in idle if k in ("ca", "aca"))
    want = []   # (item, work this step, lane ref)
    if s.base is not None:
        it = s.base[0]
        w = min(bp_base * dt, s.base[1])
        want.append((it, w, "base"))
    for f, job in s.fac.items():
        if job is not None:
            want.append((job[0], min(FAC_BP[f] * dt, job[1]), f))
    for tr in s.trips:
        it, dur = tr[1], tr[2]
        want.append((it, U[it][2] * dt / dur, "trip"))
    needM = sum(U[it][0] * w / U[it][2] for it, w, _ in want)
    needE = sum(U[it][1] * w / U[it][2] for it, w, _ in want)
    availM = s.m + s.minc() * dt
    availE = s.e + s.einc() * dt
    k = 1.0
    if needM > availM:
        k = min(k, availM / needM)
    if needE > availE:
        k = min(k, availE / needE)
    if k < 1.0:
        s.spent_wait += dt * (1.0 - k)
    s.m = availM - needM * k
    s.e = availE - needE * k
    for it, w, lane in want:
        if lane == "base":
            s.base[1] -= w * k
            if s.base[1] <= 1e-6:
                done(s, it)
                s.base = None
        elif lane != "trip":
            job = s.fac[lane]
            job[1] -= w * k
            if job[1] <= 1e-6:
                done(s, job[0])
                s.fac[lane] = None
    if k < 1.0:
        for tr in s.trips:
            tr[0] += dt * (1.0 - k)
        for c in s.cons:
            if c[1] > s.t:
                c[1] += dt * (1.0 - k)
    for tr in [tr for tr in s.trips if tr[0] <= s.t + dt]:
        s.trips.remove(tr)
        s.spot_st[tr[3]] = 1 if tr[1] == "mex" else 4
        if tr[1] == "moho":
            s.n["mex"] -= 1
        s.n[tr[1]] += 1
    # converters take what stands over the conversion level
    over = s.e - CONV_LEVEL * stE
    if over > 0 and s.m < stM:
        for cv in ("mmkr", "makr"):
            cap, eff = CONV[cv]
            use = min(over, cap * s.n[cv] * dt)
            s.e -= use
            s.m += use * eff
            over -= use
    if s.m > stM:
        s.waste_m += s.m - stM
        s.m = stM
    if s.e > stE:
        s.e = stE
    s.t += dt


def done(s, it):
    if it == "idle":
        return
    s.n[it] += 1
    if it in FAC_BP and it not in s.fac:
        s.fac[it] = None
    if it in BP and it != "nano":
        s.cons.append([it, 0.0, BASE[0], BASE[1]])


def conv_inc(s):
    """Metal a second the converters make at the present surplus."""
    spare = s.einc()
    out = 0.0
    for cv in ("mmkr", "makr"):
        cap, eff = CONV[cv]
        use = max(0.0, min(spare, cap * s.n[cv]))
        out += use * eff
        spare -= use
    return out


def default_base(s):
    """A plain rule for the rollouts: energy when short, converters on surplus, build power on a full bank."""
    stM, stE = s.stor()
    bp = 200.0 * s.n["nano"] + sum(BP[c[0]] for c in s.cons)
    spare = s.einc() - sum(CONV[c][0] * s.n[c] for c in CONV)
    gens = ["afus", "fus"] if s.t2() else ["advsol", "solar"]
    if s.n["lab"] == 0 and s.n["mex"] >= 2:
        return "lab"
    if s.n["ck"] >= 2 and s.n["alab"] == 0 and s.minc() > 12:
        return "alab"
    if s.n["alab"] and s.n["ap"] == 0 and s.minc() > 40:
        return "ap"
    if s.n["ca"] and s.n["aap"] == 0 and s.minc() > 80:
        return "aap"
    if s.e < 0.3 * stE or s.einc() < 20 * s.minc():
        g = gens[0] if (gens[0] != "afus" or s.einc() > 6000) else gens[1]
        if g == "advsol" and s.e < 3000:
            g = "solar"
        return g
    if s.m > 0.6 * stM and bp < 40 * s.minc():
        return "nano"
    if spare > 0 and s.m < 0.5 * stM:
        return "mmkr" if s.t2() else "makr"
    if s.m > 0.6 * stM:
        return "nano"
    return gens[1] if not s.t2() else ("afus" if s.einc() > 6000 else "fus")


def default_fac(s, f):
    unit = {v: k for k, v in FAC_OF.items()}[f]
    cons = len(s.cons)
    if f in ("lab", "ap"):
        open_spots = s.spot_st.count(0)
        have = s.n["ck"] + s.n["ca"]
        return unit if (have < 3 + open_spots // 8 and have < 14) else None
    have = s.n["ack"] + s.n["aca"]
    return unit if have < 3 + s.n["mex"] // 6 else None


def run(s, horizon, dt, first_base=None, first_fac=None):
    while s.t < horizon:
        expand(s)
        if s.base is None:
            it = first_base if first_base is not None else default_base(s)
            first_base = None
            if it != "wait" and it is not None and s.can(it):
                s.base = [it, float(U[it][2])]
        for f in list(s.fac):
            if s.fac[f] is None:
                if first_fac is not None and first_fac[0] == f:
                    u = first_fac[1]
                    first_fac = None
                else:
                    u = default_fac(s, f)
                if u is not None:
                    s.fac[f] = [u, float(U[u][2])]
        step(s, dt)
    return s.minc() + conv_inc(s)


def plan(a):
    s = S(a)
    horizon = a.minutes * 60.0
    table = {}
    while s.t < horizon:
        expand(s)
        if s.base is None:
            best, bestv = None, -1.0
            for it in BASE_ITEMS:
                if not s.can(it):
                    continue
                if it in FAC_BP and s.n[it] >= 1:
                    continue
                c = copy.deepcopy(s)
                v = run(c, horizon, a.rollout_dt, first_base=it)
                if v > bestv:
                    best, bestv = it, v
            s.base = [best, float(U[best][2])]
            s.log.append((s.t, best))
        for f in list(s.fac):
            if s.fac[f] is None:
                unit = {v: k for k, v in FAC_OF.items()}[f]
                c1 = copy.deepcopy(s)
                v1 = run(c1, horizon, a.rollout_dt, first_fac=(f, unit))
                c0 = copy.deepcopy(s)
                c0.fac[f] = ["idle", a.rollout_dt * FAC_BP[f] * 5]
                v0 = run(c0, horizon, a.rollout_dt)
                if v1 >= v0:
                    s.fac[f] = [unit, float(U[unit][2])]
                    s.log.append((s.t, unit))
                else:
                    s.fac[f] = ["idle", FAC_BP[f] * 10.0]
        step(s, a.dt)
        mn = int(s.t // 60)
        if mn not in table and s.t >= mn * 60:
            table[mn] = (s.minc() + conv_inc(s), s.einc(), dict(s.n), s.m, s.e)
    return s, table


def run_order(a, g, dt=None, keep=False):
    """Play a genome: a base order, how many of each constructor to make, how many spots the commander takes."""
    s = S(a)
    s.com_mex = g["com"]
    horizon = a.minutes * 60.0
    dt = dt or a.dt
    order = g["base"]
    i = 0
    table = {}
    while s.t < horizon:
        expand(s)
        if s.base is None:
            while i < len(order) and not s.can(order[i]):
                if order[i] in T2_ITEMS or order[i] in ("alab", "aap"):
                    break
                i += 1
            if i < len(order):
                if s.can(order[i]):
                    it = order[i]
                    i += 1
                    s.base = [it, float(U[it][2])]
                    s.log.append((s.t, it))
            else:
                it = default_base(s)
                if s.can(it):
                    s.base = [it, float(U[it][2])]
                    s.log.append((s.t, it))
        for f in s.fac:
            if s.fac[f] is None:
                unit = UNIT_OF[f]
                queued = sum(1 for j in s.fac.values() if j is not None and j[0] == unit)
                if s.n[unit] + queued < g[unit]:
                    s.fac[f] = [unit, float(U[unit][2])]
                    s.log.append((s.t, unit))
        step(s, dt)
        if keep:
            mn = int(s.t // 60)
            if mn not in table:
                table[mn] = (s.minc() + conv_inc(s), s.einc(), dict(s.n), s.m, s.e)
    v = s.minc() + conv_inc(s)
    return (v, s, table) if keep else v


UNIT_OF = {v: k for k, v in FAC_OF.items()}


def search(a, g, iters, seed):
    import random
    rng = random.Random(seed)
    best = run_order(a, g, a.rollout_dt)
    for n in range(iters):
        c = {"base": list(g["base"]), "com": g["com"], "ck": g["ck"], "ca": g["ca"], "ack": g["ack"], "aca": g["aca"]}
        r = rng.random()
        b = c["base"]
        if r < 0.25 and b:
            j = rng.randrange(len(b))
            b[j] = rng.choice(BASE_ITEMS)
        elif r < 0.45:
            b.insert(rng.randrange(len(b) + 1), rng.choice(BASE_ITEMS))
        elif r < 0.60 and len(b) > 1:
            del b[rng.randrange(len(b))]
        elif r < 0.80 and len(b) > 1:
            j, k = rng.randrange(len(b)), rng.randrange(len(b))
            b.insert(k, b.pop(j))
        else:
            key = rng.choice(["com", "ck", "ca", "ack", "aca"])
            c[key] = max(0, c[key] + rng.choice([-3, -1, 1, 3]))
        v = run_order(a, c, a.rollout_dt)
        if v >= best:
            best, g = v, c
    return g, best


def game_rows(path):
    rows = {}
    for line in open(path, errors="replace"):
        if "[BARAI_STATS] team=0 " not in line:
            continue
        f = lambda k: float(re.search(r"\b" + k + r"=([-\d.]+)", line).group(1)) if re.search(r"\b" + k + r"=([-\d.]+)", line) else 0.0
        mn = int(f("frame") / 1800)
        uc = re.search(r"unitCount=(\S+)", line)
        cnt = dict((kv.split(":")[0], int(kv.split(":")[1])) for kv in uc.group(1).split(",") if ":" in kv) if uc else {}
        rows[mn] = (f("mInc"), f("eInc"), cnt)
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--minutes", type=int, default=20)
    ap.add_argument("--spots", type=int, default=78)
    ap.add_argument("--spot-m", type=float, default=2.295)
    ap.add_argument("--dt", type=float, default=1.0)
    ap.add_argument("--rollout-dt", type=float, default=3.0)
    ap.add_argument("--search", type=int, default=0, help="local search steps over the rollout plan")
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--ban", default="", help="comma list of items the plan may not build, to price what each is worth")
    ap.add_argument("--compare", nargs="*", default=[])
    ap.add_argument("--spot-file", default=str(__import__("pathlib").Path(__file__).with_name("eco_optimum_comet_spots.txt")))
    a = ap.parse_args()
    load_spots(a.spot_file, a.spots)
    for b in [x for x in a.ban.split(",") if x]:
        BASE_ITEMS.remove(b)
    s, table = plan(a)
    if a.search > 0:
        g = {"base": [it for _, it in s.log if it in BASE_ITEMS], "com": 4,
             "ck": s.n["ck"], "ca": s.n["ca"], "ack": s.n["ack"], "aca": s.n["aca"]}
        v0 = run_order(a, g, a.rollout_dt)
        g, v = search(a, g, a.search, a.seed)
        vf, s, table = run_order(a, g, a.dt, keep=True)
        print(f"rollout plan {v0:.0f} metal/s at the horizon; after {a.search} search steps {v:.0f} (fine step {vf:.0f})")
        print(f"constructors made: ck {g['ck']} ca {g['ca']} ack {g['ack']} aca {g['aca']}; commander spots {g['com']}")
    games = [game_rows(p) for p in a.compare]
    keys = ["mex", "moho", "solar", "advsol", "fus", "afus", "makr", "mmkr", "nano", "ck", "ca", "ack", "aca"]
    print("min  metal/s energy/s | " + " ".join(f"{k:>6}" for k in keys) + (" | games metal/s" if games else ""))
    for mn in sorted(table):
        if mn == 0 or (mn % 2 and mn != a.minutes):
            continue
        mi, ei, n, m, e = table[mn]
        g = " | " + " ".join(f"{int(r[mn][0]):>5}" if mn in r else "    -" for r in games) if games else ""
        print(f"{mn:>3} {mi:>8.0f} {ei:>8.0f} | " + " ".join(f"{n[k]:>6}" for k in keys) + g)
    firsts = {}
    for t, it in s.log:
        firsts.setdefault(it, t)
    print("first started (min): " + ", ".join(f"{k} {v / 60:.1f}" for k, v in sorted(firsts.items(), key=lambda kv: kv[1])))
    print(f"stalled {s.spent_wait:.0f} s of build time, metal overflowed {s.waste_m:.0f}")
    print("order, first 60: " + " ".join(it for _, it in s.log[:60]))


if __name__ == "__main__":
    main()
