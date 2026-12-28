#!/usr/bin/env python3
"""Where a unit can get to: the ground's true steepness and depth, and which ground hangs together for it (12-23).

A recording keeps the ground's height every 64 elmos (cliffs come out as slopes), and the climb limit in the unit stats is the unit
file's `maxslope`, which the engine uses only for building; it moves units by their movement class. Here: the map file's heights
(8 elmos), the engine's own steepness of them (16 elmos: ReadMap UpdateSlopemap) and the classes' limits. In a game the engine
gives all three (Map_getSlopeMap, MoveData_getMaxSlope, MoveData_getDepth).

    ground.of(map name) -> Ground or None;  Ground.areas(limits) -> [z, x] of 16-elmo squares: 0 closed, else its area's number
    ground.limits(unit name) -> (steepest, least depth, most depth) or None for what flies or stands
    python tools/ground.py <map name>      what share of the map each kind of unit can stand on, and the areas"""
import json
import math
import re
import subprocess
import sys
from functools import lru_cache
from pathlib import Path

import numpy as np
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402

OUT, SZ, SQ = Path("G:/bar-ai-archive/ground"), "C:/Program Files/7-Zip/7z.exe", 16
plain = lambda s: re.sub(r"[^a-z0-9]", "", s.lower())      # noqa: E731


class Ground:
    def __init__(self, slope, height):
        self.slope, self.height, self._a, self._f = slope, height, {}, {}

    def areas(self, lim):
        if lim not in self._a:
            steep, lo, hi = lim
            deep = -self.height
            ok = ((self.slope <= steep) | (deep > 0) & (hi >= 1e5)) & (deep <= hi) & (deep >= lo)
            a = ndimage.label(ok, np.ones((3, 3)))[0].astype(np.int32)
            _, self._f[lim] = np.unique(np.append(a.ravel(), 0), return_index=True)      # an area by its first square: the same in any program
            self._a[lim] = a
        return self._a[lim]

    def first(self, lim, area):
        """The first square (row by row) of an area."""
        return int(self._f[lim][area])


def read_smf(b, lo=None, hi=None):
    import struct
    _, _, mx, mz, _, _, _, h0, h1, at = struct.unpack_from("<iiiiiiiffi", b, 16)
    v = np.frombuffer(b, "<u2", (mx + 1) * (mz + 1), at).reshape(mz + 1, mx + 1).astype(np.float64)
    h0, h1 = h0 if lo is None else lo, h1 if hi is None else hi
    h = h0 + v * (h1 - h0) / 65536
    a, b_, c, d = h[:-1, :-1], h[:-1, 1:], h[1:, :-1], h[1:, 1:]
    up = np.stack([8 / np.sqrt(64 + (b_ - a) ** 2 + (c - a) ** 2), 8 / np.sqrt(64 + (d - c) ** 2 + (d - b_) ** 2)])   # a square's two faces
    q = up.reshape(2, mz // 2, 2, mx // 2, 2)
    mean, least = q.mean((0, 2, 4)), q.min((0, 2, 4))
    k = least / mean
    slope = 1 - (least * (1 - k) + mean * k)
    return slope.astype(np.float32), h[1::2, 1::2].astype(np.float32)          # the height at each square's middle


def _files():
    return {plain(p.stem): p for p in (Path(bar_env.load().data) / "maps").glob("*.sd[7z]")}


@lru_cache(None)
def of(name):
    p = OUT / (plain(name) + ".npz")
    if not p.exists():
        m = _files().get(plain(name))
        if m is None:
            return None
        got = lambda pat: subprocess.run([SZ, "e", "-so", str(m), pat, "-r"], capture_output=True).stdout      # noqa: E731
        info = re.sub(r"--[^\n]*", "", got("mapinfo.lua").decode("latin-1"))
        num = lambda k: next((float(x) for x in re.findall(r"\b%s\s*=\s*(-?[\d.]+)" % k, info, re.I)), None)      # noqa: E731
        b = got("*.smf")
        if b[:14] != b"spring map file"[:14]:
            return None
        s, h = read_smf(b, num("minheight"), num("maxheight"))
        OUT.mkdir(exist_ok=True)
        np.savez_compressed(p, slope=s, height=h)
    z = np.load(p)
    return Ground(z["slope"], z["height"])


@lru_cache(None)
def classes():
    """{movement class: (steepest, least depth, most depth)} of the installed game."""
    t = re.sub(r"--[^\n]*", "", (Path(bar_env.load().game_sdd) / "gamedata/movedefs.lua").read_text("utf-8", "replace"))
    tab = {n: {k: float(v) for k, v in re.findall(r"(\w+)\s*=\s*(-?[\d.]+)", body)} for n, body in re.findall(r"local (SLOPE|DEPTH) = \{(.*?)\n\}", t, re.S)}
    val = lambda s: tab[s.split(".")[0]][s.split(".")[1]] if "." in s and s.split(".")[0] in tab else float(s)      # noqa: E731
    out = {}
    for n, body in re.findall(r"\n\t([A-Z]+\d*) = \{(.*?)\n\t\},", t, re.S):
        d = dict(re.findall(r"\b(maxslope|minwaterdepth|maxwaterdepth)\s*=\s*([\w.]+)", body))
        water = "minwaterdepth" in d
        deg = val(d.get("maxslope", "90" if water or "HOVER" not in n else "0"))
        out[n] = (1.0 if water else round(1 - math.cos(math.radians(min(max(deg / 1.5, 0), 60) * 1.5)), 6)      # the game file divides by 1.5, the engine multiplies
                 ,
                  val(d["minwaterdepth"]) if water else -1e6, 1e6 if water or "HOVER" in n else val(d.get("maxwaterdepth", "0")))
    return out


@lru_cache(None)
def _units():
    p = OUT / "movement-classes.json"
    if not p.exists():
        r = {}
        for f in (Path(bar_env.load().game_sdd) / "units").rglob("*.lua"):
            m = re.search(r"\bmovementclass\s*=\s*\"(\w+)\"", f.read_text("utf-8", "replace"), re.I)
            if m:
                r[f.stem.lower()] = m.group(1).upper()
        OUT.mkdir(exist_ok=True)
        p.write_text(json.dumps(r))
    return json.loads(p.read_text())


def limits(name):
    n = name.lower().replace("_scav", "")
    return classes().get(_units().get(n) or _units().get(re.sub(r"lvl\d+$", "", n)))      # the game makes a decoy commander's levels itself


if __name__ == "__main__":
    g = of(sys.argv[1])
    print("squares", g.slope.shape, "heights %.0f to %.0f" % (g.height.min(), g.height.max()))
    for n in ("armcv", "armck", "armcom", "armflash", "armpw", "armch"):
        a = g.areas(limits(n))
        big = np.sort(np.bincount(a.ravel())[1:])[::-1]
        print("%-9s limits %s: open %.0f%% of the map, %d areas, largest %s" % (n, limits(n), 100 * (a > 0).mean(), len(big), (100 * big[:5] / a.size).round(1)))
