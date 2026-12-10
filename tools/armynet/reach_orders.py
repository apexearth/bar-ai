#!/usr/bin/env python3
"""Order points inside known enemy reach (Fable 12-06, after the traced deaths): of a seat's forward orders (trickle.py's
definition: a batch of armed ground units sent LOCAL_R or more away to a place where the side knows enemy strength,
re-issues left out), how many put the place itself inside the weapon reach of something the side knew there: a
remembered enemy armed ground unit seen in the last FRESH_S within its own range of the place, or a remembered enemy
turret within its range. Per 100 forward orders, and of those how many were covered by an enemy the batch does not
outrange (its metal-weighted range at most the coverer's longest).

Under BARAI_PRED_DIR (pred_batches.py) the predicted teams' orders replace the recorded ones on the recorded states.

    python tools/armynet/reach_orders.py --list <npz list> [--save rows.npz] | --load rows.npz
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import raid_answer  # noqa: E402
import trickle  # noqa: E402
from data import Game  # noqa: E402

FRESH_S = 60.0
COLS = ("seat", "game", "team", "minute", "inside", "inside_unit", "inside_turret", "not_outranging", "odds",
        "kill60", "lost60", "bad", "own1500", "won")
OWN_R = 1500.0   # the confound control (Fable 12-06): own and allied armed ground metal within OWN_R of the place
TRADE_S = 60.0
BANDS = ((0, 0.5), (0.5, 1), (1, 2), (2, 1e9))


def result_of(path):
    """team -> 1 won, 0 lost, nan for a time limit or a game with no result.json (human games)."""
    import json
    rp = Path(__file__).resolve().parents[2] / "matches" / Path(path).stem / "result.json"
    if not rp.exists():
        return lambda team: float("nan")
    r = json.loads(rp.read_text(encoding="utf-8"))
    win = r["result"].get("winner_specs") or []
    spec = {int(e["team"]): e["spec"] for e in r.get("teams") or [] if isinstance(e, dict)}
    return lambda team: (float(spec[team] in win) if win and team in spec else float("nan"))


def game(path):
    g = Game(path, neg_share=0.0)
    z = np.load(path)
    rec = z["decisions"]
    if "ai_decisions" in z.files and len(z["ai_decisions"]):
        have = set(rec[:, 2].astype(np.int64).tolist()) if len(rec) else set()
        ai = z["ai_decisions"]
        ai = ai[~np.isin(ai[:, 2].astype(np.int64), list(have))]
        w = max(rec.shape[1] if rec.ndim == 2 else 0, ai.shape[1])
        rec, ai = (np.pad(m, ((0, 0), (0, w - m.shape[1]))) if m.ndim == 2 else m.reshape(0, w) for m in (rec, ai))
        rec = np.concatenate([rec, ai.astype(rec.dtype)]) if len(rec) else ai
    dec = pred_batches.decisions(path, rec)
    pred = bool(pred_batches.PRED_DIR)
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    metal = g.d_metal[g.udef]
    armed = (g.ucls == trickle.ARMY) & (g.d_g[g.udef] > 0) & built
    teams = sorted(t for t in set(g.uteam[g.ucls == 2].tolist()) if t >= 0)
    # the trade after an order (D, Fable 12-06): a kill goes to its last hitter (hit frames binned up to the next 10)
    last_hit, died, by_killer = {}, {}, {}
    if "trade_hits" in z.files and "kills" in z.files:
        th = z["trade_hits"]
        for r in th[np.argsort(th[:, 0], kind="stable")]:
            last_hit[int(r[2])] = (int(r[0]), int(r[1]))
        for r in z["kills"]:
            f_, vu, vd = int(r[0]), int(r[1]), int(r[2])
            died[vu] = (f_, float(g.d_metal[vd]) if 0 <= vd < len(g.d_metal) else 0.0)
            lh = last_hit.get(vu)
            if int(r[5]) > 0 and lh is not None and lh[0] <= f_ + 10:
                by_killer.setdefault(lh[1], []).append(died[vu])
    kinds = raid_answer.seat_kinds(path, g, teams)
    won_of = result_of(path)
    ally_row = np.array([g.ally_of.get(int(t_), -9) for t_ in g.uteam])
    out = []
    for t in teams:
        if t not in g.ally_of or g.ally_of[t] not in g.allies:
            continue
        ally = g.ally_of[t]
        k = g.allies.index(ally)
        dt = dec[dec[:, 2] == t] if len(dec) else dec
        if not len(dt):
            continue
        keys = np.unique(dt[:, [0, 7]], axis=0)
        bats = []   # every batch of armed ground units with a place, re-issues too: (frame, {uid: metal}, px, pz, centre)
        for fr, gr in keys:
            b = dt[(dt[:, 0] == fr) & (dt[:, 7] == gr)]
            f = int(fr)
            sl = trickle.rows_at(g, f)
            pos = {int(v): i for i, v in enumerate(g.uid[sl])}
            idx = [pos[int(v)] for v in b[:, 3] if int(v) in pos]
            idx = [i for i in idx if g.uteam[sl][i] == t and armed[sl][i]]
            tgt = b[b[:, 5] >= 0]
            if not idx or not len(tgt):
                continue
            bm = metal[sl][idx]
            bats.append((f, {int(g.uid[sl][i]): float(metal[sl][i]) for i in idx}, float(tgt[:, 5].mean()),
                         float(tgt[:, 6].mean()), (float(np.average(x[sl][idx], weights=bm)),
                                                   float(np.average(zz[sl][idx], weights=bm))), sl, idx))
        bf = np.array([v[0] for v in bats], np.int64)
        last = {}
        for bi, (f, um, px, pz, cen, sl, idx) in enumerate(bats):
            ids = set(um)
            bm = metal[sl][idx]
            same = sum(1 for v in ids if v in last and f - last[v][0] <= trickle.REISSUE_S * 30
                       and np.hypot(last[v][1] - px, last[v][2] - pz) <= trickle.REISSUE_R)
            for v in ids:
                last[v] = (f, px, pz)
            if same * 2 > len(ids):
                continue
            if np.hypot(px - cen[0], pz - cen[1]) < trickle.LOCAL_R:
                continue
            mx, mz, md, mage, mst, _, _ = g._memory(k, f - f % 10, ally)
            if not len(md):
                continue
            d = np.hypot(mx - px, mz - pz)
            gun = g.d_g[md] > 0
            arm = ~mst & (g.d_cls[md] == trickle.ARMY) & gun & (d <= trickle.REACH_R)
            tur = mst & gun & (d <= g.d_range[md] + trickle.TURRET_PAD)
            if not (arm | tur).any():
                continue   # not a forward order
            cu = ~mst & (g.d_cls[md] == trickle.ARMY) & gun & (mage <= FRESH_S) & (d <= g.d_range[md])
            ct = mst & gun & (d <= g.d_range[md])
            cov = cu | ct
            own_r = float(np.average(g.d_range[g.udef[sl][idx]], weights=bm))
            # joined (trickle.py): other batches of the seat sent to within JOIN_DEST_R of the place within JOIN_S
            joined = {}
            lo, hi = np.searchsorted(bf, [f - trickle.JOIN_S * 30, f + trickle.JOIN_S * 30 + 1])
            for oj in range(int(lo), int(hi)):
                o = bats[oj]
                if oj != bi and np.hypot(o[2] - px, o[3] - pz) <= trickle.JOIN_DEST_R:
                    joined.update({v: m_ for v, m_ in o[1].items() if v not in ids})
            near = (~mst & (g.d_cls[md] == trickle.ARMY) & gun & (mage <= FRESH_S) & (d <= trickle.REACH_R)) | ct
            odds = (float(bm.sum()) + sum(joined.values())) / max(float(g.d_metal[md[near]].sum()), 1.0)
            if pred:
                kill60 = lost60 = float("nan")   # open loop: the recorded future is not the predicted orders'
            else:
                w1 = f + TRADE_S * 30
                kill60 = sum(m_ for v in ids for f_, m_ in by_killer.get(v, ()) if f <= f_ <= w1)
                lost60 = sum(died[v][1] for v in ids if v in died and f <= died[v][0] <= w1)
            outr = bool(cov.any() and own_r > float(g.d_range[md[cov]].max()))
            ii_ = np.arange(sl.start, sl.stop)
            mine = ii_[armed[ii_] & (ally_row[ii_] == ally)]
            own1500 = float(metal[mine][np.hypot(x[mine] - px, zz[mine] - pz) <= OWN_R].sum())
            out.append({"seat": ("pred-" if pred else "") + kinds.get(t, "?"), "game": Path(path).stem, "team": t,
                        "minute": f / 1800, "inside": bool(cov.any()), "inside_unit": bool(cu.any()),
                        "inside_turret": bool(ct.any()),
                        "not_outranging": bool(cov.any() and not outr),
                        "odds": odds, "kill60": kill60, "lost60": lost60,
                        "bad": bool(cov.any() and (odds < 0.5 or outr)), "own1500": own1500,
                        "won": won_of(t)})
    return out


def report(R):
    print("forward orders whose place is inside known enemy reach, per 100 forward orders (re-issues out)")
    print("  %-14s %-6s %7s | %7s %7s %8s | %13s" % ("seat", "phase", "orders", "inside", "units", "turrets",
                                                     "not outranging"))
    for seat in sorted(set(R["seat"])):
        for ph, lo, hi in (("<8", 0, 8), ("8+", 8, 1e9), ("all", 0, 1e9)):
            s = (R["seat"] == seat) & (R["minute"] >= lo) & (R["minute"] < hi)
            if not s.any():
                continue
            print("  %-14s %-6s %7d | %7.1f %7.1f %8.1f | %13.1f" % (
                seat, ph, s.sum(), 100 * R["inside"][s].mean(), 100 * R["inside_unit"][s].mean(),
                100 * R["inside_turret"][s].mean(), 100 * R["not_outranging"][s].mean()))
    if "bad" in R:
        print("into reach at bad odds (D), per 100 forward orders: inside known reach with local odds under 0.5, or with"
              " a batch that outranges what covers the place (it could have fired from outside)")
        print("  %-16s %7s %6s | %5s %5s %5s" % ("seat", "orders", "bad", "<0.5", "outr", "inside"))
        for seat in sorted(set(R["seat"])):
            s = R["seat"] == seat
            print("  %-16s %7d %6.1f | %5.1f %5.1f %5.1f" % (
                seat, s.sum(), 100 * R["bad"][s].mean(), 100 * (R["inside"][s] & (R["odds"][s] < 0.5)).mean(),
                100 * (R["inside"][s] & ~R["not_outranging"][s]).mean(), 100 * R["inside"][s].mean()))
    if "odds" in R:
        print("orders inside reach, split (D): local odds = the batch's metal plus joined batches' (trickle.py: other"
              " batches of the seat sent within %d of the place within %ds) over the known enemy armed metal there (units"
              " seen in the last %ds within %d, turrets covering it); trade = enemy metal the batch killed and its own"
              " metal lost in the %ds after the order (recorded seats only)" % (
                  trickle.JOIN_DEST_R, trickle.JOIN_S, FRESH_S, trickle.REACH_R, TRADE_S))
        print("  %-14s %-9s %-12s %6s | %8s %8s %6s %8s" % ("seat", "odds", "range", "orders", "killed", "lost",
                                                            "k/l", "net/ord"))
        for seat in sorted(set(R["seat"])):
            for lo, hi in BANDS:
                for rn, rm in (("outranges", ~R["not_outranging"]), ("outranged", R["not_outranging"])):
                    s = (R["seat"] == seat) & R["inside"] & (R["odds"] >= lo) & (R["odds"] < hi) & rm
                    if not s.any() or np.isnan(R["kill60"][s]).all():
                        continue
                    k_, l_ = R["kill60"][s].sum(), R["lost60"][s].sum()
                    print("  %-14s %-9s %-12s %6d | %8.0f %8.0f %6.2f %8.0f" % (
                        seat, "%g-%g" % (lo, hi) if hi < 1e8 else "%g+" % lo, rn, s.sum(), k_, l_, k_ / max(l_, 1.0),
                        (k_ - l_) / s.sum()))
            s = (R["seat"] == seat) & ~R["inside"]
            if s.any() and not np.isnan(R["kill60"][s]).all():
                k_, l_ = R["kill60"][s].sum(), R["lost60"][s].sum()
                print("  %-14s %-9s %-12s %6d | %8.0f %8.0f %6.2f %8.0f" % (seat, "outside", "", s.sum(), k_, l_,
                                                                       k_ / max(l_, 1.0), (k_ - l_) / s.sum()))
    if "own1500" in R:
        print("the trade of orders inside reach at odds 1+, controlled (Fable 12-06): by own and allied armed ground metal"
              " within %d of the place at the order (the batch included), and by the game's result for that side" % OWN_R)
        print("  %-14s %-14s %6s | %8s %8s %6s %8s" % ("seat", "control", "orders", "killed", "lost", "k/l", "net/ord"))
        base = R["inside"] & (R["odds"] >= 1)
        for seat in sorted(set(R["seat"])):
            rows_ = [("own <3k", R["own1500"] < 3000), ("own 3-10k", (R["own1500"] >= 3000) & (R["own1500"] < 10000)),
                     ("own 10k+", R["own1500"] >= 10000), ("game won", R["won"] == 1), ("game lost", R["won"] == 0),
                     ("time limit", np.isnan(R["won"].astype(float)))]
            for nm, m in rows_:
                s = (R["seat"] == seat) & base & m
                if not s.any() or np.isnan(R["kill60"][s]).all():
                    continue
                k_, l_ = R["kill60"][s].sum(), R["lost60"][s].sum()
                print("  %-14s %-14s %6d | %8.0f %8.0f %6.2f %8.0f" % (seat, nm, s.sum(), k_, l_, k_ / max(l_, 1.0),
                                                                     (k_ - l_) / s.sum()))
    print("  units: inside the range of an enemy armed ground unit seen in the last %ds; turrets: of a remembered turret;"
          " not outranging: covered by an enemy whose range is at least the batch's metal-weighted range" % FRESH_S)


def main(a):
    if "--load" in a:
        z = np.load(a[a.index("--load") + 1], allow_pickle=True)
        report({c: z[c] for c in z.files})
        return 0
    paths = []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
    rows = []
    for p in paths:
        try:
            rows += game(p)
        except FileNotFoundError as e:
            print("skip %s: %s" % (Path(p).stem, e), file=sys.stderr)
            continue
        print("%s done, %d forward orders" % (Path(p).stem, len(rows)), file=sys.stderr, flush=True)
    if not rows:
        print("no forward orders")
        return 1
    R = {c: np.array([r[c] for r in rows]) for c in COLS}
    if "--save" in a:
        np.savez_compressed(a[a.index("--save") + 1], **R)
    report(R)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
