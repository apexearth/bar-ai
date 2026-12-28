#!/usr/bin/env python3
"""Does the game AI replay what it learned? (12-22) A model trained to memorise one game's opening (opening_net
--games <one> --split same) plays a duel on that game's map; each side's builds are listed beside the player's who
started nearest, with the order and a mark when ours is within 200 elmos of one of his.

    python tools/memo_test.py <model.pt> <reference view.npz> [--minutes 5] [--version memo]

Every link at once: recording -> inputs -> training -> export -> the C++ inputs -> the orders written."""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import native_smoke  # noqa: E402
import replay_orders  # noqa: E402
import self_check  # noqa: E402
import train_watch  # noqa: E402

TOOLS = Path(__file__).resolve().parent


def builds(g, team, until):
    """(seconds, def, x, z) per build gesture: a build at a place (cmd < 0) or a build inserted at a queue's
    front (cmd 1 with the build as its second param, as examples.targets reads it)."""
    o = g.orders[(g.orders[:, 1] == team) & (g.orders[:, 0] < until)]
    out, seen = [], set()
    for r in o:
        cmd = int(r[4])
        if cmd < 0:
            d, x, z = -cmd, r[8], r[10]
        elif cmd == 1 and r[16] >= 7 and r[9] < 0:
            d, x, z = int(-r[9]), r[11], r[13]        # insert: [position, build, options, x, y, z, ...]
        else:
            continue
        k = (int(r[0]), d, round(float(x)), round(float(z)))
        if k not in seen:
            seen.add(k)
            out.append((r[0] / ex.FPS, d, float(x), float(z)))
    return out


def econ(g, team, minutes):
    """Per minute: (metal income, energy income) at that minute, and metal and energy made by then (R lines every
    second: frame team, metal current storage pull income expense, energy the same)."""
    e = g.econ[g.econ[:, 1] == team]
    out = []
    for m in range(1, minutes + 1):
        k = e[e[:, 0] < m * 60 * ex.FPS]
        if not len(k):
            continue
        out.append("%d: %.1f/%.0f made %.0f/%.0f" % (m, k[-1, 5], k[-1, 10], k[:, 5].sum(), k[:, 10].sum()))
    return ", ".join(out)


def name_of(g, d):
    dn = g.meta.get("names") or {}
    if isinstance(dn, dict):
        return str(dn.get(str(d)) or dn.get(d) or d)
    return str(dn[d]) if 0 <= d < len(dn) else str(d)


def main(model, ref, minutes=5, version="memo"):
    model, ref = Path(model), Path(ref)
    onnx = model.parent / "onnx" / model.stem
    train_watch.sh(TOOLS / "opening_export.py", "export", model, onnx)
    train_watch.sh(TOOLS / "native_deploy.py", "--model", onnx, "--version", version)
    native_smoke.AI_VERSION = version
    rg0 = ex.Game(ref)
    teams = sorted(rg0.start)
    native_smoke.STARTS = [rg0.start[t] for t in teams]       # its start positions, team by team
    com = rg0.units[(rg0.ufr == 0) & (rg0.units[:, 3] == teams[0])][0, 2]
    native_smoke.SIDE = {"arm": "Armada", "cor": "Cortex", "leg": "Legion"}.get(name_of(rg0, int(com))[:3], "Armada")
    rg = ex.Game(ref)
    mp = ref.stem.split("_", 2)[-1].rsplit("_", 1)[0]       # <date>_<time>_<map>_<game version>
    folder, ok = native_smoke.run(minutes, mp, False, native_smoke.SPEED, None, True)
    folder = Path(folder)
    demo = next(folder.glob("*.sdfz"))
    replay_orders.run(str(demo), str(folder / "rec" / demo.stem), minutes)
    g = ex.Game(self_check.full_view(folder))
    until = minutes * 60 * ex.FPS
    lines = ["memo test: %s on %s, game %s" % (model.name, mp, folder.name)]
    for t in g.players():
        sx, sz = g.start[t]
        rt = min(rg.players(), key=lambda u: np.hypot(rg.start[u][0] - sx, rg.start[u][1] - sz))
        ours = [(s, name_of(g, d), x, z) for s, d, x, z in builds(g, t, until)]     # by name: two games number units apart
        his = [(s, name_of(rg, d), x, z) for s, d, x, z in builds(rg, rt, until)]
        near = lambda b, other: any(o[1] == b[1] and np.hypot(o[2] - b[2], o[3] - b[3]) < 200 for o in other)  # noqa: E731
        c = self_check.counts(g, t, minutes)
        rc = self_check.counts(rg, rt, minutes)
        lines.append("  economy by minute (metal income, energy income; total metal, energy made): ours %s | his %s" % (
            econ(g, t, minutes), econ(rg, rt, minutes)))
        lines.append("side %d (start %.0f,%.0f) vs player team %d (start %.0f,%.0f): build orders %d vs %d, matching %d; "
                     "by %d min ours %s | his %s" % (t, sx, sz, rt, *rg.start[rt], len(ours), len(his),
                                                     sum(near(b, his) for b in ours), minutes, c, rc))
        for i in range(max(len(ours), len(his))):
            a = ours[i] if i < len(ours) else None
            b = his[i] if i < len(his) else None
            fa = "%6.1f s %-14s %5.0f %5.0f %s" % (a[0], a[1][:14], a[2], a[3], "=" if near(a, his) else " ") if a else ""
            fb = "%6.1f s %-14s %5.0f %5.0f" % (b[0], b[1][:14], b[2], b[3]) if b else ""
            lines.append("  %-46s | %s" % (fa, fb))
    text = "\n".join(lines)
    (folder / "memo_test.txt").write_text(text)
    print(text)


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    main(a[0], a[1], opt("--minutes", 5), opt("--version", "memo"))
