"""The helper's reply delay per side, in game frames: f - lastOrders on the bridge's periodic `apex: armynet t=` line
(the frame now minus the state frame of the last answer applied; states go out every 10 frames, so it is the delay
plus up to 10). Seats with no answer yet (lastOrders < 0) are left out.
    python tools/armynet/reply_delay.py <match dir> [...]"""
import re
import sys
from pathlib import Path

import numpy as np

LINE = re.compile(r"Skirmish AI <(\S+?)>: apex: armynet t=(\d+) f=(\d+) held=\d+ applied=\d+ lastOrders=(-?\d+)")
for m in sys.argv[1:]:
    by = {}
    for ln in open(Path(m) / "infolog.txt", encoding="utf-8", errors="replace"):
        g = LINE.search(ln)
        if g and int(g.group(4)) >= 0:
            by.setdefault(g.group(1), []).append(int(g.group(3)) - int(g.group(4)))
    parts = []
    for side, v in sorted(by.items()):
        a = np.array(v)
        parts.append("%s n=%d median=%d p95=%d max=%d" % (side, len(a), np.median(a), np.percentile(a, 95), a.max()))
    print("%s: %s" % (Path(m).name, "; ".join(parts) or "no armynet lines"))
