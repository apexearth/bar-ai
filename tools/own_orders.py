"""Is what a recording of our own game calls an order one the network chose? The AI logs each choice; the recording holds those and what helpers, the
engine and the game added. Per decision as training would read it: is there a logged choice (same order kind, up to 40 frames before) with one of its units?
    python tools/own_orders.py <game folder> ..."""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402

PAT = re.compile(r"\]\[f=(-?\d+)\].*?\[BARLearned\] order f(\d+) unit (\d+) units (\d+) cmd (-?\d+) mods (\d+) params (\d+)(?: p0 \S+| item \S+)? -> (taken|refused) (\d+)")      # one-param orders (guard, repair, a state) carry it (12-25: they were missed)
NAME = {10: "move", 16: "fight", 20: "attack", 25: "guard", 40: "repair", 90: "reclaim", 45: "fire state", 50: "move state", 115: "repeat", 5: "wait", 105: "d-gun", 2: "remove", 34923: "set target", 145: "fly", 0: "stop"}


def logged(folder):
    f = Path(folder) / "wd/infolog.txt"
    f = f if f.exists() else Path(folder) / "infolog.txt"
    out = []
    for ln in open(f, errors="replace"):
        m = PAT.search(ln)
        if m:
            out.append((int(m[2]), int(m[1]), int(m[3]), int(m[4]), int(m[5]), int(m[6]), int(m[7]), int(m[9]) if m[8] == "taken" else 0))
    return np.array(out, np.int64).reshape(-1, 8)     # frame sent, the same by the engine's clock, unit, how many, command, mods, params, taken


def match(g, t, L, back=40):
    """Per decision: the logged choice it came from (index), -1 where there is none."""
    by = defaultdict(list)
    for i, r in enumerate(L):
        by[int(r[4])].append(i)
    res, D = [], g.decisions(t, 1 << 30)
    for f, grp, _ in D:
        c, u, hit = int(grp[0, 4]), set(grp[:, 2].astype(int).tolist()), -1
        for i in reversed(by.get(c, ())):
            if L[i, 1] > f + 2:
                continue
            if L[i, 1] < f - back:
                break
            if int(L[i, 2]) in u:
                hit = i
                break
        res.append(hit)
    return D, np.array(res)


if __name__ == "__main__":
    for folder in sys.argv[1:]:
        v = next(Path(folder).glob("view-full/*.npz"))
        g, L = ex.Game(v), logged(folder)
        for t in g.players():
            if t in barb(v):
                continue
            D, M = match(g, t, L)
            tally = defaultdict(Counter)
            for d, m in zip(D, M):
                c = int(d[1][0, 4])
                s = g.sort_of(int(d[1][0, 3]))
                who = {0: "lab", 3: "constructor", 4: "nano turret", 5: "army"}.get(s, "commander" if g.raw[int(d[1][0, 3]), ex.STAT_NAMES.index("commander")] > 0 else "other")
                tally[who + " " + ("build" if c < 0 else NAME.get(c, str(c)))][("chosen" if m >= 0 else "not")] += 1
            used = Counter(M[M >= 0].tolist())
            print("%s side %d: log %d choices (%d taken); recording read as %d decisions, chosen %d (%.0f%%), not %d; choices cut into several: %d; taken choices missing from it: %d" % (
                Path(folder).name, t, len(L), (L[:, 7] > 0).sum(), len(D), (M >= 0).sum(), 100 * (M >= 0).mean(), (M < 0).sum(), sum(v > 1 for v in used.values()), sum(1 for i in range(len(L)) if L[i, 7] > 0 and i not in used)))
            for k, v_ in sorted(tally.items(), key=lambda x: -x[1]["not"])[:12]:
                print("    %-26s chosen %4d, not %4d" % (k, v_["chosen"], v_["not"]))
            miss = Counter(NAME.get(int(L[i, 4]), "build" if L[i, 4] < 0 else str(L[i, 4])) for i in range(len(L)) if L[i, 7] > 0 and i not in used)
            print("    missing choices by kind:", dict(miss.most_common(8)))
