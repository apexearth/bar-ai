#!/usr/bin/env python3
"""Raid answer (Fable 12-05): does a side's army answer enemy army at its extractors when it outweighs it there?

A stretch: whole seconds in which enemy armed ground units stand within EX_R of one of the seat's live extractors
(the intruders) and the seat's own armed ground units within OUR_R of the intruders' centre outweigh them in metal.
Seconds less than GAP_S apart join one stretch. Per stretch: the seconds until the seat's armed metal within ANSWER_R of
the intruders at least matches theirs (answer_s; never: not within the stretch; touch_s: until its first unit is that
near), the seat's extractors the enemy killed from its start to END_S after its end (Battle Blitz extractors also die
when they level up or expire: those are not counted), and whether the seat's commander came within ANSWER_R of an
intruder (the commander went instead or as well).

Read from a frozen-builder npz (units every 10 frames, kills with def and team). Extractors are static defs named
mex/moho (the builder's ECO rule). Seats: every team with a commander; --seats picks which (model / rules / human):
own games name the model seat from the folder (t0 in sN, t1 in sNswap), public games use the npz's AI flag.

    python tools/armynet/raid_answer.py <npz or folder of game folders> ... [--seats model,rules,human] [--until <min>]
        [--alliance] [--max-seats <n>] [--list <file of npz paths>]
        [--detail]
"""
import json
import re
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import Game, find_games  # noqa: E402

EX_R = 1000.0
OUR_R = 3000.0
ANSWER_R = 600.0
GAP_S = 5
UNTIL_F = 1 << 40   # --until <minutes>: only the seconds before it
ALLIANCE = False    # --alliance: the army of every seat on the side is ours (team games: an ally may answer)
END_S = 10
MEX = re.compile(r"mex|moho", re.I)


def seat_kinds(path, g, teams):
    """{team: 'model' | 'rules' | 'human' | 'ai'} for the seats with a commander."""
    name = Path(path).stem
    out = {}
    tinfo = {int(r[0]): r for r in np.asarray(g.teams_arr if hasattr(g, "teams_arr") else np.load(path)["teams"])}
    own = re.search(r"-s\d+(swap)?$", name)
    for t in teams:
        if own and name.startswith(("s1r523", "ctlbarb", "nr30k", "nrwatch", "nrb", "msa-", "aira-", "rsb-", "rsc-", "rsm-", "nrsys")):
            # the lane-hist side is ally 0 in sN and ally 1 in sNswap (team games: every team of that side)
            model_a = 1 if name.endswith("swap") else 0
            r = tinfo.get(t)
            mine = (int(r[1]) if r is not None else t) == model_a
            if name.startswith("ctlbarb"):
                out[t] = "barbctl" if mine else "rules"
            else:
                out[t] = "model" if mine else "rules"
        else:
            r = tinfo.get(t)
            out[t] = "ai" if (r is not None and int(r[2]) == 1) else "human"
    return out


def stretches(sec):
    """Runs of whole seconds, joined across gaps under GAP_S: [(first, last)]."""
    out = []
    for s in sec:
        if out and s - out[-1][1] <= GAP_S * 30:
            out[-1][1] = s
        else:
            out.append([s, s])
    return [tuple(x) for x in out]


def game(path, detail=False, keep=None):
    """Rows per seat; keep (a dict) also gets {team: {frame: (intruder x, intruder z, answered, touched)}}."""
    g = Game(path)
    z = np.load(path)
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    names = g.d_names or {}
    is_mex = np.array([bool(MEX.search(names.get(d, ""))) for d in range(len(g.d_cls))])
    kills = z["kills"] if "kills" in z.files else np.zeros((0, 8))
    kdeath = {int(k[1]): int(k[0]) for k in kills}
    # lost to the enemy only (by_enemy): in Battle Blitz an extractor also dies when it levels up or its time runs out
    lost_f = {t: np.array(sorted(int(k[0]) for k in kills if int(k[3]) == t and k[5] > 0 and is_mex[int(k[2])]), np.int64)
              for t in set(int(k[3]) for k in kills)}
    teams = sorted(t for t in set(g.uteam[g.ucls == 2].tolist()) if t >= 0)
    kinds = seat_kinds(path, g, teams)
    ally = {t: g.ally_of.get(t, t) for t in teams}
    m_metal = g.d_metal[g.udef]
    secs = np.unique(g.frames[g.frames % 30 == 0])
    lo = np.searchsorted(g.frames, secs, "left")
    hi = np.searchsorted(g.frames, secs, "right")
    mex_rows = np.flatnonzero((g.ucls == 0) & is_mex[g.udef])
    first = {}
    for i in mex_rows:
        uid = int(g.uid[i])
        if uid not in first:
            first[uid] = (int(g.frames[i]), int(g.uteam[i]), float(x[i]), float(zz[i]))
    res = []
    for t in teams:
        mine = [(f0, px, pz, uid) for uid, (f0, tt, px, pz) in first.items() if tt == t]
        mf = np.array([m[0] for m in mine], np.int64)
        md = np.array([kdeath.get(m[3], 1 << 40) for m in mine], np.int64)
        mx = np.array([m[1] for m in mine])
        mz = np.array([m[2] for m in mine])
        on = []
        info = {}
        for s, a, b in zip(secs, lo, hi):
            live = (mf <= s) & (md > s)
            if not live.any():
                continue
            sl = slice(a, b)
            tm, cl = g.uteam[sl], g.ucls[sl]
            enemy = (cl == 3) & (tm >= 0) & np.array([ally.get(int(v), -1) != ally[t] and int(v) in ally for v in tm])
            if not enemy.any():
                continue
            ex, ez = x[sl][enemy], zz[sl][enemy]
            dm = np.hypot(ex[:, None] - mx[live][None], ez[:, None] - mz[live][None]).min(1)
            intr = dm <= EX_R
            if not intr.any():
                continue
            ix, iz = ex[intr], ez[intr]
            their_m = float(m_metal[sl][enemy][intr].sum())
            cx, cz = ix.mean(), iz.mean()
            ours = (cl == 3) & (np.isin(tm, [u for u in teams if ally[u] == ally[t]]) if ALLIANCE else (tm == t))
            ox, oz = x[sl][ours], zz[sl][ours]
            near = np.hypot(ox - cx, oz - cz) <= OUR_R
            our_m = float(m_metal[sl][ours][near].sum())
            if our_m <= their_m:
                continue
            dmin = np.hypot(ox[:, None] - ix[None], oz[:, None] - iz[None]).min(1) if len(ox) else np.zeros(0)
            com = (cl == 2) & (tm == t)
            cd = np.hypot(x[sl][com][:, None] - ix[None], zz[sl][com][:, None] - iz[None]).min() if com.any() else 1e9
            if s > UNTIL_F:
                break
            close_m = float(m_metal[sl][ours][dmin <= ANSWER_R].sum()) if len(dmin) else 0.0
            on.append(int(s))
            if keep is not None:
                keep.setdefault(t, {})[int(s)] = (ix.copy(), iz.copy(), close_m >= their_m, bool((dmin <= ANSWER_R).any()))
            info[int(s)] = (close_m >= their_m, bool(cd <= ANSWER_R), our_m, their_m,
                            float(np.median(dmin)) if len(dmin) else float("nan"), bool((dmin <= ANSWER_R).any()))
        st, counted = [], set()
        for f0, f1 in stretches(on):
            ss = [s for s in on if f0 <= s <= f1]
            ans = next((s for s in ss if info[s][0]), None)
            touch = next((s for s in ss if info[s][5]), None)
            lf = lost_f.get(t, np.zeros(0, np.int64))
            dead = set(np.flatnonzero((lf >= f0) & (lf <= f1 + END_S * 30)).tolist()) - counted
            counted |= dead
            lost = len(dead)
            st.append({"start_min": round(f0 / 1800, 2), "seconds": (f1 - f0) // 30 + 1,
                       "answer_s": None if ans is None else (ans - f0) // 30, "mex_lost": lost,
                       "touch_s": None if touch is None else (touch - f0) // 30,
                       "commander": any(info[s][1] for s in ss),
                       "weight": round(float(np.median([info[s][2] / max(info[s][3], 1) for s in ss])), 2),
                       "median_dist": round(float(np.nanmedian([info[s][4] for s in ss])))})
        n = len(st)
        answered = [s["answer_s"] for s in st if s["answer_s"] is not None]
        res.append({"game": Path(path).stem, "team": t, "seat": kinds[t], "stretches": n, "kills_known": len(kills) > 0, "seats_in_game": len(teams),
                    "seconds": sum(s["seconds"] for s in st),
                    "unanswered_s": sum(s["seconds"] if s["answer_s"] is None else s["answer_s"] for s in st),
                    "never_answered": round(sum(s["answer_s"] is None for s in st) / n, 3) if n else None,
                    "answer_s_median": float(np.median(answered)) if answered else None,
                    "mex_lost": sum(s["mex_lost"] for s in st),
                    "mex_lost_unanswered": sum(s["mex_lost"] for s in st if s["answer_s"] is None),
                    "commander_share": round(sum(s["commander"] for s in st) / n, 3) if n else None,
                    "median_dist": float(np.median([s["median_dist"] for s in st])) if n else None,
                    **({"detail": st} if detail else {})})
    return res


def summary(rows, seat):
    r = [x for x in rows if x["seat"] == seat]
    st = sum(x["stretches"] for x in r)
    if not st:
        return "%-8s %3d seats, no stretches" % (seat, len(r))
    nev = sum(x["never_answered"] * x["stretches"] for x in r if x["stretches"])
    com = sum(x["commander_share"] * x["stretches"] for x in r if x["stretches"])
    ans = [x["answer_s_median"] for x in r if x["answer_s_median"] is not None]
    secs = sum(x["seconds"] for x in r)
    return ("%-8s %3d seats, %4d stretches (%5.1f min): time unanswered %.2f, never answered %.2f, answer median of "
            "seat medians %s s, extractors lost %d (%d in unanswered), commander went %.2f, median distance %s" % (
                seat, len(r), st, secs / 60, sum(x["unanswered_s"] for x in r) / max(secs, 1), nev / st,
                "%.0f" % np.median(ans) if ans else "-",
                sum(x["mex_lost"] for x in r), sum(x["mex_lost_unanswered"] for x in r), com / st,
                "%.0f" % np.median([x["median_dist"] for x in r if x["median_dist"] is not None])))


def main(a):
    detail = "--detail" in a
    global UNTIL_F, ALLIANCE
    ALLIANCE = "--alliance" in a
    if "--until" in a:
        UNTIL_F = int(float(a[a.index("--until") + 1]) * 1800)
    seats = a[a.index("--seats") + 1].split(",") if "--seats" in a else None
    paths = []
    for p in [x for i, x in enumerate(a) if not x.startswith("--") and (i == 0 or a[i - 1] not in ("--seats", "--until", "--max-seats", "--list"))]:
        paths += [p] if p.endswith(".npz") else find_games([p])
    if "--list" in a:   # a file of npz paths, one per line
        paths += [s.strip() for s in open(a[a.index("--list") + 1], encoding="utf-8") if s.strip()]
    rows = []
    for p in paths:
        try:
            rows += [r for r in game(p, detail) if (seats is None or r["seat"] in seats)
                     and r["seats_in_game"] <= int(a[a.index("--max-seats") + 1] if "--max-seats" in a else 1 << 20)]
        except Exception as e:
            print("skip", p, repr(e)[:160], file=sys.stderr)
    for r in rows:
        print(json.dumps(r))
    for s in sorted({r["seat"] for r in rows}):
        print("SUMMARY " + summary(rows, s))


if __name__ == "__main__":
    main(sys.argv[1:])
