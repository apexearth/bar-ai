"""At extractor orders of a builder that has extractors queued: how often the order goes to a queued one's square or spot (players), and the chance the model gives it."""
import sys, glob, numpy as np, torch
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); torch.set_num_threads(3)
import examples as ex, opening_net as on, odd_play
net = on.load_net(sys.argv[1], "cpu"); MX = ex.STAT_NAMES.index("metal_extract"); O = len(ex.KINDS) + ex.NSTAT; part = int(sys.argv[3]) if len(sys.argv) > 3 else 0; rng = np.random.default_rng(part)
def run(g, cap):
    out = []
    M = []
    for t in g.players():
        for d in g.decisions(t, 14400):
            if d[1] is None or len(d[1]) > 1 or d[1][0][4] >= 0 or g.raw[int(-d[1][0][4]), MX] <= 0: continue
            q = g.queue_at(int(d[1][0][2]), d[0])
            if q is None: continue
            s, k = int(g.queues[q, 3]), int(g.queues[q, 4]); it = [(float(r[1]), float(r[2])) for r in g.qitems[s:s + k] if r[0] == d[1][0][4]][:4]
            if it: M.append((t, d, it))
    for i in rng.permutation(len(M))[:cap]:
        t, d, it = M[i]; e = g.example(t, *d); y = e[3][0]
        if y["cell"] < 0: continue
        tok = e[0]; cid = np.flatnonzero(tok[:, ex.KINDS.index("cell")] > 0); cxz = tok[cid, O:O + 2] * 8192; r = d[1][0]; E, want = [], []
        x0, z0 = tok[y["cell"], O:O + 2] * 8192 - 256; fx, fz = int((r[8] - x0) // 64), int((r[10] - z0) // 64); order = "zx" if y["fine"] == fz * 8 + fx else "xz" if y["fine"] == fx * 8 + fz else None
        if order is None: continue
        for x, z in dict.fromkeys(it):
            c = int(np.abs(cxz - [x, z]).max(1).argmin()); a, b = cxz[c] - 256; k, l = int(np.clip((x - a) // 64, 0, 7)), int(np.clip((z - b) // 64, 0, 7)); yy = dict(y); yy["cell"] = int(cid[c]); f = l * 8 + k if order == "zx" else k * 8 + l; yy["fine"] = f; E.append((e[0], e[1], e[2], (yy, e[3][1]))); want.append((int(cid[c]), f))
        bt = on.collate(E, ctx=False)
        with torch.no_grad(): o = net(bt)
        pc, pf = torch.softmax(o["cell"].float(), 1).numpy(), torch.softmax(o["fine"].float(), 1).numpy(); p = sum({w: pc[j, w[0]] * pf[j, w[1]] for j, w in enumerate(want)}.values()); did = (y["cell"], y["fine"]) in want
        near = 0.0; seen = set()
        for j, (w, xz) in enumerate(zip(want, dict.fromkeys(it))):
            a, b = tok[w[0], O:O + 2] * 8192 - 256
            for f in range(64):
                k, l = (f % 8, f // 8); cx, cz = a + 64 * k + 32, b + 64 * l + 32
                if (w[0], f) not in seen and np.hypot(cx - xz[0], cz - xz[1]) < 100: seen.add((w[0], f)); near += pc[j, w[0]] * pf[j, f]
        out.append((did, p, min(np.hypot(r[8] - x, r[10] - z) for x, z in it) < 100, len(want), near))
    return out
if sys.argv[2] == "ours": G = [ex.Game(odd_play.view_of("G:/bar-ai-archive/native-smoke/" + f)) for f in ("20261222-snap9-newcode-c0", "20261222-fix3-newcode-c0", "20261222-192601")]; cap = 45
else: on.ONLY = {l.strip() for l in open("G:/bar-ai-archive/narrow-isidis-1v1.txt")}; G = [ex.Game(p) for p in on.views("game", True)[part::2][:16]]; cap = 12
A = np.array(sum((run(g, cap) for g in G), []), float); print("%s %d orders with extractors already queued (%.1f of them): on one's square: happened %.1f%%, model %.1f%% | on its spot: happened %.1f%%, model %.1f%% (its own cell only)" % (sys.argv[2], len(A), A[:, 3].mean(), 100 * A[:, 0].mean(), 100 * A[:, 1].mean(), 100 * A[:, 2].mean(), 100 * A[:, 4].mean()))
