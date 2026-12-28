"""What was built, how likely the network held it at the moment, its place among the choices, and what it says of the same moment on the mirrored map: was an odd building an unlucky draw or its own idea?
    python tools/odd_choices.py <checkpoint> <view.npz> <seat> [unit name parts, comma separated]"""
import os, sys, tempfile, time
os.environ["CUDA_VISIBLE_DEVICES"] = ""
from pathlib import Path
import numpy as np, torch
sys.path.insert(0, str(Path(__file__).resolve().parent)); import examples as ex, opening_net as on, turns
torch.set_num_threads(4); ck, view, t = sys.argv[1], sys.argv[2], int(sys.argv[3]); want = sys.argv[4].split(",") if len(sys.argv) > 4 else ["drag", "armap", "beamer", "llt", "mex", "nano", "solar"]
net, g = on.load_net(ck, "cpu").eval(), ex.Game(view); N = g.meta["names"]; c = ex.STAT_NAMES.index
with tempfile.TemporaryDirectory(dir="G:/bar-ai-archive/tools-scratch") as tmp: m = turns.game(ex, Path(view), 1, tmp)
D = [d for d in g.decisions(t, 1 << 30) if d[1] is not None and d[1][0, 4] < 0 and d[1][0, 16] >= 3 and g.raw[int(d[1][0, 3]), c("factory")] <= 0]
E = [d for d in m.decisions(t, 1 << 30) if d[1] is not None and d[1][0, 4] < 0 and d[1][0, 16] >= 3 and m.raw[int(d[1][0, 3]), c("factory")] <= 0]
assert len(D) == len(E), (len(D), len(E)); rng = np.random.default_rng(1); name = [N[str(int(-d[1][0, 4]))] for d in D]; t0 = time.time()
print("presses (one press can order a row):", len(D))
def chance(G, L, i):
    d = L[i]; b = on.collate([G.example(t, *d)], ctx=False); b = {k: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for k, v in b.items()}; op = [int(x) for x in G.opts.get(int(d[1][0, 3]), [])[:ex.MAX_OPT]]
    with torch.no_grad(): return op, torch.softmax(net(b)["what"][0, :len(op)].float(), 0).numpy()
for w in want:
    I = [i for i, n in enumerate(name) if w in n]
    if not I: print("%-8s never" % w); continue
    R = []
    for i in rng.permutation(I)[:14]:
        op, p = chance(g, D, i); _, q = chance(m, E, i); k = op.index(int(-D[i][1][0, 4])); R.append((D[i][0] / 1800, len(D[i][1]), p[k], (p > p[k]).sum() + 1, p.max(), q[k], (q > q[k]).sum() + 1))
        if time.time() - t0 > 80: break
    R = np.array(R); print("%-8s %3d presses; chance given %.0f%% (median; lowest %.1f%%), first choice in %.0f%%, under a tenth in %.0f%%; mirrored: %.0f%%, first in %.0f%%" % (w, len(I), 100 * np.median(R[:, 2]), 100 * R[:, 2].min(), 100 * (R[:, 3] == 1).mean(), 100 * (R[:, 2] < .1).mean(), 100 * np.median(R[:, 5]), 100 * (R[:, 6] == 1).mean()))
    if len(I) < 4: print("        ", [("min %.1f" % r[0], "chance %.1f%%" % (100 * r[2]), "place %d" % r[3], "likeliest had %.0f%%" % (100 * r[4]), "mirrored %.1f%%" % (100 * r[5])) for r in R])
print("%.0f s" % (time.time() - t0))
