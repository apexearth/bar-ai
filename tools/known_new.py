"""Too small, or learning by heart? The error at players' orders in games it trained on against held-out ones, same maps and kind of game, for snapshots of a run.
    python tools/known_new.py <run folder> <snapshot> ... [--seconds 40]     (making the questions, each of the two)"""
import random, sys, time
from pathlib import Path
import numpy as np, torch
a = sys.argv[1:]; RUN = Path(a[0]); SEC = int(a[a.index("--seconds") + 1]) if "--seconds" in a else 40; CK = [x for x in a[1:] if x.startswith(("snap", "save", "model", "start"))]
sys.path.insert(0, str(RUN / "frozen/tools"))
import opening_net as on  # noqa: E402
torch.set_num_threads(4); on.ONLY = {x.strip() for x in open(RUN / "games.txt", encoding="utf-8") if x.strip()}
KEYS = ("act", "sel", "with", "kind", "mode", "what", "cell", "tgt")


def score(net, E):
    """An order's whole error, averaged over these."""
    with torch.no_grad(), torch.autocast("cuda", dtype=torch.bfloat16), torch.random.fork_rng(devices=[]):
        torch.manual_seed(7); b = on.to_dev(on.collate(E, ctx=net.ctx), "cuda"); r = on.losses(net(b), b)
    return sum(float(v) * n for k, (v, n) in r.items() if k in KEYS and n) / len(E)


Q = {}
for name, held in (("trained on", False), ("never seen", True)):
    P = [p for p in on.views("game", held) if ("Isidis" in p.name or "Comet" in p.name) and p.stat().st_size < 2e7]; random.Random(3).shuffle(P); S = on.Stream(P, 0, seed=1, emphasis=False); t0 = time.time(); E = []
    for i, p in enumerate(P):
        if time.time() - t0 > SEC: break
        o = S.open(p, np.random.default_rng([3, i]))
        if o:
            g, ms = o; ms = [m for m in ms if m[2] is not None]
            E += [(i, g.example(*ms[j])) for j in np.random.default_rng(i).permutation(len(ms))[:8]]
    Q[name] = E; print(name, "%d games, %d orders" % (len({i for i, _ in E}), len(E)), flush=True)
rng = np.random.default_rng(0)
for ck in CK:
    net = on.load_net(RUN / (ck + ".pt"), "cuda").eval(); R = {}
    for n, E in Q.items():
        m = np.array([score(net, [e for k, e in E if k == u]) for u in sorted({k for k, _ in E})])
        R[n] = (m.mean(), np.percentile([m[rng.integers(len(m), size=len(m))].mean() for _ in range(400)], (5, 95)))
    print(ck, " | ".join("%s %.3f (%.2f-%.2f)" % (n, r[0], *r[1]) for n, r in R.items()), flush=True)
    del net; torch.cuda.empty_cache()
