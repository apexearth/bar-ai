#!/usr/bin/env python3
"""What is odd about a game, against players on Isidis (12-22: a silent minute, endless queueing and a commander
walking off were each found by eye, none by our counts).

    python tools/odd_play.py ref                          the players' reference (every 2nd Isidis game) -> REF
    python tools/odd_play.py <game folder | view.npz> ... one line per side: what is outside the players' range
    python tools/odd_play.py test                         the other half of the players' games: how often each flags

A game folder is a test game of ours or a watch game: it needs its replay (.sdfz) and is recorded once if no view
of it exists. Each number is at 5 and at 10 minutes. Odd: beyond 98 of 100 players, on the bad side only.
"""
import glob
import hashlib
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

REF = Path("G:/bar-ai-archive/odd-play-ref.json")
GAMES = "G:/bar-ai-archive/narrow-isidis-1v1.txt"
RECORDED = Path("G:/bar-ai-archive/tools-scratch/odd-play")
FAC = ex.STAT_NAMES.index("factory")
MARKS = (5, 10)
# which end is bad: +1 too much, -1 too little, 0 either
STATS = {"commander builds": 0, "commander queue": 1, "commander builds to the front %": 1, "commander walked": 1,
         "commander from start": 1, "commander idle %": 1, "first factory s": 1, "longest silence s": 1,
         "longest silence after 2 min s": 1,
         "team orders": -1}


def side(g, t, minute):
    end = minute * 60 * ex.FPS
    u = g.units[(g.units[:, 3] == t) & (g.units[:, 0] <= end)]
    com = int(u[u[:, 0] == u[0, 0]][0, 1])
    c = u[u[:, 1] == com]
    o = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] <= end)]
    mine = o[o[:, 2] == com]
    b = mine[mine[:, 4] < 0]
    fac = [int(r[0]) for r in u[(u[:, 9] >= 1)] if g.raw[int(r[2]), FAC] > 0]
    fr = np.unique(np.concatenate([[0], o[:, 0], [min(end, int(c[-1, 0]))]]))
    q = [0 if k is None else int(g.queues[k, 2]) for k in (g.queue_at(com, f) for f in range(150, int(c[-1, 0]), 300))]
    d = np.hypot(c[:, 4] - c[0, 4], c[:, 5] - c[0, 5])
    step = np.hypot(np.diff(c[:, 4]), np.diff(c[:, 5]))
    still = (c[1:, 11] == -1) & (step < 2)
    late = np.unique(np.concatenate([[3600], o[o[:, 0] > 3600, 0], [min(end, int(c[-1, 0]))]]))
    return {"commander builds": len(b), "commander queue": max(q, default=0),
            "commander builds to the front %": 100 * float(np.mean(b[:, 5].astype(int) & 8 > 0)) if len(b) > 9 else 0.0,
            "commander walked": float(step.sum()), "commander from start": float(d.max()),
            "commander idle %": 100 * float(still.mean()) if len(still) else 0.0,
            "first factory s": min(fac) / 30 if fac else minute * 60.0,
            "longest silence s": float(np.diff(fr).max()) / 30 if len(fr) > 1 else minute * 60.0,
            "longest silence after 2 min s": float(np.diff(late).max()) / 30 if len(late) > 1 else 0.0, "team orders": len(o)}


def game(p):
    g = ex.Game(Path(p))
    last = int(g.units[-1, 0])
    return {int(t): {m: side(g, t, m) for m in MARKS if last >= m * 1800 - 60} for t in g.players()}


def players(part):
    names = [ln.strip() for ln in open(GAMES) if ln.strip()][part::2]
    with ProcessPoolExecutor(4) as p:
        return [s for r in p.map(game, [str(ex.VIEWS / n) for n in names]) for s in r.values()]


def limits(sides):
    out = {}
    for m in MARKS:
        have = [s[m] for s in sides if m in s]
        out[str(m)] = {k: [float(np.percentile([h[k] for h in have], q)) for q in (1, 2, 50, 98, 99)] for k in STATS}
    return out


def odd(s, lim):
    """[(minute, stat, value, the players' usual, their limit)] of what is beyond 98 of 100 players (99 for both ends)."""
    out = []
    for m, st in s.items():
        for k, v in st.items():
            p1, p2, mid, p98, p99 = lim[str(m)][k]
            way = STATS[k]
            hi, lo = (p99, p1) if way == 0 else (p98, p2)
            if (way >= 0 and v > hi) or (way <= 0 and v < lo):
                out.append((m, k, v, mid, hi if v > mid else lo))
    return out


def view_of(p):
    """The view of a game folder: the one it has, else its replay recorded now."""
    if str(p).endswith(".npz"):
        return p
    for pat in ("view-full/*.npz", "view/*.npz"):
        hit = glob.glob(glob.escape(str(p)) + "/" + pat)
        if hit:
            return hit[0]
    import game_view
    import replay_orders
    demo = glob.glob(glob.escape(str(p)) + "/*.sdfz")[0]
    d = RECORDED / hashlib.md5(demo.encode()).hexdigest()[:10]
    rec = d / "rec" / Path(demo).stem
    if not glob.glob(str(d / "view" / "*.npz")):
        if not (rec / "orders.txt.gz").exists():
            replay_orders.run(demo, str(rec), 12)
        game_view.view_one((rec, None, 0, True, str(d / "view")))
    return glob.glob(str(d / "view" / "*.npz"))[0]


def report(p, lim):
    lines = []
    for t, s in game(view_of(p)).items():
        o = odd(s, lim)
        lines.append("side %d: %s" % (t, "; ".join("%s %.0f by %d min (players usually %.0f, limit %.0f)" %
                                                 (k, v, m, mid, hi) for m, k, v, mid, hi in o) or "nothing odd"))
    return lines


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["ref"]:
        REF.write_text(json.dumps(limits(players(0)), indent=1))
        print(REF.read_text())
    elif a[:1] == ["test"]:
        lim = json.loads(REF.read_text())
        S = players(1)
        F = [odd(s, lim) for s in S]
        print("%d sides not in the reference: %.0f%% have something odd, %.2f odd things each" % (
            len(S), 100 * np.mean([bool(f) for f in F]), np.mean([len(f) for f in F])))
        for k in STATS:
            print("  %-32s flagged in %.1f%%" % (k, 100 * np.mean([any(x[1] == k for x in f) for f in F])))
    elif a:
        lim = json.loads(REF.read_text())
        for p in a:
            print(Path(p).name)
            print("\n".join("  " + ln for ln in report(p, lim)))
    else:
        print(__doc__)
