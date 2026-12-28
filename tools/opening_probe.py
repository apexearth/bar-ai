#!/usr/bin/env python3
"""Step 4's two questions, on held-out games: does the opening model's choice change with the map, and with what
it has seen of the enemy?

    python tools/opening_probe.py <model.pt> [--split game|map]

Map: each player's first factory. Per map, the share of each factory type players chose, the model's mean
predicted share among factory types (given that it builds a factory then), and the overall share (what a map-blind guess would say). The model follows the map if its
per-map shares sit closer to the players' than the overall share does (total variation distance, weighted by games).
Scouting: every build decision after the player's side first saw an enemy unit, run twice: as seen, and with every
enemy unit taken out of view. How far the choice moves (KL, nats), and whether anti-air rises after enemy aircraft
were seen, in the players' builds and in the model's.
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402


def plain(name):
    for p in ("arm", "cor", "leg"):
        if name.startswith(p):
            return name[len(p):]
    return name


def run(net, items):
    b = on.to_dev(on.collate(items, ctx=net.ctx), "cuda")
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
        return torch.softmax(net(b)["what"], 1).float().cpu().numpy()


def tv(p, q):
    keys = set(p) | set(q)
    return 0.5 * sum(abs(p.get(k, 0) - q.get(k, 0)) for k in keys)


def main(model_path, split, minutes=8.0):
    net = on.load_net(model_path)
    held = on.views(split, True)
    last = int(minutes * 60 * ex.FPS)
    by_map = defaultdict(lambda: [defaultdict(float), defaultdict(float), 0, 0.0])   # actual, model, n, P(factory)
    kl, nll = [], defaultdict(lambda: [0.0, 0.0, 0])        # group -> -log chance of the real choice: seen, hidden, n
    react = defaultdict(lambda: [0.0, 0.0, 0.0, 0])        # (what, seen?) -> players, model, model hidden, n
    for p in held:
        g = ex.Game(p)
        names = {int(k): v for k, v in g.meta.get("names", {}).items()}
        sn = g.meta["stat_names"]
        raw = np.load(p)["stats"]
        factory, aa_dps, fly, gdps, speed = (raw[:, sn.index(s)] for s in ("factory", "aa_dps", "fly", "ground_dps",
                                                                          "speed"))
        udef = dict(zip(g.units[:, 1].astype(int).tolist(), g.units[:, 2].astype(int).tolist()))
        o = len(ex.KINDS) + ex.NSTAT
        for team in g.players():
            first_lab = True
            for f, grp, nprev in g.decisions(team, last):
                cmd = int(grp[0, 4])
                if cmd >= 0:
                    continue
                tok, tuid, glob, (y, opt) = g.example(team, f, grp, nprev)
                if y["what"] < 0:
                    continue
                options = g.opts.get(int(grp[0, 3]), [])[:ex.MAX_OPT]
                item = (tok, tuid, glob, (y, opt))
                if first_lab and factory[-cmd] > 0:
                    first_lab = False
                    pr = run(net, [item])[0]
                    m = by_map[g.meta["map"]]
                    m[0][plain(names.get(-cmd, str(-cmd)))] += 1
                    fac = [(j, d) for j, d in enumerate(options) if factory[d] > 0]
                    tot = sum(float(pr[j]) for j, _ in fac) or 1.0
                    for j, d in fac:      # which factory, given that it builds one now
                        m[1][plain(names.get(d, str(d)))] += float(pr[j]) / tot
                    m[3] += tot
                    m[2] += 1
                enemy = (tok[:, ex.KINDS.index("enemy")] + tok[:, ex.KINDS.index("enemy_mem")]) > 0
                if not enemy.any():
                    continue
                keep = ~enemy
                blind = (tok[keep], tuid[keep], glob, ({**y, "sel": y["sel"][keep]}, opt))
                if y["cell"] >= 0 or y["tgt"] >= 0:      # token positions move when enemies are taken out
                    blind[3][0].update(cell=-1, tgt=-1)
                pr, pb = run(net, [item, blind])
                kl.append(float(np.sum(pr * (np.log(pr + 1e-9) - np.log(pb + 1e-9)))))
                edef = np.array([udef.get(int(u), 0) for u in tuid[enemy]])
                sx, sz = g.start.get(team, (0, 0))
                near = np.hypot(tok[enemy, o] * 8192 - sx, tok[enemy, o + 1] * 8192 - sz) < 1500
                insight = tok[enemy, -2] > 0
                known = tok[enemy, len(ex.KINDS):len(ex.KINDS) + ex.RAW].any(1)   # a radar dot has no type
                air = bool((known & (fly[edef] > 0)).any())
                threat = bool((insight & near & (gdps[edef] > 0) & (speed[edef] > 0)).any())
                w = y["what"]
                for grp_name in ("all", "armed enemy near base" if threat else "no enemy near base"):
                    r = nll[grp_name]
                    r[0] += float(-np.log(pr[w] + 1e-9))
                    r[1] += float(-np.log(pb[w] + 1e-9))
                    r[2] += 1
                pad = [False] * (len(pr) - len(options))
                cats = {"anti-air": (np.array([aa_dps[d] > 0 and factory[d] == 0 for d in options] + pad), air),
                        "turret": (np.array([gdps[d] > 0 and speed[d] == 0 and factory[d] == 0 for d in options] + pad),
                                   threat)}
                for cat, (mask, seen) in cats.items():
                    a = react[(cat, seen)]
                    a[0] += float(mask[w])
                    a[1] += float(pr[mask].sum())
                    a[2] += float(pb[mask].sum())
                    a[3] += 1
    report = {"maps": {}, "scouting": {}}
    tot = defaultdict(float)
    for m, (act, _, n, _) in by_map.items():
        for k, v in act.items():
            tot[k] += v
    n_all = sum(tot.values())
    overall = {k: v / n_all for k, v in tot.items()}
    w_model = w_blind = n_used = 0
    print("first factory, by map (players' share / model's share; overall share in brackets)")
    for m, (act, mod, n, pfac) in sorted(by_map.items(), key=lambda kv: -kv[1][2]):
        pa = {k: v / n for k, v in act.items()}
        pm = {k: v / n for k, v in mod.items()}
        report["maps"][m] = {"n": n, "players": pa, "model": pm}
        if n >= 4:
            w_model += n * tv(pa, pm)
            w_blind += n * tv(pa, overall)
            n_used += n
            top = sorted(set(pa) | set(pm), key=lambda k: -pa.get(k, 0) - pm.get(k, 0))[:4]
            print("  %-28s n=%3d  P(a factory now) %.2f  " % (m[:28], n, pfac / n) + "  ".join(
                "%s %.0f/%.0f (%.0f)" % (k, 100 * pa.get(k, 0), 100 * pm.get(k, 0), 100 * overall.get(k, 0)) for k in top))
    if n_used:
        print("distance to the players' per-map shares: model %.3f, map-blind overall share %.3f (maps with 4+ games)"
              % (w_model / n_used, w_blind / n_used))
        report["map_tv"] = {"model": w_model / n_used, "map_blind": w_blind / n_used, "n": n_used}
    if kl:
        print("scouting: %d build decisions with enemy units in view or memory; KL(seen || blind) mean %.3f, "
              "median %.3f nats" % (len(kl), np.mean(kl), np.median(kl)))
        report["scouting"]["kl_mean"], report["scouting"]["n"] = float(np.mean(kl)), len(kl)
    for gname, (s_, b_, n) in nll.items():
        print("  -log chance of the real build, %s: n=%d  enemy in view %.3f  enemy hidden %.3f" % (gname, n, s_ / n,
                                                                                               b_ / n))
        report["scouting"]["nll " + gname] = {"n": n, "seen": s_ / n, "hidden": b_ / n}
    for (cat, seen), (act, mod, bl, n) in sorted(react.items()):
        cond = {"anti-air": "enemy aircraft seen", "turret": "armed enemy near base"}[cat]
        print("  %s=%s: n=%d  %s share  players %.1f%%  model %.1f%%  model, enemy hidden %.1f%%"
              % (cond, seen, n, cat, 100 * act / n, 100 * mod / n, 100 * bl / n))
        report["scouting"]["%s %s" % (cat, seen)] = {"n": n, "players": act / n, "model": mod / n, "model_blind": bl / n}
    Path(model_path).with_name("probe-%s.json" % split).write_text(json.dumps(report, indent=1))


if __name__ == "__main__":
    a = sys.argv[1:]
    main(a[0], a[a.index("--split") + 1] if "--split" in a else "game")
