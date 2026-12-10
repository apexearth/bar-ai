#!/usr/bin/env python3
"""The army model's history inputs (the Fable session 11-30, his direction: the model must know how the game has been
going, over seconds and over minutes; todo/armynet-objectives.md 'History inputs'). One per-second series per side,
and the three input blocks read from it, the same code for a replay (series_replay) and for serve (Series.push from
each state it reads).

Series row (one per second): five running totals and fifteen levels
  totals  our mobile army metal lost, our building metal lost, enemy mobile metal killed in our sight, enemy building
          metal killed in our sight, damage taken by our units (as metal: damage / health x cost)
  levels  our armed mobile metal; their armed mobile metal seen or remembered (MEMORY_S, less those seen to die); our
          army centre and front (90th percentile) on the base axis (0 our buildings, 1 theirs); their army centre; our
          army share in their half; our army share in contact (an enemy armed unit in sight within 600); metal income,
          pull / income, stored share, army spend / income, energy income / metal income (the B line; zero without);
          our economy buildings' income over theirs as last seen (log); their armed mobile metal (seen or remembered)
          within RISK_R of our costly buildings (at_risk.py: finished, 60 s of our income and 300 metal or more), and
          our armed mobile metal within COVER_R of them
Blocks
  windows  every quantity at WINDOWS s: totals as the amount in the window, levels as the window's mean; each with its
           change against the window before of the same length. Totals as log1p of the amount over the mean army
           through the window, metal levels as log1p
  episodes the last 3 attacks and the last 3 retreats: seconds since it ended, how long, killed, lost, building metal
           killed (over our army at its start), peak share committed, army ratio at its start (log, ours over theirs
           seen); and a flag per slot
  so far   minute, totals and their log ratio, peak army ratio and seconds since, seconds since our army was last
           ahead and the share of the game it was, income ratio slope over 300 s, attacks launched and their mean net,
           our highest factory cost and seconds since it finished, theirs as seen
An attack begins when our metal in their half or within NEAR of their buildings rises by 20% of our army or more
within 60 s, and ends below half its peak. A retreat begins when 20% of our army metal or more has moved homeward by
0.1 of the axis within 30 s (the units' own moves, so new units at home are not one) and ends when under 5% moves
homeward over 10 s.

    python tools/armynet/history.py <game.npz> [--team T]      print a game's series and blocks at a few minutes
"""
import math
import os
import sys
from pathlib import Path

import numpy as np

TOTALS = ("lost_mob", "lost_bld", "kill_mob", "kill_bld", "dmg_taken")
LEVELS = ("army", "foe_army", "centre", "front", "foe_centre", "in_half", "contact", "inc", "pull", "stored", "spend",
          "energy", "inc_ratio", "threat_costly", "cover_costly")
METAL_LEVELS = (0, 1, 13, 14)
WINDOWS = (5, 10, 20, 40, 60, 120, 180, 240, 300, 600)
KEEP_S = 2 * max(WINDOWS)
NEAR = 1500.0
CONTACT_R = 600.0
RISK_R = 1500.0
COVER_R = 1000.0
COSTLY_S = 60.0
COSTLY_MIN = 300.0
# Episodes (attacks, retreats) are soft on both ends (Fable 11-30, after parity found a hard slot change flip on small
# differences): an episode starts at a low bar and counts by a weight that ramps from 0 at the bar to 1 at RAMP above it
# (its peak rise), and closed episodes enter as sums decayed by age at each of EP_TAUS, so a borderline episode or a
# second's difference in its timing moves the inputs a little, not a slot's worth
EP_BAR = 0.1
EP_RAMP = 0.2
EP_TAUS = (120, 600, 1800)
EP_KEEP = 60
EP_FIELDS = ("weight", "killed", "lost", "bld_killed", "share", "ratio_at_start", "lasted")
EP_NOW = ("on", "elapsed", "killed", "lost")
N_WINDOW = (len(TOTALS) + len(LEVELS)) * len(WINDOWS) * 2
N_EPISODE = 2 * (len(EP_TAUS) * len(EP_FIELDS) + len(EP_NOW))
N_SOFAR = 14
N_INPUTS = N_WINDOW + N_EPISODE + N_SOFAR
CLIP = 10.0  # every input is bounded here (a flow over a 100-metal army can run to hundreds), on both paths
SOFAR = ("minute", "lost_total", "killed_total", "kill_loss_ratio", "peak_army_ratio", "since_peak", "since_ahead",
         "ahead_share", "inc_ratio_slope", "attacks_per_min", "attack_mean_net", "top_factory", "since_top_factory",
         "their_top_factory")


def input_names():
    """One name per input, in Series.inputs() order: <quantity>@<window>s and its :chg, then the episode slots, then
    the game-so-far terms."""
    out = []
    for w in WINDOWS:
        for q in TOTALS + LEVELS:
            out += ["%s@%ds" % (q, w), "%s@%ds:chg" % (q, w)]
    for kind in ("attack", "retreat"):
        for tau in EP_TAUS:
            out += ["%s@%ds.%s" % (kind, tau, f) for f in EP_FIELDS]
        out += ["%s.now.%s" % (kind, f) for f in EP_NOW]
    return out + ["sofar." + s for s in SOFAR]


CACHE_DIR = Path(os.environ.get("BARAI_HIST_CACHE", r"G:\bar-ai-archive\history-cache"))


def cache_path(p):
    """The training cache of recording p (history_cache.py writes it)."""
    return CACHE_DIR / (Path(p).stem + ".npz")


class Series:
    """A side's per-second series and the episode and game-so-far state. push() once per second, in order; a gap
    (serve late or restarted) is filled with the last row."""

    def __init__(self):
        self.sec = []
        self.rows = []
        self.attacks, self.retreats = [], []
        self._att = self._ret = None
        self.pmin = []            # (sec, pressure share) over the last 60 s
        self.peak_ratio, self.peak_at, self.ahead_at, self.ahead_s = -1e9, 0, -1, 0
        self.top_fac, self.top_fac_at, self.foe_fac, self.foe_fac_at = 0.0, -1, 0.0, -1
        self.inc_hist = []
        self.n_att, self.net_sum, self.n_ret = 0, 0.0, 0
        self.ua_hist = []

    def push(self, s, totals, levels, pressure, fac=(0.0, 0.0), ua=None):
        """s: the second; totals: running totals (TOTALS); levels: LEVELS; pressure: our army metal in their half
        or within NEAR of their buildings; fac: our highest finished factory cost, theirs as seen; ua: our army
        units {uid: (place on the axis, metal)}."""
        row = np.concatenate([np.asarray(totals, np.float64), np.asarray(levels, np.float64)])
        if self.sec and s <= self.sec[-1]:
            return
        while self.sec and s - self.sec[-1] > 1:
            self.sec.append(self.sec[-1] + 1)
            self.rows.append(self.rows[-1].copy())
        self.sec.append(s)
        self.rows.append(row)
        if len(self.sec) > KEEP_S + 1:
            del self.sec[0], self.rows[0]
        army, foe = levels[0], levels[1]
        ratio = math.log((army + 50.0) / (foe + 50.0))
        if ratio > self.peak_ratio:
            self.peak_ratio, self.peak_at = ratio, s
        if army > foe:
            self.ahead_at = s
            self.ahead_s += 1
        if fac[0] > self.top_fac:
            self.top_fac, self.top_fac_at = fac[0], s
        if fac[1] > self.foe_fac:
            self.foe_fac, self.foe_fac_at = fac[1], s
        self.inc_hist.append((s, levels[12]))
        while self.inc_hist and self.inc_hist[0][0] < s - 300:
            self.inc_hist.pop(0)
        ua = ua or {}
        self._episodes(s, row, army, pressure, ua)
        self.ua_hist.append((s, ua))
        while self.ua_hist and self.ua_hist[0][0] < s - 30:
            self.ua_hist.pop(0)

    def _episodes(self, s, row, army, pressure, ua):
        share = pressure / max(army, 1.0)
        self.pmin.append((s, share))
        while self.pmin and self.pmin[0][0] < s - 60:
            self.pmin.pop(0)
        if self._att is None:
            base = min(p for _, p in self.pmin)
            if army > 0 and share - base >= EP_BAR:
                self._att = dict(start=s, row=row.copy(), army=army, peak=pressure, share=share, base=base,
                                 rise=share - base)
        else:
            a = self._att
            a["peak"], a["share"] = max(a["peak"], pressure), max(a["share"], share)
            a["rise"] = max(a["rise"], share - a["base"])
            if pressure < 0.5 * a["peak"]:
                e = self._close(a, s, row)
                self.attacks.append(e)
                self.n_att += e[0]
                self.net_sum += e[0] * (e[2] - e[3])
                self._att = None
        # moves of the units there at both times, not the centre: new units at home are not a retreat
        w30 = self.moved(s - 30, ua, 0.1) / max(army, 1.0)
        if self._ret is None:
            if army > 0 and w30 >= EP_BAR:
                self._ret = dict(start=s, row=row.copy(), army=army, peak=0.0, share=w30, rise=w30)
        else:
            self._ret["share"] = self._ret["rise"] = max(self._ret["share"], w30)
            if self.moved(s - 10, ua, 0.03) < 0.05 * max(army, 1.0):
                e = self._close(self._ret, s, row)
                self.retreats.append(e)
                self.n_ret += e[0]
                self._ret = None
        self.attacks, self.retreats = self.attacks[-EP_KEEP:], self.retreats[-EP_KEEP:]

    @staticmethod
    def _weight(e):
        return min(max((e["rise"] - EP_BAR) / EP_RAMP, 0.0), 1.0)

    def _close(self, e, s, row):
        """(weight, end second, killed, lost, building killed, peak share, army ratio at start, lasted)."""
        nt = len(TOTALS)
        d = row[:nt] - e["row"][:nt]
        m = max(e["army"], 100.0)
        ratio = math.log((e["row"][nt] + 50.0) / (e["row"][nt + 1] + 50.0))
        return (self._weight(e), s, (d[2] + d[3]) / m, (d[0] + d[1]) / m, d[3] / m, e["share"], ratio,
                s - e["start"])

    def moved(self, s_then, ua, by):
        """Metal of our army units there at s_then and now that moved homeward on the axis by `by` or more."""
        then = next((u for t, u in self.ua_hist if t == s_then), None)
        if not then or not ua:
            return 0.0
        return sum(m for uid, (a, m) in ua.items() if uid in then and then[uid][0] - a >= by)

    def level_at(self, s, j):
        if not self.sec or s < self.sec[0] or s > self.sec[-1]:
            return None
        return float(self.rows[s - self.sec[0]][len(TOTALS) + j])

    def inputs(self):
        """N_INPUTS floats at the latest second."""
        if not self.sec:
            return np.zeros(N_INPUTS, np.float32)
        return np.clip(np.concatenate([window_block(np.array(self.rows)), self.tail_block()]), -CLIP, CLIP)

    def tail_block(self):
        """The episode and game-so-far parts (N_EPISODE + N_SOFAR) at the latest second."""
        out = np.zeros(N_EPISODE + N_SOFAR, np.float32)
        if not self.sec:
            return out
        now = self.rows[-1]
        i = 0
        s = self.sec[-1]
        nt = len(TOTALS)
        for eps, cur in ((self.attacks, self._att), (self.retreats, self._ret)):
            if eps:
                e = np.array(eps, np.float64)
                for tau in EP_TAUS:
                    # how many (log1p of the decayed weight), and what they were like (weighted means): one more
                    # borderline episode moves a mean a little, where a sum moved by a whole episode
                    w = e[:, 0] * np.exp(-(s - e[:, 1]) / tau)
                    sw = float(w.sum())
                    out[i] = math.log1p(sw)
                    if sw > 1e-6:
                        out[i + 1:i + 6] = (w[:, None] * e[:, 2:7]).sum(0) / sw
                        out[i + 6] = float((w * np.minimum(e[:, 7], 600.0)).sum()) / sw / 300.0
                    i += len(EP_FIELDS)
            else:
                i += len(EP_TAUS) * len(EP_FIELDS)
            if cur is not None:
                d = now[:nt] - cur["row"][:nt]
                m = max(cur["army"], 100.0)
                out[i:i + len(EP_NOW)] = [self._weight(cur), min(s - cur["start"], 600) / 300.0, (d[2] + d[3]) / m,
                                          (d[0] + d[1]) / m]
            i += len(EP_NOW)
        lost, kill = now[0] + now[1], now[2] + now[3]
        slope = 0.0
        if len(self.inc_hist) > 10:
            t_ = np.array([p[0] for p in self.inc_hist], np.float64)
            y_ = np.array([p[1] for p in self.inc_hist], np.float64)
            slope = float(np.polyfit(t_ - t_[0], y_, 1)[0]) * 60.0
        out[i:i + N_SOFAR] = [s / 1800.0, math.log1p(lost) / 10, math.log1p(kill) / 10,
                              math.log1p(kill) - math.log1p(lost), self.peak_ratio if self.peak_ratio > -1e8 else 0.0,
                              min(s - self.peak_at, 3600) / 600.0,
                              min(s - self.ahead_at, 3600) / 600.0 if self.ahead_at >= 0 else 6.0,
                              self.ahead_s / max(s, 1), slope, self.n_att * 60.0 / max(s, 60),
                              self.net_sum / max(self.n_att, 1), math.log1p(self.top_fac) / 10,
                              min(s - self.top_fac_at, 3600) / 600.0 if self.top_fac_at >= 0 else 6.0,
                              math.log1p(self.foe_fac) / 10]
        return out


def window_block(a):
    """N_WINDOW floats from the series rows up to now (a: rows, oldest first, the last KEEP_S + 1 at most used)."""
    a = np.asarray(a, np.float64)[-(KEEP_S + 1):]
    out = np.zeros(N_WINDOW, np.float32)
    n, nt = len(a), len(TOTALS)
    if not n:
        return out
    now = a[-1]
    cs = np.vstack([np.zeros(a.shape[1]), np.cumsum(a, 0)])
    i = 0
    for w in WINDOWS:
        # flows over the window, as log1p of the amount over the army that stood through it (the audit, 11-30: over
        # the army standing NOW, long windows hit the clip in 5-19% of late states, the army being small after a loss)
        lo_w, mid_w = max(n - w, 0), max(n - 2 * w, 0)
        m_cur = max((cs[n, nt] - cs[lo_w, nt]) / max(n - lo_w, 1), 100.0)
        m_prev = max((cs[lo_w, nt] - cs[mid_w, nt]) / max(lo_w - mid_w, 1), 100.0) if lo_w > mid_w else m_cur
        for j in range(a.shape[1]):
            if j < nt:
                v0 = a[max(n - 1 - w, 0), j]
                vp = a[max(n - 1 - 2 * w, 0), j]
                cur = math.log1p(max(now[j] - v0, 0.0) / m_cur)
                prev = math.log1p(max(v0 - vp, 0.0) / m_prev)
            else:
                lo, mid = max(n - w, 0), max(n - 2 * w, 0)
                cur = (cs[n, j] - cs[lo, j]) / max(n - lo, 1)
                prev = (cs[lo, j] - cs[mid, j]) / max(lo - mid, 1) if lo > mid else cur
                if j - nt in METAL_LEVELS:
                    cur, prev = math.log1p(max(cur, 0.0)) / 10, math.log1p(max(prev, 0.0)) / 10
            out[i], out[i + 1] = cur, cur - prev
            i += 2
    return out


def cache_game(g):
    """Per side of Game g: the series rows (every second from 1) and the tail block per second, float32 both (serve
    computes in float32 from float64 rows; parity checks the difference), so training reads a side's inputs at any
    second without replaying the game (inputs_at). Sides: those training learns from (Game.examples)."""
    out = {}
    for t in sorted({t for t, _f in g.examples}):
        rows, tails = [], []
        for s, ser in series_replay(g, t):
            rows.append(ser.rows[-1].astype(np.float32))
            tails.append(ser.tail_block())
        if rows:
            out["rows_%d" % t] = np.array(rows)
            out["tail_%d" % t] = np.array(tails)
    return out


def inputs_at(rows, tails, f):
    """A side's N_INPUTS at frame f from cache_game's arrays (second 1 is row 0); zeros before the first second."""
    s = min(f // 30, len(rows))
    if s < 1:
        return np.zeros(N_INPUTS, np.float32)
    return np.clip(np.concatenate([window_block(rows[:s]), tails[s - 1].astype(np.float32)]), -CLIP, CLIP)


def _axis(xs, zs, ms, own, foe):
    if not own.any() or not foe.any():
        return None
    w = ms + 1.0
    o = np.array([np.average(xs[own], weights=w[own]), np.average(zs[own], weights=w[own])])
    e = np.array([np.average(xs[foe], weights=w[foe]), np.average(zs[foe], weights=w[foe])])
    return o, e - o


def step(g, team, k, f, eco, fac_cost, dead=()):
    """One second's levels, pressure and factory pair for `team` (side index k) from Game g's rows at f (replay or
    live: both are a Game). eco: the B fields or None."""
    ally = g.ally_of[team]
    idx = g.rows_at(f)
    u = g.units
    cls, d = g.ucls[idx], g.udef[idx]
    metal = g.d_metal[d]
    x, z = u[idx, 4], u[idx, 5]
    built = u[idx, 9] >= 1.0
    mine = g.uteam[idx] == team
    friend = g.ually[idx] == ally
    foe = (g.ually[idx] != ally) & (g.ually[idx] >= 0)
    bits = (u[idx, 10].astype(np.int64) >> (2 * k)) & 3
    vis = foe & ((bits & 1) > 0)
    armed = (g.d_g[d] > 0) | (g.d_a[d] > 0)
    army = mine & np.isin(cls, (3, 4)) & built & armed
    mx, mz, md, mage, mstatic, _, _ = g._memory(k, f, ally)
    mm = g.d_metal[md]
    foe_army_m = ~mstatic & np.isin(g.d_cls[md], (3, 4)) & ((g.d_g[md] > 0) | (g.d_a[md] > 0))
    if len(dead) and len(md):
        # a remembered unit we saw die is not their army any more (a player saw it die)
        foe_army_m &= ~np.isin(g._mem_last[2], np.fromiter(dead, np.int64))
    own_b = friend & (cls == 0) & built
    ax = _axis(np.r_[x[own_b], mx[mstatic]], np.r_[z[own_b], mz[mstatic]], np.r_[metal[own_b], mm[mstatic]],
               np.r_[np.ones(own_b.sum(), bool), np.zeros(mstatic.sum(), bool)],
               np.r_[np.zeros(own_b.sum(), bool), np.ones(mstatic.sum(), bool)])
    am = metal[army]
    A = float(am.sum())
    F = float(mm[foe_army_m].sum())
    centre = front = foe_c = in_half = contact = pressure = 0.0
    ua = {}
    if ax is not None:
        o, a_ = ax
        L2 = max(float(a_ @ a_), 1.0)
        if A > 0:
            al = ((x[army] - o[0]) * a_[0] + (z[army] - o[1]) * a_[1]) / L2
            centre = float(np.average(al, weights=am))
            ua = {int(i_): (float(a__), float(m__)) for i_, a__, m__ in zip(g.uid[idx][army], al, am)}
            front = float(np.percentile(al, 90))
            in_half = float(am[al > 0.5].sum() / A)
            near = np.zeros(army.sum(), bool)
            bx, bz = mx[mstatic], mz[mstatic]
            for j in range(0, len(bx), 256):
                near |= ((x[army][:, None] - bx[None, j:j + 256]) ** 2
                         + (z[army][:, None] - bz[None, j:j + 256]) ** 2 <= NEAR ** 2).any(1)
            pressure = float(am[(al > 0.5) | near].sum())
            fx, fz = x[vis & armed & (cls != 0)], z[vis & armed & (cls != 0)]
            if len(fx):
                c = np.zeros(army.sum(), bool)
                for j in range(0, len(fx), 256):
                    c |= ((x[army][:, None] - fx[None, j:j + 256]) ** 2
                          + (z[army][:, None] - fz[None, j:j + 256]) ** 2 <= CONTACT_R ** 2).any(1)
                contact = float(am[c].sum() / A)
        if F > 0:
            fa = ((mx[foe_army_m] - o[0]) * a_[0] + (mz[foe_army_m] - o[1]) * a_[1]) / L2
            foe_c = float(np.average(fa, weights=mm[foe_army_m]))
    e = [0.0] * 5
    if eco is not None:
        mi, mp, mst, msto, ei, ep, est, sp = [float(v) for v in eco]
        inc = max(mi, 1.0)
        e = [math.log1p(max(mi, 0.0)) / 5, min(mp / inc, 5.0), min(mst / max(msto, 1.0), 1.0), min(sp / inc, 3.0),
             min(ei / (60.0 * inc), 5.0)]
    ours_inc = float(g.d_income[d][mine & (cls == 0) & built].sum())
    theirs_inc = float(g.d_income[md][mstatic].sum())
    inc_ratio = math.log((ours_inc + 1.0) / (theirs_inc + 1.0))
    # their army near our costly buildings, and ours by them (at_risk.py's costly: 60 s of our income, 300 metal)
    income = float(eco[0]) if eco is not None else ours_inc
    costly = mine & (cls == 0) & built & (metal >= max(COSTLY_S * income, COSTLY_MIN))
    threat = cover = 0.0
    if costly.any():
        cx, cz = x[costly], z[costly]

        def near_any(px, pz, r):
            hit = np.zeros(len(px), bool)
            for j in range(0, len(cx), 256):
                hit |= ((px[:, None] - cx[None, j:j + 256]) ** 2 + (pz[:, None] - cz[None, j:j + 256]) ** 2
                        <= r * r).any(1)
            return hit
        if foe_army_m.any():
            threat = float(mm[foe_army_m][near_any(mx[foe_army_m], mz[foe_army_m], RISK_R)].sum())
        if army.any():
            cover = float(am[near_any(x[army], z[army], COVER_R)].sum())
    fac_ours = float(fac_cost[d][mine & (cls == 0) & built].max()) if (mine & (cls == 0) & built).any() else 0.0
    fac_theirs = float(fac_cost[md][mstatic].max()) if mstatic.any() else 0.0
    levels = [A, F, centre, front, foe_c, in_half, contact] + e + [inc_ratio, threat, cover]
    return levels, pressure, (fac_ours, fac_theirs), ua


def fac_costs(g):
    """Per def: its metal cost when it is a factory (eco_kinds), else 0."""
    out = np.zeros(len(g.d_metal), np.float32)
    try:
        from data import eco_kinds
        kinds = eco_kinds() or {}
    except Exception:  # noqa: BLE001
        kinds = {}
    for dd, n in g.d_names.items():
        if 0 <= dd < len(out) and kinds.get(n, (False,))[0]:
            out[dd] = g.d_metal[dd]
    return out


def deaths(g, team, k):
    """Running-total events for side k's team from the recording: (frame, column, metal), column per TOTALS. A unit
    dies on its last sample unless that is the game's last 10 s; an enemy's death counts only when its last sample
    was in our sight (what a player sees die)."""
    ally = g.ally_of[team]
    end = int(g.frames.max()) if len(g.frames) else 0
    o = np.lexsort((g.frames, g.uid))
    last = o[np.r_[np.nonzero(np.diff(g.uid[o]))[0], len(o) - 1]] if len(o) else np.zeros(0, np.int64)
    ev = []
    for i in last:
        f = int(g.frames[i])
        if f >= end - 300 or g.units[i, 9] < 1.0:
            continue
        dd = int(g.udef[i])
        m = float(g.d_metal[dd])
        static = g.d_cls[dd] == 0
        armed = (g.d_g[dd] > 0) or (g.d_a[dd] > 0)
        if g.uteam[i] == team:
            if static:
                ev.append((f, 1, m, -1))
            elif g.d_cls[dd] in (3, 4) and armed:
                ev.append((f, 0, m, -1))
        elif g.ually[i] != ally and g.ually[i] >= 0:
            seen = ((int(g.units[i, 10]) >> (2 * k)) & 1) > 0
            if seen:
                ev.append((f, 3 if static else 2, m, int(g.uid[i])))
    return sorted(ev)


def damage(g, team):
    """(frame, metal) of damage taken by our units: damage over the victim's health times its cost."""
    if not len(g.hits):
        return []
    first = {}
    for i in range(len(g.uid)):
        first.setdefault(int(g.uid[i]), i)
    out = []
    for fr, _a, v, dmg in g.hits:
        i = first.get(int(v))
        if i is None or g.uteam[i] != team:
            continue
        dd = int(g.udef[i])
        out.append((int(fr), float(dmg) / max(float(g.d_hp[dd]), 1.0) * float(g.d_metal[dd])))
    return out


class Live:
    """serve's side, one per bot: k_line() with each state's K line (the bridge's running totals and the ids of
    enemies seen to die), update() once per state with the live Game, inputs() for the model."""

    def __init__(self, team):
        self.team = team
        self.ser = Series()
        self.totals = np.zeros(len(TOTALS))
        self.dead = set()
        self.fc = None
        self.k_seen = False

    def k_line(self, ln):
        v = ln.split()
        if len(v) < 7 or v[0] != "K":
            return
        self.totals = np.array([float(x) for x in v[2:7]])
        self.dead.update(int(x) for x in v[7:])
        self.k_seen = True

    def update(self, g, frame, eco):
        s = frame // 30
        if self.ser.sec and s <= self.ser.sec[-1]:
            return
        if self.fc is None:
            self.fc = fac_costs(g)
        k = g.allies.index(g.ally_of[self.team])
        levels, pressure, fac, ua = step(g, self.team, k, frame, eco, self.fc, self.dead)
        self.ser.push(s, self.totals.copy(), levels, pressure, fac, ua)

    def inputs(self):
        return self.ser.inputs()


def series_replay(g, team, every_s=1, upto=None):
    """Feed a Series from a recording, second by second; yields (second, Series) after each push."""
    k = g.allies.index(g.ally_of[team])
    fc = fac_costs(g)
    ev = deaths(g, team, k)
    dm = sorted(damage(g, team))
    tot = np.zeros(len(TOTALS))
    ie = idm = 0
    ser = Series()
    dead = set()
    end = int(g.frames.max()) if upto is None else upto
    for f in range(30, end + 1, 30 * every_s):
        while ie < len(ev) and ev[ie][0] <= f:
            tot[ev[ie][1]] += ev[ie][2]
            if ev[ie][3] >= 0:
                dead.add(ev[ie][3])
            ie += 1
        while idm < len(dm) and dm[idm][0] <= f:
            tot[4] += dm[idm][1]
            idm += 1
        eco = g.eco_b_at(team, f) if hasattr(g, "eco_r") else None
        levels, pressure, fac, ua = step(g, team, k, f, eco, fc, dead)
        ser.push(f // 30, tot.copy(), levels, pressure, fac, ua)
        yield f // 30, ser


def main(a):
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from data import Game
    g = Game(a[0])
    team = int(a[a.index("--team") + 1]) if "--team" in a else [t for t in g.ally_of
                                                                 if t >= 0 and g.ally_of[t] in g.allies][0]
    for s, ser in series_replay(g, team):
        if s % 300 == 0:
            r = ser.rows[-1]
            v = ser.inputs()
            print("t%d %2d min | lost %.0f/%.0f killed %.0f/%.0f dmg %.0f | army %.0f foe %.0f centre %.2f front %.2f "
                  "foe %.2f half %.2f contact %.2f | threat %.0f cover %.0f | attacks %d retreats %d | inputs %d, "
                  "nonzero %d" % (team, s // 60, *r[:5], *r[5:12], r[18], r[19], ser.n_att, ser.n_ret, len(v),
                      int((v != 0).sum())))


if __name__ == "__main__":
    main(sys.argv[1:])
