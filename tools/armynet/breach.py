"""The break-in response for serve (--breach; the Fable session 11-28, his direct ask, after the rules army's
military/safetynet.as). Serve-only, off by default; with the flag off nothing here runs.

Each decision:
1. Breach: an armed enemy ground group (the known enemy army tokens, clustered) standing within our ground: within
   BREACH_R of one of our buildings and nearer our buildings than theirs (base axis under 0.5).
2. Bare: its metal exceeds what of ours meets it: our armed metal within MEET_R, and the metal of our armed buildings
   whose weapon range reaches it.
3. Who answers, with the right amount: for the largest bare breach, units are taken until their metal is PARITY times
   the breach, by their own travel time (distance over speed): among those arriving within WINDOW_S of the nearest,
   the cheaper of the cheapest single unit that completes it and the cheapest few that do; if none there completes
   it, all of them are taken and the next window is looked at. Units on the far half only if the near ones do not
   reach it. Units come only from forces with nobody in contact (a fighting force gives nothing); a unit with no
   ground weapon is neither taken nor counted. The answer keeps its units while it lasts and tops itself up.
4. How, as the rules army's hunt: when the first window's units already meet parity (a raid) they fight at the
   breach at once. Otherwise (a push) they gather at a point GATHER_D from the breach toward what it threatens (our
   nearest building on the home side), out of its reach and of MEET_R, and commit, a fight at the breach, when the
   metal gathered there meets parity (all go), or, with LOSS_COMMITS, once a building of ours near it is lost (what
   has gathered goes, the rest each as it gathers). A taken unit already in gun range of the breach fights instead of
   walking back to gather, and a unit sent to fight stays sent; units the unit heads hold in contact keep their
   orders.
5. An answer ends when its breach is gone from our ground. Before committing it also ends when the breach is met;
   once committed it holds while the breach is there, met or not, so the units fighting it are not pulled out of
   the fight they were sent into. The rest of each force keeps the model's order throughout.
"""
import numpy as np

BREACH_R = 600.0
MEET_R = 1000.0
PARITY = 1.2
GROUP_R = 500.0       # enemy army tokens this close join one group
MIN_SPEED = 30.0      # elmos/s floor for travel time (a unit with no speed stat)
WINDOW_S = 10.0       # a unit this much later than the nearest may answer in its place when it is the cheaper answer
GATHER_D = MEET_R + 200.0   # the gather point's distance from the breach: outside what counts as meeting it
GATHER_R = 400.0      # a taken unit this close to the gather point has gathered
LATCH_R = 1000.0      # a breach this close to the answer's last one is the same breach
CONTACT_M = 100.0     # gun range margin for "already in range of the breach"
HOME_EPS = 0.02       # a building this much further back on the base axis than the breach is on its home side
LOSS_COMMITS = False  # a building lost near the breach commits a gathering answer (the Fable session 11-28, step 7:
                      # off, gather to parity whatever is lost; on in c6ebadef, where 231 of 250 push answers did)
FIGHT, MOVE = 16, 10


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


def take_units(rows, um, need):
    """rows: (far, t, j) sorted; the units taken for `need` metal, and the metal of the first window's take."""
    pick, got, first = [], 0.0, None
    while got < need and rows:
        rem = need - got
        win = [r for r in rows if r[0] == rows[0][0] and r[1] <= rows[0][1] + WINDOW_S]
        one = min((r for r in win if um[r[2]] >= rem), key=lambda r: (float(um[r[2]]), r[1]), default=None)
        few, s = [], 0.0
        for r in sorted(win, key=lambda r: (float(um[r[2]]), r[1])):
            if s >= rem:
                break
            few.append(r)
            s += float(um[r[2]])
        take = [one] if one is not None and float(um[one[2]]) <= s else few
        pick += take
        got += sum(float(um[r[2]]) for r in take)
        first = got if first is None else first
        rows = [r for r in rows if r not in take]
    return pick, first or 0.0


class Breach:
    def __init__(self):
        self.breach_s = self.bare_s = self.bare_ms = 0.0
        self.decisions = self.active = self.gathering = 0
        self.live = None      # the answer in progress: breach point, gather point, its units, committed and why

    def answer(self, tok, uids, fidx, contact, kept, etok, stat_f, mapxz, buildings, defs_of, axis, dt):
        """tok/uids/fidx/contact/kept: this decision's own tokens; etok: the enemy tokens; buildings: (x, z, def) of
        our side's buildings; defs_of(def) -> (metal, range, armed); axis(x, z): 0 at our buildings, 1 at theirs;
        dt: seconds since the last decision. Returns ({uid: (x, z, cmd)} orders, cmd FIGHT or MOVE, a log line or
        None)."""
        self.decisions += 1
        if not len(etok) or not len(buildings) or not len(tok):
            self.live = None
            return {}, None
        b = stat_f
        army = (etok[:, b + 3] > 0) & (etok[:, b + 15] <= 0)
        if not army.any():
            self.live = None
            return {}, None
        ex, ez = etok[army, b + 8] * mapxz[0], etok[army, b + 9] * mapxz[1]
        em = np.expm1(etok[army, b + 17] * 10.0)
        erng = etok[army, 14] * 1000.0
        bx = np.array([p[0] for p in buildings], np.float64)
        bz = np.array([p[1] for p in buildings], np.float64)
        bmeta = [defs_of(int(p[2])) for p in buildings]
        b_metal = np.array([v[0] for v in bmeta])
        b_range = np.array([v[1] for v in bmeta])
        b_armed = np.array([v[2] for v in bmeta], bool)
        ux, uz = tok[:, 10] * mapxz[0], tok[:, 11] * mapxz[1]
        um = np.expm1(tok[:, 4])
        um[tok[:, 8] <= 0] = 0.0      # no ground weapon (radar, jammer, fighter): neither meets a breach nor is sent
        # the units of an answer still gathering do not count as meeting its breach, or a spread gather would end it
        mine = (np.isin(uids, self.live["uids"]) if self.live is not None and not self.live["committed"]
                else np.zeros(len(uids), bool))
        brs, bare_m = [], 0.0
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
            met = float(um[(((ux - gx) ** 2 + (uz - gz) ** 2) <= MEET_R ** 2) & ~kept & ~mine].sum())
            met += float(b_metal[b_armed & (d2b <= b_range ** 2)].sum())
            brs.append((m, gx, gz, met, idx))
            bare_m += m if m > met else 0.0
        if brs:
            self.breach_s += dt
        if bare_m > 0:
            self.bare_s += dt
            self.bare_ms += bare_m * dt
        live = self.live

        def near_live(r):
            return live is not None and np.hypot(r[1] - live["gx"], r[2] - live["gz"]) <= LATCH_R

        tgt = None
        if live is not None and live["committed"]:
            tgt = min((r for r in brs if near_live(r)), key=lambda r: np.hypot(r[1] - live["gx"], r[2] - live["gz"]),
                      default=None)
        if tgt is None:
            tgt = max((r for r in brs if r[0] > r[3]), key=lambda r: r[0], default=None)
            if tgt is not None and not near_live(tgt):
                live = None
        if tgt is None:
            self.live = None
            return {}, None
        m, gx, gz, met, idx = tgt
        here = {(round(float(x)), round(float(z)), int(p[2])) for x, z, p in zip(bx, bz, buildings)}
        if live is None:
            live = {"uids": [], "fight": set(), "committed": False, "why": "", "gx": gx, "gz": gz, "px": None,
                    "pz": None, "bset": set()}
        lost = len(live["bset"] - here)
        live["bset"] = {k for k in here if (k[0] - gx) ** 2 + (k[1] - gz) ** 2 <= (BREACH_R + GROUP_R) ** 2}
        live["gx"], live["gz"] = gx, gz
        if live["px"] is None or np.hypot(live["px0"] - gx, live["pz0"] - gz) > GROUP_R:
            home = axis(bx, bz) < float(np.asarray(axis(gx, gz))) - HOME_EPS
            pool = np.nonzero(home)[0] if home.any() else np.arange(len(bx))
            k = pool[np.argmin((bx[pool] - gx) ** 2 + (bz[pool] - gz) ** 2)]
            vx, vz = bx[k] - gx, bz[k] - gz
            n = float(np.hypot(vx, vz))
            if n < 1.0:
                k = int(np.argmin(axis(bx, bz)))
                vx, vz = bx[k] - gx, bz[k] - gz
                n = max(float(np.hypot(vx, vz)), 1.0)
            live["px"] = float(np.clip(gx + vx / n * GATHER_D, 0, mapxz[0]))
            live["pz"] = float(np.clip(gz + vz / n * GATHER_D, 0, mapxz[1]))
            live["px0"], live["pz0"] = gx, gz
        need = PARITY * m
        pos = {int(u): j for j, u in enumerate(uids)}
        keep = [pos[u] for u in live["uids"] if u in pos and um[pos[u]] > 0]
        have = float(sum(um[j] for j in keep))
        busy = {int(f) for f in np.unique(fidx[(fidx >= 0) & contact])}
        rows = []
        for j in np.nonzero(~kept & ~contact & (um > 0))[0]:
            if int(fidx[j]) in busy or j in keep:
                continue
            sp = max(float(tok[j, 6]) * 100.0, MIN_SPEED)
            t = float(np.hypot(ux[j] - gx, uz[j] - gz)) / sp
            rows.append((float(np.asarray(axis(ux[j], uz[j]))) > 0.5, t, int(j)))
        rows.sort()
        add, first = take_units(rows, um, need - have) if have < need else ([], 0.0)
        team = keep + [r[2] for r in add]
        live["uids"] = [int(uids[j]) for j in team]
        bxs, bzs = ex[idx], ez[idx]
        inrange = {j for j in team if not contact[j] and float(np.min(np.hypot(bxs - ux[j], bzs - uz[j])
                                                                          - np.maximum(erng[idx], tok[j, 7] * 1000.0)))
                   <= CONTACT_M}
        gathered = float(sum(um[j] for j in team if j in inrange or contact[j]
                             or np.hypot(ux[j] - live["px"], uz[j] - live["pz"]) <= GATHER_R))
        if not live["committed"] or live["why"] == "a building lost":
            why = ("immediate" if not keep and first >= need else "gathered" if gathered >= need
                   else "a building lost" if LOSS_COMMITS and (lost or live["committed"]) else "")
            if why:
                live["committed"], live["why"] = True, why
        # committed on parity, all go; on a building lost, what has gathered goes and the rest go as they gather
        go_all = live["committed"] and live["why"] != "a building lost"
        orders = {}
        for j in team:
            if contact[j]:
                continue
            u = int(uids[j])
            at_p = np.hypot(ux[j] - live["px"], uz[j] - live["pz"]) <= GATHER_R
            if go_all or u in live["fight"] or j in inrange or (live["committed"] and at_p):
                orders[u] = (gx, gz, FIGHT)
                live["fight"].add(u)
            else:
                orders[u] = (live["px"], live["pz"], MOVE)
        self.live = live
        self.active += 1
        self.gathering += 0 if live["committed"] else 1
        sent_m = float(sum(um[j] for j in team))
        worst_t = max([r[1] for r in add], default=0.0)
        forces = {int(fidx[j]) for j in team}
        phase = ("committed (%s)" % live["why"] if live["committed"] else
                 "gathering at %.0f,%.0f, %.0f of %.0f there" % (live["px"], live["pz"], gathered, need))
        line = ("breach: %s %.0f metal at %.0f,%.0f (ours meeting it %.0f); %s; sent %d units from %d forces, "
                "%.0f metal (%.2fx; each %s), slowest new arrives in %.0f s" % (
                    "bare" if m > met else "met", m, gx, gz, met, phase, len(team), len(forces), sent_m, sent_m / m,
                    "+".join("%.0f" % um[j] for j in team), worst_t))
        return orders, line

    def summary(self, minute):
        return ("minute %d breach: decisions %d, answering %d (gathering %d) | breach s %.0f, bare s %.0f, "
                "bare metal-s %.0f" % (minute, self.decisions, self.active, self.gathering, self.breach_s, self.bare_s,
                                       self.bare_ms))
