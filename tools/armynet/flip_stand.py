"""Why the stand head lets a force flip between two places (Fable 12-04). Reads a match run with the test helper that
writes the stand read on every order-reasons line (ARMYNET_ORDER_LOG=1; reasons-armynet-t<N>.txt copied into the
match folder) and the bridge's order trace (apex_order_trace=1).

    python tools/armynet/flip_stand.py <match dir> [--top]

A flip: a held unit's replacing order sent more than 800 from the one before it and back within 300 of the one before
that, within 6 s. For the force's act behind the out-leg and the back-leg against every other act: the stand
probabilities (none, keep, adjust, new), the class drawn and used (2 adjust on the ring around S, 3 new over the full
cells), seconds since the force's last order, whether S exists, the top two cells' probabilities and distance apart,
and the drawn cell's distance from S. --top keeps top-tier units only.
"""
import glob, math, os, re, statistics, sys
from bisect import bisect_right
from collections import Counter, defaultdict

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import contract  # noqa: E402

ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) (\S+) f=(\d+) src=\S* kind=(\w+) to=(-?[\d.]+),(-?[\d.]+) .*?task=(-?\d+)/"
                 r".*? q=(\d+)")
KV = re.compile(r"(\w+)=(\S+)")


def read_reasons(m):
    out = defaultdict(list)
    for p in glob.glob(os.path.join(m, "reasons-armynet-t*.txt")):
        t = int(re.search(r"t(\d+)\.txt$", p).group(1))
        for ln in open(p):
            a = ln.split()
            if len(a) < 7:
                continue
            kv = dict(KV.findall(" ".join(a[7:])))
            out[(t, int(a[1]))].append((int(a[0]), a[2], kv))
    for v in out.values():
        v.sort(key=lambda r: r[0])
    return out


def read_orders(m, top):
    seq = defaultdict(list)
    with open(os.path.join(m, "infolog.txt"), "rb") as fh:
        for raw in fh:
            if b"apex: ord " not in raw:
                continue
            g = ORD.search(raw.decode("utf-8", "replace"))
            if not g:
                continue
            t, u, name, f, kind, tx, tz, task, q = g.groups()
            if task != "1" or q != "0" or kind not in ("move", "fight", "attack"):
                continue
            if top is not None and name not in top:
                continue
            seq[(int(t), int(u))].append((int(f), float(tx), float(tz)))
    return seq


def at(reasons, key, f):
    r = reasons.get(key)
    if not r:
        return None
    i = bisect_right([x[0] for x in r], f) - 1
    if i < 0 or f - r[i][0] > 40:
        return None
    return r[i]


def summary(rows, label):
    rows = [r for r in rows if r and "q" in r[2]]
    if not rows:
        print("%-10s none" % label)
        return
    q = [[float(x) for x in r[2]["q"].split(",")] for r in rows]
    med = lambda xs: statistics.median(xs) if xs else float("nan")
    used = Counter(r[2].get("used") for r in rows)
    drawn = Counter(r[2].get("drawn") for r in rows)
    since = [float(r[2]["since"]) for r in rows]
    cs = [float(r[2]["cS"]) for r in rows if float(r[2].get("cS", -1)) >= 0]
    print("%-10s n=%5d  q none/keep/adj/new %.3f/%.3f/%.3f/%.3f  act(adj+new) %.3f  drawn %s used %s  since med %.1f"
          " (<=1s %.2f)  S %.2f  p1 %.3f p2 %.3f d12 %.0f  pc %.3f  cell-S %.0f" % (
              label, len(rows), med([x[0] for x in q]), med([x[1] for x in q]), med([x[2] for x in q]),
              med([x[3] for x in q]), med([x[2] + x[3] for x in q]), dict(drawn), dict(used), med(since),
              sum(s <= 1.0 for s in since) / len(since), sum(r[2].get("has") == "1" for r in rows) / len(rows),
              med([float(r[2]["p1"]) for r in rows]), med([float(r[2]["p2"]) for r in rows]),
              med([float(r[2]["d12"]) for r in rows]), med([float(r[2]["pc"]) for r in rows]), med(cs)))


def main(argv):
    m = argv[0]
    top = contract._top_tier() if "--top" in argv else None
    reasons = read_reasons(m)
    seq = read_orders(m, top)
    flips_out, flips_back, other = [], [], []
    for key, rows in seq.items():
        rows.sort()
        flip_idx = set()
        for i in range(2, len(rows)):
            qf, qx, qz = rows[i - 2]
            pf, px, pz = rows[i - 1]
            f, tx, tz = rows[i]
            if f - qf <= 180 and math.hypot(px - qx, pz - qz) > 800 and math.hypot(tx - qx, tz - qz) < 300:
                flips_out.append(at(reasons, key, pf))
                flips_back.append(at(reasons, key, f))
                flip_idx.update((i - 1, i))
        for i, (f, _, _) in enumerate(rows):
            if i not in flip_idx:
                other.append(at(reasons, key, f))
    print("%s: %d flips; units %s" % (m, len(flips_out), "top tier" if top else "all held"))
    summary(flips_out, "out-leg")
    summary(flips_back, "back-leg")
    summary(other, "other acts")


if __name__ == "__main__":
    main(sys.argv[1:])
