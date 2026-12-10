#!/usr/bin/env python3
"""Beside a model-vs-model judge's win count (todo/armynet-objectives.md, history step 5): per side, the exchange
(enemy metal killed in sight over our metal lost, mobile plus buildings) by game-minute band, summed over the games,
and the attacks (history.py's soft episodes, by weight) whose net (killed - lost, over our army at the start) is
negative. From the judge's replays (selfplay_build.sh -> own-games/<set>), through history.series_replay, so the
attack and its net are the model's own history inputs. Low priority, one core.

    python tools/armynet/judge_read.py runtime/armynet/mvr-<set>.log [more logs]
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import Game  # noqa: E402
from history import series_replay  # noqa: E402

LINE = re.compile(r"seed (\d+) model t(\d) \S+ \S+ (\S+)")
BANDS = ((0, 5), (5, 10), (10, 15), (15, 20), (20, 30), (30, 41))


def side(g, team):
    """Per band (killed, lost); attacks [(weight, net)]."""
    ser = None
    marks = {}
    for s, ser in series_replay(g, team):
        if s % 60 == 0:
            marks[s // 60] = ser.rows[-1][:4].copy()
    last = ser.rows[-1][:4].copy()
    end_min = len(marks)
    bands = []
    for a, b in BANDS:
        if a >= end_min + 1:
            bands.append(None)
            continue
        t0 = marks.get(a, np.zeros(4))
        t1 = marks.get(b, last)
        d = t1 - t0
        bands.append((d[2] + d[3], d[0] + d[1]))
    return bands, [(e[0], e[2] - e[3]) for e in ser.attacks]


def main(a):
    yield_guard.set_priority(0x4000)
    acc = {who: defaultdict(lambda: [0.0, 0.0]) for who in ("model", "other")}
    atk = {who: [] for who in ("model", "other")}
    for log in a:
        st = Path(log).stem[len("mvr-"):]
        for line in Path(log).read_text().splitlines():
            m = LINE.match(line)
            if not m:
                continue
            seed, mt, match = int(m.group(1)), int(m.group(2)), Path(m.group(3)).name
            p = Path("runtime/armynet/own-games") / st / match / (match + ".npz")
            if not p.exists():
                print("missing", p)
                continue
            g = Game(p)
            for who, team in (("model", mt), ("other", 1 - mt)):
                bands, att = side(g, team)
                for i, bd in enumerate(bands):
                    if bd is not None:
                        acc[who][i][0] += bd[0]
                        acc[who][i][1] += bd[1]
                atk[who] += att
            print("read %s s%d" % (st, seed), flush=True)
    print("| side | " + " | ".join("min %d-%d" % (x, min(y, 40)) for x, y in BANDS) + " |")
    print("|---|" + "---|" * len(BANDS))
    for who in ("model", "other"):
        cells = []
        for i in range(len(BANDS)):
            k, lo = acc[who][i]
            cells.append("%.2f (%.0fk/%.0fk)" % (k / max(lo, 1.0), k / 1000, lo / 1000))
        print("| %s | %s |" % (who, " | ".join(cells)))
    print()
    print("| side | attacks (by weight) | negative net share | mean net |")
    print("|---|---|---|---|")
    for who in ("model", "other"):
        w = np.array([x[0] for x in atk[who]])
        n = np.array([x[1] for x in atk[who]])
        if w.sum() > 0:
            print("| %s | %.1f | %.2f | %+.3f |" % (who, w.sum(), (w * (n < 0)).sum() / w.sum(), (w * n).sum() / w.sum()))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
