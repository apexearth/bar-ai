"""Does it want more of something only because it has already made some? At moments where it ordered <kind>, the chance it gives that kind as things stood; with its own last orders hidden;
and with every earlier one of them (built, queued, ordered) taken out of what it sees.
    python tools/without.py <checkpoint> <view.npz> <seat> <unit name part> [moments, 12]"""
import os, sys, tempfile, time
os.environ["CUDA_VISIBLE_DEVICES"] = ""
from pathlib import Path
import numpy as np, torch
sys.path.insert(0, str(Path(__file__).resolve().parent)); import examples as ex, opening_net as on
torch.set_num_threads(4); ck, view, t, part = sys.argv[1], Path(sys.argv[2]), int(sys.argv[3]), sys.argv[4]; n = int(sys.argv[5]) if len(sys.argv) > 5 else 12
net, g = on.load_net(ck, "cpu").eval(), ex.Game(view); N = g.meta["names"]; c = ex.STAT_NAMES.index; bad = {int(k) for k, v in N.items() if part in v}; Z = dict(np.load(view))


def less(upto):
    """The game with none of them but orders from row `upto` of the seat on."""
    z = dict(Z); o = z["orders"]; mine = np.flatnonzero(o[:, 1] == t); gone = np.zeros(len(o), bool); gone[mine[:upto]] = np.isin(-o[mine[:upto], 4], list(bad)); z["orders"] = o[~gone]
    z["units"] = z["units"][~np.isin(z["units"][:, 2], list(bad))]; q, it = z["queues"].copy(), z["qitems"]; keep = ~np.isin(-it[:, 0], list(bad)); cum = np.concatenate([[0], keep.cumsum()])
    a, k = QCOL; e = q[:, a] + q[:, k]; left = cum[e] - cum[q[:, a]]; q[:, 2] = np.maximum(q[:, 2] - (q[:, k] - left), left); q[:, a], q[:, k] = cum[q[:, a]], left; z["queues"], z["qitems"] = q, it[keep]
    z["fin"] = z["fin"][~np.isin(z["fin"][:, 2], list(bad))]; z["dead"] = z["dead"][~np.isin(z["dead"][:, 2], list(bad))]
    p = Path(TMP) / view.name; np.savez(p, **z); G = ex.Game(p); return G, int(gone.sum())


def ask(G, d, thin=None):
    b = on.collate([G.example(t, *d, thin)], ctx=False); b = {k: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for k, v in b.items()}; op = [int(x) for x in G.opts.get(int(d[1][0, 3]), [])[:ex.MAX_OPT]]
    with torch.no_grad(): p = torch.softmax(net(b)["what"][0, :len(op)].float(), 0).numpy()
    return sum(x for q, x in zip(op, p) if q in bad), N[str(op[int(p.argmax())])]


q = Z["queues"]; QCOL = 3, 4; assert np.array_equal(q[1:, 3], q[:-1, 3] + q[:-1, 4])
D = [d for d in g.decisions(t, 1 << 30) if d[1] is not None and int(-d[1][0, 4]) in bad and d[1][0, 16] >= 3]; t0 = time.time(); print(len(D), "presses;", "minute: chance as it was / own orders hidden / as if there had been none (likeliest then)")
R = []
with tempfile.TemporaryDirectory(dir="G:/bar-ai-archive/tools-scratch") as TMP:
    for i in sorted({*range(min(4, len(D))), *np.linspace(4, len(D) - 1, max(n - 4, 1)).astype(int).tolist()} & set(range(len(D)))):
        d = D[i]; a, h = ask(g, d)[0], ask(g, d, (0, 0.0))[0]; G, gone = less(d[2]); w, likely = ask(G, (d[0], d[1], d[2] - gone)); had = int(np.isin(g.snapshot(d[0])[:, 2], list(bad)).sum()); R.append((a, h, w, had))
        print("  %5.1f: %3.0f%% / %3.0f%% / %3.0f%% (%s); %d stood, %d ordered before" % (d[0] / 1800, 100 * a, 100 * h, 100 * w, likely, had, gone))
        if time.time() - t0 > 75: break
R = np.array(R); print("mean %.0f%% / %.0f%% / %.0f%%, %.0f s" % (*100 * R[:, :3].mean(0), time.time() - t0))
