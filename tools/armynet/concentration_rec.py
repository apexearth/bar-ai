#!/usr/bin/env python3
"""concentration.py's measure on player recordings (tools/replay_orders.py output), winning side against losing side
(Fable 12-03: if the model fights locally outnumbered, players' data should show the winners concentrating).

    python tools/armynet/concentration_rec.py [--dir G:/bar-ai-archive/replay-orders] [--max-per-side 8]

Games with two allyteams of human players only and one winner. Army = recordings' class "army" (mobile, armed, not a
builder, commander or flyer). The census is the U lines at every 10 s; deaths are K lines whose killer is an army unit
standing within 600 of the victim at its last U line.
"""
import gzip
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from concentration import CONTACT_R, MINUTES, measure, wmedian  # noqa: E402


def read(path, max_per_side, with_ai=False):
    ally, ai, cls, snap, pos, deaths, win, end = {}, {}, {}, defaultdict(lambda: defaultdict(list)), {}, [], None, 0
    with gzip.open(path, "rt", encoding="utf-8", errors="replace") as fh:
        started = False
        for ln in fh:
            k = ln[:2]
            if k == "U ":
                if not started:
                    started = True
                    sides = defaultdict(list)
                    gaia = max(ally)
                    for t, a in ally.items():
                        if t != gaia:
                            sides[a].append(t)
                    real = dict(sides)
                    if len(real) != 2 or (not with_ai and any(ai[t] for ts in real.values() for t in ts)) \
                            or max(len(ts) for ts in real.values()) > max_per_side:
                        return None
                    keep = set(real)
                    size = "%dv%d" % tuple(sorted(len(ts) for ts in real.values()))
                    humans = {a for a, ts in real.items() if not any(ai[t] for t in ts)}
                p = ln.split()
                f, uid, d, t = int(p[1]), p[2], int(p[3]), int(p[4])
                c = cls.get(d)
                if c is None or c[0] != "army":
                    continue
                x, z = float(p[5]), float(p[6])
                pos[uid] = (x, z)
                if f % 300 == 0 and ally.get(t) in keep:
                    snap[f][ally[t]].append((uid, d, x, z, c[1]))
            elif k == "K ":
                if not started:
                    continue
                p = ln.split()
                f, d, t, x, z, au, ad, at = int(p[1]), int(p[3]), int(p[4]), float(p[5]), float(p[6]), p[7], \
                    int(p[8]), int(p[9])
                vc, ac = cls.get(d), cls.get(ad)
                if not vc or vc[0] != "army" or not ac or ac[0] != "army":
                    continue
                va, aa = ally.get(t), ally.get(at)
                if va not in keep or aa not in keep or va == aa or au not in pos:
                    continue
                ax, az = pos[au]
                if (x - ax) ** 2 + (z - az) ** 2 <= CONTACT_R ** 2:
                    deaths.append((f, va, vc[1], x, z))
            elif k == "D ":
                p = ln.split()
                cls[int(p[1])] = (p[3], float(p[4]))
            elif k == "T ":
                p = ln.split()
                ally[int(p[1])] = int(p[2])
                ai[int(p[1])] = p[3] == "true"
            elif k == "W ":
                p = ln.split()
                end = int(p[1])
                win = [int(x) for x in p[2:]]
    if not started or len(win) != 1 or win[0] not in keep or not snap:
        return None
    lose = next(a for a in keep if a != win[0])
    if with_ai:
        size = "humans %s" % ("won" if win[0] in humans else "lost")
    return size,measure(snap, [x for x in deaths if x[0] <= end - 60], {"model": win[0], "other": lose}, end)


def main(a):
    root = Path(a[a.index("--dir") + 1]) if "--dir" in a else Path("G:/bar-ai-archive/replay-orders")
    mps = int(a[a.index("--max-per-side") + 1]) if "--max-per-side" in a else 8
    groups = defaultdict(lambda: {"tot": {s: {"w": 0.0, "lo": 0.0, "lobig": 0.0, "ratios": [], "wave": 0.0,
                                              "took": 0.0} for s in ("model", "other")},
                                  "pcs": {s: defaultdict(list) for s in ("model", "other")}, "n": 0})
    for f in sorted(root.glob("*/orders.txt.gz")):
        try:
            res = read(f, mps, "--with-ai" in a)
        except (OSError, EOFError, ValueError, IndexError) as e:
            print("skip %s: %s" % (f.parent.name, e), file=sys.stderr)
            continue
        if res is None:
            continue
        size, (out, pc) = res
        for key in (size, "all"):
            g = groups[key]
            g["n"] += 1
            for s in out:
                for k in ("w", "lo", "lobig", "wave", "took"):
                    g["tot"][s][k] += out[s][k]
                g["tot"][s]["ratios"] += out[s]["ratios"]
                for mnt, v in pc[s].items():
                    g["pcs"][s][mnt].append(v)
        print("%s %s" % (size, f.parent.name), file=sys.stderr)
    print("side   local<0.8  ..big army  local ratio  wave  trickle  " +
          "  ".join("pieces/blob@%d" % m for m in MINUTES))
    for key in sorted(groups):
        g = groups[key]
        print("%s (%d games)" % (key, g["n"]))
        for s, name in (("model", "win"), ("other", "lose")):
            t = g["tot"][s]
            med = wmedian(t["ratios"])
            cells = []
            for m in MINUTES:
                v = g["pcs"][s][m]
                cells.append("%.1f/%.2f (%d)" % (sum(x[0] for x in v) / len(v), sum(x[1] for x in v) / len(v),
                                                 len(v)) if v else "-")
            print("%-6s %8.2f  %10.2f  %11s  %4.2f  %7.2f  %s" % (
                name, t["lo"] / t["w"] if t["w"] else 0, t["lobig"] / t["w"] if t["w"] else 0,
                "%.2f" % med if med is not None else "-", t["wave"] / t["took"] if t["took"] else 0,
                1 - t["wave"] / t["took"] if t["took"] else 0, "  ".join("%-16s" % c for c in cells)))


if __name__ == "__main__":
    main(sys.argv[1:])
