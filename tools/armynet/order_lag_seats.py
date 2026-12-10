"""Order-lag medians (apex: order-lag lagS, logged each minute) by team, over match dirs or h2h lists.

python tools/armynet/order_lag_seats.py <h2h.log | match dir>...

Per team: the distribution of the logged median (s), the share of minutes at or over 2 s, and the game's first minute
at or over 2 s. The lag ladder's behind test fires when the median exceeds twice the game's lowest median plus 1 s.
"""
import re
import statistics
import sys
from collections import Counter
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
LINE = re.compile(r"\[f=(\d+)\][^\n]*apex: order-lag t=(\d+) lagS=([0-9.]+)")


def dirs(args):
    for a in args:
        p = Path(a)
        if p.is_file():
            for line in p.read_text().splitlines():
                q = line.split()
                if len(q) >= 7 and q[0] == "seed":
                    yield REPO / q[6]
        else:
            yield p if p.is_absolute() else REPO / p


def main():
    by = {}
    for d in dirs(sys.argv[1:]):
        f = d / "infolog.txt"
        if not f.exists():
            continue
        for fr, tm, lag in LINE.findall(f.read_text(encoding="utf-8", errors="replace")):
            by.setdefault(int(tm), []).append((int(fr), float(lag)))
    for tm in sorted(by):
        v = [x[1] for x in by[tm]]
        hist = Counter(round(x, 1) for x in v)
        print("t%d  n=%d  median %.2f  mean %.2f  >=2s %.0f%%  values %s" % (
            tm, len(v), statistics.median(v), statistics.mean(v), 100.0 * sum(1 for x in v if x >= 2.0) / len(v),
            " ".join("%s:%d" % (k, hist[k]) for k in sorted(hist))))


if __name__ == "__main__":
    main()
