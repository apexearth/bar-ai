"""The air hook's per-decision proof (Fable L128/L130). For every rules-air decision that asked the helper
(`apex: nnair-ask`), the rule's own best candidate (first highest netM among that decision's `apex: nnair-cand`
lines) against the best after the reply, how many candidates the reply moved, and the DLL's ask timings and
timeouts (`apex: armynet t= air-ask`). With no air model loaded every decision must keep the rule's best, moved=0.

    python tools/armynet/airask_check.py <match> [<match> ...]
"""
import collections
import re
import statistics
import sys
from pathlib import Path

CAND = re.compile(r"apex: nnair-cand t=(\d+) f=(\d+) kind=(\d) i=(\d+) .* netM=(-?\d+)")
ASK = re.compile(r"apex: nnair-ask t=(\d+) f=(\d+) kind=(\d) dec=(\d+) cands=(\d+) scored=(\d+) moved=(\d+) "
                 r"wait=(\S+) best=(\d+)")
DLL = re.compile(r"apex: armynet t=(\d+) air-ask f=(\d+) (?:dec=(\d+) )?(ms=([\d.]+)|timeout|no helper)")


def main(paths):
    tot = collections.Counter()
    ms = []
    bad = []
    for p in paths:
        cands = collections.defaultdict(list)
        asks = []
        for ln in open(Path(p) / "infolog.txt", errors="replace"):
            m = CAND.search(ln)
            if m:
                cands[(m[1], m[2], m[3])].append((int(m[4]), int(m[5])))
                continue
            m = ASK.search(ln)
            if m:
                asks.append(m)
                continue
            m = DLL.search(ln)
            if m:
                if m[5]:
                    ms.append(float(m[5]))
                    tot["dll answered"] += 1
                elif "timeout" in m[4]:
                    tot["dll timeout"] += 1
                else:
                    tot["dll no helper"] += 1
        for m in asks:
            cs = cands.get((m[1], m[2], m[3]), [])
            tot["asks"] += 1
            tot["candidates"] += int(m[5])
            tot["scored"] += int(m[6])
            tot["moved"] += int(m[7])
            if len(cs) != int(m[5]):
                tot["candidate count mismatch"] += 1
            if not cs:
                continue
            rule = cs[0]
            for c in cs[1:]:
                if c[1] > rule[1]:
                    rule = c
            # netM is logged as an int: a tie there may be a strict order in float, so a near-tie is reported apart
            if rule[0] == int(m[9]):
                tot["same best"] += 1
            elif any(c[0] == int(m[9]) and c[1] == rule[1] for c in cs):
                tot["same best (tie at logged precision)"] += 1
            else:
                tot["DIFFERENT best"] += 1
                bad.append("%s t=%s f=%s kind=%s rule=%d reply=%s" % (Path(p).name, m[1], m[2], m[3], rule[0], m[9]))
    for k in sorted(tot):
        print("%-40s %d" % (k, tot[k]))
    if ms:
        ms.sort()
        print("ask ms: median %.1f p95 %.1f max %.1f" % (statistics.median(ms), ms[int(0.95 * (len(ms) - 1))], ms[-1]))
    for b in bad[:20]:
        print(b)
    return 1 if bad or tot["moved"] else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
