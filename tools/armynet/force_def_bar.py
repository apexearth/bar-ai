#!/usr/bin/env python3
"""The force-target bar (the Fable session 11-28, before contact5m): on the held-out rules games of the contact bar,
of the rules army's force clicks, the share whose target is inside the range of an enemy defence its side knows of
(memory: enemy buildings with a ground weapon, their weapon's range), against the model's force heads on the same
forces at the same moments: its best place (cell + offset) and the probability mass its place head puts on covered
cells. Beside each, the blind share: the map cells covered at those moments. Per game, and pooled with a bootstrap
over games (95% interval), including rules minus the first model, paired by game. Read the side's memory with the fix
on (BARAI_ABSENT=1), as the arms play. The model rows are its force heads alone: serve's click bias (--fbias) moves
when a force clicks, not where.

    python tools/armynet/force_def_bar.py --model <model.pt> [--model ...] [--per-game 300] [--device cuda]
"""
import argparse
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from contact_data import held_out_contact, sets_games  # noqa: E402
from data import G, Game, base_axis, collate  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402

ATTACKISH = (2, 3, 4)   # force kinds that fight or attack (serve.py KIND_CMD: 16 fight, 20 attack)
SETS = "mvr-a,mvr-a2,mvr-b,mvr-cabs,mvr-cctl,mvr-e1,mvr-e2,mvr-e3,mvr-g0,mvr-g1,mvr-g2,mvr-t,mvr-tb,rules-r2"


def boot(num, den, rng, reps=4000):
    """Pooled num/den and its 95% interval, games resampled."""
    num, den = np.asarray(num, float), np.asarray(den, float)
    idx = rng.integers(0, len(den), (reps, len(den)))
    r = num[idx].sum(1) / np.maximum(den[idx].sum(1), 1e-9)
    return num.sum() / max(den.sum(), 1e-9), np.percentile(r, 2.5), np.percentile(r, 97.5)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", action="append", required=True)
    ap.add_argument("--per-game", type=int, default=300)
    ap.add_argument("--sets", default=SETS)
    ap.add_argument("--games", type=int, default=0, help="only the first N games (a smoke test)")
    ap.add_argument("--device", default="cpu")
    a = ap.parse_args()
    nets = []
    for p in a.model:
        net = ArmyNet(*arch_of(p)).to(a.device)
        load_widened(net, p, a.device, log=lambda s: None)
        net.eval()
        nets.append((Path(p).parent.name + "/" + Path(p).name, net))
    games = [x for x in sets_games(a.sets.split(",")) if held_out_contact(x[0])]
    if a.games:
        games = games[:a.games]
    gz_, gx_ = np.mgrid[0:G, 0:G]
    rows = []   # per game: name, clicks (all), n (a defence known), rules inside, blind, [best inside], [mass inside]
    for path, rules in games:
        g = Game(path, rng=np.random.default_rng(0))
        cxs, czs = ((gx_ + .5) / G * g.mapx).ravel(), ((gz_ + .5) / G * g.mapz).ravel()
        picks = [e for e in g.examples if e[0] in rules]
        picks = picks[:: max(1, len(picks) // a.per_game)]
        n_all, n, r_in, blind = 0, 0, 0, 0.0
        m_best, m_mass = [0] * len(nets), [0.0] * len(nets)
        # passivity on every moment with forces: forces, rules clicks, rules clicks forward, rules fight/attack clicks;
        # per model: summed click probability, best place forward and fight/attack kind on the rules-clicked forces
        pv = {"forces": 0, "clk": 0, "fwd": 0, "atk": 0, "m_p": [0.0] * len(nets), "m_fwd": [0] * len(nets),
              "m_atk": [0] * len(nets)}
        uv = {"orders": 0, "r_ent": 0, "r_und": 0, "m_ent": [0] * len(nets), "m_und": [0] * len(nets)}
        for t, f in picks:
            ex = g.example(t, f)
            if not len(ex["tok"]) or "force" not in ex or not ex["f_mask"].any():
                continue
            clicked = np.nonzero((ex["f_click"] > 0) & ex["f_mask"] & (ex["f_cell"] >= 0))[0]
            fm_ = np.nonzero(ex["f_mask"])[0]
            axis = base_axis(ex["grid"], g.mapx / G, g.mapz / G, g.mapx, g.mapz)

            def place(cell_, off_):
                return (cell_ % G + off_[:, 0]) / G * g.mapx, (cell_ // G + off_[:, 1]) / G * g.mapz
            b = {k: torch.from_numpy(v).to(a.device) for k, v in collate([ex], numpy=True).items()}
            outs = []
            for i, (_p, net) in enumerate(nets):
                with torch.no_grad():
                    o = net(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"))
                    fo = net.forces(o["h"], o["u64"], b["force"])
                    best_all = fo["cells"][0].float().argmax(-1)
                    off_all = net.offset_at(fo["fh"], o["u64"], best_all[None])[0].cpu().numpy()
                    uc = o["cells"][0].float().argmax(-1)
                    uoff = net.offset_at(o["h"], o["u64"], uc[None])[0].cpu().numpy()
                    outs.append((best_all.cpu().numpy(), off_all, torch.sigmoid(fo["act"][0].float()).cpu().numpy(),
                                 fo["kind"][0].float().argmax(-1).cpu().numpy(), fo["cells"][0].float(),
                                 uc.cpu().numpy(), uoff))
            mx_, mz_, md_, _ma, mst_, _vx, _vz = g._memory(g.allies.index(g.ally_of[t]), f, g.ally_of[t])
            kd = mst_ & (g.d_g[md_] > 0)
            uo = np.nonzero((ex["act"] > 0) & (ex["tcell"] >= 0))[0]
            uv["orders"] += len(uo)
            if kd.any() and len(uo):
                # unit orders entering known defence range from outside it, and those with less of our armed metal
                # inside the covering defences' range than those defences' own metal
                kx, kz, kr, kmet = mx_[kd], mz_[kd], g.d_range[md_[kd]], g.d_metal[md_[kd]]
                rr = g.rows_near(f)
                ru_ = g.units[rr]
                own = (g.ually[rr] == g.ally_of[t]) & (ru_[:, 9] >= 1) & np.isin(g.ucls[rr], (3, 4)) \
                    & ((g.d_g[g.udef[rr]] + g.d_a[g.udef[rr]]) > 0)
                om_ = g.d_metal[g.udef[rr][own]]
                o_in = ((ru_[own, 4][:, None] - kx[None]) ** 2 + (ru_[own, 5][:, None] - kz[None]) ** 2) <= kr[None] ** 2

                def cover_of(x_, z_):
                    return ((np.asarray(x_)[:, None] - kx[None]) ** 2 + (np.asarray(z_)[:, None] - kz[None]) ** 2) \
                        <= kr[None] ** 2
                out_now = ~cover_of(ex["tok"][uo, 10] * g.mapx, ex["tok"][uo, 11] * g.mapz).any(1)

                u_met = np.expm1(ex["tok"][uo, 4])

                def count(px_, pz_):
                    # ours there = already inside those defences' range + every unit sent into it this moment (itself too)
                    cv = cover_of(px_, pz_)
                    ent = out_now & cv.any(1)
                    und = 0
                    for q in np.nonzero(ent)[0]:
                        S = cv[q]
                        together = ent & cv[:, S].any(1)
                        if om_[o_in[:, S].any(1)].sum() + u_met[together].sum() < kmet[S].sum():
                            und += 1
                    return int(ent.sum()), und
                e_, u_ = count(*place(ex["tcell"][uo], ex["toff"][uo]))
                uv["r_ent"] += e_
                uv["r_und"] += u_
                for i, ot in enumerate(outs):
                    e_, u_ = count(*place(ot[5][uo], ot[6][uo]))
                    uv["m_ent"][i] += e_
                    uv["m_und"][i] += u_
            pv["forces"] += len(fm_)
            pv["clk"] += len(clicked)
            for i, (best_all, off_all, pa, kd_, _c, *_u) in enumerate(outs):
                pv["m_p"][i] += float(pa[fm_].sum())
            if len(clicked):
                lx_, lz_ = place(ex["f_cell"][clicked], ex["f_off"][clicked])
                pv["fwd"] += int((np.asarray(axis(lx_, lz_)) > 0.5).sum())
                pv["atk"] += int(np.isin(ex["f_kind"][clicked], ATTACKISH).sum())
                for i, (best_all, off_all, pa, kd_, _c, *_u) in enumerate(outs):
                    px_, pz_ = place(best_all[clicked], off_all[clicked])
                    pv["m_fwd"][i] += int((np.asarray(axis(px_, pz_)) > 0.5).sum())
                    pv["m_atk"][i] += int(np.isin(kd_[clicked], ATTACKISH).sum())
            if not len(clicked):
                continue
            n_all += len(clicked)
            if not kd.any():
                continue
            kdx, kdz, kdr = mx_[kd], mz_[kd], g.d_range[md_[kd]]

            def inside(x_, z_):
                return (((kdx[None, :] - np.asarray(x_)[:, None]) ** 2 + (kdz[None, :] - np.asarray(z_)[:, None]) ** 2)
                        <= kdr[None, :] ** 2).any(1)
            cov_cell = inside(cxs, czs).astype(np.float32)
            n += len(clicked)
            r_in += int(inside(*place(ex["f_cell"][clicked], ex["f_off"][clicked])).sum())
            blind += float(cov_cell.mean()) * len(clicked)
            for i, (best_all, off_all, pa, kd_, cells, *_u) in enumerate(outs):
                prob = torch.softmax(cells[torch.from_numpy(clicked).to(a.device)], -1).cpu().numpy()
                m_best[i] += int(inside(*place(best_all[clicked], off_all[clicked])).sum())
                m_mass[i] += float((prob * cov_cell[None, :]).sum())
        rows.append((Path(path).stem, n_all, n, r_in, blind, m_best, m_mass, pv, uv))
        print("%-22s clicks %4d, a defence known %4d: rules %.3f  blind %.3f  %s" % (
            rows[-1][0], n_all, n, r_in / max(n, 1), blind / max(n, 1),
            "  ".join("%s best %.3f mass %.3f" % (nm.split("/")[0], m_best[i] / max(n, 1), m_mass[i] / max(n, 1))
                      for i, (nm, _) in enumerate(nets))), flush=True)
    rng = np.random.default_rng(11)
    den = [r[2] for r in rows]
    print("\nforce clicks of the rules army: %d, with an enemy defence known %d, over %d games (%d with any)" % (
        sum(r[1] for r in rows), sum(den), len(rows), sum(1 for d in den if d)))
    print("pooled share inside a known defence's range [95% bootstrap over games]; blind = covered map cells then")
    print("  %-32s %.3f [%.3f, %.3f]" % (("rules army (its click target)",) + boot([r[3] for r in rows], den, rng)))
    print("  %-32s %.3f [%.3f, %.3f]" % (("blind (covered cells)",) + boot([r[4] for r in rows], den, rng)))
    for i, (nm, _) in enumerate(nets):
        print("  %-32s %.3f [%.3f, %.3f]" % ((nm + " best place",) + boot([r[5][i] for r in rows], den, rng)))
        print("  %-32s %.3f [%.3f, %.3f]" % ((nm + " place-head mass",) + boot([r[6][i] for r in rows], den, rng)))
    # rules minus each model's best place, paired by game
    for i, (nm, _) in enumerate(nets):
        d = np.array([r[3] - r[5][i] for r in rows], float)
        dd = np.asarray(den, float)
        idx = rng.integers(0, len(dd), (4000, len(dd)))
        bs = d[idx].sum(1) / np.maximum(dd[idx].sum(1), 1e-9)
        lower = sum(1 for r in rows if r[2] and r[3] < r[5][i])
        higher = sum(1 for r in rows if r[2] and r[3] > r[5][i])
        print("  rules minus %s best: %+.3f [%+.3f, %+.3f]; games rules lower %d, higher %d" % (
            nm, d.sum() / max(dd.sum(), 1), np.percentile(bs, 2.5), np.percentile(bs, 97.5), lower, higher))
    # passivity (offline): how often a force clicks, and of the rules army's clicks, the share placed past the middle
    # toward their buildings and the share of a fight or attack kind, the rules army's label against each model
    P = [r[7] for r in rows]
    fz, ck = [p["forces"] for p in P], [p["clk"] for p in P]
    print("\npassivity: %d forces, %d rules clicks [95%% bootstrap over games]" % (sum(fz), sum(ck)))
    print("  %-32s click rate %.3f [%.3f, %.3f]  forward %.3f [%.3f, %.3f]  fight/attack %.3f [%.3f, %.3f]" % (
        ("rules army (its clicks)",) + boot(ck, fz, rng) + boot([p["fwd"] for p in P], ck, rng)
        + boot([p["atk"] for p in P], ck, rng)))
    for i, (nm, _) in enumerate(nets):
        print("  %-32s click p    %.3f [%.3f, %.3f]  forward %.3f [%.3f, %.3f]  fight/attack %.3f [%.3f, %.3f]" % (
            (nm,) + boot([p["m_p"][i] for p in P], fz, rng) + boot([p["m_fwd"][i] for p in P], ck, rng)
            + boot([p["m_atk"][i] for p in P], ck, rng)))
    # unit orders entering known defence range (the unit outside every known defence's range, the place inside one),
    # and those entering with less of our armed metal inside the covering defences' range than those defences' metal
    U = [r[8] for r in rows]
    uo_ = [u["orders"] for u in U]
    print("\nunit orders entering known defence range: %d unit orders [95%% bootstrap over games]" % sum(uo_))
    re_ = [u["r_ent"] for u in U]
    print("  %-32s entering %.3f [%.3f, %.3f]  entering outweighed %.3f [%.3f, %.3f] of orders, %.3f [%.3f, %.3f] "
          "of entries" % (("rules army (its orders)",) + boot(re_, uo_, rng) + boot([u["r_und"] for u in U], uo_, rng)
                          + boot([u["r_und"] for u in U], re_, rng)))
    for i, (nm, _) in enumerate(nets):
        me_ = [u["m_ent"][i] for u in U]
        print("  %-32s entering %.3f [%.3f, %.3f]  entering outweighed %.3f [%.3f, %.3f] of orders, %.3f [%.3f, %.3f] "
              "of entries" % ((nm + " best place",) + boot(me_, uo_, rng) + boot([u["m_und"][i] for u in U], uo_, rng)
                              + boot([u["m_und"][i] for u in U], me_, rng)))


if __name__ == "__main__":
    main()
