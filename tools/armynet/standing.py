"""The force's standing order (Fable 12-03): one definition for training and serve.

A force's standing order is read from its members' unit tokens (data.example / serve build them the same way):
    has      token col 21: the unit has an engine command target; cols 22-23: its offset from the unit / 2000
    kind     token cols 15-20: the unit's current command slot (data.CMD_SLOTS, one-hot)
    S        the mean of the members' targets (members with a target only)
block() returns the head's input block, NEX floats:
    0      share of members with a target
    1, 2   S minus the members' centroid, x and z, / 2000 (0 without S)
    3      spread: RMS distance of the members' targets from S, / 2000
    4-9    mean command slot of the members with a target
    10     1 if the force has a standing order (S), else 0
    11     seconds since the latest order to any member, capped at 120, / 60 (2.0 when none is known)
    12     log1p(members) / 3
    13     contact: 1 if a member has an enemy army unit in sight within 600 (data.Game._contact)
Read-out (Fable 12-03): keep -> no new order; adjust -> the trunk's force cells renormalised inside ADJ_R of S;
new -> the trunk's force cells as they are.
"""
import numpy as np

NEX = 14
KEEP_R = 300.0
ADJ_R = 2000.0
SINCE_CAP = 120.0
CLASSES = ("keep", "adjust", "new")
CLASSES4 = ("none", "keep", "adjust", "new")


def block(tok, mem, mapx, mapz, since_s, contact):
    """tok: (n, TOKEN_F) unit tokens; mem: indices of the force's members; since_s: seconds since the latest order to
    any member (None if unknown); contact: bool. Returns (ex, S) with S = (x, z) or None."""
    ex = np.zeros(NEX, np.float32)
    mem = np.asarray(mem)
    ux, uz = tok[mem, 10] * mapx, tok[mem, 11] * mapz
    has = tok[mem, 21] > 0.5
    ex[0] = has.mean() if len(mem) else 0.0
    ex[11] = min(since_s, SINCE_CAP) / 60.0 if since_s is not None else SINCE_CAP / 60.0
    ex[12] = np.log1p(len(mem)) / 3
    ex[13] = float(contact)
    if not has.any():
        return ex, None
    tx = ux[has] + tok[mem[has], 22] * 2000
    tz = uz[has] + tok[mem[has], 23] * 2000
    sx, sz = float(tx.mean()), float(tz.mean())
    ex[1], ex[2] = (sx - float(ux.mean())) / 2000, (sz - float(uz.mean())) / 2000
    ex[3] = float(np.sqrt(((tx - sx) ** 2 + (tz - sz) ** 2).mean())) / 2000
    ex[4:10] = tok[mem[has], 15:21].mean(0)
    ex[10] = 1.0
    return ex, (sx, sz)


def label(S, nx, nz):
    """Three-way label of a click landing at (nx, nz): 0 keep, 1 adjust, 2 new."""
    if S is None:
        return 2
    d = float(np.hypot(nx - S[0], nz - S[1]))
    return 0 if d <= KEEP_R else 1 if d <= ADJ_R else 2


def cell_centres(G, mapx, mapz):
    cx, cz = np.meshgrid((np.arange(G) + 0.5) / G * mapx, (np.arange(G) + 0.5) / G * mapz)
    return cx.ravel(), cz.ravel()


def renorm(p, S, CX, CZ, r=ADJ_R):
    """The force's cell distribution p (G*G) restricted to cells whose centre lies within r of S, renormalised (the
    nearest cell alone if none does)."""
    d2 = (CX - S[0]) ** 2 + (CZ - S[1]) ** 2
    s = d2 <= r * r
    if not s.any():
        s[int(np.argmin(d2))] = True
    q = np.where(s, p, 0.0)
    t = q.sum()
    return q / t if t > 0 else s / s.sum()
