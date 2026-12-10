#!/usr/bin/env python3
"""Wait mode check (Fable 11-30): the same seed played with the bridge's wait mode off and on (runtime/armynet/
wait_check.sh). Per seat: decisions and late orders per minute (serve's minute lines), the bridge's wait counts and
timeouts (the AI's minute 'apex: armynet' lines); and serve's per-decision lines (units, new orders, mean p) on the
frames both games answered, until they first differ.

    python tools/armynet/wait_check.py [--off waitcheck-off] [--on waitcheck-on] [--seed 21]
"""
import argparse
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
LATE = re.compile(r"^minute (\d+) late orders (\d+) of (\d+)")
DEC = re.compile(r"^frame (\d+) units (\d+) new orders (\d+) mean p ([\d.]+)")
AIL = re.compile(r"apex: armynet t=(\d+) f=(\d+) .*wait=(\d) waited=(\d+)/([\d.]+)ms timeouts=(\d+)")


def serve(path):
    late, dec = {}, {}
    for ln in open(path, encoding="utf-8", errors="replace"):
        m = DEC.match(ln)
        if m:
            dec[int(m.group(1))] = tuple(m.group(i) for i in (2, 3, 4))
            continue
        m = LATE.match(ln)
        if m:
            late[int(m.group(1))] = (int(m.group(2)), int(m.group(3)))
    return late, dec


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--off", default="waitcheck-off")
    ap.add_argument("--on", default="waitcheck-on")
    ap.add_argument("--seed", default="21")
    a = ap.parse_args()
    runs = {}
    for tag, st in (("off", a.off), ("on", a.on)):
        for seat, suf in (("model", ""), ("other", "-other")):
            runs[(tag, seat)] = serve(REPO / "runtime" / "armynet" / ("mvr-%s-s%s%s.log" % (st, a.seed, suf)))
        info = REPO / "matches" / ("mvr-%s-s%s" % (st, a.seed)) / "infolog.txt"
        last = {}
        if info.exists():
            for ln in open(info, encoding="utf-8", errors="replace"):
                m = AIL.search(ln)
                if m:
                    last[int(m.group(1))] = m.groups()
        for t, g in sorted(last.items()):
            print("%s t%d: bridge wait=%s, reads that waited %s for %.0f ms in all, timeouts %s (to frame %s)" % (
                tag, t, g[2], g[3], float(g[4]), g[5], g[1]))
    for seat in ("model", "other"):
        for tag in ("off", "on"):
            late, _ = runs[(tag, seat)]
            n = sum(v[1] for v in late.values())
            k = sum(v[0] for v in late.values())
            print("%s seat, wait %s: %d decisions, %d late (%.1f%%), per minute %s" % (
                seat, tag, n, k, 100.0 * k / max(n, 1), " ".join("%d/%d" % late[mn] for mn in sorted(late)[:12])))
        d_off, d_on = runs[("off", seat)][1], runs[("on", seat)][1]
        both = sorted(set(d_off) & set(d_on))
        same = 0
        for f in both:
            if d_off[f] != d_on[f]:
                break
            same += 1
        first = both[same] if same < len(both) else None
        print("%s seat: frames answered in both %d; identical (units, new orders, mean p) for the first %d of them%s" % (
            seat, len(both), same, (", first difference at frame %d: off %s on %s" % (first, d_off[first], d_on[first]))
            if first is not None else ""))


if __name__ == "__main__":
    main()
