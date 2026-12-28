"""Does the model want a lab more when it has none? At players' commander build orders in minutes 2-6 (a lab stands): chance that the build is a lab, as it is, and with every lab of
theirs (and its orders and queue) taken out of what it sees; also at the start (before the first lab). feel.py <model> <n games>"""
import sys, numpy as np, torch
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex, opening_net as on
torch.set_num_threads(4); net = on.load_net(sys.argv[1], "cpu"); I = ex.STAT_NAMES.index; rng = np.random.default_rng(2); R = {}
N = [l.strip() for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt") if l.strip()]
def ask(ex_, lab):
    b = on.collate(ex_, ctx=False)
    with torch.no_grad(): o = net(b); kd = torch.softmax(o["kind"], 1)[:, 0]; wh = torch.softmax(o["what"], 1).numpy()
    return [(float(kd[i]), float(wh[i][:len(lab[i])][lab[i]].sum())) for i in range(len(ex_))]
for p in N[3::max(1, len(N) // int(sys.argv[2]))][:int(sys.argv[2])]:
    g = ex.Game(ex.VIEWS / p); raw = g.raw; fac = raw[:, I("factory")] > 0; com = raw[:, I("commander")] > 0
    for t in g.players():
        dec = g.decisions(t, 10800); at = on.Stream.asked(dec); L = g.units[(g.units[:, 3] == t) & fac[g.units[:, 2].astype(int)]]
        if not len(L): continue
        t0 = L[:, 0].min(); early, late = [], []
        for f, (nf, grp, n) in zip(at, dec):
            r = grp[0]
            if com[int(r[3])] and r[4] < 0: (early if nf < t0 - 60 else late if 3600 < nf < 10800 else []).append((f, grp, n))
        for name, X in (("before the first lab", early), ("minutes 2-6", late)):
            X = [X[i] for i in rng.permutation(len(X))[:5]]
            if not X: continue
            lab = [np.array([fac[o] for o in g.opts[int(x[1][0][3])][:ex.MAX_OPT]]) for x in X]
            R.setdefault(name + ", as it is", []).extend(ask([g.example(t, *x) for x in X], lab)); R.setdefault(name + ", really a lab", []).extend([(0, float(fac[int(-x[1][0][4])])) for x in X])
            if name[0] == "m":
                keep = g.units; k = (keep[:, 3] == t) & fac[keep[:, 2].astype(int)]; old = keep[k].copy(); ids = set(old[:, 1].astype(int)); q = {u: g.qidx.pop(u) for u in list(g.qidx) if u in ids}
                keep[k, 3] = 9999; R.setdefault(name + ", its labs taken away", []).extend(ask([g.example(t, *x) for x in X], lab)); keep[k] = old; g.qidx.update(q)
for k, v in R.items():
    v = np.array(v); print("%-42s n %3d | chance the build is a lab: mean %.1f%%, half above %.1f%%" % (k, len(v), 100 * v[:, 1].mean(), 100 * np.median(v[:, 1])))
