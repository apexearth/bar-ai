#!/usr/bin/env python3
"""Where each side may start, as the lobby shows it to everyone: python tools/start_boxes.py [<demo or folder> ...]

Read from the start script inside each demo; kept in G:/bar-ai-archive/start-boxes.json as {demo stem: {ally team: [left, top, right, bottom]}}, shares of the
map 0..1. No box in the script (fixed starts, 6% of the games): the places it gives the teams (startposx, in elmos: as [x, z]), else nothing. Without
arguments: every public replay not in it yet."""
import gzip
import json
import re
import sys
from pathlib import Path

FILE = Path("G:/bar-ai-archive/start-boxes.json")


def sections(script, name):
    """{number: its text} of [name<number>] { ... } in a start script (its own keys only)."""
    out = {}
    for m in re.finditer(r"\[%s(\d+)\]\s*\{([^{}]*)" % name, script, re.I):
        out[int(m.group(1))] = m.group(2).lower()
    return out


def read(demo):
    with gzip.open(demo) as fh:
        t = fh.read(600000).decode("latin1")
    num = lambda s, k: next((float(x) for x in re.findall(r"\b%s\s*=\s*(-?[\d.]+)" % k, s)), None)      # noqa: E731
    out = {}
    for a, s in sections(t, "allyteam").items():
        b = [num(s, "startrect" + k) for k in ("left", "top", "right", "bottom")]
        if None not in b:
            out[a] = b
    if not out:
        for s in sections(t, "team").values():
            p = [num(s, "startposx"), num(s, "startposz")]
            if None not in p and num(s, "allyteam") is not None:
                out.setdefault(int(num(s, "allyteam")), p)
    return out


def load():
    return json.loads(FILE.read_text()) if FILE.exists() else {}


def add(paths):
    have, n = load(), 0
    for p in map(Path, paths):
        if p.stem not in have:
            have[p.stem] = read(p)
            n += 1
    if n:
        FILE.with_suffix(".tmp").write_text(json.dumps(have))
        FILE.with_suffix(".tmp").replace(FILE)
    return n


if __name__ == "__main__":
    src = [Path(x) for x in sys.argv[1:]] or [Path("G:/bar-ai-archive/public-replays"), Path("G:/bar-ai-archive/tools-scratch/whole-games")]
    print("added", add([d for s in src for d in ([s] if s.is_file() else s.rglob("*.sdfz"))]))
    h = load()
    print(len(h), "games,", sum(len(v) > 0 and len(next(iter(v.values()))) == 4 for v in h.values()), "with boxes,", sum(len(v) == 0 for v in h.values()), "with nothing")
