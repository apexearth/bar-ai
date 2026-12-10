"""The break-in response for serve, version 1 (--breach-v1; the Fable session 11-29: breach.py 6915da88 kept as it
played, so the guard arms can be rebased on it). Its answer logic is 6915da88's unchanged; only the orders carry their
command (a fight) as breach.py's do, and `live` names the units sent this decision so the guards and the hold leave
them alone. Serve-only, off by default; with the flag off nothing here runs.

Each decision:
1. Breach: an armed enemy ground group (the known enemy army tokens, clustered) standing within our ground: within
   BREACH_R of one of our buildings and nearer our buildings than theirs (base axis under 0.5).
2. Bare: its metal exceeds what of ours meets it: our armed metal within MEET_R, and the metal of our armed buildings
   whose weapon range reaches it.
3. Answer, with the right amount: for the largest bare breach, units are sent nearest first by their own travel time
   (distance over speed) until the metal sent is PARITY times the breach; units on the far half go only if the near
   ones do not reach it. Units come only from forces with nobody in contact (a fighting force gives nothing). The sent
   units get a fight order at the breach, in place of what the model chose for them this decision; the rest of each
   force keeps the model's order. No minimum size: a lone raider in our ground kills extractors and builders.
4. No bare breach: nothing changes. Re-evaluated every decision, so a sent unit returns to its force's order the
   decision after the breach is gone or met.
"""
import numpy as np

BREACH_R = 600.0
MEET_R = 1000.0
PARITY = 1.2
GROUP_R = 500.0       # enemy army tokens this close join one group
MIN_SPEED = 30.0      # elmos/s floor for travel time (a unit with no speed stat)
FIGHT = 16


def groups(xs, zs, r=GROUP_R):
    """Single-link groups of points: a list of index arrays."""
    n = len(xs)
    if n == 0:
        return []
    near = (xs[:, None] - xs[None]) ** 2 + (zs[:, None] - zs[None]) ** 2 <= r * r
    lab = np.arange(n)
    while True:
        nl = np.array([lab[near[i]].min() for i in range(n)])
        if (nl == lab).all():
            break
        lab = nl
    return [np.nonzero(lab == v)[0] for v in np.unique(lab)]


class Breach:
    def __init__(self):
        self.breach_s = self.bare_s = self.bare_ms = 0.0
        self.decisions = self.active = 0
        self.live = None

    def answer(self, *args):
        """As breach.py 6915da88's answer, with each order (x, z, FIGHT); `live` holds this decision's sent units."""
        orders, line = self._answer(*args)
        self.live = {"uids": list(orders)} if orders else None
        return {u: (x, z, FIGHT) for u, (x, z) in orders.items()}, line

    def _answer(self, tok, uids, fidx, contact, kept, etok, stat_f, mapxz, buildings, defs_of, axis, dt):
        """tok/uids/fidx/contact/kept: this decision's own tokens; etok: the enemy tokens; buildings: (x, z, def) of
        our side's buildings; defs_of(def) -> (metal, range, armed); axis(x, z): 0 at our buildings, 1 at theirs;
        dt: seconds since the last decision. Returns ({uid: (x, z)} fight orders, a log line or None)."""
        self.decisions += 1
        if not len(etok) or not len(buildings) or not len(tok):
            return {}, None
        b = stat_f
        army = (etok[:, b + 3] > 0) & (etok[:, b + 15] <= 0)
        if not army.any():
            return {}, None
        ex, ez = etok[army, b + 8] * mapxz[0], etok[army, b + 9] * mapxz[1]
        em = np.expm1(etok[army, b + 17] * 10.0)
        bx = np.array([p[0] for p in buildings], np.float64)
        bz = np.array([p[1] for p in buildings], np.float64)
        bmeta = [defs_of(int(p[2])) for p in buildings]
        b_metal = np.array([v[0] for v in bmeta])
        b_range = np.array([v[1] for v in bmeta])
        b_armed = np.array([v[2] for v in bmeta], bool)
        ux, uz = tok[:, 10] * mapxz[0], tok[:, 11] * mapxz[1]
        um = np.expm1(tok[:, 4])
        um[tok[:, 8] <= 0] = 0.0      # no ground weapon (radar, jammer, fighter): neither meets a breach nor is sent
        best, n_br, bare_m = None, 0, 0.0
        for idx in groups(ex, ez):
            m = float(em[idx].sum())
            if m <= 0:
                continue
            gx = float((ex[idx] * em[idx]).sum() / m)
            gz = float((ez[idx] * em[idx]).sum() / m)
            if float(np.asarray(axis(gx, gz))) >= 0.5:
                continue
            d2b = (bx - gx) ** 2 + (bz - gz) ** 2
            if not bool((d2b <= BREACH_R ** 2).any()):
                continue
            n_br += 1
            met = float(um[(((ux - gx) ** 2 + (uz - gz) ** 2) <= MEET_R ** 2) & ~kept].sum())
            met += float(b_metal[b_armed & (d2b <= b_range ** 2)].sum())
            if m > met:
                bare_m += m
                if best is None or m > best[0]:
                    best = (m, gx, gz, met)
        if n_br:
            self.breach_s += dt
        if best is None:
            return {}, None
        self.bare_s += dt
        self.bare_ms += bare_m * dt
        m, gx, gz, met = best
        # the right amount, as a player answers (the Fable session 11-28): units, not whole forces, nearest first by
        # their own travel time, from forces with nobody in contact (a fighting force gives nothing), until PARITY x
        # the breach is sent; units on the far half only if the near ones fall short. The rest keep the model's order.
        busy = {int(f) for f in np.unique(fidx[(fidx >= 0) & contact])}
        cand = [j for j in np.nonzero(~kept & ~contact & (um > 0))[0] if int(fidx[j]) not in busy]
        rows = []
        for j in cand:
            sp = max(float(tok[j, 6]) * 100.0, MIN_SPEED)
            t = float(np.hypot(ux[j] - gx, uz[j] - gz)) / sp
            far = float(np.asarray(axis(ux[j], uz[j]))) > 0.5
            rows.append((far, t, int(j)))
        rows.sort()
        need = PARITY * m
        orders, sent_m, worst_t, forces, each = {}, 0.0, 0.0, set(), []
        for far, t, j in rows:
            if sent_m >= need:
                break
            orders[int(uids[j])] = (gx, gz)
            sent_m += float(um[j])
            each.append("%.0f" % um[j])
            worst_t = max(worst_t, t)
            forces.add(int(fidx[j]))
        self.active += 1
        line = ("breach: bare %.0f metal at %.0f,%.0f (ours meeting it %.0f); sent %d units from %d forces, %.0f metal "
                "(%.2fx; each %s), slowest arrives in %.0f s" % (m, gx, gz, met, len(orders), len(forces), sent_m,
                                                                 sent_m / m, "+".join(each), worst_t))
        return orders, line

    def summary(self, minute):
        return ("minute %d breach: decisions %d, answering %d | breach s %.0f, bare s %.0f, bare metal-s %.0f" % (
            minute, self.decisions, self.active, self.breach_s, self.bare_s, self.bare_ms))
