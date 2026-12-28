"""A recorded game seen from another side: the map mirrored and turned, everything on it with it (12-25). turn 0..7: bit 1 mirrors left-right, bit 2 top-bottom, bit 4
swaps the two axes; 0 is the game as it was. The same decisions in the same situation, so a network should decide the same, turned.
    python tools/turns.py test <run folder> <snapshot> [--seconds 30]       the error at players' orders of held-out games as they were, and turned"""
import json, sys, time
from pathlib import Path
import numpy as np

FACE = ((0, 1), (1, 0), (0, -1), (-1, 0))        # the engine's facings: south, east, north, west


def point(x, z, size, k):
    x, z = (size[0] - x if k & 1 else x), (size[1] - z if k & 2 else z)
    return (z, x) if k & 4 else (x, z)


def way(x, z, k):
    x, z = (-x if k & 1 else x), (-z if k & 2 else z)
    return (z, x) if k & 4 else (x, z)


FACES = np.array([[FACE.index(way(*FACE[f], k)) for f in range(4)] for k in range(8)])


def grid(a, k):
    a = a[:, ::-1] if k & 1 else a
    a = a[::-1] if k & 2 else a
    return np.ascontiguousarray(a.T if k & 4 else a)


def turned(z, k, snd=None):
    """(view arrays, senders arrays or None) turned; copies, z itself is left as it is."""
    if not k:
        return z, snd
    z = dict(z)
    m = json.loads(str(z["meta"]))
    size = m["size"]

    def move(name, cx, cz, ok=None):
        if name in z and len(z[name]):
            a = z[name].copy()
            i = np.ones(len(a), bool) if ok is None else ok(a)
            a[i, cx], a[i, cz] = point(a[i, cx].copy(), a[i, cz].copy(), size, k)
            z[name] = a
    move("spots", 0, 1); move("feats", 1, 2); move("fin", 4, 5); move("dead", 4, 5); move("units", 4, 5)
    ids = np.unique(np.concatenate([z["units"][:, 1], z["dead"][:, 1]]))
    most = m.get("max_units", 32000)

    def real(c, x):
        """Not the id of the thing worked on: a reclaim, repair or resurrect given over an area is (id, x, height, z, radius), and the recorder and the live
        AI both keep its first and third as if they were x and z (review 12-25). Left as it is, as play shows it."""
        return ~(np.isin(c, (90, 125, 40)) & (x == np.floor(x)) & ((x >= most) | np.isin(x, ids)))
    move("units", 12, 13, lambda a: (a[:, 12] >= 0) & real(a[:, 11], a[:, 12]))
    place = lambda a: (a[:, 3] < 0) & ((a[:, 1] != 0) | (a[:, 2] != 0)) & real(a[:, 0], a[:, 1])      # noqa: E731  an item with a place, not a unit
    move("qitems", 1, 2, place); move("ritems", 1, 2, place)
    u = z["units"]
    u[:, 6], u[:, 7] = way(u[:, 6].copy(), u[:, 7].copy(), k)
    o = z["orders"].copy()
    o[:, 6], o[:, 7] = point(o[:, 6].copy(), o[:, 7].copy(), size, k)
    cmd, n = o[:, 4], o[:, 16]

    def pair(i, c):
        o[i, c], o[i, c + 2] = point(o[i, c].copy(), o[i, c + 2].copy(), size, k)

    def face(i, c):
        o[i, c] = FACES[k][o[i, c].astype(int) % 4]
    five = np.isin(cmd, (90, 125, 40)) & (n == 5)      # the thing's id first, then the circle
    pair(five, 9)
    plain = (cmd != 1) & (cmd != 2) & (n >= 3) & ~five
    pair(plain, 8); pair(plain & (cmd >= 0) & (n == 6), 11); face((cmd < 0) & (n >= 4), 11)
    put = cmd == 1                               # an insert: its place in the queue, the command, its options, then what it is given
    pair(put & (n >= 6), 11); face(put & (o[:, 9] < 0) & (n >= 7), 14)
    z["orders"] = o
    z["heights"] = grid(z["heights"], k)
    if "boxes" in z and len(z["boxes"]):
        z["boxes"] = boxes(z["boxes"], (1, 1), k)
    m["size"] = [size[1], size[0]] if k & 4 else size
    z["meta"] = np.array(json.dumps(m))
    if snd is not None and "hidden" in snd and len(snd["hidden"]):
        h = snd["hidden"].copy()
        i = h[:, 5] >= 3
        h[i, 6], h[i, 8] = point(h[i, 6].copy(), h[i, 8].copy(), size, k)
        snd = {**snd, "hidden": h}
    return z, snd


def boxes(b, size, k):
    """[ally, left, top, right, bottom] turned."""
    if not k or not len(b):
        return b
    p, q = point(b[:, 1], b[:, 2], size, k), point(b[:, 3], b[:, 4], size, k)
    return np.stack([b[:, 0], np.minimum(p[0], q[0]), np.minimum(p[1], q[1]), np.maximum(p[0], q[0]), np.maximum(p[1], q[1])], 1).astype(np.float32)


def ground(g, k):
    return g if g is None or not k else type(g)(grid(g.slope, k), grid(g.height, k))


def game(ex, path, k, tmp):
    """examples.Game of a turned copy, for any version of examples.py (tests; training turns inside Game)."""
    s = np.load(ex.SENDERS / path.name) if (ex.SENDERS / path.name).exists() else None
    if not k:
        return ex.Game(path)
    z, s = turned(dict(np.load(path)), k, None if s is None else dict(s))
    if "hits" not in z and (ex.HITS / path.name).exists():
        z["hits"] = np.load(ex.HITS / path.name)["hits"]
    size, q, keep = json.loads(str(np.load(path)["meta"]))["size"], Path(tmp) / path.name, ex.SENDERS
    np.savez(q, **z)
    ex.SENDERS = Path(tmp) / "senders"; ex.SENDERS.mkdir(exist_ok=True); (ex.SENDERS / path.name).unlink(missing_ok=True)
    if s is not None: np.savez(ex.SENDERS / path.name, **s)
    try:
        g = ex.Game(q)
    finally:
        ex.SENDERS = keep
    g.ground, g.boxes = ground(g.ground, k), boxes(ex.boxes_of(path, size), size, k)
    q.unlink()
    return g


if __name__ == "__main__":
    import random, tempfile, torch
    a = sys.argv[2:]; RUN = Path(a[0]); SEC = int(a[a.index("--seconds") + 1]) if "--seconds" in a else 30
    sys.path.insert(0, str(RUN / "frozen/tools"))
    import examples as ex, opening_net as on, concepts  # noqa: E402
    torch.set_num_threads(4); on.ONLY = {x.strip() for x in open(Path("G:/bar-ai-archive/models/isidis35/games.txt"), encoding="utf-8") if x.strip()}
    P = [p for p in on.views("game", True) if p.stat().st_size < 2e7]; random.Random(7).shuffle(P); KS, Q, t0 = (0, 1, 2, 3, 4), [], time.time(); S = on.Stream(P, 0, seed=1, emphasis=False)
    with tempfile.TemporaryDirectory(dir="G:/bar-ai-archive/tools-scratch") as tmp:
        for i, p in enumerate(P):
            if time.time() - t0 > SEC: break
            row = {}
            for k in KS:
                g = game(ex, p, k, tmp); ms = [m for m in S.moments(g, np.random.default_rng(i)) if m[2] is not None]; of = concepts.slices(g)
                row[k] = [(m[1], of(m[2][0]).split(":")[0] == "build", g.example(*m)) for m in (ms[j] for j in np.random.default_rng(i).permutation(len(ms))[:24])]
            assert all([q[0] for q in row[k]] == [q[0] for q in row[0]] for k in KS), "not the same moments"
            Q.append(row)
    KEYS = ("act", "sel", "with", "kind", "mode", "what", "cell", "fine", "tgt", "face")
    print("%d games, %d orders, each %d ways, made in %.0f s; inputs besides place the same: %s" % (len(Q), sum(len(r[0]) for r in Q), len(KS), time.time() - t0, all(np.shape(r[0][0][2][0]) == np.shape(r[k][0][2][0]) for r in Q for k in KS)), flush=True)
    net = on.load_net(RUN / (a[1] + ".pt"), "cuda").eval(); rng = np.random.default_rng(0)

    def score(E):
        with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16), torch.random.fork_rng(devices=[]):
            torch.manual_seed(7); b = on.to_dev(on.collate(E, ctx=net.ctx), "cuda"); r = on.losses(net(b), b)
        return {key: (float(r[key][0]) * r[key][1], r[key][1]) for key in KEYS if key in r and r[key][1]}
    for what, pick in (("all orders", None), ("building", True)):
        T = {k: [score([q[2] for q in r[k] if pick is None or q[1]]) for r in Q if any(pick is None or q[1] for q in r[k])] for k in KS}
        for key in KEYS:
            if key in ("mode",): continue
            L = {k: np.array([t.get(key, (0, 0)) for t in T[k]]) for k in KS}
            if L[0][:, 1].sum() < 20: continue
            base = L[0].sum(0); line = []
            for k in KS[1:]:
                z = rng.integers(len(Q), size=(300, len(Q))) % len(L[k]); d = (L[k][:, 0] - L[0][:, 0]); b = d[z].sum(1) / np.maximum(L[0][:, 1][z].sum(1), 1); line.append("%+.3f (%+.2f %+.2f)" % (d.sum() / base[1], *np.percentile(b, (5, 95))))
            print("%-10s %-5s n %4d as it was %.3f | mirrored left-right %s, top-bottom %s, half turn %s, axes swapped %s" % (what, key, base[1], base[0] / base[1], *line), flush=True)
