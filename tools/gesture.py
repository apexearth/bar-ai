"""A gesture's line laid out as BAR's own tools do it (docs/gestures.md); native/src/line.cpp the same.

- formation(centre, gap, ang, starts): customformations2 -- one spot per unit, evenly along the line, both ends
  included; units to spots by least total distance (whole-elmo distances, as the widget rounds them).
- build_line(first, step, ang, n): n buildings from the first, step elmos apart on the major axis (BAR's line
  build; the step is a whole number of 16-elmo build squares, examples.build_gap_of).

These place what the model drew; they choose nothing.
"""
import numpy as np
from scipy.optimize import linear_sum_assignment


def nodes(centre, gap, ang, n):
    u = np.array([np.cos(ang), np.sin(ang)])
    half = gap * (n - 1) / 2
    return np.asarray(centre, float) + np.outer(np.linspace(-half, half, n), u)


def dist(starts, spots):
    return np.floor(np.sqrt(((starts[:, None, :] - spots[None, :, :]) ** 2).sum(-1)) + 0.5)


def formation(centre, gap, ang, starts):
    """Each unit's spot ([n, 2], in the units' order) and the total distance (whole elmos)."""
    starts = np.asarray(starts, float)
    spots = nodes(centre, gap, ang, len(starts))
    d = dist(starts, spots)
    r, k = linear_sum_assignment(d)
    out = np.zeros_like(starts)
    out[r] = spots[k]
    return out, float(d[r, k].sum())


def build_grid(first, step, ang, n, rows, across):
    """As BAR lays a rectangle of buildings that is dragged: rows of n, step apart, along the axis nearest to ang, every other
    row backwards; the next row `across` elmos on (its sign: which side), examples.grid_of."""
    c, s = np.cos(ang), np.sin(ang)
    ax = 0 if abs(c) >= abs(s) else 1
    sgn = 1.0 if (c if ax == 0 else s) >= 0 else -1.0
    out = np.zeros((n * rows, 2))
    for i in range(n * rows):
        r, k = divmod(i, n)
        out[i, ax] = first[ax] + sgn * step * (n - 1 - k if r % 2 else k)
        out[i, 1 - ax] = first[1 - ax] + across * r
    return out


def across_of(k):
    """The step to the next row in elmos, signed, from class k (examples.NACROSS)."""
    return 16 * (k // 2 + 1) * (1 if k % 2 else -1)


def build_line(first, step, ang, n):
    """As BAR lays a line of buildings: whole steps along the line's major axis, the other axis following the
    direction, its offsets on the 16-elmo build grid."""
    c, s = np.cos(ang), np.sin(ang)
    major = 0 if abs(c) >= abs(s) else 1
    sgn = np.sign(c if major == 0 else s)
    slope = s / c if major == 0 else c / s
    out = np.zeros((n, 2))
    for k in range(n):
        m = k * step * sgn
        out[k, major] = first[major] + m
        out[k, 1 - major] = first[1 - major] + np.floor(m * slope / 16 + 0.5) * 16
    return out
