#!/usr/bin/env python3
"""Can history help imitate the orders at all? (the Fable session 12-01, the action counterpart of history_probe.py.)
On the probe's states (its 400 sidecar games, player seats, every 30 s from minute 3 to 2 minutes before the end, 5
folds by game; each second at the side's first decision frame within 10 s, where the examples sit), G2 frozen: each
unit's final embedding h (what the act and cell heads read) and G2's own act logit and cell logits. A small head is
fitted on top, as a residual on G2's output (zero at the start):
  act    logit = G2's + MLP(x)
  cell   query = G2's + MLP(x), scored against u64 at G2's own top K cells; every other cell, the true one included
         when it is not among them, keeps G2's logit, so the softmax is over the whole map (the candidates never
         depend on the label)
with x = (a) h; (b) h + HT 9k's 13 history tokens (standardised, its token MLPs), mean-pooled; (b') h + the standardised
history block itself (465, clipped +-5); (c, c') as b, b' with each state's history from a state of another game. The
history enters as its 32 principal components on the training folds' states. Act over up to 12 labelled units per
state (mask and lossmask), cell over up to 4 ordered units (act > 0), unweighted.
CPU, idle priority, stops for his game (yield_guard).

    BARAI_HIST=1 BARAI_HIST_TOK=1 BARAI_ABSENT=1 python tools/armynet/action_probe.py [--collect] [--fit] [--workers 4]
"""
import sys
import zlib
from multiprocessing import Pool
from pathlib import Path

import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import ECO_END, HIST_TOK, SCALARS, Game, collate, find_games  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
G2 = REPO / "runtime" / "armynet" / "enemy1-absent" / "model-010000.pt"
HT = REPO / "runtime" / "armynet" / "hist-ht" / "model-009000.pt"
CACHE = REPO / "runtime" / "armynet" / "hist-ht" / "action-probe.npz"
OUT = REPO / "runtime" / "armynet" / "hist-ht" / "action-probe.txt"
IN = ("grid", "scal", "tok", "mask", "etok", "emask")
K = 16
MAX_ACT, MAX_CELL = 12, 4   # units per state kept (at random), so the set fits in memory
_M = {}


def cap(m, k, rng):
    idx = np.where(m)[0]
    if len(idx) <= k:
        return m
    out = np.zeros_like(m)
    out[rng.choice(idx, k, replace=False)] = True
    return out


def models():
    if not _M:
        torch.set_num_threads(1)
        g2 = ArmyNet(*arch_of(str(G2)))
        load_widened(g2, str(G2), "cpu", log=lambda *a: None)
        ht = ArmyNet(*arch_of(str(HT)))
        ht.load_state_dict(torch.load(str(HT), map_location="cpu"))
        _M["g2"], _M["ht"] = g2.eval(), ht.eval()
    return _M["g2"], _M["ht"]


def game_rows(p):
    try:
        g = Game(p)
    except Exception as e:  # noqa: BLE001
        print("skip", p, e, file=sys.stderr, flush=True)
        return None
    g2, ht = models()
    rng = np.random.default_rng(zlib.crc32(Path(p).name.encode()))
    ex = {}
    for t_, f_ in g.examples:
        ex.setdefault(int(t_), []).append(int(f_))
    end = int(g.frames.max()) // 30
    st = dict(hs=[], tk=[], H=[], A=[], AL=[], AS=[], C=[], CI=[], CT=[], CL=[], CU=[], CR=[], CS=[])
    n = 0
    for t in [t for t in g.ally_of if t >= 0 and g.ally_of[t] in g.allies and not g.is_ai.get(t, False)]:
        fs = np.array(sorted(ex.get(t, [])))
        for s in range(180, end - 120 + 1, 30):
            # the probe's second, at the side's first decision frame within the next 10 s (examples sit on those)
            i = np.searchsorted(fs, s * 30)
            if i >= len(fs) or fs[i] >= s * 30 + 300:
                continue
            try:
                b = collate([g.example(t, int(fs[i]))])
            except Exception as e:  # noqa: BLE001
                print("skip state", p, t, s, e, file=sys.stderr, flush=True)
                continue
            with torch.no_grad():
                o = g2(*[b[k] for k in IN])
                x = b["scal"][:, ECO_END:SCALARS].float()
                st["hs"].append(((x - ht.hist_mu) / ht.hist_sd).clamp(-5.0, 5.0)[0].numpy().astype(np.float16))
                st["tk"].append(ht.history_tokens(b["scal"]).mean(1)[0].numpy().astype(np.float16))
            lab = (b["mask"] & b["lossmask"])[0].numpy().astype(bool)
            al = b["act"][0].numpy()
            m = cap(lab, MAX_ACT, rng)
            h = o["h"][0].numpy()
            st["H"].append(h[m].astype(np.float16))
            st["A"].append(o["act"][0].numpy()[m])
            st["AL"].append(al[m])
            st["AS"].append(np.full(m.sum(), n, np.int32))
            new = cap(lab & (al > 0), MAX_CELL, rng)
            if new.any():
                cl = o["cells"][0].float()[torch.from_numpy(new)]                # (k units, G*G)
                tc = torch.from_numpy(b["tcell"][0].numpy()[new]).long().clamp(min=0)
                top = cl.topk(K, -1).indices                                      # G2's own top K, never the label
                has = (top == tc[:, None]).any(1)
                lt = cl.gather(1, top)
                rest = cl.scatter(1, top, -1e9).logsumexp(-1)
                u = o["u64"][0].flatten(1).T[top]                                  # (k, K, c)
                st["C"].append(h[new].astype(np.float16))
                # the true cell's slot among the K, or -1: outside them it keeps G2's logit (CT), inside `rest`
                st["CI"].append(torch.where(has, (top == tc[:, None]).float().argmax(1), -1).numpy().astype(np.int8))
                st["CT"].append(cl.gather(1, tc[:, None])[:, 0].numpy().astype(np.float32))
                st["CL"].append(lt.numpy().astype(np.float32))
                st["CU"].append(u.numpy().astype(np.float16))
                st["CR"].append(rest.numpy().astype(np.float32))
                st["CS"].append(np.full(int(new.sum()), n, np.int32))
            n += 1
    if not n:
        return None
    out = {k: np.concatenate(v) if k not in ("hs", "tk") else np.stack(v) for k, v in st.items() if v}
    return out


def collect(workers):
    import yield_guard
    yield_guard.start(priority=0x40)
    ps = eco_games(find_games(ROOTS))
    rng = np.random.default_rng(0)
    ps = [ps[i] for i in rng.permutation(len(ps))][:400]      # history_probe.py's games, in its order
    acc = {}
    gid, base = [], 0
    with Pool(workers) as pool:
        yield_guard.track(pool)
        for i, r in enumerate(pool.imap(game_rows, ps, chunksize=1)):
            if r is not None:
                ns = len(r["hs"])
                r["AS"] = r["AS"] + base
                if "CS" in r:
                    r["CS"] = r["CS"] + base
                for k, v in r.items():
                    acc.setdefault(k, []).append(v)
                gid.append(np.full(ns, i, np.int32))
                base += ns
            if (i + 1) % 25 == 0:
                print("games %d of %d, states %d" % (i + 1, len(ps), base), flush=True)
    np.savez(CACHE, gid=np.concatenate(gid), **{k: np.concatenate(v) for k, v in acc.items()})


class Head(nn.Module):
    def __init__(self, n_in, n_out, hid=64):
        super().__init__()
        self.f = nn.Sequential(nn.Linear(n_in, hid), nn.GELU(), nn.Linear(hid, n_out))
        nn.init.zeros_(self.f[2].weight)
        nn.init.zeros_(self.f[2].bias)

    def forward(self, x):
        return self.f(x)


def feats(h, hist, rows_state):
    return h if hist is None else torch.cat([h, hist[rows_state]], -1)


def fit_act(z, tr, te, hist, epochs=3, seed=0):
    torch.manual_seed(seed)
    h, a0, y, si = (torch.from_numpy(z["H"]).float(), torch.from_numpy(z["A"]), torch.from_numpy(z["AL"]),
                    torch.from_numpy(z["AS"]).long())
    head = Head(h.shape[1] + (0 if hist is None else hist.shape[1]), 1)
    opt = torch.optim.AdamW(head.parameters(), 1e-3, weight_decay=1e-4)
    for _ in range(epochs):
        for j in torch.split(tr[torch.randperm(len(tr))], 2048):
            loss = F.binary_cross_entropy_with_logits(a0[j] + head(feats(h[j], hist, si[j]))[:, 0], y[j])
            opt.zero_grad()
            loss.backward()
            opt.step()
    with torch.no_grad():
        return float(F.binary_cross_entropy_with_logits(a0[te] + head(feats(h[te], hist, si[te]))[:, 0], y[te]))


def fit_cell(z, tr, te, hist, epochs=3, seed=0):
    torch.manual_seed(seed)
    h, ci, ct, lt, u, rest, si = (torch.from_numpy(z["C"]).float(), torch.from_numpy(z["CI"]).long(),
                                  torch.from_numpy(z["CT"]), torch.from_numpy(z["CL"]), torch.from_numpy(z["CU"]),
                                  torch.from_numpy(z["CR"]), torch.from_numpy(z["CS"]).long())
    c = u.shape[-1]
    head = Head(h.shape[1] + (0 if hist is None else hist.shape[1]), c)
    opt = torch.optim.AdamW(head.parameters(), 1e-3, weight_decay=1e-4)

    def nll(j):
        dq = head(feats(h[j], hist, si[j]))
        lg = lt[j] + torch.einsum("kc,kmc->km", dq, u[j].float()) / c ** 0.5
        return cell_nll(lg, rest[j], ci[j], ct[j])
    for _ in range(epochs):
        for j in torch.split(tr[torch.randperm(len(tr))], 1024):
            loss = nll(j)
            opt.zero_grad()
            loss.backward()
            opt.step()
    with torch.no_grad():
        return float(nll(te))


def cell_nll(lg, rest, ci, ct):
    """-log p(true cell): the K candidates' logits (adjusted), every other cell at G2's (rest = their log-sum); the true
    cell is a candidate (slot ci) or keeps G2's logit ct."""
    allz = torch.logsumexp(torch.cat([lg, rest[:, None]], 1), 1)
    true = torch.where(ci >= 0, lg.gather(1, ci.clamp(min=0)[:, None])[:, 0], ct)
    return (allz - true).mean()


def pca(x, tr_states, k=32):
    """x (states, n) projected on the top k components of the training states', standardised by their sd."""
    xt = x[tr_states]
    mu = xt.mean(0)
    _, _, v = torch.pca_lowrank(xt - mu, q=k, center=False)
    y = (x - mu) @ v
    return y / y[tr_states].std(0).clamp(min=1e-6)


def shuffled(gid, rng):
    """For each state, a random state of another game (whose history it is given)."""
    idx = rng.permutation(len(gid))
    bad = gid[idx] == gid
    while bad.any():
        idx[bad] = rng.integers(0, len(gid), bad.sum())
        bad = gid[idx] == gid
    return torch.from_numpy(idx)


def fit():
    import yield_guard
    from sklearn.model_selection import GroupKFold
    yield_guard.start(priority=0x40)
    torch.set_num_threads(4)
    z = dict(np.load(CACHE))
    gid = z["gid"]
    rng = np.random.default_rng(0)
    tk, hs = torch.from_numpy(z["tk"]).float(), torch.from_numpy(z["hs"]).float()
    perm = shuffled(gid, rng)
    # (history, shuffled?): projected on the training states' 32 components, then (c, c') taken from another game
    sets = {"a: embedding": None, "b: + HT tokens pooled": (tk, False), "c: + HT tokens shuffled": (tk, True),
            "b': + standardised block": (hs, False), "c': + block shuffled": (hs, True)}
    folds = list(GroupKFold(5).split(np.zeros(len(gid)), groups=gid))
    a_state, c_state = z["AS"], z["CS"]
    res = {k: {"act": [], "cell": []} for k in ["G2 as is"] + list(sets)}
    for fi, (tr_s, te_s) in enumerate(folds):
        trm = np.zeros(len(gid), bool)
        trm[tr_s] = True
        a_tr, a_te = torch.from_numpy(np.where(trm[a_state])[0]), torch.from_numpy(np.where(~trm[a_state])[0])
        c_tr, c_te = torch.from_numpy(np.where(trm[c_state])[0]), torch.from_numpy(np.where(~trm[c_state])[0])
        a0, y = torch.from_numpy(z["A"]), torch.from_numpy(z["AL"])
        res["G2 as is"]["act"].append(float(F.binary_cross_entropy_with_logits(a0[a_te], y[a_te])))
        ix = c_te.numpy()
        res["G2 as is"]["cell"].append(float(cell_nll(torch.from_numpy(z["CL"][ix]), torch.from_numpy(z["CR"][ix]),
                                                      torch.from_numpy(z["CI"][ix]).long(),
                                                      torch.from_numpy(z["CT"][ix]))))
        trs = torch.from_numpy(tr_s)
        for name, spec in sets.items():
            hist = None
            if spec is not None:
                hist = pca(spec[0], trs)
                if spec[1]:
                    hist = hist[perm]
            res[name]["act"].append(fit_act(z, a_tr, a_te, hist))
            res[name]["cell"].append(fit_cell(z, c_tr, c_te, hist))
            print("fold %d %s act %.4f cell %.4f" % (fi, name, res[name]["act"][-1], res[name]["cell"][-1]), flush=True)
    inside = float((z["CI"] >= 0).mean())
    lines = ["action probe: %d states, %d games, %d unit rows (act), %d ordered units (cell; true cell in G2's top %d:"
             " %.2f); 5 folds by game; G2 frozen, a residual head on its output (MLP 64, 3 epochs, AdamW 1e-3);"
             " history as 32 components of the training states" % (
                 len(gid), len(set(gid.tolist())), len(z["A"]), len(z["CI"]), K, inside),
             "| x | act logloss | fold sd | vs a | cell logloss | fold sd | vs a |", "|---|---|---|---|---|---|---|"]
    ra, rc = np.array(res["a: embedding"]["act"]), np.array(res["a: embedding"]["cell"])
    for name, r in res.items():
        act, cell = np.array(r["act"]), np.array(r["cell"])
        lines.append("| %s | %.4f | %.4f | %+.4f (sd %.4f) | %.4f | %.4f | %+.4f (sd %.4f) |" % (
            name, act.mean(), act.std(), (act - ra).mean(), (act - ra).std(), cell.mean(), cell.std(),
            (cell - rc).mean(), (cell - rc).std()))
    lines.append("real minus shuffled history, per fold (negative: real history helps):")
    for b_, c_ in (("b: + HT tokens pooled", "c: + HT tokens shuffled"),
                   ("b': + standardised block", "c': + block shuffled")):
        da = np.array(res[b_]["act"]) - np.array(res[c_]["act"])
        dc = np.array(res[b_]["cell"]) - np.array(res[c_]["cell"])
        lines.append("  %s: act %+.4f (sd %.4f; %s), cell %+.4f (sd %.4f; %s)" % (
            b_[:2], da.mean(), da.std(), " ".join("%+.4f" % x for x in da), dc.mean(), dc.std(),
            " ".join("%+.4f" % x for x in dc)))
    OUT.write_text("\n".join(lines) + "\n")
    print("\n".join(lines))


def main(a):
    if not HIST_TOK:
        raise SystemExit("BARAI_HIST=1 BARAI_HIST_TOK=1 are needed (HT's tokens)")
    if "--collect" in a:
        collect(int(a[a.index("--workers") + 1]) if "--workers" in a else 4)
    if "--fit" in a:
        fit()
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
