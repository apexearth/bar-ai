#!/usr/bin/env python3
"""Where the model's place mass goes on a seat's good forward orders (Fable 12-06, E): forward orders (reach_orders.py's
definition, joined batches in the odds) whose place stayed outside known enemy reach, or went inside at local odds of
0.5 or more. On each, the model reads the recorded state and gives the ordered force's place distribution; its mass is
split by where it lies against the seat's own place: within SAME_R of it; inside known reach; further forward or
further back along our-base-to-theirs; on a remembered enemy building (within SAME_R). Mean shares, and where the
argmax cell falls. Human seats by default. Run under the checkpoint's env.txt.

    python tools/armynet/place_mass.py --model <pt> --list <npz list> [--seat human] [--per-game 200] [--out f.txt]
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import raid_answer  # noqa: E402
import trickle  # noqa: E402
from data import BLOCKS, G, Game, base_axis, collate  # noqa: E402

SAME_R = 600.0
FRESH_S = 60.0
CATS = ("same", "inside reach", "forward", "back", "enemy building", "sideways")


def orders(g, path, seat):
    """(team, frame, uid set, px, pz, inside, odds) of the seat's forward orders."""
    z = np.load(path)
    dec = pred_batches.decisions(path, z["decisions"])
    u = g.units
    x, zz = u[:, 4].astype(np.float64), u[:, 5].astype(np.float64)
    metal = g.d_metal[g.udef]
    armed = (g.ucls == trickle.ARMY) & (g.d_g[g.udef] > 0) & (u[:, 9] >= 1.0)
    teams = sorted(t for t in set(g.uteam[g.ucls == 2].tolist()) if t >= 0)
    kinds = raid_answer.seat_kinds(path, g, teams)
    out = []
    for t in teams:
        if kinds.get(t) != seat or t not in g.ally_of or g.ally_of[t] not in g.allies:
            continue
        ally = g.ally_of[t]
        k = g.allies.index(ally)
        dt = dec[dec[:, 2] == t] if len(dec) else dec
        bats = []
        for fr, gr in (np.unique(dt[:, [0, 7]], axis=0) if len(dt) else []):
            b = dt[(dt[:, 0] == fr) & (dt[:, 7] == gr)]
            sl = trickle.rows_at(g, int(fr))
            pos = {int(v): i for i, v in enumerate(g.uid[sl])}
            idx = [pos[int(v)] for v in b[:, 3] if int(v) in pos]
            idx = [i for i in idx if g.uteam[sl][i] == t and armed[sl][i]]
            tgt = b[b[:, 5] >= 0]
            if idx and len(tgt):
                bm = metal[sl][idx]
                bats.append((int(fr), {int(g.uid[sl][i]): float(metal[sl][i]) for i in idx}, float(tgt[:, 5].mean()),
                             float(tgt[:, 6].mean()), float(np.average(x[sl][idx], weights=bm)),
                             float(np.average(zz[sl][idx], weights=bm))))
        bf = np.array([v[0] for v in bats], np.int64)
        last = {}
        for bi, (f, um, px, pz, cx, cz) in enumerate(bats):
            ids = set(um)
            same = sum(1 for v in ids if v in last and f - last[v][0] <= trickle.REISSUE_S * 30
                       and np.hypot(last[v][1] - px, last[v][2] - pz) <= trickle.REISSUE_R)
            for v in ids:
                last[v] = (f, px, pz)
            if same * 2 > len(ids) or np.hypot(px - cx, pz - cz) < trickle.LOCAL_R:
                continue
            mx, mz, md, mage, mst, _, _ = g._memory(k, f - f % 10, ally)
            if not len(md):
                continue
            d = np.hypot(mx - px, mz - pz)
            gun = g.d_g[md] > 0
            if not ((~mst & (g.d_cls[md] == trickle.ARMY) & gun & (d <= trickle.REACH_R))
                    | (mst & gun & (d <= g.d_range[md] + trickle.TURRET_PAD))).any():
                continue
            cu = ~mst & (g.d_cls[md] == trickle.ARMY) & gun & (mage <= FRESH_S) & (d <= g.d_range[md])
            ct = mst & gun & (d <= g.d_range[md])
            joined = {}
            lo, hi = np.searchsorted(bf, [f - trickle.JOIN_S * 30, f + trickle.JOIN_S * 30 + 1])
            for oj in range(int(lo), int(hi)):
                o = bats[oj]
                if oj != bi and np.hypot(o[2] - px, o[3] - pz) <= trickle.JOIN_DEST_R:
                    joined.update({v: m_ for v, m_ in o[1].items() if v not in ids})
            near = (~mst & (g.d_cls[md] == trickle.ARMY) & gun & (mage <= FRESH_S) & (d <= trickle.REACH_R)) | ct
            odds = (sum(um.values()) + sum(joined.values())) / max(float(g.d_metal[md[near]].sum()), 1.0)
            out.append((t, k, ally, f, ids, px, pz, bool((cu | ct).any()), odds))
    return out


def main(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    import torch

    from model import ArmyNet, arch_of, load_widened
    dev = "cuda" if torch.cuda.is_available() and "--cpu" not in a else "cpu"
    model = load_widened(ArmyNet(*arch_of(opt("--model", ""))), opt("--model", ""), dev).to(dev).eval()
    seat, per = opt("--seat", "human"), int(opt("--per-game", "200"))
    rng = np.random.default_rng(1)
    acc = {s: {"n": 0, "mass": np.zeros(len(CATS)), "arg": np.zeros(len(CATS))} for s in ("outside", "inside >=0.5")}
    for p in [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()]:
        g = Game(p, neg_share=0.0)
        od = [o for o in orders(g, p, seat) if not o[7] or o[8] >= 0.5]
        if len(od) > per:
            od = [od[i] for i in sorted(rng.choice(len(od), per, replace=False))]
        sx, sz = g.mapx / G, g.mapz / G
        cz_, cx_ = np.mgrid[0:G, 0:G]
        cxs, czs = ((cx_ + .5) * sx).ravel(), ((cz_ + .5) * sz).ravel()
        for t, k, ally, f, ids, px, pz, inside, odds in od:
            ex = g.example(t, f - f % 10)
            if ex is None or "force" not in ex or not len(ex["tok"]):
                continue
            fk = [int(ex["force"][j]) for j, v in enumerate(ex["uid"]) if int(v) in ids and int(ex["force"][j]) >= 0]
            if not fk:
                continue
            fk = int(np.bincount(fk).argmax())
            b = {kk: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
                 for kk, v in collate([ex]).items()}
            with torch.no_grad():
                o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                          pack=b.get("pack") if BLOCKS else None)
                fo = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
            c = fo["cells"][0, fk].float().cpu().numpy()
            pm = np.exp(c - c.max())
            pm /= pm.sum()
            axis = base_axis(ex["grid"], sx, sz, g.mapx, g.mapz)
            mx, mz, md, mage, mst, _, _ = g._memory(k, f - f % 10, ally)
            gun = g.d_g[md] > 0
            cov = np.zeros(G * G, bool)
            bld = np.zeros(G * G, bool)
            for i in np.flatnonzero(gun & ((mst) | ((g.d_cls[md] == trickle.ARMY) & (mage <= FRESH_S)))):
                cov |= np.hypot(cxs - mx[i], czs - mz[i]) <= g.d_range[md[i]]
            for i in np.flatnonzero(mst):
                bld |= np.hypot(cxs - mx[i], czs - mz[i]) <= SAME_R
            a0 = float(axis(px, pz))
            ac = axis(cxs, czs)
            cat = np.full(G * G, 5)
            cat[ac < a0 - 0.05] = 3
            cat[ac > a0 + 0.05] = 2
            cat[bld] = 4
            cat[cov] = 1
            cat[np.hypot(cxs - px, czs - pz) <= SAME_R] = 0
            key = "inside >=0.5" if inside else "outside"
            acc[key]["n"] += 1
            acc[key]["mass"] += np.bincount(cat, weights=pm, minlength=len(CATS))
            acc[key]["arg"][cat[int(pm.argmax())]] += 1
        print("%s done" % Path(p).stem[:40], file=sys.stderr, flush=True)
    lines = ["model %s, seat %s: the model's place mass on the seat's forward orders that stayed outside known reach or"
             " went in at odds 0.5+ (categories in priority order: same = within %d of the seat's place; inside reach"
             " (known armed units seen in the last %ds, turrets); enemy building within %d; forward / back = 0.05 along"
             " our-base-to-theirs; else sideways)" % (opt("--model", ""), seat, SAME_R, FRESH_S, SAME_R)]
    for key, v in acc.items():
        if not v["n"]:
            continue
        lines.append("  %-13s orders %5d | mass %s | argmax %s" % (
            key, v["n"], " ".join("%s %.2f" % (c, m / v["n"]) for c, m in zip(CATS, v["mass"])),
            " ".join("%s %.0f%%" % (c, 100 * m / v["n"]) for c, m in zip(CATS, v["arg"]))))
    txt = "\n".join(lines)
    print(txt)
    if "--out" in a:
        Path(opt("--out", "")).write_text(txt + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
