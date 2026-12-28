"""Chance the commander / a constructor with a long queue gets another order in 10 frames, with the model's inputs hidden in turn.  runaway.py <model> <label> <views>"""
import sys, numpy as np, torch
sys.path.insert(0, "C:/Users/apexe/WebstormProjects/bar-learned/tools"); import examples as ex, opening_net as on
torch.set_num_threads(3); net = on.load_net(sys.argv[1], "cpu"); I = ex.STAT_NAMES.index; rng = np.random.default_rng(3); H, Q = ex.KINDS.index("history"), ex.KINDS.index("queue"); R = {}
for p in sys.argv[3:]:
    g = ex.Game(p); raw = g.raw; com = raw[:, I("commander")] > 0; mob = (raw[:, I("buildpower")] > 0) & (raw[:, I("speed")] > 0)
    for t in g.players():
        o = g.orders[g.orders[:, 1] == t]; fs = o[:, 0]; end = min(int(g.ufr.max()), 18000); pool = {}
        u = g.units[(g.units[:, 3] == t) & (g.units[:, 9] >= 1) & (g.units[:, 0] > 1200) & (g.units[:, 0] < end)]; u = u[mob[u[:, 2].astype(int)]]
        for r in u[::3]:
            q = g.queue_at(int(r[1]), int(r[0])); n = 0 if q is None else int(g.queues[q, 2]); pool.setdefault((bool(com[int(r[2])]), "0-2" if n < 3 else "3-10" if n < 11 else "11+"), []).append((int(r[0]), int(r[1])))
        E = []
        for k, v in pool.items():
            for i in rng.permutation(len(v))[:8]:
                f, uid = v[i]; n = int((fs <= f).sum()); did = ((o[:, 2] == uid) & (fs > f) & (fs <= f + 10)).any(); E.append((k, uid, did, g.example(t, f, None, n)))
        for a in range(0, len(E), 8):
            b = on.collate([x[3] for x in E[a:a + 8]], ctx=False); base = b["pad"].clone() if "pad" in b else None
            for nm, hide in (("as is", ()), ("history hidden", (H,)), ("queue hidden", (Q,))):
                tok = b["tok"].clone(); pad = base.clone()
                for h in hide: pad |= tok[:, :, h] > 0
                c = dict(b); c["tok"], c["pad"] = tok, pad
                with torch.no_grad(): out = net(c)
                for j, (k, uid, did, e) in enumerate(E[a:a + 8]):
                    act = float(torch.sigmoid(out["act"][j].float().reshape(-1)[0])); s = torch.softmax(out["sel"][j].float(), 0).numpy()[:len(e[1])]
                    R.setdefault((k, nm), []).append((act * s[np.asarray(e[1]) == uid].sum(), did))
print("==", sys.argv[2])
for k in sorted({k for k, _ in R}, key=str):
    a = [np.array(R[k, nm]) for nm in ("as is", "history hidden", "queue hidden")]; print("%-11s queued %-5s n %3d | game did %.1f%% | model %.1f%%  history hidden %.1f%%  queue hidden %.1f%%" % ("commander" if k[0] else "constructor", k[1], len(a[0]), 100 * a[0][:, 1].mean(), *(100 * x[:, 0].mean() for x in a)))
