#!/usr/bin/env python3
"""How the model plays in its own test games against how players play, and why (12-22).

    python tools/self_check.py <test game folder> <model.pt> [--players 12] [--minutes 20]

1. The test game's recording made a whole-game view (full_view), as a player's replay is.
2. What each side did by minute 5, 10, 20: orders, factories, extractors, buildings, mobile units (from the view),
   beside the same in held-out player games (median).
3. Why, for the first factory: every 30 s of game time until a side's first factory, from that side's own
   situation, the model's chance that its next order is the commander starting a factory here and now:
   act now x pick the commander x build x a factory among its options (the place and kind of factory not asked).
   The same at players' own situations in held-out games before their first factory.
   Low in both: the model has not learned to open with a factory (more training, or a fault in the data).
   High for players, low in its own games: its own situations are unlike players' (exposure): the cure is
   training on its own games, not more of the same.
Written to <test game folder>/self_check.json; the text to stdout.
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

FAC = ex.STAT_NAMES.index("factory")
COM = ex.STAT_NAMES.index("commander")
MEX = ex.STAT_NAMES.index("metal_extract")
MARKS = (5, 10, 20)


def counts(g, team, minute):
    """What a side did by `minute`: orders given, and own buildings / factories / extractors / mobile units made."""
    f = minute * 60 * ex.FPS
    o = g.orders[(g.orders[:, 1] == team) & (g.orders[:, 0] < f)]
    u = g.units[(g.units[:, 3] == team) & (g.units[:, 0] < f) & (g.units[:, 9] >= 1)]   # finished
    defs = {}
    for r in u:
        defs.setdefault(int(r[1]), int(r[2]))
    d = np.array(list(defs.values()), int) if defs else np.zeros(0, int)
    raw = g.raw[d] if len(d) else np.zeros((0, ex.RAW))
    speed, mex = raw[:, ex.STAT_NAMES.index("speed")], raw[:, ex.STAT_NAMES.index("metal_extract")]
    return {"orders": len(o), "factories": int((raw[:, FAC] > 0).sum()), "extractors": int((mex > 0).sum()),
            "buildings": int((speed <= 0).sum()), "mobile units": int(((speed > 0) & (raw[:, COM] <= 0)).sum())}


def first_factory(g, team):
    """The frame of the side's first factory order: a build at a place, or one inserted at a queue's front
    (cmd 1 with the build as its second param, as examples.targets reads it)."""
    o = g.orders[g.orders[:, 1] == team]
    d = np.where(o[:, 4] < 0, -o[:, 4], np.where((o[:, 4] == 1) & (o[:, 16] >= 7) & (o[:, 9] < 0), -o[:, 9], 0))
    d = d.astype(int)
    hit = (d > 0) & (g.raw[np.clip(d, 0, len(g.raw) - 1), FAC] > 0)
    return int(o[hit][0, 0]) if hit.any() else None


def commander(g, team, f):
    u = g.units[(g.units[:, 3] == team) & (g.units[:, 0] < f) & (g.units[:, 0] >= f - 300)]
    u = u[g.raw[u[:, 2].astype(int), COM] > 0]
    return u[-1] if len(u) else None


def factory_chance(net, g, team, f):
    """The model's chance that the next order is the commander starting a factory, at frame f; None if no
    commander or none of its options is a factory. Also the parts and the model's top options."""
    c = commander(g, team, f)
    if c is None:
        return None
    cdef = int(c[2])
    options = g.opts.get(cdef, [])[:ex.MAX_OPT]
    fac = [j for j, d in enumerate(options) if g.raw[d, FAC] > 0]
    if not fac:
        return None
    row = np.zeros(17, np.float32)
    row[:4] = f, team, c[1], cdef
    row[4] = -options[fac[0]]
    row[6:8] = c[4], c[5]
    row[8], row[10], row[16] = c[4], c[5], 4
    nprev = int(((g.orders[:, 1] == team) & (g.orders[:, 0] < f)).sum())
    tok, tuid, glob, (y, opt) = g.example(team, f, row[None, :], nprev)
    b = on.to_dev(on.collate([(tok, tuid, glob, (y, opt))], ctx=net.ctx), "cuda")
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
        out = net(b)
    act = float(torch.sigmoid(out["act"].float())[0])
    sel = torch.softmax(out["sel"][0].float(), 0).cpu().numpy()
    hit = np.nonzero(tuid == int(c[1]))[0]
    p_sel = float(sel[hit[0]]) if len(hit) else 0.0
    p_build = float(torch.softmax(out["kind"][0].float(), 0)[0])
    what = torch.softmax(out["what"][0].float(), 0).cpu().numpy()[:len(options)]
    p_fac = float(what[fac].sum())
    names = g.meta.get("names", {})
    top = [names.get(str(options[j]), str(options[j])) for j in np.argsort(-what)[:3]]
    return {"t": round(f / ex.FPS / 60, 2), "chance": act * p_sel * p_build * p_fac, "act": act, "commander": p_sel,
            "build": p_build, "factory": p_fac, "top": top}


def com_queue(g, team):
    """The commander's build queue length at minutes 1..6 (the latest queue line at or before each)."""
    u = g.units[(g.units[:, 3] == team) & (g.raw[g.units[:, 2].astype(int), COM] > 0)]
    if not len(u):
        return []
    q = g.queues[g.queues[:, 1] == int(u[0, 1])]
    return [int(q[q[:, 0] <= m * 60 * ex.FPS][-1, 2]) if (q[:, 0] <= m * 60 * ex.FPS).any() else 0 for m in range(1, 7)]


def build_spread(g, team):
    """The commander's build orders in the first 6 minutes: how many, and the median distance from the commander."""
    o = g.orders[(g.orders[:, 1] == team) & (g.orders[:, 0] < 6 * 60 * ex.FPS) & (g.orders[:, 4] < 0) &
                 (g.orders[:, 16] >= 3)]
    o = o[g.raw[o[:, 3].astype(int), COM] > 0]
    d = np.hypot(o[:, 8] - o[:, 6], o[:, 10] - o[:, 7])
    return len(o), float(np.median(d)) if len(d) else None


PACE = ((0, 1), (1, 3), (3, 5))


def pace(net, g, team, rng, per=12):
    """Per minute band: the model's chance of acting now (an order in the next 10 frames) at random frames, with the
    side's own order history as training builds it, and how often the side really did."""
    tor = g.orders[g.orders[:, 1] == team, 0]
    out = {}
    for lo, hi in PACE:
        m, r = [], []
        for f in rng.integers(lo * 60 * ex.FPS + 30, hi * 60 * ex.FPS, per):
            item = g.example(team, int(f), None, int(np.searchsorted(tor, int(f))))
            if item[3][0]["act"] < 0:
                continue
            b = on.to_dev(on.collate([item], ctx=net.ctx), "cuda")
            with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
                m.append(float(torch.sigmoid(net(b)["act"].float())[0]))
            r.append(item[3][0]["act"])
        out["%d-%d" % (lo, hi)] = (m, r)
    return out


def side_report(net, g, team, until):
    first = first_factory(g, team)
    stop = min(first or until, until)
    rows = []
    for f in range(15 * ex.FPS, stop, 30 * ex.FPS):
        r = factory_chance(net, g, team, f)
        if r:
            rows.append(r)
    return {"first factory min": round(first / ex.FPS / 60, 2) if first else None,
            "by minute": {m: counts(g, team, m) for m in MARKS}, "factory chance": rows,
            "commander queue by minute": com_queue(g, team), "commander builds, 6 min": build_spread(g, team),
            "pace": {k: {"model": float(np.mean(m)) if m else None, "real": float(np.mean(r)) if r else None}
                     for k, (m, r) in pace(net, g, team, np.random.default_rng(team)).items()}}


def player_report(net, n, until):
    out, rows = defaultdict(list), defaultdict(list)
    held = [p for p in on.views("game", True)]
    rng = np.random.default_rng(0)
    rng.shuffle(held)
    used = 0
    for p in held:
        if used >= n:
            break
        g = ex.Game(p)
        teams = g.players()
        if len(teams) != 2:
            continue
        used += 1
        for team in teams:
            out["queue at 3 min"].append((com_queue(g, team) or [0, 0, 0])[2])
            n_b, d_b = build_spread(g, team)
            out["commander builds by 6 min"].append(n_b)
            out["build distance from the commander"].append(d_b if d_b is not None else np.nan)
            for k, (m, r) in pace(net, g, team, rng).items():
                out["pace model " + k] += m
                out["pace real " + k] += r
            first = first_factory(g, team)
            out["first factory min"].append(first / ex.FPS / 60 if first else np.nan)
            for m in MARKS:
                for k, v in counts(g, team, m).items():
                    out["%d %s" % (m, k)].append(v)
            for f in range(15 * ex.FPS, min(first or until, until), 10 * ex.FPS):
                r = factory_chance(net, g, team, f)
                if r:
                    rows[min(int(r["t"] * 2) / 2, 3)].append(r["chance"])
            for f, grp, nprev in g.decisions(team, 3 * 60 * ex.FPS):    # the commander's real builds, first 3 min
                cmd, d = int(grp[0, 4]), int(grp[0, 3])
                if cmd >= 0 or g.raw[d, COM] <= 0:
                    continue
                item = g.example(team, f, grp, nprev)
                options = g.opts.get(d, [])[:ex.MAX_OPT]
                if item[3][0]["what"] < 0:
                    continue
                b = on.to_dev(on.collate([item], ctx=net.ctx), "cuda")
                with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16):
                    o = net(b)
                what = torch.softmax(o["what"][0].float(), 0).cpu().numpy()[:len(options)]
                kind = torch.softmax(o["kind"][0].float(), 0).cpu().numpy()
                fac = [j for j, x in enumerate(options) if g.raw[x, FAC] > 0]
                out["com builds"].append(1)
                out["com builds: a factory"].append(float(g.raw[-cmd, FAC] > 0))
                out["model: factory among them"].append(float(what[fac].sum()))
                mx = [j for j, x in enumerate(options) if g.raw[x, MEX] > 0]
                out["com builds: an extractor"].append(float(g.raw[-cmd, MEX] > 0))
                out["model: extractor among them"].append(float(what[mx].sum()))
                out["model: the real one"].append(float(what[item[3][0]["what"]]))
                out["model: build, given the commander"].append(float(kind[0]))
                if item[3][0]["cell"] >= 0 and grp[0, 16] >= 3:      # where: the cell head (12-22: builds strewn
                    p = torch.softmax(o["cell"][0].float(), 0).cpu().numpy()   # over the map kept the queue full)
                    xz = b["tok"][0, :, len(ex.KINDS) + ex.NSTAT:len(ex.KINDS) + ex.NSTAT + 2].float().cpu().numpy()
                    d = np.hypot(xz[:, 0] * 8192 - grp[0, 6], xz[:, 1] * 8192 - grp[0, 7])
                    out["cell: model near the commander"].append(float(p[d < 1.5 * ex.CELL].sum()))
                    out["cell: model's chance of the real one"].append(float(p[b["cell"][0].item()]))
    med = {k: float(np.nanmedian(v)) for k, v in out.items() if not k.startswith(("com builds", "model:", "pace", "cell:"))}
    pc = {k: float(np.mean(v)) for k, v in out.items() if k.startswith("pace")}
    cal = {k: float(np.mean(v)) for k, v in out.items() if k.startswith(("com builds:", "model:", "cell:"))}
    cal["n"] = len(out["com builds"])
    return {"games": used, "median": med, "commander builds, first 3 min": cal, "pace": pc,
            "factory chance by half minute": {str(k): (float(np.mean(v)), len(v)) for k, v in sorted(rows.items())}}


def full_view(folder):
    """The test game's recording as a whole-game view (every order, the army's too, as the training views keep
    them; review 12-22: a timed view keeps only builders' orders). The recording comes from the watcher."""
    import game_view
    demo = sorted(folder.glob("*.sdfz"))[-1]
    rec = folder / "rec" / demo.stem
    if not (rec / "orders.txt.gz").exists():
        raise SystemExit("no recording in %s (train_watch makes it)" % rec)
    out = folder / "view-full"
    out.mkdir(exist_ok=True)
    print(game_view.view_one((rec, None, 0, True, str(out))))
    return out / (demo.stem + ".npz")


def main(folder, model, players=12, minutes=20):
    folder = Path(folder)
    view = full_view(folder)
    net = on.load_net(model)
    g = ex.Game(view)
    until = minutes * 60 * ex.FPS
    rep = {"game": folder.name, "model": str(model), "sides": {}}
    for team in g.players():
        rep["sides"][str(team)] = side_report(net, g, team, min(until, 10 * 60 * ex.FPS))
    rep["players"] = player_report(net, players, 6 * 60 * ex.FPS)
    (folder / "self_check.json").write_text(json.dumps(rep, indent=1))
    print("%s with %s" % (folder.name, Path(model).name))
    pm = rep["players"]["median"]
    print("by minute      " + "  ".join("%-34s" % ("min %d" % m) for m in MARKS))
    keys = ("orders", "factories", "extractors", "buildings", "mobile units")
    for team, s in rep["sides"].items():
        print("side %s         %s" % (team, "  ".join(
            "%-34s" % " ".join("%s %d" % (k[:4], s["by minute"][m][k]) for k in keys) for m in MARKS)))
    print("players median %s" % "  ".join(
        "%-34s" % " ".join("%s %g" % (k[:4], pm["%d %s" % (m, k)]) for k in keys) for m in MARKS))
    print("first factory (min): players median %.2f; ours %s" % (
        pm["first factory min"], ", ".join(str(s["first factory min"]) for s in rep["sides"].values())))
    print("model's chance the next order is the commander starting a factory:")
    print("  at players' situations: " + "  ".join(
        "%s min %.3f (n %d)" % (k, v[0], v[1]) for k, v in rep["players"]["factory chance by half minute"].items()))
    for team, s in rep["sides"].items():
        print("  side %s's own: " % team + "  ".join(
            "%.1f min %.3f (act %.2f com %.2f build %.2f fac %.2f)" % (r["t"], r["chance"], r["act"], r["commander"],
                                                                      r["build"], r["factory"])
            for r in s["factory chance"][:8]))
    pc = rep["players"]["pace"]
    print("pace (chance of an order in the next 10 frames), min " + " / ".join(k for k in ("0-1", "1-3", "3-5")))
    print("  players really %s; model at players' moments %s" % (
        " / ".join("%.2f" % pc.get("pace real " + k, float("nan")) for k in ("0-1", "1-3", "3-5")),
        " / ".join("%.2f" % pc.get("pace model " + k, float("nan")) for k in ("0-1", "1-3", "3-5"))))
    for team, s in rep["sides"].items():
        print("  side %s really %s; model at its own moments %s" % (team, " / ".join(
            "%.2f" % (s["pace"][k]["real"] or 0) for k in ("0-1", "1-3", "3-5")), " / ".join(
            "%.2f" % (s["pace"][k]["model"] or 0) for k in ("0-1", "1-3", "3-5"))))
    for team, s in rep["sides"].items():
        print("side %s: commander queue at minutes 1-6 %s; builds by 6 min %s, median %s elmos from the commander" % (
            team, s["commander queue by minute"], *s["commander builds, 6 min"]))
    print("players: queue at 3 min (median) %g; builds by 6 min %g, median %.0f elmos from the commander" % (
        pm["queue at 3 min"], pm["commander builds by 6 min"], pm["build distance from the commander"]))
    print("players' commander builds in the first 3 min, the real order fed in: " + ", ".join(
        "%s %.3g" % (k, v) for k, v in rep["players"]["commander builds, first 3 min"].items()))
    return rep


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) < 2:
        print(__doc__)
    else:
        opt = lambda name, default: a[a.index(name) + 1] if name in a else default  # noqa: E731
        main(a[0], a[1], int(opt("--players", 12)), int(opt("--minutes", 20)))
