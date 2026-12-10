#!/usr/bin/env python3
"""Does the group reader's outcome label (data.Game.group_trade) say what the game's own death log says?

For the biggest fights in a recorded own-play game: our armed mobile units by position (tasks.groups_at, every unit
free) at the fight's start, the label over 30 and 60 s, and the same window read from the match's infolog
(`apex: unit-destroyed`, the lines deaths.py reads): the metal of the group's members that died, and the enemy
metal that died within REACH of the group. Unit ids are the same in the game and its replay.

    python tools/armynet/label_audit.py <game .npz> <match dir> [--fights 5] [--team 0]
"""
import re
import sys
from pathlib import Path

import numpy as np

from data import Game
from tasks import groups_at

REACH = 900.0
LINE = re.compile(r"\[(?:[\d.]+m )?t(\d+)\] apex: unit-destroyed (\S+) .*? id=(\d+) frame=(\d+) at=(-?[\d.]+),(-?[\d.]+)"
                  r" .*?cost=(\d+)")


FRAME = re.compile(r"\]\[f=(-?\d+)\]")


def deaths(match):
    """The death lines, and the log's last frame (a replay can run on past a game that was closed)."""
    out, end = [], 0
    for ln in open(Path(match) / "infolog.txt", encoding="utf-8", errors="replace"):
        fm = FRAME.search(ln[:40])
        if fm:
            end = max(end, int(fm.group(1)))
        if "unit-destroyed" not in ln:
            continue
        m = LINE.search(ln)
        if m:
            t, name, uid, f, x, z, cost = m.groups()
            out.append((int(f), int(uid), int(t), float(x), float(z), float(cost), name))
    return out, end


def army_at(g, team, f):
    """Our armed mobile units sampled in the 2 s up to f: uid, x, z."""
    sel = (g.uteam == team) & (g.frames <= f) & (g.frames > f - 60) & (g.ucls == 3)
    sel &= (g.d_g[g.udef] > 0) | (g.d_a[g.udef] > 0)
    rows = np.flatnonzero(sel)
    last = {}
    for r in rows[np.argsort(g.frames[rows], kind="stable")]:
        last[int(g.uid[r])] = r
    r = np.array(list(last.values()), np.int64)
    if not len(r):
        return np.zeros(0, np.int64), np.zeros(0), np.zeros(0)
    return g.uid[r], g.units[r, 4].astype(np.float64), g.units[r, 5].astype(np.float64)


def main(a):
    npz, match = a[0], a[1]
    nf = int(a[a.index("--fights") + 1]) if "--fights" in a else 5
    team = int(a[a.index("--team") + 1]) if "--team" in a else 0
    g = Game(npz, neg_share=0.0)
    log, log_end = deaths(match)
    ally = g.ally_of.get(team)
    # fight starts: 10 s windows with the most hits between our units and theirs, at least 60 s apart
    h = g.hits
    mine = {int(u) for u in g.uid[g.uteam == team]}
    ours = np.array([int(a_) in mine or int(v) in mine for _, a_, v, _ in h], bool) if len(h) else np.zeros(0, bool)
    fr = h[ours, 0].astype(np.int64)
    bins = np.bincount(fr // 300) if len(fr) else np.zeros(0)
    starts = []
    for b in np.argsort(-bins):
        f = int(b) * 300
        if bins[b] == 0 or len(starts) >= nf:
            break
        if all(abs(f - s) >= 1800 for s in starts):
            starts.append(f)
    rows = []
    for f in sorted(starts):
        uid, x, z = army_at(g, team, f)
        if not len(uid):
            continue
        grp, _, _ = groups_at(np.full(len(uid), -1), x, z, np.zeros(len(uid), np.int64), uid)
        for k in range(int(grp.max()) + 1):
            m = grp == k
            mem = uid[m]
            cx, cz = float(x[m].mean()), float(z[m].mean())
            for hs in (30, 60):
                r = g.group_trade(mem, f, hs)
                if r is None or f + hs * 30 > log_end - 300:
                    continue
                dealt, taken, lost = r
                end = f + hs * 30
                memset = {int(u) for u in mem}
                log_lost = sum(d[5] for d in log if f < d[0] <= end and d[1] in memset)
                lo, hi = np.searchsorted(h[:, 0], [f, end], "right")
                hit_by = {int(v) for _, a_, v, _ in h[lo:hi] if int(a_) in memset}
                log_kill = sum(d[5] for d in log if f < d[0] <= end and g.ally_of.get(d[2]) != ally
                               and d[1] in hit_by)
                if dealt + taken + log_lost + log_kill < 50:
                    continue
                rows.append((f / 1800.0, len(mem), hs, dealt, taken, lost, log_lost, log_kill))
    print("%s team %d: %d fight groups" % (Path(npz).name[:50], team, len(rows) // 2))
    print("  min   n  h  label: dealt  taken  lost | log: lost  enemies it hit that died | trade sign label/log")
    agree = n = 0
    for mi, nm, hs, d, t, lo, ll, lk in rows:
        sl, sg = np.sign(round(d - t)), np.sign(round(lk - ll))
        n += 1
        agree += sl == sg
        print("  %4.1f %3d %2d  %6.0f %6.0f %5.0f | %5.0f %6.0f | %+d/%+d%s" % (
            mi, nm, hs, d, t, lo, ll, lk, sl, sg, "" if sl == sg else "  <-"))
    if rows:
        lost_l = np.array([r[5] for r in rows])
        lost_g = np.array([r[6] for r in rows])
        print("  members lost, label vs log: equal %d of %d; trade sign agrees %d of %d" % (
            int(np.sum(np.abs(lost_l - lost_g) < 1)), len(rows), agree, n))


if __name__ == "__main__":
    main(sys.argv[1:])
