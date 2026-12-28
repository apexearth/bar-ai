"""Held-out 1v1s, the player's own order moments, minutes 1 to 10: how often who got the order and what it was, against the chance the network gives. Builders: build / help (guard, repair) / move / other.
Usage: lean.py <run> <ckpt> <i>/<n> <minutes>; lean.py show"""
import os, sys, time, json, glob; os.environ["CUDA_VISIBLE_DEVICES"] = ""; S = "C:/Users/apexe/AppData/Local/Temp/claude/s/076331836933/scratchpad/"
import numpy as np
WHO, DO = ("commander", "constructor", "lab", "nano", "army", "other"), ("build", "help", "move/fight", "other")
if sys.argv[1] == "show":
    a = [r for f in glob.glob(S + "lean-*.json") for r in json.load(open(f))]; G = sorted({r[0] for r in a}); print(len(a), "orders of", len(G), "games"); rng = np.random.default_rng(0)
    B = [rng.choice(G, len(G)) for _ in range(300)]; by = {g: [r for r in a if r[0] == g] for g in G}
    def line(name, rows_of):
        s = {g: np.array([rows_of(r) for r in by[g] if rows_of(r) is not None], float).reshape(-1, 2) for g in G}; t = np.concatenate(list(s.values()))
        if not len(t) or not t[:, 0].sum(): return
        z = [np.concatenate([s[g] for g in b]).sum(0) for b in B]; q = np.percentile([x[1] / max(x[0], 1e-9) for x in z], (5, 95)); print("%-28s %5d | player %5.1f%% network %5.1f%% | %.2f (%.2f to %.2f)" % (name, len(t), 100 * t[:, 0].mean(), 100 * t[:, 1].mean(), t[:, 1].sum() / t[:, 0].sum(), *q))
    for i, w in enumerate(WHO): line("who: " + w, lambda r: (r[1] == i, r[3][i]))
    for w in (0, 1, 4):
        for j, d in enumerate(DO): line(WHO[w] + ": " + d, lambda r: (r[2] == j, r[4][j]) if r[1] == w else None)
    sys.exit()
R, ck, part, mins = sys.argv[1:5]; D = "G:/bar-ai-archive/models/%s/" % R; sys.path.insert(0, D + "frozen/tools"); import torch, examples as ex, opening_net as on
i, n = map(int, part.split("/")); torch.set_num_threads(2); T0 = time.time(); net = on.load_net(D + ck + ".pt", "cpu").eval(); on.ONLY = {x.strip() for x in open(D + "games.txt", encoding="utf-8") if x.strip()}
V = [p for p in on.views("game", True)]; V = [V[k] for k in np.random.default_rng(6).permutation(len(V))]; out = []; K = list(ex.ORDER_KINDS); c = ex.STAT_NAMES.index
def do(cmd, isbuild): return 0 if isbuild else 1 if cmd in (25, 40) else 2 if cmd in (10, 16) else 3
KD = np.array([do(x, not isinstance(x, (int, np.integer)) or x < 0) for x in K]); print("kinds", K, flush=True)
for gi, p in list(enumerate(V))[i::n]:
    if time.time() - T0 > 60 * float(mins): break
    g = ex.Game(p); T = g.players()
    if len(T) != 2: continue
    k = np.array([g.sort_of(d) for d in range(len(g.raw))]); com = g.raw[:, c("commander")] > 0; who = lambda d: 0 if com[d] else {3: 1, 0: 2, 4: 3, 5: 4}.get(int(k[d]), 5)
    for t in T:
        Q = [x for x in g.decisions(t, 18000) if x[1] is not None and x[0] > 1800]; Q = [Q[z] for z in np.random.default_rng(gi).permutation(len(Q))[:48]]; E = [g.example(t, *x) for x in Q]
        for z in range(0, len(E), 8):
            b = on.collate(E[z:z + 8], ctx=False); b = {q: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for q, v in b.items()}
            with torch.no_grad(): r = net(b)
            s, kd = torch.softmax(r["sel"].float(), 1).numpy(), torch.softmax(r["kind"].float(), 1).numpy(); s = s[-len(E[z:z + 8]):]
            for y, (e, q) in enumerate(zip(E[z:z + 8], Q[z:z + 8])):
                d = {int(x[1]): int(x[2]) for x in g.snapshot(min(q[0], int(g.oreal_of[int(t)][q[2]])) - 1)}; w = np.zeros(6)
                for x in np.nonzero(e[0][:, 0] > 0)[0]:
                    u = int(e[1][x])
                    if u in d: w[who(d[u])] += s[y, x]
                o = q[1][0]; out.append((gi, who(int(o[3])), do(int(o[4]), o[4] < 0), [float(v) for v in w], [float(kd[y][KD == j].sum()) for j in range(4)]))
    json.dump(out, open(S + "lean-%d.json" % i, "w"))
