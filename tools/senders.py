"""Who sent each order of a recording, from its replay file (12-22, results/opening/2026-12-22-order-mechanisms.md).

    python tools/senders.py <list of view names> [--redo]     one file per game in G:/bar-ai-archive/senders

A replay file holds each order as it left a player's computer. src, one per order row of the view:
    11  given to the selection: the player's hand (or a widget acting on the whole selection)
    14, 15  a widget's orders unit by unit: drawn lines and split builds, but also widgets acting on their own
    0   no such order left any computer: the game or the engine gave it
opt: the order's whole option byte (-1 without one); bit 8 is the "internal" mark widgets set on orders of their own.
hidden: orders the game's scripts take out before the recorder hears them (set target, build priority, cloak), and
area attacks as drawn (recorded only as single attacks): [frame, uid, cmd, src, opt, params, p0..p3]."""
import gzip
import os
import struct
import sys
from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

import examples as ex

OUT = Path("G:/bar-ai-archive/senders")
REPLAYS = "G:/bar-ai-archive/public-replays"
HIDDEN = (34922, 34923, 34924, 34925, 34571, 37382)     # set target (4), build priority, cloak
ATTACK = 20


def demo_files():
    return {f[:-5]: os.path.join(p, f) for d in ("C:/Users/apexe/AppData/Local/Programs/Beyond-All-Reason/data/demos", "G:/bar-ai-archive/his-games", "G:/bar-ai-archive/mpgames", "G:/bar-ai-archive/for-mac/eco", REPLAYS) for p, _, fs in os.walk(d) for f in fs if f.endswith(".sdfz")}


def packets(path):
    """[(frame, src, units, cmd, opt, params)] and how many packets could not be read."""
    b = gzip.open(path).read()
    hs, = struct.unpack_from("<i", b, 20)
    ss, ds = struct.unpack_from("<ii", b, 16 + 8 + 256 + 16 + 8)
    o = hs + ss
    end = len(b) if ds <= 0 else min(len(b), o + ds)
    frame, sel, out, bad = -1, {}, [], 0
    while o + 8 <= end:
        _, n = struct.unpack_from("<fi", b, o)
        d = b[o + 8:o + 8 + n]
        o += 8 + n
        if not d:
            continue
        k = d[0]
        try:
            if k == 1:
                frame, = struct.unpack_from("<i", d, 1)
            elif k == 2:
                frame += 1
            elif k == 12:
                sel[d[3]] = struct.unpack_from("<%dh" % ((n - 4) // 2), d, 4)
            elif k == 11 and n >= 17:
                c, _, op, m = struct.unpack_from("<iiBI", d, 4)
                out.append((frame, 11, sel.get(d[3], ()), c, op, struct.unpack_from("<%df" % m, d, 17)))
            elif k == 14:
                _, _, _, u, c, _, op, m = struct.unpack_from("<BBBhiiBI", d, 3)
                out.append((frame, 14, (u,), c, op, struct.unpack_from("<%df" % m, d, 21)))
            elif k == 15:
                _, _, pair, sc, so, sp, nu = struct.unpack_from("<BBBIBHH", d, 3)
                q = 15
                us = struct.unpack_from("<%dh" % nu, d, q)
                q += 2 * nu
                nc, = struct.unpack_from("<H", d, q)
                q += 2
                cs = []
                for _ in range(nc):
                    c, op, m = sc, so, sp
                    if sc == 0:
                        c, = struct.unpack_from("<I", d, q)
                        q += 4
                    if so == 0xFF:
                        op = d[q]
                        q += 1
                    if sp == 0xFFFF:
                        m, = struct.unpack_from("<H", d, q)
                        q += 2
                    cs.append((c - (1 << 32) if c >= 1 << 31 else c, op, struct.unpack_from("<%df" % m, d, q)))
                    q += 4 * m
                if pair:
                    out += [(frame, 15, (u,), *c) for u, c in zip(us, cs)]
                else:
                    out += [(frame, 15, us, *c) for c in cs]
        except struct.error:
            bad += 1
    return out, bad


def mods(op):
    return (op >> 5 & 1) | (op >> 6 & 1) << 1 | (op >> 7 & 1) << 2 | (op >> 2 & 1) << 3 | (op >> 4 & 1) << 4


def senders(orders, pk):
    """src, opt per order row. A row and its packet have the same frame, unit, command, keys and first value. The
    engine turns some orders to a selection into one per unit with values of its own (area attacks into single ones, a
    group's fight or move into places side by side): those rows take the order of that frame, unit and command."""
    idx = defaultdict(list)
    for f, src, us, c, op, ps in pk:
        for u in us:
            idx[(f, u & 0xFFFF, c)].append([src, op, ps, False])
    src, opt = np.zeros(len(orders), np.int16), np.full(len(orders), -1, np.int16)
    for i, r in enumerate(orders):
        for e in idx.get((int(r[0]), int(r[2]) & 0xFFFF, int(r[4])), ()):
            if e[3] or mods(e[1]) != int(r[5]) or len(e[2]) != int(r[16]) or (e[2] and abs(e[2][0] - r[8]) > 1.5):
                continue
            e[3], src[i], opt[i] = True, e[0], e[1]
            break
        else:
            e = next((e for e in idx.get((int(r[0]), int(r[2]) & 0xFFFF, int(r[4])), ()) if len(e[2]) >= 3), None)
            if e:
                src[i], opt[i] = e[0], e[1]
    return src, opt


def one(args):
    name, demo = args
    z = np.load(ex.VIEWS / name, allow_pickle=True)
    pk, bad = packets(demo)
    src, opt = senders(z["orders"], pk)
    hid = [[f, u & 0xFFFF, c, s, op, len(ps), *(list(ps[:4]) + [0] * 4)[:4]] for f, s, us, c, op, ps in pk
           if c in HIDDEN or (c == ATTACK and len(ps) >= 4) for u in us]
    np.savez_compressed(OUT / name, src=src, opt=opt, hidden=np.array(hid, np.float32).reshape(-1, 10))
    o = z["orders"]
    return name, bad, len(o), int((src == 0).sum()), len(hid)


def main():
    names = [x.strip() for x in open(sys.argv[1], encoding="utf-8") if x.strip()]
    OUT.mkdir(parents=True, exist_ok=True)
    files = demo_files()
    miss = [n for n in names if n[:-4] not in files]
    todo = [(n, files[n[:-4]]) for n in names if n[:-4] in files and ("--redo" in sys.argv or not (OUT / n).exists())]
    print("games", len(names), "to do", len(todo), "without a replay file", len(miss), miss[:2], flush=True)
    with ProcessPoolExecutor(3) as p:
        R = list(p.map(one, todo, chunksize=2))
    if R:
        print("unread packets", sum(r[1] for r in R), "| rows", sum(r[2] for r in R), "given by nobody", sum(r[3] for r in R),
              "| hidden orders", sum(r[4] for r in R), "| most given by nobody", sorted((round(r[3] / max(1, r[2]), 2), r[0][:19]) for r in R)[-3:])


if __name__ == "__main__":
    main()
