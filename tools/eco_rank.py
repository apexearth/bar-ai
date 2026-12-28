#!/usr/bin/env python3
"""Which people grew the largest economies in the games against AI: metal made per second at minutes 10, 15, 20, 25, 30, converters, extractors, energy.

    python tools/eco_rank.py [<folder of views>] [--workers 3]       default G:/bar-ai-archive/eco-views -> table, and <folder>/rank.json"""
import glob
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402

AT = (10, 15, 20, 25, 30)


def one(p):
    z = np.load(p)
    teams, e, out = json.loads(str(z["meta"]))["teams"], z["econ"], []
    g, c = ex.Game(p), ex.STAT_NAMES.index
    mex, conv = g.raw[:, c("metal_extract")] > 0, g.raw[:, c("convert_e")] > 0
    for t, v in teams.items():
        x = e[e[:, 1] == int(t)]
        if v["ai"] or not len(x) or x[:, 5].max() < 3:      # no player there (the map's own team)
            continue
        inc = [float(x[(x[:, 0] > (m - 1) * 1800) & (x[:, 0] <= m * 1800), 5].mean()) if x[-1, 0] >= m * 1800 - 60 else None for m in AT]
        s = g.snapshot(min(36000, int(x[-1, 0])))
        d = s[(s[:, 3] == int(t)) & (s[:, 9] >= 1), 2].astype(int)
        out.append({"game": Path(p).name, "team": int(t), "ends": round(float(x[-1, 0]) / 1800, 1), "metal": inc, "extractors": int(mex[d].sum()), "converters": int((conv[d] & ~mex[d]).sum())})
    return out


if __name__ == "__main__":
    a = sys.argv[1:]
    D = a[0] if a and a[0][0] != "-" else "G:/bar-ai-archive/eco-views"
    with ProcessPoolExecutor(int(a[a.index("--workers") + 1]) if "--workers" in a else 3) as pool:
        R = [r for y in pool.map(one, sorted(glob.glob(D + "/*.npz"))) for r in y]
    R.sort(key=lambda r: -(r["metal"][2] or 0))
    json.dump(R, open(D + "/rank.json", "w"))
    f = lambda v: "%5.0f" % v if v is not None else "    -"      # noqa: E731
    print(len(R), "people; metal a second at minutes", AT, "| extractors, converters at 20")
    for r in R:
        print(r["game"][:46].ljust(46), "%2d ends %4.0f |" % (r["team"], r["ends"]), *[f(v) for v in r["metal"]], "| %3d %3d" % (r["extractors"], r["converters"]))
    for k, m in enumerate(AT):
        q = [r["metal"][k] for r in R if r["metal"][k] is not None]
        if q:
            print("minute %d: %d people, middle %.0f, top quarter over %.0f" % (m, len(q), np.median(q), np.percentile(q, 75)))
