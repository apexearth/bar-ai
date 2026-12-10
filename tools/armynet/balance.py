"""Army balance around a place, as the side sees it (Fable 12-03: the skill is in where a force is sent; the target
choice must see the balance there). New inputs, not yet wired into data.example or serve.

At frame f for a side (team's allyteam), around a point or every grid cell centre, within R = 1,000:
    en      enemy army and air metal, in sight now or remembered (data.Game._memory: the same view the grids use;
            remembered movers fade as channel 10 does, exp(-age / 60))
    own     our side's finished army and air metal now (allies included)
    arrive  our side's finished army and air metal that can be within R within ARRIVE_S (30 s): distance to the
            point minus R, over the unit's speed, <= 30 s (those already within R included)
Inputs are log1p of each (planes (3, G, G) for the cells, 3 floats at a point such as the stand head's S).
"""
import numpy as np

R = 1000.0
ARRIVE_S = 10.0  # predict_balance.py 12-03: own now and 10 s predict the realised balance best; 30 s is too hopeful
FIGHTERS = (3, 4)


def view(g, team, f):
    """Our and the enemy's army units as this side knows them at f: (ox, oz, om, ospeed), (ex, ez, em)."""
    ally = g.ally_of[team]
    k = g.allies.index(ally)
    idx = g.rows_at(f)
    u = g.units
    d = g.udef[idx]
    sel = (g.ually[idx] == ally) & np.isin(g.ucls[idx], FIGHTERS) & (u[idx, 9] >= 1.0)
    own = (u[idx[sel], 4], u[idx[sel], 5], g.d_metal[d[sel]], g.d_speed[d[sel]])
    mx, mz, md, mage, mstatic, _, _ = g._memory(k, f, ally)
    if len(md):
        army = np.isin(g.d_cls[md], FIGHTERS) & ~mstatic
        w = np.exp(-mage[army] / 60.0)
        en = (mx[army], mz[army], g.d_metal[md[army]] * w)
    else:
        e = np.zeros(0)
        en = (e, e, e)
    return own, en


def _sums(px, pz, own, en):
    ox, oz, om, osp = own
    ex, ez, em = en
    dx = px[:, None] - ox[None, :]
    dz = pz[:, None] - oz[None, :]
    do = np.sqrt(dx * dx + dz * dz)
    o = (om[None, :] * (do <= R)).sum(1)
    a = (om[None, :] * ((do - R) <= np.maximum(osp, 1.0)[None, :] * ARRIVE_S)).sum(1)
    if len(ex):
        de2 = (px[:, None] - ex[None, :]) ** 2 + (pz[:, None] - ez[None, :]) ** 2
        e = (em[None, :] * (de2 <= R * R)).sum(1)
    else:
        e = np.zeros(len(px))
    return e, o, a


def planes(g, team, f, G):
    """(3, G, G) float32: log1p of en, own, arrive around each cell centre (row z, column x, as the grids)."""
    cx, cz = np.meshgrid((np.arange(G) + 0.5) / G * g.mapx, (np.arange(G) + 0.5) / G * g.mapz)
    own, en = view(g, team, f)
    e, o, a = _sums(cx.ravel(), cz.ravel(), own, en)
    return np.log1p(np.stack([e, o, a]).reshape(3, G, G)).astype(np.float32)


def _scatter(x, z, w, r, cx, cz, G):
    """For units at (x, z) with metal w and reach r (per unit), the (G * G) sum over units of w at every cell centre
    within r: each unit visits only the cells in the box around its reach, the distance test as _sums makes it."""
    out = np.zeros(G * G)
    if not len(x):
        return out
    kx = np.ceil(r / cx).astype(np.int64) + 1
    kz = np.ceil(r / cz).astype(np.int64) + 1
    ci = np.clip((z / cz).astype(np.int64), 0, G - 1)
    cj = np.clip((x / cx).astype(np.int64), 0, G - 1)
    # the box's rows and columns apart (L9: 280k box cells a call late): the same per-cell sum, test and order
    for key in np.unique(np.stack([kx, kz], 1), axis=0):
        s = (kx == key[0]) & (kz == key[1])
        i = ci[s][:, None] + np.arange(-key[1], key[1] + 1)[None, :]      # (n, h)
        j = cj[s][:, None] + np.arange(-key[0], key[0] + 1)[None, :]      # (n, w)
        dx = (j + 0.5) * cx - x[s][:, None]
        dz = (i + 0.5) * cz - z[s][:, None]
        rs = r[s][:, None]
        # a row or column whose own distance is past r fails the full test (a non-negative term only raises a correctly
        # rounded sqrt): the box shrinks to the span some unit can reach, the sum's order unchanged
        rows = np.flatnonzero((np.sqrt(dz * dz) <= rs).any(0))
        cols = np.flatnonzero((np.sqrt(dx * dx) <= rs).any(0))
        if not len(rows) or not len(cols):
            continue
        i, dz = i[:, rows[0]:rows[-1] + 1], dz[:, rows[0]:rows[-1] + 1]
        j, dx = j[:, cols[0]:cols[-1] + 1], dx[:, cols[0]:cols[-1] + 1]
        ok = (np.sqrt((dz * dz)[:, :, None] + (dx * dx)[:, None, :]) <= r[s][:, None, None])
        ok &= ((i >= 0) & (i < G))[:, :, None] & ((j >= 0) & (j < G))[:, None, :]
        # every box cell to bincount, the failing ones into a spare bin G*G that is dropped: each kept cell gets the
        # same terms in the same order as the nonzero-and-gather form, without it
        idx = np.where(ok, (i * G)[:, :, None] + j[:, None, :], G * G)
        out += np.bincount(idx.ravel(), np.broadcast_to(w[s][:, None, None], idx.shape).ravel(), G * G + 1)[:G * G]
    return out


def planes_local(g, team, f, G):
    """planes(), the same sums, at a cost that grows with the units rather than units x cells."""
    cx, cz = g.mapx / G, g.mapz / G
    own, en = view(g, team, f)
    ox, oz, om, osp = own
    ex, ez, em = en
    e = _scatter(ex, ez, em, np.full(len(ex), R), cx, cz, G)
    o = _scatter(ox, oz, om, np.full(len(ox), R), cx, cz, G)
    a = _scatter(ox, oz, om, R + np.maximum(osp, 1.0) * ARRIVE_S, cx, cz, G)
    return np.log1p(np.stack([e, o, a]).reshape(3, G, G)).astype(np.float32)


def at_point(g, team, f, x, z):
    """3 floats: log1p of en, own, arrive around (x, z)."""
    own, en = view(g, team, f)
    e, o, a = _sums(np.array([x], float), np.array([z], float), own, en)
    return np.log1p(np.array([e[0], o[0], a[0]], np.float32))


ARRIVE_VARIANTS = (0, 10, 20, 30)
FADE_VARIANTS = ("seen", 30, 60, 120, "flat")


def variants(g, team, f, px, pz):
    """For the predictor check: {"own_<s>": metal within R now (0) or able to be within R in s seconds,
    "en_<fade>": enemy army within R, seen now only, faded exp(-age / fade), or remembered unfaded}."""
    px, pz = np.asarray(px, float), np.asarray(pz, float)
    ally = g.ally_of[team]
    k = g.allies.index(ally)
    idx = g.rows_at(f)
    u = g.units
    d = g.udef[idx]
    sel = (g.ually[idx] == ally) & np.isin(g.ucls[idx], FIGHTERS) & (u[idx, 9] >= 1.0)
    ox, oz, om, osp = u[idx[sel], 4], u[idx[sel], 5], g.d_metal[d[sel]], np.maximum(g.d_speed[d[sel]], 1.0)
    do = np.sqrt((px[:, None] - ox[None, :]) ** 2 + (pz[:, None] - oz[None, :]) ** 2)
    out = {}
    for s in ARRIVE_VARIANTS:
        out["own_%d" % s] = (om[None, :] * ((do - R) <= osp[None, :] * s)).sum(1)
    mx, mz, md, mage, mstatic, _, _ = g._memory(k, f, ally)
    army = np.isin(g.d_cls[md], FIGHTERS) & ~mstatic if len(md) else np.zeros(0, bool)
    mx, mz, mage, mm = mx[army], mz[army], mage[army], g.d_metal[md[army]] if len(md) else np.zeros(0)
    inr = ((px[:, None] - mx[None, :]) ** 2 + (pz[:, None] - mz[None, :]) ** 2) <= R * R
    for fd in FADE_VARIANTS:
        if fd == "seen":
            w = (mage <= 1.0).astype(float)
        elif fd == "flat":
            w = np.ones(len(mage))
        else:
            w = np.exp(-mage / float(fd))
        out["en_%s" % fd] = (inr * (mm * w)[None, :]).sum(1)
    return out


def raw(g, team, f, px, pz):
    """Unlogged en, own, arrive at the given points (for probes)."""
    own, en = view(g, team, f)
    return _sums(np.asarray(px, float), np.asarray(pz, float), own, en)
