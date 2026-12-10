"""Fight, not walk, on our own ground (serve --home-fight; the Fable session 11-29). In the plain-G2 mirror, of our
armed units within 1,000 of an extractor that died, half were aimed at it, and 96% of all their orders were plain
moves: a move carries a unit to the point without making it engage the raiders there. Off by default.

A raider is a visible armed enemy within HOME_R of one of our buildings. Each decision:
1. A new move order of ours whose point lies within reach of a raider (the longer of its range and the unit's own,
   plus MARGIN) becomes a fight order to the same point.
2. A unit of ours on a standing move order (and none new this decision) that comes within its own weapon range (plus
   MARGIN) of a raider gets a fight order to the point it was moving to, so units passing through raiders engage.
"""
import numpy as np

MOVE, FIGHT = 10, 16
HOME_R = 1000.0
MARGIN = 50.0


class HomeFight:
    def __init__(self):
        self.n = dict(decisions=0, new_orders=0, passing=0)
        self.last = (0, 0, 0)

    def apply(self, uids, ux, uz, urng, standing, en, buildings, orders):
        """uids/ux/uz/urng: our units (range 0 for the unarmed); standing: (moving, tx, tz) per unit, its standing
        order a move and that move's point; en: fight_guards.enemies(); buildings: [(x, z)] of ours; orders: {uid:
        fields} this decision's orders, changed in place. Returns (raiders, new moves turned, passing units)."""
        self.n["decisions"] += 1
        ex, ez, _em, erng, vis = en[0], en[1], en[2], en[3], en[4]
        if not len(ex) or not len(buildings):
            self.last = (0, 0, 0)
            return self.last
        bx = np.array([p[0] for p in buildings], np.float64)
        bz = np.array([p[1] for p in buildings], np.float64)
        raid = vis & np.array([bool((np.hypot(bx - x, bz - z) <= HOME_R).any()) for x, z in zip(ex, ez)], bool)
        if not raid.any():
            self.last = (0, 0, 0)
            return self.last
        rx, rz, rr = ex[raid], ez[raid], erng[raid]
        pos = {int(u): j for j, u in enumerate(uids)}
        turned = passing = 0
        for u, o in orders.items():
            j = pos.get(int(u))
            if j is None or urng[j] <= 0 or len(o) < 3 or int(o[0]) != MOVE:
                continue
            px, pz = float(o[1]), float(o[2])
            if (np.hypot(rx - px, rz - pz) <= np.maximum(rr, urng[j]) + MARGIN).any():
                o[0] = str(FIGHT)
                turned += 1
        for j, u in enumerate(uids):
            if int(u) in orders or urng[j] <= 0 or not standing[0][j]:
                continue
            if (np.hypot(rx - ux[j], rz - uz[j]) <= urng[j] + MARGIN).any():
                orders[int(u)] = [str(FIGHT), "%.0f" % standing[1][j], "%.0f" % standing[2][j]]
                passing += 1
        self.n["new_orders"] += turned
        self.n["passing"] += passing
        self.last = (int(raid.sum()), turned, passing)
        return self.last

    def line(self):
        return "home-fight: %d raiders on our ground, %d move orders turned to fights, %d moving units engaged" % (
            self.last)

    def summary(self, minute):
        n = self.n
        return "minute %d home-fight: decisions %d, move orders turned %d, moving units engaged %d" % (
            minute, n["decisions"], n["new_orders"], n["passing"])
