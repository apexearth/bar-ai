"""After a builder is sent to help an own lab (or to build), how soon does it get its next order: what the player did against the chance the network
gives, at the player's own moments (held-out 1v1s), minutes 1 to 10.  One look an order, weighted by how many it stood for (else orders soon replaced count too much). Chance = an order in the next 10 frames x this builder is the one.
    python tools/stay_check.py <run> <ckpt> <i>/<n> <minutes> <out folder>    (parts side by side)
    python tools/stay_check.py show <out folder>"""
import os, sys, time, json, glob; os.environ["CUDA_VISIBLE_DEVICES"] = ""
import numpy as np
SPAN = ((0, 5), (5, 10), (10, 20))
if sys.argv[1] == "show":
    a = [r for f in glob.glob(sys.argv[2] + "/stay-*.json") for r in json.load(open(f))]; rng = np.random.default_rng(0)
    for com in (1, 0):
        for h in (1, 0):
            for s in range(3):
                q = [r for r in a if r[1] == com and r[2] == h and r[3] == s]; G = sorted({r[0] for r in q})
                if len(G) < 3: continue
                by = np.array([[sum(r[4] * r[6] for r in q if r[0] == g), sum(r[5] * r[6] for r in q if r[0] == g), sum(r[6] for r in q if r[0] == g)] for g in G]); t = by.sum(0)
                z = [by[rng.integers(len(G), size=len(G))].sum(0) for _ in range(400)]; lo, hi = np.percentile([x[1] / max(x[0], .5) for x in z], (5, 95))
                print("%-11s after %-5s %2d-%2d s: %5d looks stood for, %2d games | reordered in 10 frames: player %4.1f%% network %4.1f%% | %.2f (%.2f to %.2f)" % ("commander" if com else "constructor", "help" if h else "build", *SPAN[s], t[2], len(G), 100 * t[0] / t[2], 100 * t[1] / t[2], t[1] / max(t[0], .5), lo, hi))
    sys.exit()
R, ck, part, mins, OUT = sys.argv[1:6]; D = "G:/bar-ai-archive/models/%s/" % R; sys.path.insert(0, D + "frozen/tools"); import torch, examples as ex, opening_net as on
i, n = map(int, part.split("/")); torch.set_num_threads(2); T0 = time.time(); net = on.load_net(D + ck + ".pt", "cpu").eval(); on.ONLY = {x.strip() for x in open(D + "games.txt", encoding="utf-8") if x.strip()}
V = [p for p in on.views("game", True)]; V = [V[k] for k in np.random.default_rng(6).permutation(len(V))]; out = []; c = ex.STAT_NAMES.index
for gi, p in list(enumerate(V))[i::n]:
    if time.time() - T0 > 60 * float(mins): break
    g = ex.Game(p); T = g.players(); rng = np.random.default_rng(gi)
    if len(T) != 2: continue
    k = np.array([g.sort_of(d) for d in range(len(g.raw))]); com = g.raw[:, c("commander")] > 0
    for t in T:
        O = g.orders[g.orders[:, 1] == t]; u = g.units[g.units[:, 3] == t]; labs = {int(x) for x in u[k[u[:, 2].astype(int)] == 0, 1]}; W = {0: [], 1: []}
        for o in O[(O[:, 0] > 1800) & (O[:, 0] < 18000)]:
            if not (com[int(o[3])] or k[int(o[3])] == 3) or int(o[5]) & 1: continue      # given at once, not queued
            h = 1 if o[4] in (25, 40) and int(o[8]) in labs else 0 if o[4] < 0 else None
            if h is None: continue
            nx = O[(O[:, 2] == o[2]) & (O[:, 0] > o[0]), 0]; nx = nx[0] if len(nx) else 1e9
            for s, (a, b) in enumerate(SPAN):
                L = [f for f in range(int(o[0]) + 30 * a + 1, int(o[0]) + 30 * b, 10) if f < nx]      # looks while the order still stands
                if L: W[h].append((L, s, int(o[2]), int(com[int(o[3])]), nx))
        Q = []
        for h in (0, 1):
            for z in rng.permutation(len(W[h]))[:24]: L, s, uid, cm, nx = W[h][z]; f = int(rng.choice(L)); Q.append((f, h, s, uid, cm, nx, len(L)))
        E = [g.example(t, q[0], None, int(np.searchsorted(O[:, 0], q[0]))) for q in Q]
        for z in range(0, len(E), 8):
            b = on.collate(E[z:z + 8], ctx=False); b = {q: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for q, v in b.items()}
            with torch.no_grad(): r = net(b)
            pa, s = torch.sigmoid(r["act"].float()).numpy()[-len(E[z:z + 8]):], torch.softmax(r["sel"].float(), 1).numpy(); s = s[-len(E[z:z + 8]):]
            for y, (e, q) in enumerate(zip(E[z:z + 8], Q[z:z + 8])):
                w = sum(float(s[y, x]) for x in np.nonzero(e[0][:, 0] > 0)[0] if int(e[1][x]) == q[3])
                out.append((gi, q[4], q[1], q[2], int(q[5] <= q[0] + 10), float(pa[y]) * w, q[6]))
    json.dump(out, open("%s/stay-%d.json" % (OUT, i), "w"))
