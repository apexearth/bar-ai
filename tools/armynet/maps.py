"""Power, security, threat and safety maps (todo/armynet-objectives.md 9a-9c and 10; the Fable session 11-28), one
module for training and serving, from what one side sees and remembers (data.Game's view: its own units, the enemy in
sight or on radar once known, remembered buildings until seen gone). numpy only: the packaged serve has no scipy.

On the 64 x 64 grid (data.G), per side:
  power     what can hit a cell: each armed unit's or defence's ground dps (AA dps for the air layer), in metal units
            (dps over the game's median dps per metal; standing fire only: no D-gun shot or bomb detonator), over
            every cell within its weapon range of where it can be in
            MOVE_S seconds on ground its movement class can cross.
  security  per cluster of our buildings: the least of our power a ground raid from their side must pass on its
            easiest path there (the path whose strongest cell is weakest, the cluster's own cells included), over the
            army metal they can field. The way in is the same from us into their clusters.
  threat    their power where they are seen or remembered, plus their unseen army: ground not in our sight or radar
            that they could have reached from their side by now (it fills at their speed from their side and from
            ground unseen since, and sight empties it) holds the army metal we believe they have and do not see,
            spread by travel time from their side, each share counted over a typical unit's reach.
  safety    our power over our own ground (cells nearer our buildings than theirs).
  gap       our ground where threat exceeds safety; gaps() lists its connected parts, the largest first.
"""
import numpy as np

from data import G, unit_stats
from unitstats import _hits


def standing_dps(st, name):
    """(ground, air) dps a unit keeps up, from the game's weapon list: a manual D-gun shot, a crawling bomb's
    detonator and the zero-range footstep and aim helpers are not standing fire (the recorded defs table counted the
    commander's D-gun at 99,999 damage a shot)."""
    u = st.units.get(str(name)) if st else None
    if not u:
        return None
    out = [0.0, 0.0]
    for w in u.get("weapons") or ():
        if w.get("interceptor") or str(w.get("type", "")).lower() in ("shield", "dgun") or float(w.get("range") or 0) < 20:
            continue
        g, a = _hits(w.get("only"))
        for t, ok in enumerate((g, a)):
            if not ok:
                continue
            dm = w.get("damages") or []
            idx = st._idx[t]
            d = float(dm[idx]) if idx < len(dm) else (float(dm[0]) if dm else 0.0)
            if d <= 1.0:
                continue
            per = d * max(float(w.get("salvo") or 1), 1.0) * max(float(w.get("projectiles") or 1), 1.0)
            out[t] += per / max(float(w.get("reload") or 1.0), 0.03)
    return out

MOVE_S = 5.0          # "a few seconds of movement" for a unit's projected reach
FILL_TAU = 120.0      # unseen army metal thins with travel time from their side by exp(-t / FILL_TAU)
CLUSTER_R = 500.0     # buildings this close are one cluster
CLUSTER_M = 300.0     # a cluster's building metal floor
SIGHT_PAD = 0.0
NEIGH = [(-1, 0, 1.0), (1, 0, 1.0), (0, -1, 1.0), (0, 1, 1.0),
         (-1, -1, 2 ** .5), (-1, 1, 2 ** .5), (1, -1, 2 ** .5), (1, 1, 2 ** .5)]


def shift(a, dz, dx, fill):
    """a moved by (dz, dx) cells, the edge filled."""
    out = np.full_like(a, fill)
    zs = slice(max(dz, 0), G + min(dz, 0))
    zd = slice(max(-dz, 0), G + min(-dz, 0))
    xs = slice(max(dx, 0), G + min(dx, 0))
    xd = slice(max(-dx, 0), G + min(-dx, 0))
    out[zs, xs] = a[zd, xd]
    return out


def travel(src, passable, cell, limit=np.inf):
    """Elmos over passable cells from the cells where src > 0 (8-neighbour steps), inf where not reached; cells past
    `limit` are left inf."""
    d = np.where(src & passable, 0.0, np.inf)
    for _ in range(4 * G):
        best = d
        for dz, dx, w in NEIGH:
            best = np.minimum(best, shift(d, dz, dx, np.inf) + w * cell)
        best = np.where(passable, best, np.inf)
        best[best > limit] = np.inf
        if np.array_equal(best, d):
            break
        d = best
    return d


def bottleneck(src, cost, passable):
    """Per cell, the least over paths from src (passable cells, 8-neighbour) of the largest cost on the path, the end
    cell included; inf where no path."""
    b = np.where(src & passable, cost, np.inf)
    for _ in range(4 * G):
        best = b
        for dz, dx, _w in NEIGH:
            best = np.minimum(best, np.maximum(shift(b, dz, dx, np.inf), cost))
        best = np.where(passable, best, np.inf)
        if np.array_equal(best, b):
            break
        b = best
    return b


def min_cost(src, cost, passable, step_cost=0.0):
    """Per cell, the least over paths from src (passable cells, 8-neighbour) of the summed cost of the cells entered
    (the end cell included; a step's cost scales with its length); inf where no path."""
    d = np.where(src & passable, cost, np.inf)
    for _ in range(8 * G):
        best = d
        for dz, dx, w in NEIGH:
            best = np.minimum(best, shift(d, dz, dx, np.inf) + w * (cost + step_cost))
        best = np.where(passable, best, np.inf)
        if np.array_equal(best, d):
            break
        d = best
    return d


def disk_offsets(r_cells):
    r = int(np.ceil(r_cells))
    dz, dx = np.mgrid[-r:r + 1, -r:r + 1]
    k = dz ** 2 + dx ** 2 <= r_cells ** 2 + 1e-9
    return dz[k], dx[k]


class Maps:
    """One game's terrain and unit tables; per frame and side, the maps (see the module doc)."""

    def __init__(self, g, heights):
        self.g = g
        self.mapx, self.mapz = g.mapx, g.mapz
        self.cell = max(self.mapx, self.mapz) / G
        h = np.asarray(heights, np.float32)
        self._fine = h
        self._pass = {}
        self._foot = {}
        d = np.arange(len(g.d_metal))
        # standing dps per def (standing_dps), the recorded table where the weapon list is missing; in metal units over
        # the game's median dps per metal
        st = unit_stats()
        self.dps_g, self.dps_a = g.d_g.astype(np.float64).copy(), g.d_a.astype(np.float64).copy()
        for dd, n in g.d_names.items():
            v = standing_dps(st, n)
            if v is not None and 0 <= dd < len(self.dps_g):
                self.dps_g[dd], self.dps_a[dd] = v
        armed = (self.dps_g > 0) & (g.d_metal > 0)
        self.k_g = float(np.median(self.dps_g[armed] / g.d_metal[armed])) if armed.any() else 1.0
        arm_a = (self.dps_a > 0) & (g.d_metal > 0)
        self.k_a = float(np.median(self.dps_a[arm_a] / g.d_metal[arm_a])) if arm_a.any() else 1.0
        self.fly = g.d_stat[:, 11] > 0 if g.d_stat.shape[1] > 11 else np.zeros(len(d), bool)

    # ---- terrain ----------------------------------------------------------------------------------------------

    def passable(self, mv, fly=False):
        """Cells a unit of movement row mv (land, water, under, slope/90, wade) can stand on: half its 64-elmo samples
        or more passable for it."""
        key = ("fly",) if fly else tuple(np.round(np.asarray(mv, np.float64), 3))
        if key in self._pass:
            return self._pass[key]
        h = self._fine
        if fly or h.size == 0:
            p = np.ones((G, G), bool)
        else:
            land, water, under, slope, wade = [float(v) for v in mv]
            step = self.mapx / max(h.shape[1], 1)
            gy = np.abs(np.diff(h, axis=0, append=h[-1:]))
            gx = np.abs(np.diff(h, axis=1, append=h[:, -1:]))
            steep = np.degrees(np.arctan(np.maximum(gx, gy) / max(step, 1.0)))
            depth = np.maximum(-h, 0.0)
            wade_d = np.expm1(wade * np.log1p(5000.0))
            dry = (depth <= 0) | (depth <= wade_d)
            ok = np.where(dry, (land > 0) & (steep <= slope * 90.0 + 1e-6), (water > 0) | (under > 0))
            ry = np.minimum((np.arange(h.shape[0]) * G) // h.shape[0], G - 1)
            rx = np.minimum((np.arange(h.shape[1]) * G) // h.shape[1], G - 1)
            cell = (ry[:, None] * G + rx[None, :]).ravel()
            cnt = np.maximum(np.bincount(cell, minlength=G * G), 1)
            p = (np.bincount(cell, ok.ravel().astype(np.float64), G * G) / cnt >= 0.5).reshape(G, G)
        self._pass[key] = p
        return p

    def cells(self, x, z):
        cx = np.clip((np.asarray(x) / max(self.mapx, 1) * G).astype(np.int64), 0, G - 1)
        cz = np.clip((np.asarray(z) / max(self.mapz, 1) * G).astype(np.int64), 0, G - 1)
        return cx, cz

    def footprint(self, d, cz, cx):
        """The cells a unit of def d at (cz, cx) can hit within MOVE_S: its weapon range around where it can walk."""
        g = self.g
        fly = bool(self.fly[d])
        rm = float(g.d_speed[d]) * MOVE_S / self.cell
        rr = float(g.d_range[d]) / self.cell
        key = (int(cz), int(cx), int(d) if rm > 0 else -1, round(rm, 1), round(rr, 1), fly)
        if key in self._foot:
            return self._foot[key]
        if rm > 0:
            p = self.passable(g.d_move[d], fly)
            src = np.zeros((G, G), bool)
            src[cz, cx] = True
            t = travel(src, p | src, self.cell, rm * self.cell) if not fly else None
            if fly:
                oz, ox = disk_offsets(rm)
                at = (np.clip(cz + oz, 0, G - 1), np.clip(cx + ox, 0, G - 1))
            else:
                at = np.nonzero(np.isfinite(t))
        else:
            at = (np.array([cz]), np.array([cx]))
        oz, ox = disk_offsets(rr + 0.5)
        zz = np.clip(at[0][:, None] + oz[None], 0, G - 1).ravel()
        xx = np.clip(at[1][:, None] + ox[None], 0, G - 1).ravel()
        flat = np.unique(zz * G + xx)
        self._foot[key] = flat
        return flat

    # ---- what a side sees -------------------------------------------------------------------------------------

    def view(self, f, ally):
        """(own rows, enemy (x, z, def, age, static, vx, vz), sight cells (G x G bool: in our sight or radar))."""
        g = self.g
        k = g.allies.index(ally)
        rows = g.rows_near(f)
        own = rows[g.ually[rows] == ally]
        ex, ez, ed, eage, est, evx, evz = g._memory(k, f, ally)
        u = g.units
        return own, (ex, ez, ed, eage, est, evx, evz), self.sight(g.udef[own], u[own, 4], u[own, 5])

    def sight(self, defs, x, z):
        """G x G: cells in sight or radar of these units."""
        g = self.g
        seen = np.zeros(G * G, bool)
        cx, cz = self.cells(x, z)
        for rad in (g.d_sight, g.d_radar):
            r = rad[defs]
            sel = r > 0
            if not sel.any():
                continue
            rcs = np.round(r[sel] / self.cell, 1)
            for rc in np.unique(rcs):
                oz, ox = disk_offsets(rc)
                m = rcs == rc
                zz = np.clip(cz[sel][m][:, None] + oz[None], 0, G - 1).ravel()
                xx = np.clip(cx[sel][m][:, None] + ox[None], 0, G - 1).ravel()
                seen[zz * G + xx] = True
        return seen.reshape(G, G)

    def power(self, defs, x, z, air=False):
        """G x G power of these units (defs, positions) against ground (or air) targets, in metal units."""
        g = self.g
        k = self.k_a if air else self.k_g
        dps = (self.dps_a if air else self.dps_g)[defs]
        out = np.zeros(G * G, np.float64)
        cx, cz = self.cells(x, z)
        for j in np.nonzero(dps > 0)[0]:
            out[self.footprint(int(defs[j]), int(cz[j]), int(cx[j]))] += float(dps[j]) / k
        return out.reshape(G, G)

    def clusters(self, x, z, metal):
        """Building clusters: (cell mask, metal, centre)."""
        from breach import groups
        out = []
        for idx in groups(np.asarray(x, np.float64), np.asarray(z, np.float64), CLUSTER_R):
            m = float(metal[idx].sum())
            if m < CLUSTER_M:
                continue
            cx, cz = self.cells(x[idx], z[idx])
            mask = np.zeros((G, G), bool)
            mask[cz, cx] = True
            out.append((mask, m, (float(np.mean(x[idx])), float(np.mean(z[idx])))))
        return out

    def security(self, defender_power, src_mask, clusters, raid_mv, raid_metal):
        """Per cluster: (least defender power P on the easiest raid path from src, P / (P + raid_metal): 0 a raid walks
        in unopposed, 1/2 it meets its own size)."""
        p = self.passable(raid_mv)
        b = bottleneck(src_mask, defender_power, p | src_mask)
        out = []
        for mask, m, c in clusters:
            v = float(b[mask].min()) if mask.any() else np.inf
            if not np.isfinite(v):
                v = float(defender_power[mask].max()) if mask.any() else 0.0   # no ground path: their raid cannot walk in
            out.append((v, v / (v + max(raid_metal, 1.0))))
        return out

    def exposure(self, defender_power, src_mask, clusters, raid_mv, raid_speed, raid_hp):
        """Per cluster (variant a): the least damage a raid takes on its way there from src, our dps (power x the
        game's dps per metal) times its time in each cell at raid_speed, summed along the path; with that over
        (that + the raid's health)."""
        p = self.passable(raid_mv)
        dmg = defender_power * self.k_g * self.cell / max(raid_speed, 1.0)
        e = min_cost(src_mask, dmg, p | src_mask, step_cost=1e-6)
        out = []
        for mask, m, c in clusters:
            v = float(e[mask].min()) if mask.any() and np.isfinite(e[mask]).any() else float(dmg[mask].sum())
            out.append((v, v / (v + max(raid_hp, 1.0))))
        return out

    def threat_seen(self, ex, ez, ed, eage, evx, evz, seen, horizon=10.0, max_r=3000.0, power=None):
        """Variant b: each remembered armed enemy unit not in sight now, from where it was last seen moved along its
        heading for up to `horizon` s, may be anywhere its speed reaches in the time since (to max_r), minus what we
        see now; its power is spread over that ground and counted over its weapon range around it. Units in sight
        count where they are. Never-seen army is not guessed at. `power`, when given, replaces each entry's own (a
        presumed army standing in for many units)."""
        g = self.g
        out = np.zeros((G, G))
        dps = self.dps_g[ed]
        for j in np.nonzero(dps > 0)[0]:
            d = int(ed[j])
            pw = float(dps[j]) / self.k_g if power is None else float(power[j])
            cx, cz = self.cells([ex[j]], [ez[j]])
            if eage[j] <= 2.0:
                out.ravel()[self.footprint(d, int(cz[0]), int(cx[0]))] += pw
                continue
            t = float(eage[j])
            hx = float(ex[j]) + float(evx[j]) * min(t, horizon)
            hz = float(ez[j]) + float(evz[j]) * min(t, horizon)
            r = min(float(g.d_speed[d]) * t, max_r) / self.cell
            hcx, hcz = self.cells([hx], [hz])
            oz, ox = disk_offsets(max(r, 0.5))
            zz, xx = np.clip(hcz[0] + oz, 0, G - 1), np.clip(hcx[0] + ox, 0, G - 1)
            region = np.zeros((G, G), bool)
            region[zz, xx] = True
            region &= self.passable(g.d_move[d], bool(self.fly[d])) & ~seen
            n = int(region.sum())
            if not n:
                continue
            kz, kx = disk_offsets((float(g.d_range[d]) + float(g.d_speed[d]) * MOVE_S) / self.cell)
            reach = np.zeros((G, G), bool)
            rz, rx = np.nonzero(region)
            reach[np.clip(rz[:, None] + kz[None], 0, G - 1), np.clip(rx[:, None] + kx[None], 0, G - 1)] = True
            out[reach] += pw * min(1.0, len(kz) / n)
        return out

    def travel_from(self, x, z, mv, fly=False):
        """Elmos over ground of movement mv from the cell of (x, z) to every cell (cached per cell and movement)."""
        cx, cz = self.cells([x], [z])
        key = (int(cz[0]), int(cx[0]), "fly" if fly else tuple(np.round(np.asarray(mv, np.float64), 3)))
        cache = self.__dict__.setdefault("_tfrom", {})
        if key not in cache:
            if fly:
                zz, xx = np.mgrid[0:G, 0:G]
                cache[key] = np.hypot(xx - key[1], zz - key[0]) * self.cell
            else:
                p = self.passable(mv)
                src = np.zeros((G, G), bool)
                src[key[0], key[1]] = True
                cache[key] = travel(src, p | src, self.cell)
        return cache[key]

    def threat_clusters(self, ex, ez, ed, eage, evx, evz, centres, horizon=10.0, power=None):
        """Variant b' (Fable 11-28): each remembered armed enemy unit, from where it was last seen moved along its
        heading for up to `horizon` s, gives its power to the clusters of ours (centres) it could have reached in the
        time unseen, split by inverse travel time among them; before it can reach any, to the nearest, scaled by time
        unseen over the time to get there. Returns the threat per cluster, in metal units."""
        g = self.g
        out = np.zeros(len(centres))
        if not len(centres) or not len(ex):
            return out
        dps = self.dps_g[ed]
        for j in np.nonzero((dps > 0) if power is None else (np.asarray(power) > 0))[0]:
            d = int(ed[j])
            pw = float(dps[j]) / self.k_g if power is None else float(power[j])
            t_h = min(float(eage[j]), horizon)
            px, pz = float(ex[j]) + float(evx[j]) * t_h, float(ez[j]) + float(evz[j]) * t_h
            cx, cz = self.cells([px], [pz])
            sp = max(float(g.d_speed[d]), 1.0)
            fly = bool(self.fly[d])
            t = np.array([self.travel_from(c[0], c[1], g.d_move[d], fly)[cz[0], cx[0]] / sp for c in centres])
            t = np.where(np.isfinite(t), np.maximum(t, 1.0), np.inf)
            if not np.isfinite(t).any():
                continue
            age = float(eage[j])
            ok = t <= max(age, 1.0)
            if ok.any():
                w = np.where(ok, 1.0 / t, 0.0)
                out += pw * w / w.sum()
            else:
                k = int(np.argmin(t))
                out[k] += pw * min(age / t[k], 1.0)
        return out

    def threat(self, enemy_power, possible, unseen_metal, from_side_t, reach_kernel):
        """Their power where known plus the unseen army spread over the cells they could be on."""
        w = np.where(possible & np.isfinite(from_side_t), np.exp(-np.where(np.isfinite(from_side_t), from_side_t, 0)
                                                                 / FILL_TAU), 0.0)
        mass = w / w.sum() * unseen_metal if w.sum() > 0 and unseen_metal > 0 else np.zeros((G, G))
        spread = np.zeros((G, G))
        oz, ox = reach_kernel
        for dz, dx in zip(oz, ox):
            spread += shift(mass, int(dz), int(dx), 0.0)
        return enemy_power + spread


class Possible:
    """Ground their army could be on unseen: grows at their speed over their passable ground from their side and from
    itself each step, minus our sight and radar."""

    def __init__(self, maps, start_mask, mv):
        self.m = maps
        self.p = maps.passable(mv)
        self.now = start_mask & self.p
        self.home = start_mask & self.p

    def step(self, dt, speed, seen):
        reach = travel(self.now | self.home, self.p, self.m.cell, max(speed, 1.0) * dt)
        self.now = np.isfinite(reach) & ~seen
        return self.now


def gaps(gap, ours):
    """Connected parts (8-neighbour) of our ground where gap > 0: [(sum, cell mask)], the largest first."""
    pos = (gap > 0) & ours
    lab = np.where(pos, np.arange(G * G).reshape(G, G), -1)
    while True:
        best = lab
        for dz, dx, _w in NEIGH:
            best = np.where(pos, np.maximum(best, shift(lab, dz, dx, -1)), -1)
        if np.array_equal(best, lab):
            break
        lab = best
    out = []
    for v in np.unique(lab[lab >= 0]):
        mk = lab == v
        out.append((float(gap[mk].sum()), mk))
    return sorted(out, key=lambda t: -t[0])
