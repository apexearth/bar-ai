#!/usr/bin/env python3
"""(l) loss memory, serve form against training form on recorded games (design (l), check 4; Fable 12-05: the allies'
error measured before the channel is trusted). Each team of each game in turn is serve's own seat: its side's unit
samples go through serve.track_losses as the bridge's U lines would (buildings on the 10-s states only, the game's hits
as X lines), and what it counts is set against the training form, the kills rows the enemy caused (by_enemy > 0).
Per own team / allies, by metal: what both count, what serve counts that training does not (by_enemy = 0: reclaims,
self-destructs, gifts; or no kill row), and what serve misses.

    python tools/armynet/lossmem_parity.py --list <npz list> [--teams N]
"""
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import serve  # noqa: E402
from data import Game  # noqa: E402


def one(path, max_teams):
    g = Game(path, neg_share=0.0)
    z = np.load(path)
    if "kills" not in z.files or z["kills"].shape[1] < 6:
        return None
    kills = z["kills"]
    hits = z["hits"] if "hits" in z.files else np.zeros((0, 4))
    hits = hits[np.argsort(hits[:, 0], kind="stable")]
    cls_by_def = {d: int(g.d_cls[d]) for d in range(len(g.d_cls))}
    metal_by_def = {d: float(g.d_metal[d]) for d in range(len(g.d_metal))}
    ally_by_team = {int(t): int(a) for t, a in g.ally_of.items() if t >= 0}
    frames = np.unique(g.frames[g.frames % 30 == 0])
    metal = lambda d: float(g.d_metal[int(np.clip(d, 0, len(g.d_metal) - 1))])  # noqa: E731
    out = defaultdict(float)
    for t in sorted(t for t in ally_by_team if ally_by_team[t] in g.allies)[:max_teams or None]:
        a = ally_by_team[t]
        side = np.array([ally_by_team.get(int(x), -9) == a for x in g.uteam])
        rows_all, fr_all = g.units[side], g.frames[side]
        alive, log, uids = {}, [], []
        for f in frames:
            lo, hi = np.searchsorted(fr_all, [f, f + 1])
            rows = rows_all[lo:hi]
            h0, h1 = np.searchsorted(hits[:, 0], [f - 300, f], "right")
            serve.track_losses(rows, int(f), alive, log, [hits[h0:h1]], ally_by_team, cls_by_def, metal_by_def,
                               [(t, t)], uids)
        side_k = kills[np.array([ally_by_team.get(int(x), -9) == a for x in kills[:, 3]], bool)]
        kz = {int(r[1]): r for r in side_k}
        tr_all = side_k[side_k[:, 5] > 0]
        tu = set(tr_all[:, 1].astype(np.int64).tolist())
        su = {uid for uid, _, _ in uids}
        for kind, own_sel in (("own", lambda q: q == t), ("allies", lambda q: q != t)):
            tr = [r for r in tr_all if own_sel(int(r[3]))]
            sv = [(uid, d) for uid, d, tm in uids if own_sel(tm)]
            out[kind + " train"] += sum(metal(r[2]) for r in tr)
            out[kind + " missed"] += sum(metal(r[2]) for r in tr if int(r[1]) not in su)
            out[kind + " serve"] += sum(metal(d) for _, d in sv)
            out[kind + " both"] += sum(metal(d) for uid, d in sv if uid in tu)
            out[kind + " be0"] += sum(metal(d) for uid, d in sv if uid not in tu and uid in kz)
            out[kind + " norow"] += sum(metal(d) for uid, d in sv if uid not in kz)
    return out


def main(a):
    paths = []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
    max_teams = int(a[a.index("--teams") + 1]) if "--teams" in a else 0
    tot = defaultdict(float)
    for p in paths:
        o = one(p, max_teams)
        if o is None:
            print("skip %s: no kills rows with by_enemy" % Path(p).stem, file=sys.stderr)
            continue
        for k, v in o.items():
            tot[k] += v
        print("%s done" % Path(p).stem, file=sys.stderr, flush=True)
    print("serve form (vanished finished units; own team only if hit in its last 10 s) against training form (kills "
          "rows by_enemy > 0), metal summed over every team taken as the own seat")
    for kind in ("own", "allies"):
        tr, sv = tot[kind + " train"], tot[kind + " serve"]
        print("  %-6s training %9.0f | serve %9.0f | both %9.0f | training missed by serve %8.0f (%4.1f%%) | serve not in "
              "training: by_enemy=0 %8.0f (%4.1f%% of serve), no kill row %8.0f (%4.1f%%)" % (
                  kind, tr, sv, tot[kind + " both"], tot[kind + " missed"], 100 * tot[kind + " missed"] / max(tr, 1),
                  tot[kind + " be0"], 100 * tot[kind + " be0"] / max(sv, 1), tot[kind + " norow"],
                  100 * tot[kind + " norow"] / max(sv, 1)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
