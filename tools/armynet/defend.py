"""Defend a costly building before its attackers reach it (serve --defend; the Fable session 11-30, after the defend
scenario, results/armynet/2026-11-30-defend-corners.md: answering pays whenever the army can arrive, held loses the
building every time, and a finished advanced lab dies 5-10 s after the attackers reach it). Serve-only, off by
default; with the flag off nothing here runs.

Each decision:
1. Costly buildings: ours, costing COST_S seconds of our income or more (income from our finished buildings, as the
   model's income scalar) and at least MIN_COST.
2. A threat: an armed enemy ground group (enemy tokens seen or remembered, clustered as breach.groups) whose centre is
   within THREAT_R of such a building and closing: nearer the building than at the last decision that saw it, or new
   within THREAT_R. It arrives after (centre distance minus its longest range) over its slowest unit's speed.
3. In time: an armed ground unit of ours arrives after its distance over its speed. Only units that arrive before the
   group count (a later arrival meets a dead building). Units the unit heads hold in contact, kept unit types and
   units in a breach answer are not taken.
4. How many: nearest first until their metal is PARITY (breach.py's) times the group's. If everything in time falls
   short, nothing is sent: an answer that cannot beat the group loses the army too (the scenario's 0.5x and 1x cells
   check this). Never stopped at an even fight: sending more beat matching in every corner cell.
5. Orders: a fight at the point STAND_D from the building toward the group, or halfway when the group is nearer. An
   answer keeps its units, topped up the same way, while its group is within THREAT_R of the building and the
   building stands; then they go back to the model. The largest threat is answered first.
"""
import json
from pathlib import Path

import numpy as np

from breach import MIN_SPEED, PARITY, groups

# --defend-grow (the Fable session 11-30, after s6_task: on a feint with a task left behind, sending everything cost about
# what it gained over the matching amount on a real attack): the answer starts at the matching amount and becomes
# everything that arrives in time only when P(real) x G >= (1 - P(real)) x C. P(real) by the group's distance and its
# size over the building's cost (feint_rate.py, players); G, C per size band (defend_gain.py). The decision is the
# comparison of those two measured metals; nothing here is a fixed share.
RUNTIME = Path(__file__).resolve().parents[2] / "runtime" / "armynet"


def _load(name):
    p = RUNTIME / name
    return json.loads(p.read_text()) if p.exists() else None


def _band(v, bands):
    for i, (lo, hi) in enumerate(bands):
        if lo <= v < hi:
            return i
    return len(bands) - 1

COST_S = 60.0
MIN_COST = 300.0
THREAT_R = 1500.0
STAND_D = 300.0
FIGHT = 16
FIGHT_R = 800.0       # the fight around a unit in contact (fight_guards.FIGHT_R)


def enemy_movers(etok, stat_f, mapxz):
    """Armed enemy ground units, seen or remembered, not buildings: x, z, believed metal, longest ground range, speed."""
    b = stat_f
    if not len(etok):
        z = np.zeros(0)
        return z, z, z, z, z
    arm = (etok[:, 13] > 0) & (etok[:, b + 4] <= 0) & (etok[:, b + 15] <= 0)
    ex, ez = etok[arm, b + 8] * mapxz[0], etok[arm, b + 9] * mapxz[1]
    vis = etok[arm, b + 13] > 0
    m = np.expm1(etok[arm, b + 17] * 10.0) * np.where(vis, 1.0, etok[arm, b + 12])
    return ex, ez, m, etok[arm, 14] * 1000.0, np.maximum(etok[arm, 2] * 100.0, MIN_SPEED)


def _axis(v, ax):
    """Index and weight of v between the points of ax (clamped at the ends)."""
    ax = np.asarray(ax, float)
    if v <= ax[0]:
        return 0, 0.0
    if v >= ax[-1]:
        return len(ax) - 2, 1.0
    i = int(np.searchsorted(ax, v) - 1)
    return i, float((v - ax[i]) / (ax[i + 1] - ax[i]))


class Grid:
    """--defend-grid (the Fable session 11-30, after the 48-cell grid: arriving first is not the test; at even size,
    arriving while the group is on the building pays more): the expected net of an answer, from the defend scenario's
    measured tables (defend_grid.py), interpolated between cells: P(real) x gain(ratio, delay, size) - (1 - P(real)) x
    cost(ratio, size). Ratio 0 (nothing sent) gains and costs 0."""

    def __init__(self):
        g, fr = _load("defend-grid.json"), _load("feint-rate.json")
        if g is None or fr is None:
            raise SystemExit("--defend-grid needs runtime/armynet/defend-grid.json and feint-rate.json")
        self.r = [0.0] + g["r"]
        gain = np.array([[[v if v is not None else np.nan for v in row] for row in plane] for plane in g["gain"]], float)
        self.gain = np.concatenate([np.zeros((1,) + gain.shape[1:]), gain], 0)
        self.delay, self.size = g["delay"], g["size"]
        self.cr, self.cs = g["cost_r"], g["cost_size"]
        self.cost = np.array([[v if v is not None else np.nan for v in row] for row in g["cost"]], float)
        # P(real) at the bands' middles: distance 300 / 800 / 1,250, size 0.5 / 1.7 / 4 (log-middles of the size bands)
        self.pd, self.ps = [300.0, 800.0, 1250.0], [0.5, 1.7, 4.0]
        self.p = np.array([[fr["p_real"].get("%d,%d" % (i, j), [np.nan])[0] for j in range(3)] for i in range(3)], float)
        lv = g.get("leave")
        self.leave_t = None
        if lv:
            self.le, self.ld, self.ls = lv["e"], lv["delay"], lv["size"]
            self.leave_t = np.array([[[v if v is not None else np.nan for v in row] for row in plane] for plane in lv["L"]],
                                    float)

    def leave(self, e, dl, s):
        """The measured price of leaving a fight whose enemy metal is e times ours (s6_engrid), all of it leaving."""
        if self.leave_t is None:
            return 0.0
        i, wi = _axis(e, self.le)
        j, wj = _axis(dl, self.ld)
        k, wk = _axis(s, self.ls)
        a = np.nan_to_num(self.leave_t)
        out = 0.0
        for di, fi in ((0, 1 - wi), (1, wi)):
            for dj, fj in ((0, 1 - wj), (1, wj)):
                for dk, fk in ((0, 1 - wk), (1, wk)):
                    out += fi * fj * fk * a[i + di, j + dj, k + dk]
        return float(out)

    def p_real(self, d, s):
        i, wi = _axis(d, self.pd)
        j, wj = _axis(s, self.ps)
        q = self.p
        v = ((1 - wi) * ((1 - wj) * q[i, j] + wj * q[i, j + 1]) + wi * ((1 - wj) * q[i + 1, j] + wj * q[i + 1, j + 1]))
        return float(np.nan_to_num(v, nan=0.25))

    def g(self, r, dl, s):
        i, wi = _axis(r, self.r)
        j, wj = _axis(dl, self.delay)
        k, wk = _axis(s, self.size)
        a = self.gain
        out = 0.0
        for di, fi in ((0, 1 - wi), (1, wi)):
            for dj, fj in ((0, 1 - wj), (1, wj)):
                for dk, fk in ((0, 1 - wk), (1, wk)):
                    out += fi * fj * fk * np.nan_to_num(a[i + di, j + dj, k + dk])
        return float(out)

    def c(self, r, s):
        i, wi = _axis(r, self.cr)
        k, wk = _axis(s, self.cs)
        a = np.nan_to_num(self.cost)
        return float((1 - wi) * ((1 - wk) * a[i, k] + wk * a[i, k + 1]) + wi * ((1 - wk) * a[i + 1, k] + wk * a[i + 1, k + 1]))


class Defend:
    def __init__(self, grow=False, grid=False, contact=False, weigh=False):
        self.grid = Grid() if (grid or contact or weigh) else None
        # --defend-grid-weigh (the Fable session 11-30): the contact rule plus the two-buildings weighing (a fight that
        # defends one of our buildings costs that building to leave; threats answered by their best expected net)
        self.weigh = weigh
        contact = contact or weigh
        # --defend-grid-contact (the Fable session 11-30, after s6_engrid): units in a fight may be taken, each prefix
        # paying the measured price of leaving (Grid.leave) at the fight it leaves, scaled by the share of it that leaves
        self.contact = contact
        self.fight_e = self.fight_o = self.extra_leave = None
        self.last_e = 0.0
        self.prev = {}   # building key -> distance of its nearest threat at the last decision
        self.live = {}   # building key -> set of uids answering
        self.n = dict(decisions=0, threats=0, answered=0, short=0, units=0, all_sent=0)
        self.last = "defend: -"
        self.grow = grow
        if grow:
            fr, gc = _load("feint-rate.json"), _load("defend-gain.json")
            if fr is None or gc is None:
                raise SystemExit("--defend-grow needs runtime/armynet/feint-rate.json and defend-gain.json")
            self.d_bands, self.s_bands = fr["d_bands"], fr["s_bands"]
            self.p_real = {tuple(int(x) for x in k.split(",")): v[0] for k, v in fr["p_real"].items()}

            def per_band(d):
                vals = {int(k): v for k, v in d.items()}
                out = {}
                for b in range(len(self.s_bands)):
                    near = [vals[k] for k in vals if abs(k - b) == min(abs(j - b) for j in vals)]
                    out[b] = vals.get(b, float(np.mean(near)))   # an unmeasured band: its nearest measured ones
                return out
            self.G, self.C = per_band(gc["G"]), per_band(gc["C"])

    def _grid_pick(self, tt, um, free, uids, taken, t_arrive, gm, bcost, d):
        """--defend-grid: over prefixes of our free units (each counted at its own arrival), the one with the largest
        expected net P x gain - (1 - P) x cost - leaving; None when no prefix expects more than holding. Without
        units in contact the order is nearest first. With --defend-grid-contact each unit pays the price of leaving
        (Grid.leave, measured on real attacks) at the fight it is in, times its share of our metal there, and the order
        is by each unit's own expected net per metal, so units in a small fight leave before units in an even one."""
        cj = [j for j in np.argsort(tt) if free[j] and int(uids[j]) not in taken][:80]
        s = gm / max(bcost, 1.0)
        p = self.grid.p_real(d, s)
        self.grid_note = "p%.2f, %d free" % (p, len(cj))
        self.last_e = 0.0
        if not cj:
            return None
        lv = np.zeros(len(cj))
        if self.fight_e is not None:
            fe, fo = self.fight_e[cj], self.fight_o[cj]
            for i, j in enumerate(cj):
                if fo[i] > 0:
                    lv[i] = self.grid.leave(fe[i] / fo[i], tt[j] - t_arrive, s) * min(1.0, um[j] / fo[i])
            if self.extra_leave is not None:
                lv = lv + self.extra_leave[cj]   # the building a unit's fight defends, lost if it leaves
            alone = np.array([(p * self.grid.g(um[j] / max(gm, 1.0), tt[j] - t_arrive, s) - lv[i]
                               - (1.0 - p) * self.grid.c(um[j] / max(gm, 1.0), s)) / max(um[j], 1.0)
                              for i, j in enumerate(cj)])
            o = np.argsort(-alone, kind="stable")
            cj, lv = [cj[i] for i in o], lv[o]
        m = um[cj]
        cm = np.cumsum(m)
        cd = np.cumsum(m * (tt[cj] - t_arrive))
        cl = np.cumsum(lv)
        best_e, best_k = 0.0, 0
        for k in range(len(cj)):
            r, dbar = cm[k] / max(gm, 1.0), cd[k] / max(cm[k], 1e-6)
            # leaving a fight costs the same whether the attack on the building is real or a feint (the Fable session
            # 11-30, after s6_task: inside the P term, a feint let units walk off a raid on our outpost for nothing)
            e = p * self.grid.g(r, dbar, s) - (1.0 - p) * self.grid.c(r, s) - cl[k]
            if e > best_e:
                best_e, best_k = e, k + 1
        self.last_e = best_e
        if best_k == 0:
            self.grid_note += ", nothing expects more than holding"
            return None
        k = best_k - 1
        return (list(cj[:best_k]), float(cm[k]),
                " p%.2f e%+.0f r%.2f d%+.0fs leave%.0f" % (p, best_e, cm[k] / max(gm, 1.0), cd[k] / max(cm[k], 1e-6),
                                                          cl[k]))

    def wants_all(self, d, gm, bcost):
        """P(real) x G >= (1 - P(real)) x C at this distance and size; and the P(real) used."""
        db, sb = _band(d, self.d_bands), _band(gm / max(bcost, 1.0), self.s_bands)
        p = self.p_real.get((db, sb))
        if p is None:
            ps = [v for (a, _b), v in self.p_real.items() if a == db]
            p = float(np.mean(ps)) if ps else 0.0
        return p * self.G[sb] >= (1.0 - p) * self.C[sb], p

    def answer(self, tok, uids, contact, kept, etok, stat_f, mapxz, buildings, income, busy=()):
        """tok/uids: our unit tokens; contact/kept: per token, left alone; buildings: [(x, z, metal)] of ours;
        income: metal/s; busy: uids in another answer. Returns {uid: (x, z, FIGHT)}."""
        self.n["decisions"] += 1
        bar = max(COST_S * income, MIN_COST)
        costly = [(x, z, m) for x, z, m in buildings if m >= bar]
        ex, ez, em, er, es = enemy_movers(etok, stat_f, mapxz)
        ux, uz = tok[:, 10] * mapxz[0], tok[:, 11] * mapxz[1]
        um = np.expm1(tok[:, 4])
        us = np.maximum(tok[:, 6] * 100.0, MIN_SPEED)
        cont = np.asarray(contact, bool)
        free = (tok[:, 0] > 0) & (tok[:, 8] > 0) & ~np.asarray(kept, bool)
        free &= ~np.isin(uids.astype(np.int64), np.array(sorted(busy), np.int64))
        self.fight_e = self.fight_o = None
        if self.contact:
            # each unit in contact: the fight it is in, enemy armed metal within FIGHT_R over ours there
            own = (tok[:, 0] > 0) & (tok[:, 8] > 0)
            fe, fo = np.zeros(len(tok)), np.zeros(len(tok))
            for j in np.flatnonzero(cont & free):
                fe[j] = float(em[np.hypot(ex - ux[j], ez - uz[j]) <= FIGHT_R].sum()) if len(ex) else 0.0
                fo[j] = float(um[own & (np.hypot(ux - ux[j], uz - uz[j]) <= FIGHT_R)].sum())
            self.fight_e, self.fight_o = fe, fo
            fe_all = fe
        else:
            free &= ~cont
        pos = {int(u): j for j, u in enumerate(uids)}
        threats = []
        if len(ex) and costly:
            for gi in groups(ex, ez):
                gm = float(em[gi].sum())
                if gm <= 0:
                    continue
                gx, gz = float((ex[gi] * em[gi]).sum() / gm), float((ez[gi] * em[gi]).sum() / gm)
                for x, z, m in costly:
                    d = float(np.hypot(gx - x, gz - z))
                    if d <= THREAT_R:
                        threats.append((gm, (round(x), round(z)), x, z, gx, gz, d, float(er[gi].max()),
                                        float(es[gi].min()), m, gi))
        seen = {}
        for t in threats:
            k = t[1]
            if k not in seen or t[6] < seen[k][6]:
                seen[k] = t   # the nearest group to each building
        out, lines = {}, []
        taken = set()
        order = sorted(seen.items(), key=lambda kv: -kv[1][0])
        self.extra_leave = None
        if self.contact:
            # the two-buildings case (the Fable session 11-30): units fighting a group that threatens one of our
            # buildings are already answering that threat. Per group: our contact units near it, and the metal of
            # the buildings it threatens. Leaving that fight costs its price plus those buildings' metal times the
            # unit's share of the fight, at P 1 (that threat is real: it is being fought)
            gkey = {k: tuple(int(i) for i in t[10]) for k, t in seen.items()}
            gbld = {}
            for k, t in seen.items():
                gbld[gkey[k]] = gbld.get(gkey[k], 0.0) + t[9]
            near = {}
            for g in set(gkey.values()):
                gi_ = np.array(g, np.int64)
                nm = np.zeros(len(tok))
                for j in np.flatnonzero(fe_all > 0):
                    nm[j] = float(em[gi_][np.hypot(ex[gi_] - ux[j], ez[gi_] - uz[j]) <= FIGHT_R].sum())
                near[g] = nm

            def setup(key):
                g = gkey[key]
                # a unit fighting this threat's own group is answering it, not leaving a fight (11-30 corners fix)
                self.fight_e = np.maximum(fe_all - near[g], 0.0)
                if not self.weigh:
                    return
                extra = np.zeros(len(tok))
                share = np.minimum(1.0, um / np.maximum(self.fight_o, 1.0))
                for g2, nm in near.items():
                    if g2 != g:
                        extra += np.where(nm > 0, gbld[g2] * share, 0.0)
                self.extra_leave = extra

            if self.weigh:
                # answer the threats in the order of their own best expected net (a first pass with nothing taken)
                best = {}
                for key, t in seen.items():
                    setup(key)
                    t_arr = max(t[6] - t[7], 0.0) / t[8]
                    tt_ = np.hypot(ux - t[2], uz - t[3]) / us
                    self._grid_pick(tt_, um, free, uids, set(), t_arr, t[0], t[9], t[6])
                    best[key] = self.last_e
                order = sorted(seen.items(), key=lambda kv: -best.get(kv[0], 0.0))
        for key, t in order:
            gm, _k, bx, bz, gx, gz, d, grange, gspeed, bcost, gi = t
            if self.contact:
                setup(key)
            closing = key not in self.prev or d < self.prev[key] - 1.0
            self.n["threats"] += 1
            if key not in self.live and not closing:
                continue
            t_arrive = max(d - grange, 0.0) / gspeed
            dist = np.hypot(ux - bx, uz - bz)
            tt = dist / us
            if self.grid is not None:
                picked = self._grid_pick(tt, um, free, uids, taken, t_arrive, gm, bcost, d)
                if picked is None:
                    self.n["short"] += 1
                    self.live.pop(key, None)
                    lines.append("hold at %.0f,%.0f t%.0fs (%s)" % (bx, bz, t_arrive, self.grid_note))
                    continue
                pick, got, mode = picked
                cand = []
            else:
                have = [j for j in self.live.get(key, ()) if j in pos and free[pos[j]]]
                have_j = [pos[j] for j in have]
                got = float(um[have_j].sum()) if have_j else 0.0
                cand = [j for j in np.argsort(tt) if free[j] and tt[j] <= t_arrive and int(uids[j]) not in taken
                        and j not in have_j]
                pick = list(have_j)
                for j in cand:
                    if got >= PARITY * gm:
                        break
                    pick.append(j)
                    got += float(um[j])
                if got < PARITY * gm:
                    self.n["short"] += 1
                    if key in self.live:
                        del self.live[key]
                    fj = np.flatnonzero(free)
                    lines.append("short %.0f/%.0f at %.0f,%.0f t%.0fs (free %d of %d, army %d, nearest %.0fs)" % (
                        got, PARITY * gm, bx, bz, t_arrive, len(fj), len(uids), int((tok[:, 0] > 0).sum()),
                        float(tt[fj].min()) if len(fj) else -1.0))
                    continue
                mode = ""
            if self.grow and self.grid is None:
                # the answer grows with the chance the attack is real: everything that arrives first once it pays
                want_all, p = self.wants_all(d, gm, bcost)
                mode = " p%.2f" % p
                if want_all:
                    extra = [j for j in cand if j not in pick]
                    pick += extra
                    got += float(um[extra].sum()) if extra else 0.0
                    mode += " all"
                    self.n["all_sent"] += 1
            step = min(STAND_D, d / 2.0)
            px, pz = bx + (gx - bx) / max(d, 1.0) * step, bz + (gz - bz) / max(d, 1.0) * step
            self.live[key] = {int(uids[j]) for j in pick}
            for j in pick:
                out[int(uids[j])] = (px, pz, FIGHT)
                taken.add(int(uids[j]))
            self.n["answered"] += 1
            self.n["units"] += len(pick)
            lines.append("answer %d units %.0f vs %.0f at %.0f,%.0f t%.0fs%s" % (len(pick), got, gm, bx, bz, t_arrive,
                                                                                  mode))
        for key in list(self.live):
            if key not in seen:
                del self.live[key]   # its group is gone from the building, or the building is gone
        self.prev = {k: t[6] for k, t in seen.items()}
        self.last = "defend: %d costly (bar %.0f), %d threats; %s" % (len(costly), bar, len(seen),
                                                                       "; ".join(lines) or "-")
        return out

    def line(self):
        return self.last

    def summary(self, minute):
        n = self.n
        return "minute %d defend: decisions %d, threats %d, answered %d (%d units), short %d, everything sent %d" % (
            minute, n["decisions"], n["threats"], n["answered"], n["units"], n["short"], n["all_sent"])
