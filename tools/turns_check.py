"""tools/turns.py checked on real games: every order's place, and every place in queues and unit targets, turned = where the turn puts it; ids left alone; the network blind to a moved map.
    python tools/turns_check.py [games]"""
import sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, turns  # noqa: E402
L = [x.strip() for x in open("G:/bar-ai-archive/tools-scratch/ai-only.txt", encoding="utf-8") if x.strip()]; L = [L[i] for i in np.random.default_rng(int(sys.argv[2]) if len(sys.argv) > 2 else 1).permutation(len(L))][:int(sys.argv[1]) if len(sys.argv) > 1 else 3]
for n in L + ["2026-11-10_15-34-26-636"]:
    p = next(ex.VIEWS.glob(n + "*")) if not n.endswith(".npz") else ex.VIEWS / n
    z = dict(np.load(p)); g = ex.Game(p); size = g.size; bad = 0; rng = np.random.default_rng(0); five = int((np.isin(z["orders"][:, 4], (90, 125, 40)) & (z["orders"][:, 16] == 5)).sum())
    T = [t for t in g.players() if not g.teams[t].get("ai")]; t = int(rng.choice(T)); D = [d for d in g.decisions(t, 1 << 30) if d[1] is not None]; pick = rng.permutation(len(D))[:40]; out = []
    for k in range(1, 8):
        w, _ = turns.turned(z, k); h = ex.Game(p, k); big = max(size)
        off = lambda a, i, j, s: ((a[:, i] > s[0] + 1) | (a[:, j] > s[1] + 1) | (a[:, i] < -1) | (a[:, j] < -1)).mean() if len(a) else 0      # noqa: E731
        s2 = [size[1], size[0]] if k & 4 else size; q0, q1 = z["qitems"], w["qitems"]; m = q0[:, 3] < 0
        a, b = off(q0[m], 1, 2, size), off(q1[m], 1, 2, s2); neg = int((q1[:, 1:3].min(1) < -1).sum()) + int((w["units"][:, 12:14].min(1) < -1.5).sum())
        E = [(g.example(t, D[i][0], D[i][1], D[i][2]), h.example(t, h.decisions(t, 1 << 30)[i][0], h.decisions(t, 1 << 30)[i][1], D[i][2])) for i in pick[:10]] if k in (3, 5) else []
        O = len(ex.KINDS) + ex.NSTAT
        for x, y in E:
            c, d = x[3][0].get("cell", -1), y[3][0].get("cell", -1)
            if c >= 0 and d >= 0:
                r = turns.point(x[0][c, O] * 8192, x[0][c, O + 1] * 8192, size, k); bad += abs(r[0] - y[0][d, O] * 8192) > 513 or abs(r[1] - y[0][d, O + 1] * 8192) > 513
            elif (c >= 0) != (d >= 0): bad += 1
        out.append("%d: off the map %.4f/%.4f neg %d" % (k, a, b, neg))
    print(n[:48], "size", size, "orders with id and circle", five, "| areas chosen wrong", bad, "of 20 |", "; ".join(out), flush=True)
