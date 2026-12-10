#!/usr/bin/env python3
"""Raid stand (Fable 12-06, his watch: our army stood beside its own turrets while a raid killed them): when enemy armed
ground units hit a seat's buildings and an own armed ground group stands near, does the seat send that group, how,
and where; and what each model's heads say on the same state.

An event: enemy armed ground units (built, ground weapons) damage buildings of the seat. Hits on the seat's buildings
less than GAP_S apart and within SAME_R of the event's first hit join it. At the event's start f0 (its first hit, on
the STEP grid):
- raiders: the enemy armed ground units the side knows (data.Game._memory, seen within FRESH_S) within RAID_R of the
  hit buildings; raid centre = their metal-weighted centre; their metal. No known raider: no event.
- the group: the seat's force (Game.example's force partition, what the model clicks) with 2+ armed ground units
  whose centre is nearest the raid centre, within NEAR_R. None: no event.
- odds: (group metal + the seat's built armed buildings whose range covers the raid centre) / raiders' metal.
Recorded response: the first decision of the seat on any of the group's units in [f0, f0 + 20 s]: within 5 / 10 / 20 s,
its kind (the batch's commonest: 0 stop, 1 move, 2 fight, 3 attack a target, 4 area attack, 5 patrol), its place
(the batch's mean target) as distance to the raid centre and as on (within ON_R of the centre or a raider), short
(between the group and the raid: projection on the group->raid line in (0, 1) and within LANE_R of it), or elsewhere.
Trade: over (f0, f0 + 60 s], within TRADE_R of the raid centre, the metal of the seat's side killed by the enemy
(buildings separately) and the enemy metal killed.
Model readings on the same state (open loop): the group force's act p per step and the chance of a click within 5 /
10 / 20 s at that p (1 - (1 - p)^steps), the kind head's argmax, the place head's argmax cell + offset as above.

    python tools/armynet/raid_stand.py --list <npz list> [--seats human] [--model name=ckpt ...] [--save rows.npz]
    python tools/armynet/raid_stand.py --load rows.npz
Run with the switches the checkpoints were trained under (ARMYNET_DEFS, BARAI_ABSENT, BARAI_GLAYER, BARAI_BLOCKS,
BARAI_BLOCK_MIN); every model reads the same example.
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import raid_answer  # noqa: E402
from data import STEP, Game  # noqa: E402

GAP_S, SAME_R, RAID_R, NEAR_R, FRESH_S = 30.0, 2000.0, 800.0, 1500.0, 10.0
ON_R, LANE_R, TRADE_R, TRADE_S, TURRET_PAD = 600.0, 600.0, 1500.0, 60.0, 100.0
WITHIN = (5, 10, 20)
ARMY, STATIC = 3, 0
BANDS = ((0, 0.5, "<0.5"), (0.5, 1, "0.5-1"), (1, 2, "1-2"), (2, 1e18, ">2"))
KIND = ("stop", "move", "fight", "attack", "area", "patrol")
PLACE = ("on", "short", "elsewhere", "none")


def rows_at(g, f):
    a, b = np.searchsorted(g.frames, [f, f + 1])
    return slice(int(a), int(b))


def place_class(px, pz, gx, gz, cx, cz, rx, rz):
    if min(np.hypot(px - cx, pz - cz), np.hypot(rx - px, rz - pz).min()) <= ON_R:
        return 0
    v = np.array([cx - gx, cz - gz])
    L2 = float(v @ v)
    if L2 > 0:
        s = float(np.array([px - gx, pz - gz]) @ v) / L2
        perp = abs((px - gx) * v[1] - (pz - gz) * v[0]) / np.sqrt(L2)
        if 0 < s < 1 and perp <= LANE_R:
            return 1
    return 2


def load_models(specs):
    if not specs:
        return []
    import torch
    from model import ArmyNet, arch_of, load_widened
    torch.set_num_threads(4)
    return [(n, load_widened(ArmyNet(*arch_of(p)), p, "cpu", log=lambda s: None).eval()) for n, p in specs]


def read_models(models, ex, k, g):
    import torch
    from data import BLOCKS, G, collate
    b = {kk: tuple(torch.as_tensor(x) for x in v) if isinstance(v, tuple) else torch.as_tensor(v)
         for kk, v in collate([ex]).items()}
    out = []
    for _, m in models:
        with torch.no_grad():
            o = m(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                  pack=b.get("pack") if BLOCKS else None)
            fo = m.forces(o["h"], o["u64"], b["force"], g=m.glayer_inputs(o, b))
            p = float(torch.sigmoid(fo["act"][0, k].float()))
            kd = int(fo["kind"][0, k].argmax())
            cell = fo["cells"][0].argmax(-1)
            off = m.offset_at(fo["fh"], o["u64"], cell[None])[0].cpu().numpy()
        c = int(cell[k])
        out.append((p, kd, (c % G + off[k, 0]) / G * g.mapx, (c // G + off[k, 1]) / G * g.mapz))
    return out


def game(path, seats, models):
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
    hits = g.hits
    kills = z["kills"] if "kills" in z.files else np.zeros((0, 8))
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    built = u[:, 9] >= 1.0
    metal = g.d_metal[g.udef]
    o = np.lexsort((g.frames, g.uid))
    first = np.r_[True, g.uid[o][1:] != g.uid[o][:-1]]
    u_def = dict(zip(g.uid[o][first].tolist(), g.udef[o][first].tolist()))
    u_team = dict(zip(g.uid[o][first].tolist(), g.uteam[o][first].tolist()))
    teams = sorted(t for t in set(g.uteam[g.ucls == 2].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, teams)
    out = []
    for t in teams:
        if kinds.get(t) not in seats or t not in g.ally_of or g.ally_of[t] not in g.allies:
            continue
        ally = g.ally_of[t]
        ka = g.allies.index(ally)
        dt = rec[rec[:, 2] == t] if len(rec) else rec
        # the seat's buildings hit by enemy armed ground units
        ev = []
        for fr, a, v, _ in hits:
            vd, vt = u_def.get(int(v)), u_team.get(int(v))
            ad, at_ = u_def.get(int(a)), u_team.get(int(a))
            if vt != t or vd is None or g.d_cls[vd] != STATIC or ad is None or at_ is None:
                continue
            if g.ally_of.get(at_, -9) == ally or g.d_cls[ad] != ARMY or g.d_g[ad] <= 0:
                continue
            p = g._pos(int(v), int(fr))
            if p is None:
                continue
            f = int(fr)
            if ev and f - ev[-1]["last"] <= GAP_S * 30 and np.hypot(p[0] - ev[-1]["x"], p[1] - ev[-1]["z"]) <= SAME_R:
                ev[-1]["last"] = f
                ev[-1]["hx"].append(p[0])
                ev[-1]["hz"].append(p[1])
                continue
            ev.append({"f0": f - f % STEP, "last": f, "x": p[0], "z": p[1], "hx": [p[0]], "hz": [p[1]]})
        for e in ev:
            f0 = e["f0"]
            mx, mz, md, mage, mst, _, _ = g._memory(ka, f0, ally)
            if not len(md):
                continue
            hx, hz = np.array(e["hx"][:1]), np.array(e["hz"][:1])
            dh = np.hypot(mx[:, None] - hx[None], mz[:, None] - hz[None]).min(1)
            rd = ~mst & (g.d_cls[md] == ARMY) & (g.d_g[md] > 0) & (mage <= FRESH_S) & (dh <= RAID_R)
            if not rd.any():
                continue
            rm = g.d_metal[md[rd]]
            em = float(rm.sum())
            cx, cz = float(np.average(mx[rd], weights=rm)), float(np.average(mz[rd], weights=rm))
            ex = g.example(t, f0)
            if ex is None or not len(ex["tok"]) or "force" not in ex:
                continue
            sl = rows_at(g, f0)
            pos = {int(v): i for i, v in enumerate(g.uid[sl])}
            force, uids = np.asarray(ex["force"]), np.asarray(ex["uid"])
            best = None
            for k in np.unique(force[force >= 0]):
                if k >= len(ex["f_mask"]) or not ex["f_mask"][k]:
                    continue
                ii = [pos.get(int(v)) for v in uids[force == k]]
                ii = [i for i in ii if i is not None and g.uteam[sl][i] == t and g.ucls[sl][i] == ARMY
                      and g.d_g[g.udef[sl][i]] > 0 and built[sl][i]]
                if len(ii) < 2:
                    continue
                gm = metal[sl][ii]
                gx, gz = float(np.average(x[sl][ii], weights=gm)), float(np.average(zz[sl][ii], weights=gm))
                d = float(np.hypot(gx - cx, gz - cz))
                if d <= NEAR_R and (best is None or d < best[0]):
                    best = (d, int(k), ii, gx, gz, float(gm.sum()))
            if best is None:
                continue
            d0, k, ii, gx, gz, gm = best
            tur = ((g.uteam[sl] == t) & (g.ucls[sl] == STATIC) & built[sl] & (g.d_g[g.udef[sl]] > 0)
                   & (np.hypot(x[sl] - cx, zz[sl] - cz) <= g.d_range[g.udef[sl]] + TURRET_PAD))
            tm = float(metal[sl][tur].sum())
            members = set(int(v) for v in g.uid[sl][ii])
            row = {"seat": kinds[t], "game": Path(path).stem, "team": t, "minute": f0 / 1800, "odds": (gm + tm) / em,
                   "gm": gm, "tm": tm, "em": em, "dist": d0, "n": len(ii)}
            # recorded response
            q = (dt[:, 0] >= f0) & (dt[:, 0] <= f0 + WITHIN[-1] * 30) & np.isin(dt[:, 3].astype(np.int64), list(members))
            r = dt[q]
            if len(r):
                f1 = r[:, 0].min()
                b = r[r[:, 0] == f1]
                kd = int(np.bincount(b[:, 4].astype(np.int64), minlength=6).argmax())
                tg = b[b[:, 5] >= 0]
                row["t_s"] = (f1 - f0) / 30
                row["kind"] = kd
                if kd == 0 or not len(tg):
                    row["pdist"], row["place"] = np.nan, 3
                else:
                    px, pz = float(tg[:, 5].mean()), float(tg[:, 6].mean())
                    row["pdist"] = float(np.hypot(px - cx, pz - cz))
                    row["place"] = place_class(px, pz, gx, gz, cx, cz, mx[rd], mz[rd])
            else:
                row["t_s"], row["kind"], row["pdist"], row["place"] = np.nan, -1, np.nan, -1
            # trade
            kk = kills[(kills[:, 0] > f0) & (kills[:, 0] <= f0 + TRADE_S * 30) & (kills[:, 5] > 0)] if len(kills) else kills
            if len(kk):
                near = np.hypot(kk[:, 6] - cx, kk[:, 7] - cz) <= TRADE_R
                kal = np.array([g.ally_of.get(int(v), -9) for v in kk[:, 3]])
                kmet = g.d_metal[np.clip(kk[:, 2].astype(np.int64), 0, len(g.d_metal) - 1)]
                kst = g.d_cls[np.clip(kk[:, 2].astype(np.int64), 0, len(g.d_cls) - 1)] == STATIC
                row["lost"] = float(kmet[near & (kal == ally)].sum())
                row["lost_b"] = float(kmet[near & (kal == ally) & kst].sum())
                row["killed"] = float(kmet[near & (kal != ally) & (kal >= 0)].sum())
            else:
                row["lost"] = row["lost_b"] = row["killed"] = 0.0
            for (name, _), (p, kd, px, pz) in zip(models, read_models(models, ex, k, g)):
                row[name + ":p"] = p
                row[name + ":kind"] = kd
                row[name + ":pdist"] = np.nan if kd == 0 else float(np.hypot(px - cx, pz - cz))
                row[name + ":place"] = 3 if kd == 0 else place_class(px, pz, gx, gz, cx, cz, mx[rd], mz[rd])
            out.append(row)
    return out


def report(R, names):
    seats = sorted(set(R["seat"]))
    print("raid stand: enemy armed ground hitting the seat's buildings, an own group of 2+ armed ground units within "
          "%d of the raid; odds = (group + covering turrets) / known raiders' metal" % NEAR_R)
    for seat in seats:
        S = R["seat"] == seat
        print("\n%s: events per band" % seat)
        for lo, hi, nm in BANDS:
            s = S & (R["odds"] >= lo) & (R["odds"] < hi)
            print("  %-6s %6d  (games %d, median group %d units, %.0f metal vs %.0f raiders, turrets %.0f)" % (
                nm, s.sum(), len(set(R["game"][s])), np.median(R["n"][s]) if s.any() else 0,
                np.median(R["gm"][s]) if s.any() else 0, np.median(R["em"][s]) if s.any() else 0,
                np.median(R["tm"][s]) if s.any() else 0))
        print("\n%s recorded: ordered within %s s | first order kind %s | place %s, median dist | 60 s: own lost "
              "(buildings) / enemy killed, per event" % (seat, "/".join(map(str, WITHIN)), "/".join(KIND[:4]),
                                                         "/".join(PLACE[:3])))
        for lo, hi, nm in BANDS:
            s = S & (R["odds"] >= lo) & (R["odds"] < hi)
            if not s.any():
                continue
            t_s = R["t_s"][s]
            w = " ".join("%.2f" % np.mean(t_s <= v) for v in WITHIN)
            kd = R["kind"][s]
            o = kd >= 0
            ks = " ".join("%.2f" % (np.mean(kd[o] == i) if o.any() else 0) for i in range(4))
            pl = R["place"][s]
            pq = pl >= 0
            ps = " ".join("%.2f" % (np.mean(pl[pq] == i) if pq.any() else 0) for i in range(3))
            pdm = np.nanmedian(R["pdist"][s]) if np.isfinite(R["pdist"][s]).any() else np.nan
            print("  %-6s %s | %s | %s %5.0f | %6.0f (%5.0f) / %6.0f" % (
                nm, w, ks, ps, pdm, R["lost"][s].mean(), R["lost_b"][s].mean(), R["killed"][s].mean()))
        for name in names:
            print("\n%s on the same states: click within %s s at its p (mean p) | kind argmax %s | place %s, "
                  "median dist" % (name, "/".join(map(str, WITHIN)), "/".join(KIND[:4]), "/".join(PLACE[:3])))
            for lo, hi, nm in BANDS:
                s = S & (R["odds"] >= lo) & (R["odds"] < hi)
                if not s.any():
                    continue
                p = R[name + ":p"][s]
                w = " ".join("%.2f" % np.mean(1 - (1 - p) ** (v * 30 / STEP)) for v in WITHIN)
                kd = R[name + ":kind"][s]
                ks = " ".join("%.2f" % np.mean(kd == i) for i in range(4))
                pl = R[name + ":place"][s]
                ps = " ".join("%.2f" % np.mean(pl == i) for i in range(3))
                pd = R[name + ":pdist"][s]
                pdm = np.nanmedian(pd) if np.isfinite(pd).any() else np.nan
                print("  %-6s %s (%.3f) | %s | %s %5.0f" % (nm, w, p.mean(), ks, ps, pdm))
    print("\nplace: on = within %d of the raid centre or a raider; short = between the group and the raid (projection "
          "in (0, 1), within %d of the line); elsewhere = the rest; a stop has no place" % (ON_R, LANE_R))


def main(a):
    if "--load" in a:
        z = np.load(a[a.index("--load") + 1], allow_pickle=True)
        R = {c: z[c] for c in z.files}
        names = sorted({c.split(":")[0] for c in R if ":" in c})
        report(R, names)
        return 0
    paths, specs = [], []
    for i, v in enumerate(a):
        if v == "--list":
            paths += [s.strip() for s in open(a[i + 1], encoding="utf-8") if s.strip()]
        if v == "--model":
            n, p = a[i + 1].split("=", 1)
            specs.append((n, p))
    seats = set(a[a.index("--seats") + 1].split(",")) if "--seats" in a else {"human"}
    models = load_models(specs)
    rows = []
    for p in paths:
        try:
            rows += game(p, seats, models)
        except FileNotFoundError as e:
            print("skip %s: %s" % (Path(p).stem, e), file=sys.stderr)
        print("%s done, %d events" % (Path(p).stem, len(rows)), file=sys.stderr, flush=True)
    if not rows:
        print("no events")
        return 1
    cols = sorted({c for r in rows for c in r})
    R = {c: np.array([r.get(c, np.nan) for r in rows]) for c in cols}
    if "--save" in a:
        np.savez_compressed(a[a.index("--save") + 1], **R)
    report(R, [n for n, _ in specs])
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
