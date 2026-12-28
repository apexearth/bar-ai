#!/usr/bin/env python3
"""Checks the native reader (native/src/tokens.cpp) against tools/examples.py on recorded games.

    python tools/native_parity.py [--games 24] [--per-game 50] [--redo] [--new-games] [--make-only] [--seed 0]

Writes per game G:/bar-ai-archive/native-parity/<i>.view.bla (the View) and <i>.cases.bla (moments and what
examples.Game.example gave for each), then runs native/build/token_parity.exe on the folder, which rebuilds every
case in C++ and compares: same token count, same uid order, max difference per kind of token, glob, option stats.
Games: 1v1s, mid-size and 16-player team games, some held out (opening_net.held_out by game or by map).
--redo remakes the cases on the games of the last run (games.json); --new-games picks games again.
Moments per game: the players' order decisions up to 8 minutes (Game.decisions) drawn to ~per-game, the latest
ones always, plus random frames as the trainer draws them.
"""
import json
import os
import subprocess
import sys
import time
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import native_view  # noqa: E402
from openings import _low_priority  # noqa: E402

OUT = Path("G:/bar-ai-archive/native-parity")
EXE = Path(__file__).resolve().parent.parent / "native" / "build" / "token_parity.exe"
LAST = int(os.environ.get("PARITY_MINUTES", "8")) * 60 * ex.FPS     # PARITY_MINUTES=60 with BAR_VIEWS=views-full: whole games


def held_out(p):
    from opening_net import held_out as ho     # imports torch; only needed when picking games
    return ho(p, "game") or ho(p, "map")


def pick_games(n, rng):
    """About a third 1v1s, a quarter mid-size, the rest 16-player games; a third of each group held out where
    there are enough."""
    groups = {"duel": [], "mid": [], "big": []}
    for p in sorted(q for q in ex.VIEWS.glob("*.npz") if not q.name.endswith(".tmp.npz")):
        meta = json.loads(str(np.load(p)["meta"]))
        nt = sum(1 for t in meta["teams"].values() if t["ally"] in meta["allies"])
        groups["duel" if nt == 2 else "big" if nt >= 11 else "mid"].append(p)
    want = {"duel": n // 3, "mid": n // 4}
    want["big"] = n - want["duel"] - want["mid"]
    out = []
    for g, paths in groups.items():
        ho = [p for p in paths if held_out(p)]
        rest = [p for p in paths if p not in ho]
        k = min(len(ho), max(1, want[g] // 3))
        take = [ho[j] for j in rng.choice(len(ho), k, replace=False)] if k else []
        take += [rest[j] for j in rng.choice(len(rest), min(len(rest), want[g] - k), replace=False)]
        out += [(g, p, p in ho) for p in take]
    return out


def moments(g, rng, per_game):
    dec = []
    for team in g.players():
        dec += [(team, f, grp, nprev) for f, grp, nprev in g.decisions(team, LAST)]
    dec.sort(key=lambda m: m[1])
    latest, rest = dec[-5:], dec[:-5]
    k = min(len(rest), max(0, per_game - 5))
    out = latest + [rest[i] for i in sorted(rng.choice(len(rest), k, replace=False))]
    for _ in range(max(2, per_game // 5)):
        team = int(rng.choice(g.players()))
        f = int(rng.integers(1, LAST // 10)) * 10
        team_orders = g.orders[g.orders[:, 1] == team, 0]
        out.append((team, f, None, int(np.searchsorted(team_orders, f))))
    return out


def make_game(i, path, rng, per_game):
    g = ex.Game(path)
    g.live = True        # nor orders of one instant to put in the queue: it sees its own (12-24)
    g.oreal_of = {}      # the live side has no moved orders: the state is the asked frame's (12-22)
    cases = sorted(moments(g, rng, per_game), key=lambda m: m[1])      # in time order, as a game asks: what was seen last is kept, not each tick (12-23)
    cols = {k: [] for k in ("team", "frame", "nprev", "bdef")}
    toks, tuids, globs, opts, py_ms = [], [], [], [], []
    for team, f, grp, nprev in cases:
        t0 = time.perf_counter()
        tok, tuid, glob, (_, opt) = g.example(team, f, grp, nprev)
        py_ms.append((time.perf_counter() - t0) * 1000)
        cols["team"].append(team)
        cols["frame"].append(f)
        cols["nprev"].append(nprev)
        cols["bdef"].append(int(grp[0][3]) if grp is not None else -1)
        toks.append(tok)
        tuids.append(tuid)
        globs.append(glob)
        opts.append(opt)
    off = lambda parts: np.cumsum([0] + [len(p) for p in parts]).astype(np.int64)  # noqa: E731
    arrays = {k: np.array(v, np.int64) for k, v in cols.items()}
    arrays.update(tok_off=off(toks), tok=np.concatenate(toks).astype(np.float32),
                  tuid=np.concatenate(tuids).astype(np.int64), glob=np.stack(globs).astype(np.float32),
                  opt_off=off(opts), opt=np.concatenate(opts).reshape(-1, ex.NSTAT).astype(np.float32),
                  py_ms=np.array(py_ms, np.float32))
    view = native_view.view_arrays(path)
    view["orders"] = g.orders.astype(view["orders"].dtype)      # as the lessons have them, without what a player's client sends by itself (12-24: a false alarm since 12-23)
    native_view.save(OUT / ("%02d.view.bla" % i), view)
    native_view.save(OUT / ("%02d.cases.bla" % i), arrays)
    return len(cases), float(np.median(py_ms))


def make(n, per_game, seed, redo, new_games=False):
    OUT.mkdir(parents=True, exist_ok=True)
    if (OUT / "games.json").exists() and not redo:
        print("cases already made (--redo to remake)", flush=True)
        return
    before = json.loads((OUT / "games.json").read_text()) if (OUT / "games.json").exists() else None
    for old in OUT.glob("*.bla"):
        old.unlink()
    rng = np.random.default_rng(seed)
    if before and not new_games:
        games = [(e["group"], ex.VIEWS / e["game"], e["held_out"]) for e in before]
    else:
        games = pick_games(n, rng)
    listing = []
    for i, (group, path, ho) in enumerate(games):
        nc, py = make_game(i, path, rng, per_game)
        meta = json.loads(str(np.load(path)["meta"]))
        listing.append({"i": i, "game": path.name, "group": group, "held_out": ho, "cases": nc,
                        "teams": len(meta["teams"]), "py_ms_median": round(py, 2)})
        print("%02d %-5s %s %3d cases, python %.1f ms each  %s" % (i, group, "held" if ho else "    ", nc, py,
                                                                    path.name), flush=True)
    (OUT / "games.json").write_text(json.dumps(listing, indent=1))


def run():
    if not EXE.exists():
        raise SystemExit("build it first: native\\build_tests.cmd")
    r = subprocess.run([str(EXE), str(OUT)], creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
    return r.returncode


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: type(default)(a[a.index(name) + 1]) if name in a else default  # noqa: E731
    _low_priority()
    make(opt("--games", 24), opt("--per-game", 50), opt("--seed", 0), "--redo" in a, "--new-games" in a)
    if "--make-only" not in a:
        raise SystemExit(run())
