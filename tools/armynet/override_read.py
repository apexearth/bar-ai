#!/usr/bin/env python3
"""Which rule keeps the army home (the Fable session 11-29), from serve --override-log lines:
  frame N overrides (model orders T a O b): uid:rule:cmd@x,z/H>cmd@x,z/H:enemy:ours; ...
Per minute FROM-TO: the model's orders pointing to their half (T), how many of those a rule overrode, by rule, and
where the overridden were sent (their half, ours, no order); per rule over the whole window: count, the mean
enemy and our metal within 800 at the override, and how often a unit with 4,000+ of ours near was overridden for
under 500 of enemy.
    python tools/armynet/override_read.py <serve log> [<serve log> ...] [--from 10] [--to 18]
"""
import re
import sys
from collections import Counter, defaultdict

LINE = re.compile(r"^frame (\d+) overrides \(model orders T (\d+) O (\d+)\): (.*)$")
ITEM = re.compile(r"^(\d+):([a-z-]+):(\S+?)@(-?[\d.]+),(-?[\d.]+)/([TO-])>(\S+?)@(-?[\d.]+),(-?[\d.]+)/([TO-]):"
                  r"([\d.]+):([\d.]+)$")


def main(a):
    lo = float(a[a.index("--from") + 1]) if "--from" in a else 10.0
    hi = float(a[a.index("--to") + 1]) if "--to" in a else 18.0
    logs = [x for i, x in enumerate(a) if not x.startswith("--") and (i == 0 or a[i - 1] not in ("--from", "--to"))]
    per_min = defaultdict(lambda: [0, Counter(), Counter()])   # minute -> [model T orders, rule counts, sent-to]
    per_rule = defaultdict(lambda: [0, 0.0, 0.0, 0])           # rule -> [count, enemy sum, ours sum, pinned]
    for p in logs:
        for ln in open(p, encoding="utf-8", errors="replace"):
            m = LINE.match(ln.strip())
            if not m:
                continue
            f = int(m.group(1))
            mn = f / 1800.0
            if not (lo <= mn < hi):
                continue
            b = per_min[int(mn)]
            b[0] += int(m.group(2))
            if m.group(4) == "none":
                continue
            for it in m.group(4).split("; "):
                r = ITEM.match(it)
                if not r or r.group(6) != "T":
                    continue
                rule = r.group(2)
                b[1][rule] += 1
                b[2][{"T": "their half", "O": "our half"}.get(r.group(10), "no order")] += 1
                e, o = float(r.group(11)), float(r.group(12))
                pr = per_rule[rule]
                pr[0] += 1
                pr[1] += e
                pr[2] += o
                pr[3] += int(o >= 4000 and e < 500)
    print("model orders to their half overridden, by minute (%g-%g), over %d logs:" % (lo, hi, len(logs)))
    for mn in sorted(per_min):
        t, rc, st = per_min[mn]
        n = sum(rc.values())
        print("  min %2d: %5d model orders to their half, %5d overridden (%.2f): %s | sent: %s" % (
            mn, t, n, n / max(t, 1), ", ".join("%s %d" % kv for kv in rc.most_common()),
            ", ".join("%s %d" % kv for kv in st.most_common())))
    tot_t = sum(v[0] for v in per_min.values())
    print("all: %d model orders to their half; by rule (count, share of them, mean enemy / ours within 800, pinned "
          "4,000+ of ours for under 500):" % tot_t)
    for rule, (n, e, o, pin) in sorted(per_rule.items(), key=lambda kv: -kv[1][0]):
        print("  %-26s %6d  %.3f  %6.0f / %6.0f  %d" % (rule, n, n / max(tot_t, 1), e / max(n, 1), o / max(n, 1), pin))


if __name__ == "__main__":
    main(sys.argv[1:])
