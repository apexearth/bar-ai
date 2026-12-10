"""The front as one side sees it, and army strength along it (BARAI_GLAYER input; group-model-design.md (i)).

The front is defined as the Mac's front_cover.py defines it (vendor/workhorse-outbox/front-cover/SPEC.md), so the
measure and the input agree: each side's finished buildings add sqrt(metal) into 256-elmo cells, smoothed with a
Gaussian of sigma 1000; a cell is owned by the side with more influence, none where both are under 1e-3 of the peak;
front points are the midpoints of edges between cells the two sides own; the length axis is their first principal
axis, from the 2nd to the 98th percentile of their projections, cut into S segments.

Only what the side knows: its own and its allies' buildings and army; the enemy's buildings and army from the side's
memory (data.Game._memory, as the balance planes read it; army faded over 60 s).

Orientation: the normal n runs from our building centroid to the enemy's (the mirror of ours when none is remembered);
the length axis is n turned a quarter left, and the principal axis is signed to agree with it. A one-axis mirror of
the map therefore reverses the segment order and the force's position along the front; mirror() does that.
"""
import functools

import numpy as np

CELL = 256.0
SIGMA = 1000.0
TRUNC = 4.0           # scipy.ndimage.gaussian_filter's default
FLOOR = 1e-3
S = 10
FADE_S = 60.0
PAR = 0.1             # |sin| of the angle under which the front counts as running along the normal (orient)
NF_SIDE = 4 * S + 1   # own seat, allies, enemy army per segment (log1p metal / 10, as the enemy tokens); segment has a
#                       front point; front found
NF_FORCE = 2          # the force centre along the front (-1..1 over its length), and across it (+ toward the enemy)


@functools.lru_cache(maxsize=16)
def _kmat(n):
    """(n, n): the 1-D Gaussian with scipy's 'reflect' edges (numpy 'symmetric', repeated past the edge) as a matrix."""
    s = SIGMA / CELL
    r = int(TRUNC * s + 0.5)
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / s) ** 2)
    k /= k.sum()
    q = (np.arange(n)[:, None] + np.arange(-r, r + 1)[None, :]) % (2 * n)
    q = np.where(q >= n, 2 * n - 1 - q, q)
    M = np.zeros((n, n))
    np.add.at(M, (np.repeat(np.arange(n), 2 * r + 1), q.ravel()), np.tile(k, n))
    return M


def _smooth(m):
    """Separable Gaussian as two matrix products (review 12-05: per-row convolutions were ~250 Python calls)."""
    return _kmat(m.shape[0]) @ m @ _kmat(m.shape[1]).T


def influence(x, z, metal, mapx, mapz):
    nx, nz = max(int(np.ceil(mapx / CELL)), 1), max(int(np.ceil(mapz / CELL)), 1)
    m = np.zeros((nz, nx))
    if len(x):
        # a building exactly on a cell line (BAR's 16-elmo build grid puts many there) goes half to each side, so the
        # binning is the same on the mirrored map (flooring sends it one way here and the other way mirrored)
        w = np.sqrt(np.maximum(np.asarray(metal, float), 0))
        gx, gz = np.asarray(x, float) / CELL, np.asarray(z, float) / CELL
        ex, ez = (gx == np.floor(gx)) & (gx > 0), (gz == np.floor(gz)) & (gz > 0)
        for sx in (0, 1):
            for sz in (0, 1):
                share = np.where(ex, 0.5, float(sx == 0)) * np.where(ez, 0.5, float(sz == 0))
                ix = np.clip(np.floor(gx).astype(int) - sx * ex, 0, nx - 1)
                iz = np.clip(np.floor(gz).astype(int) - sz * ez, 0, nz - 1)
                np.add.at(m, (iz, ix), w * share)
    return _smooth(m)


def _centroid(x, z, w):
    w = np.sqrt(np.maximum(np.asarray(w, float), 0))
    if not len(x) or w.sum() <= 0:
        return None
    return np.array([np.dot(x, w), np.dot(z, w)]) / w.sum()


def _normal(co, ce, mapx, mapz):
    """From our centroid toward theirs; if they coincide, from the map centre toward ours (both turn with the map).
    Only with both at the map centre is it the fixed (1, 0), which no flip can follow."""
    for v in (ce - co, co - np.array([mapx / 2, mapz / 2])):
        nv = float(np.linalg.norm(v))
        if nv > 1e-6:
            return v / nv
    return np.array([1.0, 0.0])


def orient(L, n, origin, co):
    """The principal axis signed to lie left of n. Where it runs within PAR of n itself, left of n says little and
    flips with rounding, so the sign comes from which side of the line through our centroid along n the front's centre
    lies (cross(n, origin - co), a quantity that changes sign under a mirror and not under a turn): toward n if left of
    it, against n if right. Both rules reverse the order under one flip and keep it under a half turn."""
    left = np.array([-n[1], n[0]])
    s = float(np.dot(L, left))
    if abs(s) < PAR:
        w = origin - co
        c = float(n[0] * w[1] - n[1] * w[0])
        if abs(c) > 1e-6:
            return L if (np.dot(L, n) >= 0) == (c > 0) else -L
    return L if s >= 0 else -L


def frame(own_b, foe_b, mapx, mapz, own_hint=None):
    """own_b, foe_b: (x, z, metal) of each side's buildings. Returns the front's frame: points (m, 2), the length axis
    L, its origin and range (lo, hi) along L, the normal n toward the enemy, and whether a front was found."""
    io = influence(*own_b, mapx, mapz)
    ie = influence(*foe_b, mapx, mapz)
    peak = max(io.max(), ie.max(), 1e-12)
    owner = np.where(io > ie, 1, np.where(ie > io, 2, 0))
    owner[(io < FLOOR * peak) & (ie < FLOOR * peak)] = 0
    pts = []
    a, b = owner[:, :-1], owner[:, 1:]          # neighbours along x
    iz, ix = np.nonzero(((a == 1) & (b == 2)) | ((a == 2) & (b == 1)))
    pts += [np.stack([(ix + 1) * CELL, (iz + 0.5) * CELL], 1)]
    a, b = owner[:-1, :], owner[1:, :]          # neighbours along z
    iz, ix = np.nonzero(((a == 1) & (b == 2)) | ((a == 2) & (b == 1)))
    pts += [np.stack([(ix + 0.5) * CELL, (iz + 1) * CELL], 1)]
    pts = np.concatenate(pts).astype(float)
    co = _centroid(*own_b)
    if co is None:
        co = np.asarray(own_hint, float) if own_hint is not None else np.array([mapx / 2, mapz / 2])
    ce = _centroid(*foe_b)
    if ce is None:
        ce = np.array([mapx - co[0], mapz - co[1]])
    n = _normal(co, ce, mapx, mapz)
    left = np.array([-n[1], n[0]])
    if len(pts) >= 2:
        origin = pts.mean(0)
        w, v = np.linalg.eigh(np.cov((pts - origin).T))
        L = orient(v[:, int(np.argmax(w))], n, origin, co)
        p = (pts - origin) @ L
        lo, hi = float(np.percentile(p, 2)), float(np.percentile(p, 98))
        known = True
    else:
        origin, L = (co + ce) / 2, left
        corners = np.array([[0, 0], [mapx, 0], [0, mapz], [mapx, mapz]], float)
        p = (corners - origin) @ L
        lo, hi = float(p.min()), float(p.max())
        pts = origin[None, :]
        known = False
    if hi - lo < CELL:
        mid = (hi + lo) / 2
        lo, hi = mid - CELL / 2, mid + CELL / 2
    return {"pts": pts, "L": L, "origin": origin, "lo": lo, "hi": hi, "n": n, "known": known}


def segment(fr, x, z):
    p = (np.stack([np.asarray(x, float), np.asarray(z, float)], -1) - fr["origin"]) @ fr["L"]
    return np.clip(((p - fr["lo"]) / (fr["hi"] - fr["lo"]) * S).astype(int), 0, S - 1)


def side_floats(fr, own_a, ally_a, foe_a):
    """own_a, ally_a, foe_a: (x, z, metal) of the army of our seat, our allies and the enemy (faded)."""
    out = np.zeros(NF_SIDE, np.float32)
    for j, (x, z, m) in enumerate((own_a, ally_a, foe_a)):
        if len(x):
            out[j * S:(j + 1) * S] = np.log1p(np.bincount(segment(fr, x, z), weights=m, minlength=S)[:S]) / 10
    if fr["known"]:
        out[3 * S + np.unique(segment(fr, fr["pts"][:, 0], fr["pts"][:, 1]))] = 1
    out[4 * S] = float(fr["known"])
    return out


def force_floats(fr, cx, cz):
    """(F, 2): along the front, -1..1 over its 2-98% length (clipped at +-1.5); across it, the distance to the nearest
    front point in units of 2,000 elmos (clipped at 2), positive on the enemy side of it."""
    c = np.stack([np.asarray(cx, float), np.asarray(cz, float)], -1)
    out = np.zeros((len(c), NF_FORCE), np.float32)
    if not len(c):
        return out
    mid, half = (fr["hi"] + fr["lo"]) / 2, (fr["hi"] - fr["lo"]) / 2
    out[:, 0] = np.clip(((c - fr["origin"]) @ fr["L"] - mid) / half, -1.5, 1.5)
    if fr["known"]:
        d = c[:, None, :] - fr["pts"][None, :, :]
        k = np.argmin((d * d).sum(-1), 1)
        near = d[np.arange(len(c)), k]
        dist = np.linalg.norm(near, axis=1)
        sign = np.sign(near @ fr["n"])
    else:
        dist = np.abs((c - fr["origin"]) @ fr["n"])
        sign = np.sign((c - fr["origin"]) @ fr["n"])
    out[:, 1] = np.clip(sign * dist / 2000.0, -2, 2)
    return out


def mirror(front, f_front, fx, fz):
    """The inputs of the map mirrored: one flip reverses the order along the front, two (a half turn) do not."""
    if not (bool(fx) ^ bool(fz)):
        return front, f_front
    fr = front.copy()
    for j in range(4):
        fr[j * S:(j + 1) * S] = front[j * S:(j + 1) * S][::-1]
    ff = f_front.copy()
    ff[:, 0] = -ff[:, 0]
    return fr, ff


def example_inputs(g, team, f, ux, uz, force, nf, mem=None):
    """{"front": (NF_SIDE,), "f_front": (nf, NF_FORCE)} for data.Game.example: the side of `team` at frame f; ux, uz
    the token units' positions, force their force index (-1 none)."""
    return from_parts(parts(g, team, f, ux, uz, force, nf, mem), g.mapx, g.mapz)


def from_parts(p, mapx, mapz):
    fr = frame(p["own_b"], p["foe_b"], mapx, mapz, own_hint=p["hint"])
    cx = np.where(p["has"], p["cx"], fr["origin"][0])
    cz = np.where(p["has"], p["cz"], fr["origin"][1])
    return {"front": side_floats(fr, p["own_a"], p["ally_a"], p["foe_a"]), "f_front": force_floats(fr, cx, cz)}


def mirror_parts(p, mapx, mapz, fx, fz):
    """The parts on the map mirrored (review_checks: the inputs computed from a mirrored map equal mirror())."""
    def m(x, z):
        return (mapx - np.asarray(x, float) if fx else np.asarray(x, float),
                mapz - np.asarray(z, float) if fz else np.asarray(z, float))
    out = dict(p)
    for k in ("own_b", "foe_b", "own_a", "ally_a", "foe_a"):
        out[k] = (*m(p[k][0], p[k][1]), p[k][2])
    out["cx"], out["cz"] = m(p["cx"], p["cz"])
    out["hint"] = None if p["hint"] is None else tuple(float(v) for v in m(p["hint"][0], p["hint"][1]))
    return out


def parts(g, team, f, ux, uz, force, nf, mem=None):
    """What the side knows at f: buildings and army as (x, z, metal), and the token forces' centres."""
    ally = g.ally_of[team]
    k = g.allies.index(ally)
    idx = g.rows_at(f)
    u = g.units
    d = g.udef[idx]
    mine = g.ually[idx] == ally
    done = u[idx, 9] >= 1.0
    b = mine & done & (g.ucls[idx] == 0)
    own_b = (u[idx[b], 4], u[idx[b], 5], g.d_metal[d[b]])
    army = mine & done & (g.ucls[idx] == 3) & (g.d_g[d] > 0)
    seat = u[idx, 3].astype(int) == int(team)
    sel = [army & seat, army & ~seat]
    own_a, ally_a = [(u[idx[s], 4], u[idx[s], 5], g.d_metal[d[s]]) for s in sel]
    # mem: (x, z, def, age, static) of _memory(k, f, ally), as example() already holds it; read here only without it
    mx, mz, md, mage, mstatic = mem if mem is not None else g._memory(k, f, ally)[:5]
    if len(md):
        st = mstatic
        foe_b = (mx[st], mz[st], g.d_metal[md[st]])
        a = ~st & (g.d_cls[md] == 3) & (g.d_g[md] > 0)
        foe_a = (mx[a], mz[a], g.d_metal[md[a]] * np.exp(-mage[a] / FADE_S))
    else:
        e = np.zeros(0)
        foe_b = foe_a = (e, e, e)
    hint = (float(np.mean(ux)), float(np.mean(uz))) if len(ux) else None
    force = np.asarray(force)
    cx, cz, has = np.zeros(nf), np.zeros(nf), np.zeros(nf, bool)
    for j in range(nf):
        m = force == j
        if m.any():
            cx[j], cz[j], has[j] = float(np.mean(ux[m])), float(np.mean(uz[m])), True
    return {"own_b": own_b, "foe_b": foe_b, "own_a": own_a, "ally_a": ally_a, "foe_a": foe_a, "hint": hint,
            "cx": cx, "cz": cz, "has": has}
