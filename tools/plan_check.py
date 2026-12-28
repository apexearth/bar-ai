"""Held-out moments: how far off are the network's guesses of the next 1, 2, 5 minutes, against guessing the same again as in the last span of that length (1: twice the
last 30 s) and against each number's average. Mean absolute error in the numbers' own (log) scale. Usage: plancheck.py <run> <ckpt> [seconds]"""
import os, sys, time, pickle, glob; os.environ["CUDA_VISIBLE_DEVICES"] = ""; R, ck = sys.argv[1:3]; D = "G:/bar-ai-archive/models/%s/" % R; sys.path.insert(0, D + "frozen/tools"); import numpy as np, torch, examples as ex, opening_net as on
from concurrent.futures import ProcessPoolExecutor
def one(p):
    g, out = ex.Game(p), []
    end = int(g.ufr[-1]); rng = np.random.default_rng(1)
    for t in g.players()[:2]:
        for f in rng.integers(1800, max(min(end - 9000, 45000), 1801), 6): out.append(g.example(t, int(f), None, int(np.searchsorted(g.oreal_of[int(t)], int(f)))))
    return out
if __name__ == "__main__":
    on.ONLY = {x.strip() for x in open(D + "games.txt", encoding="utf-8") if x.strip()}; V = on.views("game", True); V = [V[k] for k in np.random.default_rng(2).permutation(len(V))][:32]
    with ProcessPoolExecutor(3) as pool: E = [e for x in pool.map(one, V) for e in x]
    net = on.load_net(D + ck + ".pt", "cpu").eval(); torch.set_num_threads(4); P, Y, B = [], [], []; T0 = time.time()
    for i in range(0, len(E), 8):
        b = on.collate(E[i:i + 8], ctx=False); b = {q: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for q, v in b.items()}
        with torch.no_grad(): P.append(net(b)["plan"].numpy())
        Y.append(b["plan"].numpy()); s = b["glob"][:, 133:201].numpy().reshape(-1, 4, 17); un = lambda x: np.sign(x) * np.expm1(np.abs(x) * 5); lg = lambda x: np.sign(x) * np.log1p(np.abs(x)) / 5; z = np.zeros((len(s), 3, 10), np.float32)
        for j, (k, m) in enumerate(((0, 2), (1, 1), (2, 1))): z[:, j, :7] = lg(un(s[:, k, :7]) * m); z[:, j, 7] = lg(un(s[:, k, 12]) * m)
        B.append(z.reshape(-1, 30))
    P, Y, B = map(np.concatenate, (P, Y, B)); L = "lab metal energy con nano army turret army-lost m-income e-income".split(); A = np.nanmean(Y, 0)
    print("%s %s: %d moments of %d games" % (R, ck, len(Y), len(V)))
    for j, n in enumerate(("1 min", "2 min", "5 min")):
        e = lambda X: np.nanmean(np.abs(X[:, j * 10:j * 10 + 10] - Y[:, j * 10:j * 10 + 10]), 0); a, b_, c = e(P), e(B), e(np.broadcast_to(A, Y.shape)); print(n, "| network, same again, average |", "  ".join("%s %.2f %.2f %.2f" % (l, x, y, w) for l, x, y, w in zip(L, a, b_, c)), "| all %.3f %.3f %.3f" % (a.mean(), b_.mean(), c.mean()))
