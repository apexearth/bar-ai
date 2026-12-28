#!/usr/bin/env python3
"""Does the native AI's live View match what the recorder makes of the same game? Table by table.

    python tools/native_live_check.py [smoke_dir] [--team 0]     (default: the newest G:/bar-ai-archive/native-smoke/*)

1. plays the smoke game's demo through the recorder (tools/replay_orders.py) -> <smoke>/rec/<stem>/orders.txt.gz
2. turns it into arrays with tools/game_view.py's view_one -> <smoke>/view/<stem>.npz (not the training views)
3. compares each live dump dumps/team<t>_f<F>.bla with the recording cut at frame F, keeping of the recording only
   what team t's ally team could know: its own and allied rows, and enemy rows it had in sight or on radar.
Writes <smoke>/live_check.txt. The recorder run is one engine: same gates as native_smoke.py.
"""
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples  # noqa: E402
import game_view  # noqa: E402
import native_smoke  # noqa: E402
import native_view  # noqa: E402
import replay_orders  # noqa: E402

UCOLS = ["frame", "uid", "defid", "team", "x", "z", "vx", "vz", "health", "build", "sight", "cmd", "tx", "tz", "fire",
         "move", "lost", "fly", "last_order", "idle_since", "moved10", "moved30", "facing"]
ECOLS = ["frame", "team", "m_cur", "m_store", "m_pull", "m_inc", "m_exp", "e_cur", "e_store", "e_pull", "e_inc", "e_exp"]


def record(smoke, minutes):
    demo = sorted(smoke.glob("*.sdfz"))[-1]
    rec = smoke / "rec" / demo.stem
    if not (rec / "orders.txt.gz").exists():
        why = native_smoke.gate()
        if why:
            raise SystemExit("not starting the recorder: " + why)
        rec.mkdir(parents=True, exist_ok=True)
        print("recording", demo.name, flush=True)
        print("wall %s s, gz %s" % replay_orders.run(demo, rec, max_min=minutes), flush=True)
    out = smoke / "view"
    out.mkdir(exist_ok=True)
    print(game_view.view_one((rec, None, minutes, True, str(out))))
    return out / (demo.stem + ".npz")


def describe(name, a, b):
    """One line on how two same-shaped number arrays differ."""
    if a.shape != b.shape:
        return "%s: shapes %s vs %s" % (name, a.shape, b.shape)
    d = np.abs(a.astype(np.float64) - b.astype(np.float64))
    n = int((d > 1e-6).sum())
    return "%s: %s" % (name, "equal" if n == 0 else "%d of %d differ, max %.4g" % (n, d.size, d.max()))


def compare_rows(out, title, rec, live, cols, key, skip=()):
    """Rows matched on `key` columns: counts on each side, then per column how many matched rows differ."""
    rk = {tuple(r[list(key)]): r for r in rec}
    lk = {tuple(r[list(key)]): r for r in live}
    both = sorted(set(rk) & set(lk))
    out.append("  %s: recording %d, live %d, matched %d, only recording %d, only live %d" % (
        title, len(rk), len(lk), len(both), len(set(rk) - set(lk)), len(set(lk) - set(rk))))
    for side, ks in (("only recording", sorted(set(rk) - set(lk))), ("only live", sorted(set(lk) - set(rk)))):
        if ks:
            out.append("    %s e.g. %s" % (side, [list(map(float, (rk if side == "only recording" else lk)[k]))
                                              for k in ks[:2]]))
    if not both:
        return
    R = np.array([rk[k] for k in both], np.float64)
    L = np.array([lk[k] for k in both], np.float64)
    for c, name in enumerate(cols):
        if c in key or name in skip:
            continue
        d = np.abs(R[:, c] - L[:, c])
        bad = d > 1e-6
        if bad.any():
            i = int(np.argmax(d))
            out.append("    %-8s %5d differ (%.0f%%), median %.3g, max %.4g; e.g. recording %.4g live %.4g" % (
                name, bad.sum(), 100 * bad.mean(), np.median(d[bad]), d.max(), R[i, c], L[i, c]))
            if name in ("fire", "move", "fly", "last_order", "idle_since"):     # which units: (frame, uid, defid, recording, live), up to 6
                out.append("      rows: %s" % [(int(R[j, 0]), int(R[j, 1]), int(R[j, 2]), R[j, c], L[j, c])
                                              for j in np.nonzero(bad)[0][:6]])


def queues_of(q, qi, uids, F):
    out = defaultdict(list)
    for fr, uid, n, s, cnt in q:
        if fr <= F and uid in uids:
            out[int(uid)].append((int(fr), int(n), tuple(map(tuple, np.round(qi[s:s + cnt], 3).tolist()))))
    return out


def check(rec, live, team, F):
    out = []
    meta = json.loads(str(np.load(rec)["meta"]))
    z = native_view.view_arrays(rec)
    teams = {int(k): v["ally"] for k, v in meta["teams"].items()}
    ally = teams[team]
    bit = meta["allies"].index(ally) * 2
    lt = {int(r[0]): int(r[1]) for r in live["teams"]}
    out.append("meta: size %s/%s, wind %s/%s, max_units %s/%s, allies %s/%s, teams same %s" % (
        z["size"].tolist(), live["size"].tolist(), z["wind"].tolist(), live["wind"].tolist(), z["max_units"].tolist(),
        live["max_units"].tolist(), z["allies"].tolist(), live["allies"].tolist(), teams == lt))
    out.append(describe("stats", z["stats"], live["stats"]))
    if z["stats"].shape == live["stats"].shape:
        bad = np.argwhere(np.abs(z["stats"] - live["stats"]) > 1e-6)
        for d, c in bad[:6]:
            out.append("    def %d (%s) %s: recording %.6g live %.6g" % (d, meta["names"].get(str(d)), meta["stat_names"][c],
                                                                       z["stats"][d, c], live["stats"][d, c]))
    ro = defaultdict(list)
    lo = defaultdict(list)
    for b, d in z["opts"]:
        ro[int(b)].append(int(d))
    for b, d in live["opts"]:
        lo[int(b)].append(int(d))
    out.append("opts: %d builders recording, %d live, same lists %s" % (len(ro), len(lo), dict(ro) == dict(lo)))
    out.append(describe("heights", z["heights"], live["heights"]) + ", hstep %s/%s" % (z["hstep"][0], live["hstep"][0]))
    out.append(describe("spots", z["spots"], live["spots"]))
    # features known at F
    rf = z["feats"][z["feats"][:, 5] <= F].copy()
    rf[rf[:, 6] > F, 6] = 1e9
    out.append("feats:")
    compare_rows(out, "features", rf, live["feats"], ["fid", "x", "z", "metal", "energy", "born", "gone"], (0,))
    # units: what this ally team could know
    U = z["units"][z["units"][:, 0] <= F]
    ua = np.array([teams.get(int(t), -1) for t in U[:, 3]])
    friendly = ua == ally
    seen = ((U[:, 10].astype(np.int64) >> bit) & 3) > 0
    LU = live["units"]
    la = np.array([teams.get(int(t), -1) for t in LU[:, 3]])
    out.append("units (key frame, uid, sight):")
    lf = LU[la == ally].copy()
    rf = U[friendly].copy()
    # fire and move state: the live AI knows only its own units' (the tokens read no other); the recording has all
    rf[rf[:, 3] != team, 14], rf[rf[:, 3] != team, 15] = examples.FIRE_DEFAULT, examples.MOVE_DEFAULT
    rf[rf[:, 3] != team, 17] = 0
    for arr in (lf, rf):
        arr[arr[:, 3] != team, 20:22] = -1      # how far it got: own units' only
    rf[rf[:, 3] != team, 18:20] = -1      # last order and idle since: own units only (12-22)
    for arr in (lf, rf):
        arr[:, 10] = (arr[:, 10].astype(np.int64) >> bit) & 3     # the bits this ally team can know
    for name, rsel, lsel in (("own", rf[:, 3] == team, lf[:, 3] == team), ("allied", rf[:, 3] != team, lf[:, 3] != team)):
        compare_rows(out, name + " U", rf[rsel & (rf[:, 10] > 0)], lf[lsel & (lf[:, 10] > 0)], UCOLS, (0, 1))
        compare_rows(out, name + " N", rf[rsel & (rf[:, 10] == 0)], lf[lsel & (lf[:, 10] == 0)], UCOLS, (0, 1))
    re_ = U[~friendly & seen].copy()
    le = LU[la != ally].copy()
    for arr in (re_, le):          # an enemy's states and health lost are not in its tokens: not compared
        arr[:, 14], arr[:, 15], arr[:, 16], arr[:, 17] = examples.FIRE_DEFAULT, examples.MOVE_DEFAULT, 0, 0
        arr[:, 18:20] = -1
        arr[:, 20:] = -1
        arr[:, 10] = (arr[:, 10].astype(np.int64) >> bit) & 3
    compare_rows(out, "enemy in sight", re_[re_[:, 10].astype(np.int64) & 1 > 0], le[le[:, 10].astype(np.int64) & 1 > 0], UCOLS, (0, 1))
    fr = {(int(u), int(f)) for f, u in z["fin"][:, :2] if f <= F and int(u) in set(lf[:, 1].astype(int))} if "fin" in z else set()
    lv = {(int(u), int(f)) for f, u in live["fin"]}
    lag = [min([b - f for w, b in lv if w == u and b >= f], default=None) for u, f in fr]
    out.append("finished buildings: recording %d, live %d; live later by (frames, None: missing) %s; enemy commanders live %d"
               % (len(fr), len(lv), dict(Counter(None if x is None else x // 10 * 10 for x in lag)), int(live["enemy_coms"][0])))
    compare_rows(out, "enemy radar only", re_[re_[:, 10] == 2], le[le[:, 10] == 2], UCOLS, (0, 1))
    out.append("econ:")
    E = z["econ"]
    compare_rows(out, "own team", E[(E[:, 1] == team) & (E[:, 0] <= F)], live["econ"], ECOLS, (0,))
    own = set(U[U[:, 3] == team, 1].astype(int).tolist()) | set(LU[LU[:, 3] == team, 1].astype(int).tolist())
    rq = queues_of(z["queues"], z["qitems"], own, F)
    lq = queues_of(live["queues"], live["qitems"], own, F)
    same = sum(rq.get(u) == lq.get(u) for u in set(rq) | set(lq))
    out.append("queues: %d builders recording, %d live, identical histories %d" % (len(rq), len(lq), same))
    for u in sorted(set(rq) | set(lq)):
        a, b = rq.get(u, []), lq.get(u, [])
        if a != b:
            i = next((k for k in range(min(len(a), len(b))) if a[k] != b[k]), min(len(a), len(b)))
            out.append("    uid %d: %d vs %d rows, first difference at row %d: rec %s / live %s" % (
                u, len(a), len(b), i, a[i] if i < len(a) else None, b[i] if i < len(b) else None))
    O = z["orders"]
    ro = O[(O[:, 1] == team) & (O[:, 0] <= F + 30)]
    lo_ = live["orders"]
    key = lambda r: (int(r[2]), int(r[4]), int(r[5]), tuple(r[8:17].tolist()))  # noqa: E731
    rc, lc = Counter(map(key, ro)), Counter(map(key, lo_))
    out.append("orders: recording %d, live %d, same (uid, cmd, mods, params) %d" % (
        len(ro), len(lo_), sum((rc & lc).values())))
    fd = [r[0] - l[0] for l in lo_ for r in ro if key(r) == key(l)]
    out.append("    recording frame - send frame: %s" % dict(Counter(int(x) for x in fd)))
    for r in ro:
        if rc[key(r)] > lc.get(key(r), 0):
            out.append("    only recording: %s" % r.tolist())
            break
    D = z["dead"]
    rd = D[(D[:, 0] <= F) & (np.array([teams.get(int(t), -1) for t in D[:, 3]]) == ally)]
    LD = live["dead"]
    out.append("dead:")
    compare_rows(out, "friendly", rd, LD[np.array([teams.get(int(t), -1) for t in LD[:, 3]]) == ally] if len(LD) else LD,
                 ["frame", "uid", "defid", "team", "x", "z", "att_team"], (1,))
    return out


def main(smoke=None, team=0):
    smoke = Path(smoke) if smoke else sorted(p for p in native_smoke.ROOT.iterdir() if p.is_dir())[-1]
    dumps = sorted(smoke.glob("dumps/team%d_f*.bla" % team), key=lambda p: int(p.stem.split("_f")[1]))
    minutes = max(int(p.stem.split("_f")[1]) for p in dumps) / 1800 + 0.2
    rec = record(smoke, minutes)
    lines = ["live check %s team %d" % (smoke, team)]
    for p in dumps:
        F = int(p.stem.split("_f")[1])
        lines += ["", "==== frame %d ====" % F] + check(rec, native_view.load(p), team, F)
    (smoke / ("live_check_team%d.txt" % team)).write_text("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    a = sys.argv[1:]
    t = int(a[a.index("--team") + 1]) if "--team" in a else 0
    pos = [x for i, x in enumerate(a) if not x.startswith("--") and (i == 0 or a[i - 1] != "--team")]
    main(pos[0] if pos else None, t)
