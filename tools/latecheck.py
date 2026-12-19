#!/usr/bin/env python3
"""What each side did in a late-game scenario (tools/scenarios/late_*.json) or the late part of any game.

Counts what was built after the start minute (from the periodic stats' build totals) by what it is for, and how
the army and air were used (from the AI's own census lines), side by side.

    python tools/latecheck.py <match-dir> [<match-dir> ...] [--from 0]
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import contract  # noqa: E402

GROUPS = {
    "T3 plant": {"corgant", "armshltx", "leggant", "corgantuw", "armshltxuw"},
    "advanced guns": contract.ADV_GUNS - {"corint", "armbrtha", "leglrpc"},
    "long-range plasma": {"corint", "armbrtha", "leglrpc"},
    "anti-nuke": {"corfmd", "armamd", "legabm", "corcarry", "armcarry"},
    "nuke silo": {"corsilo", "armsilo", "legsilo"},
    "advanced fusion": {"corafus", "armafus", "legafus"},
    "fusion": {"corfus", "armfus", "legfus", "coruwfus", "armuwfus"},
    "converter": {"cormmkr", "armmmkr", "legadveconv", "cormakr", "armmakr", "legeconv"},
    "advanced extractor": {"cormoho", "armmoho", "legmoho", "cormexp", "armmexp"},
    "nano": {"cornanotc", "armnanotc", "legnanotc", "cornanotct2", "armnanotct2", "legnanotct2"},
    "fighter": {"corveng", "armfig", "legfig", "corvamp", "armhawk", "legionnaire"},
    "bomber": {"corshad", "armthund", "legmos", "corhurc", "armpnix", "legphoenix", "armliche", "corcrw"},
}
STOCK = re.compile(r"units=(\d+) tasks=\[([A-Z=0-9 ]*)\]")
FRAME_MIN = 1800


def built_between(s: contract.Seat, f0: int) -> dict[str, float]:
    rows = sorted(s.stats, key=lambda r: int(r.get("frame", 0)))
    if not rows:
        return {}
    first = next((r for r in rows if int(r.get("frame", 0)) >= f0), rows[0])
    a, b = contract._built(first), contract._built(rows[-1])
    return {k: b.get(k, 0.0) - a.get(k, 0.0) for k in b if b.get(k, 0.0) > a.get(k, 0.0)}


def t3_units(built: dict[str, float]) -> float:
    n = 0.0
    for name, c in built.items():
        fly, gr, _aa, metal = contract._air(name)
        if not fly and gr > 0 and metal >= 2500:
            n += c
    return n


def army_use(s: contract.Seat, f0: int) -> float:
    tot = att = 0
    for f, body in s.lines["stockarmy-stat "]:
        if f < f0:
            continue
        m = STOCK.search(body)
        if not m:
            continue
        tot += int(m.group(1))
        for kv in m.group(2).split():
            k, _, v = kv.partition("=")
            if k == "ATTACK":
                att += int(v)
    return att / tot if tot else 0.0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("matches", nargs="+")
    ap.add_argument("--from", dest="start", type=float, default=0.0, help="game minute to count from")
    a = ap.parse_args()
    f0 = int(a.start * FRAME_MIN)
    for m in a.matches:
        seats = contract.load(Path(m))
        print(f"== {Path(m).name}   (built: metal spent since the start minute)")
        rows = []
        for s in sorted(seats, key=lambda x: x.team):
            b = built_between(s, f0)
            r = {g: sum(b.get(n, 0.0) for n in names) for g, names in GROUPS.items()}
            r["T3 army"] = t3_units(b)
            r["army share attacking"] = round(army_use(s, f0), 2)
            cover = contract.bomber_cover_neg(s)
            r["fighters per bomber run"] = "-" if cover is None else round(abs(cover), 2)
            rows.append((f"t{s.team} {s.ai}", r))
        keys = list(rows[0][1]) if rows else []
        print(f"  {'':26}" + "".join(f"{name[:24]:>26}" for name, _ in rows))
        for k in keys:
            print(f"  {k:26}" + "".join(f"{str(r[k]):>26}" for _, r in rows))
    return 0


if __name__ == "__main__":
    sys.exit(main())
