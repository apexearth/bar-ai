"""python tools/order_shapes.py <test game name> ...   Every order as the game got it, minutes 0-10: its shape (unit kind, command, keys of the first and the rest, values, how many units, places).
Shapes ours has and players never or hardly do, and the other way round."""
import sys, glob
import numpy as np
from collections import Counter
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools")
import examples as ex
I = ex.STAT_NAMES.index; CN = {0: "stop", 1: "insert", 2: "remove", 5: "wait", 10: "move", 15: "patrol", 16: "fight", 20: "attack", 21: "area attack", 25: "guard", 40: "repair", 45: "fire state", 50: "move state", 90: "reclaim", 115: "repeat", 125: "resurrect"}
def one(p):
    g = ex.Game(Path(p)); raw = g.raw; o = np.load(p, allow_pickle=True)["orders"]; pl = set(g.players()); A, B, V = Counter(), Counter(), Counter()
    o = o[(o[:, 0] < 18000) & np.isin(o[:, 1], list(pl))]
    def uk(d): return "lab" if raw[d, I("factory")] > 0 else "com" if raw[d, I("commander")] > 0 else ("con" if raw[d, I("speed")] > 0 else "nano") if raw[d, I("buildpower")] > 0 else "army" if raw[d, I("speed")] > 0 else "tower"
    G = {}
    for r in o:
        c = int(r[4]); cn = "build" if c < 0 else CN.get(c, "c%d" % c)
        if c == 1: cn = "insert:" + ("build" if r[9] < 0 else CN.get(int(r[9]), "c%d" % r[9])) + " at %d" % min(int(r[8]), 3) + " opt %d" % int(r[10])
        G.setdefault((int(r[0]), int(r[1]), cn, uk(int(r[3])), c if c < 0 else 0), []).append(r)
    for (f, t, cn, k, _), b in G.items():
        b = np.array(b); U = len(set(b[:, 2])); n = len(b); m = b[:, 5].astype(int); np_ = tuple(sorted(set(b[:, 16].astype(int))))
        A[(k, cn, "keys %d" % m[0] + ("" if n == 1 or set(m[1:]) == {m[0]} else " then %s" % sorted(set(m[1:].tolist()))), "values %s" % ",".join(map(str, np_)))] += 1
        if U > 1 and b[0, 16] >= 3: P = len({(a, c) for a, c in b[:, [8, 10]]}); B[(k, cn, "%s units" % ("2-4" if U < 5 else "5+"), "one spot" if P == 1 else "own spots" if P >= U else "some shared")] += 1
        if cn == "build" and b[0, 16] >= 4: V[("facing", int(b[0, 11]))] += 1
        if b[0, 16] >= 3 and cn in ("move", "fight", "patrol"): V[("place on whole 8s", bool((b[0, [8, 10]] % 8 == 0).all()))] += 1
        if cn in ("fire state", "move state", "repeat", "c34569", "wait") and b[0, 16]: V[(k, cn, float(b[0, 8]))] += 1
    return A, B, V
def tot(L): return [sum((x[i] for x in L), Counter()) for i in range(3)]
if __name__ == "__main__":
    ns = [str(ex.VIEWS / l.strip()) for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()][::4]
    with ProcessPoolExecutor(5) as p: P = tot(list(p.map(one, ns, chunksize=3)))
    O = tot([one(glob.glob("G:/bar-ai-archive/native-smoke/" + d + "/view-full/*.npz")[0]) for d in sys.argv[1:]])
    for i, nm in enumerate(("SHAPE", "GROUPS", "VALUES")):
        a, b = sum(P[i].values()), sum(O[i].values()); print("==", nm, "players", a, "ours", b)
        odd = [(k, v, P[i][k]) for k, v in O[i].most_common() if v >= 3 and v / b > 4 * P[i][k] / a]; print(" ours far more than players (ours n, per 1000 | players per 1000):"); [print("   ", *k, "|", v, "%.1f | %.2f" % (1000 * v / b, 1000 * q / a)) for k, v, q in odd[:22]]
        mis = [(k, v, O[i][k]) for k, v in P[i].most_common() if 1000 * v / a > 1.5 and O[i][k] / b < .25 * v / a]; print(" players far more than ours:"); [print("   ", *k, "|", "%.1f | ours %.2f" % (1000 * v / a, 1000 * q / b)) for k, v, q in mis[:22]]
