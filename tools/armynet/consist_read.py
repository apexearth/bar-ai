#!/usr/bin/env python3
"""Read an ARMYNET_CONSIST_LOG (parity --consist): for forces clicked again while holding a standing move or fight
target, how much the model's own answer agrees with that target, and how much of it survives the read-out.

    python tools/armynet/consist_read.py <consist.txt> [...]

Columns: frame force why members cmd mass300 argmax_d issued_d cell_d region argmax_region cell_is_argmax kind shape p
(1) mass300: the model's cell probability within 300 elmos of the standing target; (2) the argmax cell within 300;
(3) the order issued (members' mean point) within 300; also the chosen cell within 300, and where (2) and (3) part:
the region draw left the argmax's region, or the shape spread the members, or the offset moved the point.
"""
import sys
from collections import defaultdict


def main(paths):
    rows = defaultdict(list)
    for p in paths:
        for ln in open(p):
            v = ln.split()
            if len(v) < 15:
                continue
            rows[(v[2], v[4])].append(v)
    print("%-14s %-5s %4s %8s %8s %8s %8s %8s %8s" % ("why", "cmd", "n", "(1)mass", "(2)argmx", "(3)issue", "cell<300",
                                                       "reg!=amx", "spread"))
    for (why, cmd), rs in sorted(rows.items()):
        n = len(rs)
        mass = sum(float(r[5]) for r in rs) / n
        am = sum(float(r[6]) <= 300 for r in rs) / n
        iss = sum(float(r[7]) <= 300 for r in rs) / n
        cell = sum(float(r[8]) <= 300 for r in rs) / n
        reg = sum(r[9] != r[10] for r in rs) / n
        spread = sum(r[13] != "0" for r in rs) / n
        print("%-14s %-5s %4d %8.2f %7.0f%% %7.0f%% %7.0f%% %7.0f%% %7.0f%%" % (why, cmd, n, mass, 100 * am, 100 * iss,
                                                                           100 * cell, 100 * reg, 100 * spread))
        both = [r for r in rs if float(r[6]) <= 300]
        if both:
            lost = [r for r in both if float(r[7]) > 300]
            parts = defaultdict(int)
            for r in lost:
                parts["region draw left the argmax region" if r[9] != r[10] else
                      "cell not the argmax" if r[11] == "0" else
                      "spread/offset moved the point" if float(r[8]) <= 300 else "other"] += 1
            print("    argmax within 300 in %d; of those the issued order was not in %d: %s" % (
                len(both), len(lost), ", ".join("%s %d" % kv for kv in sorted(parts.items())) or "-"))


if __name__ == "__main__":
    main(sys.argv[1:])
