#!/usr/bin/env python3
"""Multiply-adds per decision of the army model: today's (a transformer over unit tokens) and the group design
(runtime/armynet/group-model-design.md: a shared per-unit encoder, groups pooled, attention across groups only), at a
given count of own and enemy units. Arithmetic only, no model is run.

    python tools/armynet/group_cost.py [--rate 40]

--rate: multiply-adds per second in GMAC, one thread. 40 is fitted to the helper's measured times (serve logs, one
ONNX thread: 1.6M about 13 ms, 4M about 33 ms at the 160-token cap in 4v4 Carrot games, 12-04).
"""
import sys

G, TOK_F, E_F, GRID_CH, EX_F = 64, 83, 53, 31, 14
SIZES = {"1.6M": (128, 32, 3), "4M": (192, 48, 4), "8M": (256, 96, 4)}


def conv(hw, i, o):
    return hw * hw * 9 * i * o


def cnn(d, c):
    return (conv(64, GRID_CH, c) + conv(64, c, c) + conv(32, c, 2 * c) + conv(32, 2 * c, 2 * c)
            + conv(16, 2 * c, d) + 2 * conv(16, d, d) + conv(32, d + 2 * c, 2 * c) + conv(64, 3 * c, c))


def layer(n, d):
    return n * 12 * d * d + 2 * n * n * d   # projections + 4x feed-forward, and attention scores and mixing


def cross(nq, nk, d):
    return (nq + 2 * nk) * d * d + nq * d * d + 2 * nq * nk * d


def today(n, ne, d, c, layers):
    tok = n * ((TOK_F + c) * d + d * d + d * d)            # tok MLP + at_unit
    etok = ne * ((E_F + c) * d + d * d + d * d)
    units = layers * layer(n, d)
    rest = cross(n, 256, d) + cross(n, ne + 1, d) + n * (ne + 1) * d   # map tokens, enemies, target pointer
    cells = n * c * G * G                                   # per-unit place logits (unused in play, still computed)
    forces = n * 2 * d * d * 2                               # member head
    return cnn(d, c) + tok + etok + units + rest + cells + forces


def group(n, ne, d, c, layers, ng, eg):
    unit = n * ((TOK_F + c) * d + d * d)                     # shared unit encoder, reads the map where it stands
    enemy = ne * ((E_F + c) * d + d * d)
    pool = (ng + eg) * ((2 * d + EX_F) * d + d * d)          # mean+max+group stats -> group entry
    groups = layers * layer(ng, d)
    rest = cross(ng, 256, d) + cross(ng, eg + 1, d) + ng * (eg + 1) * d
    heads = ng * 3 * c * G * G                               # cells, goal, judge per group
    member = n * (2 * d * d + d)                             # per unit: its encoding and its group's decision
    return cnn(d, c) + unit + enemy + pool + groups + rest + heads + member


def main(a):
    rate = float(a[a.index("--rate") + 1]) if "--rate" in a else 40.0
    print("ms per decision, one thread at %.0f GMAC/s (enemy units seen = own units, groups 96 own + 96 enemy)" % rate)
    print("%-5s %6s | %10s %10s | %10s %10s" % ("size", "own", "today", "", "groups", ""))
    for s, (d, c, L) in SIZES.items():
        for n in (160, 200, 1000, 2000):
            t = today(n, min(n, 2000), d, c, L)
            g = group(n, min(n, 2000), d, c, L, 96, 96)
            print("%-5s %6d | %7.0f ms %6.2f G | %7.0f ms %6.2f G" % (s, n, t / rate / 1e6, t / 1e9, g / rate / 1e6, g / 1e9))


if __name__ == "__main__":
    main(sys.argv[1:])
