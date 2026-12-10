#!/usr/bin/env python3
"""How big the arrive-together guard's gathers are, from serve --fight-guards logs (the Fable session 11-29: size the
problem before changing it). Per log: decisions; gathers open and units in them per decision (mean, max) and those
units as a share of our units; gathers started; their mean wait (by Little's law: gathers open on average times the
time covered, over gathers started); and from the last minute summary, released / gave up / next target.
    python tools/armynet/gather_sizes.py <serve log> [<serve log> ...] [--by-minute 8]
--by-minute N adds, per game minute to N, the mean units in gathers per decision and gathers started (the Fable
session 11-29: does the arrive fix give back the early raiding?).
"""
import re
import sys

DEC = re.compile(r"^frame (\d+) fight-guards: .*\| arrive: (\d+) checked, (\d+) held to gather, (\d+) next target, "
                 r"(\d+) gathering \((\d+) units\)")
UNITS = re.compile(r"^frame (\d+) units (\d+) new orders")
SUMMARY = re.compile(r"^minute \d+ fight-guards: .*held to gather (\d+) \(absorbed (\d+)\), released (\d+), gave up "
                     r"(\d+), next target (\d+)")


def read(path):
    dec, units, last = [], [], None
    for ln in open(path, encoding="utf-8", errors="replace"):
        m = DEC.match(ln)
        if m:
            dec.append(tuple(int(v) for v in m.groups()))
            continue
        m = UNITS.match(ln)
        if m:
            units.append((int(m.group(1)), int(m.group(2))))
            continue
        m = SUMMARY.match(ln)
        if m:
            last = tuple(int(v) for v in m.groups())
    if not dec:
        return None
    frames = [d[0] for d in dec]
    open_g = [d[4] for d in dec]
    in_u = [d[5] for d in dec]
    started = sum(d[2] for d in dec)
    span_s = (frames[-1] - frames[0]) / 30.0 if len(frames) > 1 else 0.0
    mean_open = sum(open_g) / len(open_g)
    share = []
    k = 0
    for f, u_in in zip(frames, in_u):
        while k + 1 < len(units) and units[k + 1][0] <= f:
            k += 1
        if units and units[k][1] > 0:
            share.append(u_in / units[k][1])
    by_min = {}
    for d in dec:
        m = d[0] // 1800
        b = by_min.setdefault(m, [0, 0, 0])
        b[0] += 1
        b[1] += d[5]
        b[2] += d[2]
    return dict(decisions=len(dec), mean_open=mean_open, max_open=max(open_g), mean_units=sum(in_u) / len(in_u),
                max_units=max(in_u), mean_share=sum(share) / len(share) if share else None, started=started,
                wait_s=mean_open * span_s / started if started else None, summary=last, by_min=by_min)


def main(a):
    upto = int(a[a.index("--by-minute") + 1]) if "--by-minute" in a else None
    if upto is not None:
        i = a.index("--by-minute")
        a = a[:i] + a[i + 2:]
    tot = []
    for p in a:
        r = read(p)
        if r is None:
            print("%s: no fight-guards lines" % p)
            continue
        tot.append(r)
        s = r["summary"]
        print("%s: decisions %d | gathers open per decision mean %.2f max %d | units in them mean %.1f max %d "
              "(%s of our units) | started %d, mean wait %s s | released %s, gave up %s, next target %s" % (
                  p, r["decisions"], r["mean_open"], r["max_open"], r["mean_units"], r["max_units"],
                  "%.2f" % r["mean_share"] if r["mean_share"] is not None else "-", r["started"],
                  "%.0f" % r["wait_s"] if r["wait_s"] is not None else "-", s[2] if s else "-", s[3] if s else "-",
                  s[4] if s else "-"))
    if tot and upto is not None:
        row = []
        for m in range(upto + 1):
            u = [r["by_min"][m][1] / r["by_min"][m][0] for r in tot if m in r["by_min"]]
            s = [r["by_min"][m][2] for r in tot if m in r["by_min"]]
            row.append("min %d: %s units in gathers, %s started" % (
                m, "%.1f" % (sum(u) / len(u)) if u else "-", "%.0f" % (sum(s) / len(s)) if s else "-"))
        print("by minute (mean over logs): " + " | ".join(row))
    if tot:
        n = len(tot)
        print("all %d logs: units in gathers per decision mean %.1f, share of our units %.2f, mean wait %.0f s, "
              "started %d, released %d, gave up %d, next target %d" % (
                  n, sum(r["mean_units"] for r in tot) / n,
                  sum(r["mean_share"] or 0 for r in tot) / n,
                  sum(r["wait_s"] or 0 for r in tot) / n, sum(r["started"] for r in tot),
                  sum(r["summary"][2] for r in tot if r["summary"]), sum(r["summary"][3] for r in tot if r["summary"]),
                  sum(r["summary"][4] for r in tot if r["summary"])))


if __name__ == "__main__":
    main(sys.argv[1:])
