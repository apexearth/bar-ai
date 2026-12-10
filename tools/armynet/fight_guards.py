"""Fight guards for serve (--fight-guards; the Fable session 11-28): two rules on the model's orders in the serve layer,
after the Blitz sets showed the model taking fights outnumbered, arriving in ones and twos and leaving fights it is
in. Off by default; with the flag off nothing here runs.

1. COMMIT. An armed unit of ours is in contact when a visible armed enemy is within the longer of the two weapon
   ranges (plus CONTACT_M), or it was hit in the last CONTACT_S (the bridge sends the hits our units take, not the
   shots they fire). Units in contact within FIGHT_LINK of each other are one fight; one with no visible armed enemy
   within FIGHT_R (hit by what it cannot see) holds nobody. The fight is decided when no
   enemy has been within reach of a unit for CONTACT_S (the unit is free again), or when our metal in it is under
   BREAK times the visible armed enemy metal within FIGHT_R of its units (or within that enemy's own reach): then
   all of ours in it break off together
   to our nearest group or building, and hold that order until they get there or BREAK_S passes. Until decided, a new
   order that takes a unit out of its fight (its point beyond FIGHT_R of the enemy there, or an attack on a unit not
   in it) is replaced by a fight order at the enemy's centre; a unit that comes into contact walking elsewhere gets
   that order once.
2. ARRIVE TOGETHER. A force order at a point with believed armed enemy metal within NEAR_R (visible tokens, the
   remembered ones of mobile units weighed by how fresh they are) is let through when the metal arriving within
   WINDOW_S of the force's lead unit (breach.py's window) is at least RATIO times it. Otherwise the force moves to a
   gather point GATHER_D short of the target on its approach and goes, a fight at the target, when the metal within
   GATHER_R of the point reaches RATIO times the enemy then there. If that has not happened in GIVE_UP_S, the target
   is barred to those units for BAR_S and the model's next place for the force is taken instead. A target with no
   armed enemy near (buildings only) is exempt.
3. With fix=True (serve --arrive-fix; the Fable session 11-29, after 9a: against plain G2 the army stood at gather
   points and gave up the middle): a force too weak for its target first takes the nearest target it can beat now,
   by its lead unit's travel time: a remembered enemy building with no armed enemy believed within NEAR_R (beatable
   at once), or an armed group whose believed metal within NEAR_R is at most what arrives together there over RATIO.
   Only when there is none does it gather, and each decision a gather pulls the nearest idle forces of ours (no order,
   at their target or with none; never one in contact or in a breach answer) to its point until the metal there and
   coming meets RATIO times the enemy at its target.
"""
import numpy as np

from breach import GATHER_R, MIN_SPEED, WINDOW_S, groups

FIGHT, MOVE, ATTACK = 16, 10, 20
CONTACT_M = 50.0
CONTACT_S = 10.0
FIGHT_LINK = 600.0
FIGHT_R = 800.0       # the enemy in a fight: what data.py's column 40 counts as the fight around a unit
BREAK = 0.6
BREAK_S = 30.0
ARRIVE_R = 400.0      # a breaking-off unit this close to where it goes has arrived
NEAR_R = 1000.0
RATIO = 1.0
GATHER_D = 1200.0
GIVE_UP_S = 60.0
BAR_S = 60.0
SAME_R = 1000.0       # a target this close to a gathering or barred one is the same target
HOME_R = 1000.0       # break_off "away": a unit this close to one of our buildings is defending it and stays
MOVING = (MOVE, FIGHT, ATTACK, 15)


def enemies(etok, stat_f, mapxz):
    """Armed enemy tokens (a ground weapon): x, z, believed metal, range, visible now, static."""
    b = stat_f
    if not len(etok):
        z = np.zeros(0)
        return z, z, z, z, z.astype(bool), z.astype(bool)
    arm = (etok[:, 13] > 0) & (etok[:, b + 4] <= 0)     # a ground weapon, not an air unit
    ex, ez = etok[arm, b + 8] * mapxz[0], etok[arm, b + 9] * mapxz[1]
    st = etok[arm, b + 15] > 0
    vis = etok[arm, b + 13] > 0
    m = np.expm1(etok[arm, b + 17] * 10.0) * np.where(st | vis, 1.0, etok[arm, b + 12])
    return ex, ez, m, etok[arm, 14] * 1000.0, vis, st


def enemy_buildings(etok, stat_f, mapxz):
    """Every remembered enemy building token, armed or not: x, z."""
    b = stat_f
    if not len(etok):
        return np.zeros(0), np.zeros(0)
    st = etok[:, b + 15] > 0
    return etok[st, b + 8] * mapxz[0], etok[st, b + 9] * mapxz[1]


def parse_out(out):
    """serve's order lines -> {uid: fields}; the first line (the frame header) is kept apart."""
    orders = {}
    for ln in out[1:]:
        p = ln.split(",")
        orders[int(p[0])] = p[1:]
    return orders


class FightGuards:
    def __init__(self, fix=False, break_off="all"):
        """fix: the arrive-together fix (3 above, and a gathering force goes elsewhere only for a target it can beat
        now); break_off (serve --break-off; the Fable session 11-29, after 9c: the commit guard's break-off pulled
        defenders off extractors under raid): "all" as in 1 above, "none" (a unit in a fight stays until no enemy is
        in reach), or "away" (only units more than HOME_R from our own buildings break off; defenders stay)."""
        if break_off not in ("all", "none", "away"):
            raise ValueError("break_off: all, none or away, not %r" % break_off)
        self.fix = fix
        self.break_off = break_off
        self.last_contact = {}   # uid -> frame of its last contact
        self.breakoff = {}       # uid -> (x, z, until frame)
        self.gathers = []        # {uids, tx, tz, px, pz, t0}
        self.bars = []           # (uids, tx, tz, until frame)
        self.n = dict(decisions=0, fights=0, held=0, replaced=0, broke=0, broke_units=0, checked=0, exempt=0, go=0,
                      gather=0, absorbed=0, released=0, gave_up=0, next=0, instead_bldg=0, instead_group=0,
                      pulls=0, pulled_units=0, pulled_m=0.0, stayed_home=0, kept_gathering=0)
        self.lifetimes = []      # seconds each gather lasted, and how it ended
        self.step_n = {}

    # ---- 2. arrive together --------------------------------------------------------------------------------------

    def barred(self, frame, uids, tx, tz):
        us = set(int(u) for u in uids)
        for b_uids, bx, bz, until in self.bars:
            if frame < until and len(us & b_uids) * 2 >= len(us) and np.hypot(tx - bx, tz - bz) <= SAME_R:
                return (bx, bz)
        return None

    def beatable(self, frame, uids, ux, uz, um, sp, tx, tz, en, bld):
        """With fix: the nearest point (by the force's lead travel time) it can beat now, other than (tx, tz): an
        enemy building with no armed enemy believed within NEAR_R, or an armed group it outweighs on arrival.
        Returns (x, z, kind) or None."""
        ex, ez, em = en[0], en[1], en[2]
        cands = []
        if bld is not None:
            for bx, bz in zip(bld[0], bld[1]):
                if np.hypot(bx - tx, bz - tz) <= SAME_R or self.barred(frame, uids, bx, bz) is not None:
                    continue
                if not len(ex) or float(em[(ex - bx) ** 2 + (ez - bz) ** 2 <= NEAR_R ** 2].sum()) <= 0:
                    cands.append((float(bx), float(bz), "bldg"))
        if len(ex):
            for idx in groups(ex, ez):
                m = float(em[idx].sum())
                if m <= 0:
                    continue
                gx, gz = float((ex[idx] * em[idx]).sum() / m), float((ez[idx] * em[idx]).sum() / m)
                if np.hypot(gx - tx, gz - tz) <= SAME_R or self.barred(frame, uids, gx, gz) is not None:
                    continue
                e = float(em[(ex - gx) ** 2 + (ez - gz) ** 2 <= NEAR_R ** 2].sum())
                t = np.hypot(ux - gx, uz - gz) / np.maximum(sp, MIN_SPEED)
                if float(um[t <= t.min() + WINDOW_S].sum()) >= RATIO * e:
                    cands.append((gx, gz, "group"))
        if not cands:
            return None
        lead = lambda c: float((np.hypot(ux - c[0], uz - c[1]) / np.maximum(sp, MIN_SPEED)).min())  # noqa: E731
        return min(cands, key=lead)

    def arrive(self, frame, uids, ux, uz, um, sp, cmd, tx, tz, en, bld=None):
        """One force order (its members' uids, positions, armed metal, speeds, the command and target point; bld the
        remembered enemy buildings, enemy_buildings()). Returns ("pass" | "exempt" | "go" | "next" | "gather" |
        "instead", gather point, barred point or the point taken instead, or None)."""
        if cmd not in MOVING or not len(uids):
            return "pass", None
        self.n["checked"] += 1
        self.step_n["checked"] = self.step_n.get("checked", 0) + 1
        bar = self.barred(frame, uids, tx, tz)
        if bar is not None:
            self.n["next"] += 1
            self.step_n["next"] = self.step_n.get("next", 0) + 1
            return "next", bar
        us = set(int(u) for u in uids)
        for g in self.gathers:
            if len(us & g["uids"]) * 2 >= len(us) and np.hypot(tx - g["tx"], tz - g["tz"]) <= SAME_R:
                g["uids"] |= us
                self.n["absorbed"] += 1
                return "gather", (g["px"], g["pz"])
        ex, ez, em = en[0], en[1], en[2]
        if self.fix and um.sum() > 0:
            # a gathering force sent elsewhere goes only for a target it can beat now (9a: 87% of gathers ended within
            # ~10 s, the model sending their units on before anything gathered)
            for g in self.gathers:
                if len(us & g["uids"]) * 2 < len(us):
                    continue
                e_new = float(em[(ex - tx) ** 2 + (ez - tz) ** 2 <= NEAR_R ** 2].sum()) if len(ex) else 0.0
                if e_new > 0:
                    t_ = np.hypot(ux - tx, uz - tz) / np.maximum(sp, MIN_SPEED)
                    if float(um[t_ <= t_.min() + WINDOW_S].sum()) < RATIO * e_new:
                        self.n["kept_gathering"] += 1
                        return "gather", (g["px"], g["pz"])
                break
        for g in self.gathers:
            g["uids"] -= us       # sent somewhere else: no longer in that gather
        self.gathers = [g for g in self.gathers if g["uids"]]
        e = float(em[(ex - tx) ** 2 + (ez - tz) ** 2 <= NEAR_R ** 2].sum()) if len(ex) else 0.0
        if e <= 0.0 or um.sum() <= 0:
            self.n["exempt"] += 1
            return "exempt", None
        t = np.hypot(ux - tx, uz - tz) / np.maximum(sp, MIN_SPEED)
        together = float(um[t <= t.min() + WINDOW_S].sum())
        if together >= RATIO * e:
            self.n["go"] += 1
            return "go", None
        if self.fix:
            alt = self.beatable(frame, uids, ux, uz, um, sp, tx, tz, en, bld)
            if alt is not None:
                self.n["instead_" + alt[2]] += 1
                self.step_n["instead"] = self.step_n.get("instead", 0) + 1
                return "instead", (alt[0], alt[1])
        cx, cz = float(ux.mean()), float(uz.mean())
        vx, vz = cx - tx, cz - tz
        n = max(float(np.hypot(vx, vz)), 1.0)
        px, pz = tx + vx / n * GATHER_D, tz + vz / n * GATHER_D
        self.gathers.append(dict(uids=us, tx=tx, tz=tz, px=px, pz=pz, t0=frame))
        self.n["gather"] += 1
        self.step_n["gather"] = self.step_n.get("gather", 0) + 1
        return "gather", (px, pz)

    def gather_step(self, frame, pos, en, taken=(), idle=None):
        """Each decision, for every gathering force: go when the metal gathered meets the enemy at the target, give up
        after GIVE_UP_S. pos: {uid: (x, z, armed metal)} of our units now; taken: uids another rule (breach) holds or
        in contact; idle (with fix): [(uid, force, x, z, armed metal)] of our idle units, the ones a gather may pull.
        Returns {uid: (x, z, cmd)}."""
        orders = {}
        ex, ez, em = en[0], en[1], en[2]
        keep = []
        free = [r for r in (idle or ()) if r[0] not in taken and r[0] not in self.gathering() and r[4] > 0]
        for g in self.gathers:
            g["uids"] = {u for u in g["uids"] if u in pos and u not in taken}
            if not g["uids"]:
                continue
            e = float(em[(ex - g["tx"]) ** 2 + (ez - g["tz"]) ** 2 <= NEAR_R ** 2].sum()) if len(ex) else 0.0
            there = sum(pos[u][2] for u in g["uids"] if np.hypot(pos[u][0] - g["px"], pos[u][1] - g["pz"]) <= GATHER_R)
            if there >= RATIO * e:
                for u in g["uids"]:
                    orders[u] = (g["tx"], g["tz"], FIGHT)
                self.n["released"] += 1
                self.lifetimes.append(((frame - g["t0"]) / 30.0, "released"))
                continue
            if frame - g["t0"] > GIVE_UP_S * 30:
                self.bars.append((set(g["uids"]), g["tx"], g["tz"], frame + BAR_S * 30))
                self.n["gave_up"] += 1
                self.lifetimes.append(((frame - g["t0"]) / 30.0, "gave up"))
                continue
            if self.fix and free:
                # pull the nearest idle forces, whole, until the metal there and coming meets the need
                need = RATIO * e - sum(pos[u][2] for u in g["uids"])
                by_f = {}
                for r in free:
                    by_f.setdefault(r[1], []).append(r)
                order = sorted(by_f.values(), key=lambda rs: float(np.hypot(np.mean([r[2] for r in rs]) - g["px"],
                                                                          np.mean([r[3] for r in rs]) - g["pz"])))
                for rs in order:
                    if need <= 0:
                        break
                    for r in rs:
                        g["uids"].add(r[0])
                        orders[r[0]] = (g["px"], g["pz"], MOVE)
                        need -= r[4]
                        self.n["pulled_units"] += 1
                        self.n["pulled_m"] += r[4]
                    self.n["pulls"] += 1
                    self.step_n["pulls"] = self.step_n.get("pulls", 0) + 1
                    pulled = {r[0] for r in rs}
                    free = [r for r in free if r[0] not in pulled]
            keep.append(g)
        self.gathers = keep
        self.bars = [b for b in self.bars if frame < b[3]]
        return orders

    def gathering(self):
        return {u for g in self.gathers for u in g["uids"]}

    # ---- 1. commit ------------------------------------------------------------------------------------------------

    def commit(self, frame, uids, ux, uz, um, urng, tgt, kept, en, hit_uids, orders, foe_pos, buildings):
        """uids/ux/uz/um/urng: our units (armed metal 0 for the unarmed); tgt: (has target, x, z) of each unit's
        standing order; en: enemies(); hit_uids: our units hit in the last CONTACT_S; orders: {uid: fields} this
        decision's orders, changed in place; foe_pos: {enemy unit id: (x, z)} of the visible ones; buildings:
        [(x, z)] of ours."""
        ex, ez, em, erng, vis = en[0], en[1], en[2], en[3], en[4]
        ve = np.nonzero(vis)[0]
        n_u = len(uids)
        armed = (um > 0) & ~kept
        contact = np.zeros(n_u, bool)
        if len(ve):
            d = np.hypot(ux[:, None] - ex[ve][None], uz[:, None] - ez[ve][None])
            contact = (d <= np.maximum(urng[:, None], erng[ve][None]) + CONTACT_M).any(1)
        contact |= np.isin(uids, list(hit_uids))
        contact &= armed
        was = {int(u) for u in uids if frame - self.last_contact.get(int(u), -10 ** 9) <= CONTACT_S * 30}
        for j in np.nonzero(contact)[0]:
            if int(uids[j]) not in self.breakoff:
                self.last_contact[int(uids[j])] = frame
        # breaking off: hold the order until there
        for j, u in enumerate(uids):
            u = int(u)
            b = self.breakoff.get(u)
            if b is None:
                continue
            if frame >= b[2] or np.hypot(ux[j] - b[0], uz[j] - b[1]) <= ARRIVE_R:
                del self.breakoff[u]
                continue
            o = orders.get(u)
            if o is not None or not tgt[0][j] or np.hypot(tgt[1][j] - b[0], tgt[2][j] - b[1]) > ARRIVE_R:
                orders[u] = [str(MOVE), "%.0f" % b[0], "%.0f" % b[1]]
        held = np.array([armed[j] and int(u) not in self.breakoff
                         and frame - self.last_contact.get(int(u), -10 ** 9) <= CONTACT_S * 30
                         for j, u in enumerate(uids)], bool)
        hj = np.nonzero(held)[0]
        st = dict(fights=0, held=0, replaced=0, broke=0, broke_units=0, stayed_home=0)
        if not len(hj):
            self.step_n.update(st)
            return
        free = np.nonzero(armed & ~held)[0]
        own = [(float(ux[free[g]].mean()), float(uz[free[g]].mean())) for g in groups(ux[free], uz[free])]
        for fg in groups(ux[hj], uz[hj], FIGHT_LINK):
            mem = hj[fg]
            st["fights"] += 1
            st["held"] += len(mem)
            near = np.zeros(len(ex), bool)
            if len(ve):
                dd = np.hypot(ux[mem][:, None] - ex[ve][None], uz[mem][:, None] - ez[ve][None])
                near[ve[(dd <= np.maximum(FIGHT_R, erng[ve] + CONTACT_M)[None]).any(0)]] = True
            ours = float(um[mem].sum())
            theirs = float(em[near].sum())
            if theirs <= 0:
                continue      # hit by what we cannot see: no fight to hold them in
            fx, fz = float(ux[mem].mean()), float(uz[mem].mean())
            cx = float((ex[near] * em[near]).sum() / theirs)
            cz = float((ez[near] * em[near]).sum() / theirs)
            if ours < BREAK * theirs and self.break_off != "none":
                leave = mem
                if self.break_off == "away" and len(buildings):
                    bx_ = np.array([p[0] for p in buildings], np.float64)
                    bz_ = np.array([p[1] for p in buildings], np.float64)
                    home = np.array([bool((np.hypot(bx_ - ux[j], bz_ - uz[j]) <= HOME_R).any()) for j in mem])
                    leave = mem[~home]
                    st["stayed_home"] = st.get("stayed_home", 0) + int(home.sum())
                cands = [p for p in own + list(buildings) if np.hypot(p[0] - cx, p[1] - cz) > FIGHT_R]
                if len(leave) and cands:
                    dx, dz = min(cands, key=lambda p: np.hypot(p[0] - fx, p[1] - fz))
                    st["broke"] += 1
                    st["broke_units"] += len(leave)
                    st.setdefault("broke_ids", []).extend(int(uids[j]) for j in leave)
                    for j in leave:
                        u = int(uids[j])
                        self.breakoff[u] = (float(dx), float(dz), frame + BREAK_S * 30)
                        self.last_contact.pop(u, None)
                        orders[u] = [str(MOVE), "%.0f" % dx, "%.0f" % dz]
                    mem = np.setdiff1d(mem, leave)
                    if not len(mem):
                        continue
                elif not cands:
                    continue
            st.setdefault("held_ids", []).extend(int(uids[j]) for j in mem)
            for j in mem:
                u = int(uids[j])
                o = orders.get(u)
                if o is None:
                    if u not in was and tgt[0][j] and np.hypot(tgt[1][j] - cx, tgt[2][j] - cz) > FIGHT_R:
                        orders[u] = [str(FIGHT), "%.0f" % cx, "%.0f" % cz]
                        st["replaced"] += 1
                    continue
                c = int(o[0])
                if c == -1:
                    continue
                if c == ATTACK and len(o) == 2:
                    p = foe_pos.get(int(o[1]))
                    if p is not None and np.hypot(p[0] - cx, p[1] - cz) <= FIGHT_R:
                        continue
                elif len(o) >= 3 and np.hypot(float(o[1]) - cx, float(o[2]) - cz) <= FIGHT_R:
                    continue
                orders[u] = [str(FIGHT), "%.0f" % cx, "%.0f" % cz]
                st["replaced"] += 1
        self.step_n.update(st)
        for k in ("fights", "held", "replaced", "broke", "broke_units", "stayed_home"):
            self.n[k] += st[k]

    # ---- logs -----------------------------------------------------------------------------------------------------

    def line(self):
        s = self.step_n
        self.n["decisions"] += 1
        out = ("fight-guards: commit %d fights, %d units held, %d orders replaced, broke off %d fights (%d units), "
               "%d breaking off | arrive: %d checked, %d held to gather, %d next target, %d gathering (%d units)" % (
                   s.get("fights", 0), s.get("held", 0), s.get("replaced", 0), s.get("broke", 0),
                   s.get("broke_units", 0), len(self.breakoff), s.get("checked", 0), s.get("gather", 0),
                   s.get("next", 0), len(self.gathers), len(self.gathering())))
        if self.fix:
            out += " | fix: %d instead, %d pulls" % (s.get("instead", 0), s.get("pulls", 0))
        if self.gathers:
            out += " | gathers at %s" % " ".join("%.0f,%.0f:%d" % (g["px"], g["pz"], len(g["uids"]))
                                                for g in self.gathers)
            out += " | gathering ids %s" % " ".join(str(u) for u in sorted(self.gathering()))
        if s.get("held_ids"):
            out += " | held ids %s" % " ".join(str(u) for u in s["held_ids"])
        if s.get("broke_ids"):
            out += " | broke off ids %s" % " ".join(str(u) for u in s["broke_ids"])
        self.step_n = {}
        return out

    def summary(self, minute):
        n = self.n
        return ("minute %d fight-guards: decisions %d | commit: fight-steps %d, unit-steps held %d, orders replaced %d, "
                "broke off %d (%d units) | arrive: force orders checked %d, exempt %d, went %d, held to gather %d "
                "(absorbed %d), released %d, gave up %d, next target %d" % (
                    minute, n["decisions"], n["fights"], n["held"], n["replaced"], n["broke"], n["broke_units"],
                    n["checked"], n["exempt"], n["go"], n["gather"], n["absorbed"], n["released"], n["gave_up"],
                    n["next"])) + (self.fix_summary() if self.fix else "") + (
            " | break-off %s, units kept in a losing fight near our buildings %d" % (self.break_off, n["stayed_home"])
            if self.break_off != "all" else "")

    def fix_summary(self):
        n, lt = self.n, self.lifetimes
        rel = [t for t, k in lt if k == "released"]
        gup = [t for t, k in lt if k == "gave up"]
        return (" | fix: instead of gathering, a building %d, a weaker group %d; pulls %d (%d units, %.0f m); kept "
                "gathering against an order elsewhere %d; gather lasted mean %s s released, %s s gave up" % (
                    n["instead_bldg"], n["instead_group"], n["pulls"], n["pulled_units"], n["pulled_m"],
                    n["kept_gathering"],
                    "%.0f" % (sum(rel) / len(rel)) if rel else "-", "%.0f" % (sum(gup) / len(gup)) if gup else "-"))
