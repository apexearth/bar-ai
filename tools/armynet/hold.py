"""The hold candidate for serve (--maps; the Fable session 11-28, delivery (2) of the maps, his idea of a net that
stands while we cannot see them). Off by default; with the flag off nothing here runs.

Their believed army is every armed mobile unit of theirs we have seen (kept until we see it gone); before any is
seen, an army of our own army's power presumed at their base. Each unit's power goes to the building clusters of
ours it could have reached in the time unseen (from where it was last seen, along its heading), split by inverse
travel time among them, and before it can reach any to the nearest, scaled by time unseen over the time to get there
(maps.threat_clusters, model b', Fable 11-28: their army is somewhere it could be and matters at the things of ours it
could reach). The threat at a cluster thins as more of our clusters come into reach and never vanishes while they
could be coming. (Spreading each unit evenly over all the ground it could be on, model b, gave the expected threat
at a cell, which thinned to no held unit within minutes.)

Each decision:
1. SPARE: armed ground units of ours out of contact (the commit guard's), not in a breach answer, not gathering, and
   not among the units the arrive-together rule needs for their force's target (the earliest arriving up to RATIO of
   the enemy metal there); a force aimed where no armed enemy is near counts whole.
2. SITE: the cluster of ours with the largest gap (its threat minus our power there), kept until another's gap is
   SWITCH times larger; on their cheapest path into it from their believed army's centre (least damage taken from
   our power, as maps.exposure), our thinnest cell within SITE_R of the cluster. Chosen again only when the
   believed centre moves over MOVE_SITE or the cluster changes.
3. AMOUNT: the gap at the site (the cluster's threat minus our power there from units not held), in metal; spare units
   nearest the site, cheapest first, are added while the held metal stays within it.
4. Held units stand on a line across the site facing their army (a fight order); the model's orders for them are
   replaced. A held unit goes back to the model when it is no longer spare (an attack needs it for parity, breach
   takes it), or when the held metal exceeds the gap (the dearest first). The commit guard rules a held unit in
   contact.
"""
import numpy as np

import maps as M
from data import G

FIGHT = 16
RATIO = 1.0
NEAR_R = 1000.0
SITE_R = 1000.0
MOVE_SITE = 1500.0
SWITCH = 1.25         # another cluster takes the site only with a gap this many times the current one's
CLUSTER_SAME = 500.0  # a cluster centre this close to the site's is the same cluster
HEAD_S = 10.0
LINE_GAP = 64.0
SLOT_R = 150.0        # a held unit this close to its place on the line is not ordered again
EVERY = 30            # frames between recomputing the maps (the spare and release checks run every decision)


class Hold:
    def __init__(self):
        self.mp = None
        self.mem = {}          # uid -> [x, z, def, frame last seen, vx, vz]
        self.base_seen = 0     # frame we last had sight of their base
        self.site = None       # dict(x, z, bx, bz (believed centre), cluster (x, z), face (fx, fz), gap)
        self.held = {}         # uid -> metal
        self.thr_k = None      # threat per cluster of ours (b'), and the cluster the site serves
        self.k = 0
        self.at = -10 ** 9
        self.n = dict(decisions=0, held_steps=0, moved=0, released_needed=0, released_gap=0, added=0)
        self.last = {}

    # ---- their believed army ------------------------------------------------------------------------------------

    def remember(self, frame, seen_rows, sight, base_xz):
        """seen_rows: (uid, def, x, z, vx, vz) of their armed mobile units in sight now; sight: G x G our sight."""
        mp = self.mp
        now = set()
        for uid, d, x, z, vx, vz in seen_rows:
            self.mem[int(uid)] = [float(x), float(z), int(d), int(frame), float(vx), float(vz)]
            now.add(int(uid))
        for uid in list(self.mem):
            if uid in now:
                continue
            x, z, d, f0, _vx, _vz = self.mem[uid]
            r = mp.g.d_speed[d] * ((frame - f0) / 30.0 + 1.0) / mp.cell
            cx, cz = mp.cells([x], [z])
            oz, ox = M.disk_offsets(max(r, 0.5))
            # seen gone: everywhere it could have got to since is in our sight now
            if sight[np.clip(cz[0] + oz, 0, G - 1), np.clip(cx[0] + ox, 0, G - 1)].all():
                del self.mem[uid]
        bx, bz = mp.cells([base_xz[0]], [base_xz[1]])
        if sight[bz[0], bx[0]]:
            self.base_seen = frame

    def believed(self, frame, base_xz, our_army_power, template_def):
        """(x, z, def, age s, vx, vz, power) of their believed army: what we remember, else the presumed army."""
        mp = self.mp
        if self.mem:
            v = np.array(list(self.mem.values()), np.float64)
            d = v[:, 2].astype(np.int64)
            return (v[:, 0], v[:, 1], d, (frame - v[:, 3]) / 30.0, v[:, 4], v[:, 5],
                    mp.dps_g[d] / mp.k_g)
        if template_def is None or our_army_power <= 0:
            z = np.zeros(0)
            return z, z, z.astype(np.int64), z, z, z, z
        return (np.array([base_xz[0]]), np.array([base_xz[1]]), np.array([template_def]),
                np.array([(frame - self.base_seen) / 30.0]), np.zeros(1), np.zeros(1), np.array([our_army_power]))

    def update(self, frame, mp, armed, buildings, sight, base_xz, seen_rows, their_static, army_mobile):
        """Each decision, before step(): armed (uids, defs, x, z) of our armed units and defences; buildings (x, z,
        metal) of ours; sight G x G; base_xz their believed base; seen_rows as remember(); their_static (defs, x, z)
        of their remembered armed buildings; army_mobile (defs) of our armed mobile units (the presumed army's size
        and kind). The maps are recomputed every EVERY frames."""
        self.mp = mp
        self.remember(frame, seen_rows, sight, base_xz)
        if frame - self.at < EVERY and self.site is not None:
            return
        self.at = frame
        a_u, a_d, a_x, a_z = armed
        free = np.array([int(u) not in self.held for u in a_u], bool)
        our_free = mp.power(a_d[free], a_x[free], a_z[free]) if free.any() else np.zeros((G, G))
        cl = mp.clusters(buildings[0], buildings[1], buildings[2]) if len(buildings[0]) else []
        zz, xx = np.mgrid[0:G, 0:G]
        px, pz = (xx + .5) * mp.cell, (zz + .5) * mp.cell
        own_d = np.full((G, G), np.inf)
        for x_, z_ in zip(buildings[0], buildings[1]):
            own_d = np.minimum(own_d, np.hypot(px - x_, pz - z_))
        th_d = np.hypot(px - base_xz[0], pz - base_xz[1])
        for x_, z_ in zip(their_static[1], their_static[2]):
            th_d = np.minimum(th_d, np.hypot(px - x_, pz - z_))
        ours = own_d < th_d
        st_pow = mp.power(their_static[0], their_static[1], their_static[2]) if len(their_static[0]) else np.zeros((G, G))
        md = np.asarray(army_mobile, np.int64)
        md = md[~mp.fly[md]] if len(md) else md
        tdef = int(np.bincount(md).argmax()) if len(md) else None
        bel = self.believed(frame, base_xz, float((mp.dps_g[md] / mp.k_g).sum()) if len(md) else 0.0, tdef)
        self.compute(frame, our_free, sight, cl, ours, st_pow, bel)

    # ---- the site and the gap ------------------------------------------------------------------------------------

    def compute(self, frame, our_free, sight, clusters, ours, their_static_pow, bel):
        """our_free: G x G our power from units not held; clusters: maps.clusters of our buildings; ours: G x G our
        ground; their_static_pow: G x G their remembered buildings' power; bel: believed()."""
        mp = self.mp
        ex, ez, ed, eage, evx, evz, pw = bel
        if not len(ex) or not clusters:
            self.site, self.thr_k = None, None
            return
        cl_xz = [c[2] for c in clusters]
        # (b'): each believed unit's power at the clusters of ours it could have reached in the time unseen
        thr_k = mp.threat_clusters(ex, ez, ed, eage, evx, evz, cl_xz, horizon=HEAD_S, power=pw)
        thr_k += np.array([float(their_static_pow[m].max()) for m, _m, _c in clusters])
        self.thr_k, self.our_free, self.cl_xz = thr_k, our_free, cl_xz
        gaps_k = np.array([thr_k[i] - float(our_free[m].max()) for i, (m, _m, _c) in enumerate(clusters)])
        k = int(np.argmax(gaps_k))
        if self.site is not None and gaps_k.max() <= 0:
            self.site["gap"] = self.gap_at(self.site["x"], self.site["z"])   # no threat anywhere yet: keep the line
            return
        if self.site is not None:
            cur = [i for i, c in enumerate(cl_xz) if np.hypot(c[0] - self.site["cluster"][0],
                                                              c[1] - self.site["cluster"][1]) < CLUSTER_SAME]
            if cur and gaps_k[k] <= SWITCH * max(gaps_k[cur[0]], 0.0):
                k = cur[0]      # the current cluster keeps the site unless another's gap is clearly larger
        t = np.minimum(eage, HEAD_S)
        px, pz = ex + evx * t, ez + evz * t
        w = np.maximum(pw, 1e-6)
        bx, bz = float((px * w).sum() / w.sum()), float((pz * w).sum() / w.sum())
        d_main = int(np.bincount(ed).argmax())
        mv = mp.g.d_move[d_main]
        speed = max(float(np.median(mp.g.d_speed[ed])), 1.0)
        p = mp.passable(mv)
        src = np.zeros((G, G), bool)
        cx, cz = mp.cells([bx], [bz])
        src[cz[0], cx[0]] = True
        self.k = k
        if self.site is not None and np.hypot(bx - self.site["bx"], bz - self.site["bz"]) <= MOVE_SITE \
                and np.hypot(cl_xz[k][0] - self.site["cluster"][0], cl_xz[k][1] - self.site["cluster"][1]) \
                < CLUSTER_SAME:
            self.site["gap"] = self.gap_at(self.site["x"], self.site["z"])
            return
        dmg = our_free * mp.k_g * mp.cell / speed
        mask = clusters[k][0]
        e_src = M.min_cost(src, dmg, p | src, step_cost=1e-6)
        e_dst = M.min_cost(mask, dmg, p | mask, step_cost=1e-6)
        best = float(e_src[mask].min()) if np.isfinite(e_src[mask]).any() else np.inf
        zz, xx = np.mgrid[0:G, 0:G]
        cxz = cl_xz[k]
        near = np.hypot((xx + .5) * mp.cell - cxz[0], (zz + .5) * mp.cell - cxz[1]) <= SITE_R
        if np.isfinite(best):
            on = np.isfinite(e_src) & np.isfinite(e_dst) & (e_src + e_dst - dmg <= best * (1 + 1e-6) + 1e-6)
            cand = on & near & ours
        else:
            cand = np.zeros((G, G), bool)
        if not cand.any():
            cand = near & ours if (near & ours).any() else mask
        g = np.where(cand, -our_free, -np.inf)       # the thinnest of our cells there: the largest gap
        j = int(np.argmax(g))
        sz_, sx_ = divmod(j, G)
        sx, sz = (sx_ + .5) * mp.cell, (sz_ + .5) * mp.cell
        fx, fz = bx - sx, bz - sz
        n = max(float(np.hypot(fx, fz)), 1.0)
        moved = self.site is not None
        self.site = dict(x=sx, z=sz, bx=bx, bz=bz, cluster=cxz, face=(fx / n, fz / n), gap=self.gap_at(sx, sz))
        if moved:
            self.n["moved"] += 1

    def gap_at(self, x, z):
        """The site's gap: the threat at the site's cluster minus our power (from units not held) at the site."""
        if self.thr_k is None:
            return 0.0
        cx, cz = self.mp.cells([x], [z])
        return max(float(self.thr_k[self.k]) - float(self.our_free[cz[0], cx[0]]), 0.0)

    # ---- spare and the hold ---------------------------------------------------------------------------------------

    def step(self, frame, uids, ux, uz, um, sp, fidx, target, busy, fighting, en, orders, tgt_now):
        """uids/ux/uz/um/sp/fidx: our tokens (um armed ground metal, 0 for the rest); target: per unit the point its
        force is sent to this decision (this decision's order, else its standing one; for a held unit only the
        model's order this decision, never its standing hold order; None for none); busy: in a
        breach answer or gathering (a held one goes back); fighting: in contact or breaking off (the commit guard's:
        a held one stays held, unordered); en: fight_guards.enemies(); orders: {uid: fields} this decision's orders,
        changed in place; tgt_now: (has, x, z) of each unit's standing order."""
        self.n["decisions"] += 1
        ex, ez, em = en[0], en[1], en[2]
        not_spare = busy | fighting
        spare = (um > 0) & ~not_spare
        for f in np.unique(fidx[fidx >= 0]):
            m = np.nonzero(fidx == f)[0]
            pts = [target[j] for j in m if target[j] is not None]
            if not pts:
                continue
            tx, tz = float(np.median([p[0] for p in pts])), float(np.median([p[1] for p in pts]))
            e = float(em[(ex - tx) ** 2 + (ez - tz) ** 2 <= NEAR_R ** 2].sum()) if len(ex) else 0.0
            if e <= 0:
                continue
            t = np.hypot(ux[m] - tx, uz[m] - tz) / np.maximum(sp[m], 1.0)
            got = 0.0
            for j in m[np.argsort(t, kind="stable")]:
                if got >= RATIO * e:
                    break
                if um[j] > 0:
                    spare[j] = False
                    got += float(um[j])
        pos = {int(u): j for j, u in enumerate(uids)}
        why = []
        for u in list(self.held):
            j = pos.get(u)
            if j is None:
                del self.held[u]
            elif busy[j] or (not spare[j] and not fighting[j]):
                del self.held[u]
                self.n["released_needed"] += 1
                why.append("needed")
        gap = self.site["gap"] if self.site is not None else 0.0
        while self.held and sum(self.held.values()) > gap:
            u = max(self.held, key=self.held.get)
            del self.held[u]
            self.n["released_gap"] += 1
            why.append("gap")
        if self.site is not None:
            have = sum(self.held.values())
            cand = [j for j in np.nonzero(spare)[0] if int(uids[j]) not in self.held]
            cand.sort(key=lambda j: (round(float(np.hypot(ux[j] - self.site["x"], uz[j] - self.site["z"]))
                                           / max(float(sp[j]), 1.0) / 10.0), float(um[j])))
            for j in cand:
                if have + float(um[j]) > gap:
                    continue
                self.held[int(uids[j])] = float(um[j])
                have += float(um[j])
                self.n["added"] += 1
        if self.site is not None and self.held:
            fx, fz = self.site["face"]
            lx, lz = -fz, fx
            order = sorted(self.held, key=lambda u: float((ux[pos[u]] - self.site["x"]) * lx
                                                          + (uz[pos[u]] - self.site["z"]) * lz))
            for k, u in enumerate(order):
                j = pos[u]
                if fighting[j]:
                    continue
                off = (k - (len(order) - 1) / 2.0) * LINE_GAP
                x, z = self.site["x"] + lx * off, self.site["z"] + lz * off
                if u in orders or not tgt_now[0][j] or np.hypot(tgt_now[1][j] - x, tgt_now[2][j] - z) > SLOT_R:
                    orders[u] = [str(FIGHT), "%.0f" % x, "%.0f" % z]
        self.n["held_steps"] += len(self.held)
        army = float(um.sum())
        held_m = sum(self.held.values())
        self.last = dict(held=len(self.held), held_m=held_m, share=held_m / army if army > 0 else 0.0,
                         gap=gap, spare=int(spare.sum()), why=",".join(why))
        return self.held

    def line(self):
        s, l_ = self.site, self.last
        where = ("site %.0f,%.0f for the cluster at %.0f,%.0f, believed army at %.0f,%.0f" % (
            s["x"], s["z"], s["cluster"][0], s["cluster"][1], s["bx"], s["bz"]) if s else "no site")
        return ("hold: %s, gap %.0f | held %d units %.0f metal (%.2f of our army), spare %d%s%s" % (
            where, l_.get("gap", 0.0), l_.get("held", 0), l_.get("held_m", 0.0), l_.get("share", 0.0),
            l_.get("spare", 0), (" | released: " + l_["why"]) if l_.get("why") else "",
            (" | holding ids " + " ".join(str(u) for u in sorted(self.held))) if self.held else ""))

    def summary(self, minute):
        n = self.n
        return ("minute %d hold: decisions %d, unit-steps held %d, units added %d, released (attack needed) %d, "
                "released (over the gap) %d, site moved %d, remembered enemy units %d" % (
                    minute, n["decisions"], n["held_steps"], n["added"], n["released_needed"], n["released_gap"],
                    n["moved"], len(self.mem)))
