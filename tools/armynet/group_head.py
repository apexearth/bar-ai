#!/usr/bin/env python3
"""Which of our units belong in one group (his 12-06: the model groups by what units can do, speed, range, toughness;
a serve built groups by position and mixed 4 unit types an order where players mix 1.5). A pairwise affinity head on
a frozen army model's per-unit embeddings h and the pair's distance, trained on human games: two armed ground units
the player ordered in one batch (each unit's last order within LIVE_S) are a positive pair, in different batches a
negative.
The serve (--group-head) forms ground forces from it by average linkage.

    python tools/armynet/group_head.py collect --model <pt> --list <npz list> --out <cache.npz> [--per-game 80]
    python tools/armynet/group_head.py train --train <cache.npz> --test <cache.npz> --out <head.pt> [--steps 4000]
    python tools/armynet/group_head.py mix --head <head.pt> --test <cache.npz>     (clusters against the players')
Run under the model's env.txt.
"""
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pred_batches  # noqa: E402
import trickle  # noqa: E402

DIST_S = 600.0
LIVE_S = 90.0   # a unit's group: its last order batch, if within this


def head_logits(P, H, X, Z):
    """Pairwise logits from head params P (numpy dict) on embeddings H (n, d) and positions; symmetric, (n, n)."""
    q, k = H @ P["wq"] + P["bq"], H @ P["wk"] + P["bk"]
    s = q @ k.T
    s = (s + s.T) / (2.0 * np.sqrt(q.shape[1]))
    d = np.hypot(X[:, None] - X[None], Z[:, None] - Z[None])
    return s + P["wd"] * np.log1p(d / DIST_S) + P["b"]


def cluster_slow(L, thr=0.0):
    """The reference: greedy average linkage, rebuilding the mean matrix each merge (O(n^3)); tests only."""
    n = len(L)
    if n == 0:
        return np.zeros(0, np.int64)
    S = L.astype(np.float64).copy()
    np.fill_diagonal(S, 0.0)
    size = np.ones(n)
    alive = np.ones(n, bool)
    lab = np.arange(n)
    while True:
        M = S / np.outer(size, size)
        M[~alive] = -np.inf
        M[:, ~alive] = -np.inf
        np.fill_diagonal(M, -np.inf)
        i = int(M.argmax())
        a, b = divmod(i, n)
        if not np.isfinite(M[a, b]) or M[a, b] <= thr:
            break
        S[a] += S[b]
        S[:, a] += S[:, b]
        S[a, a] = 0.0
        size[a] += size[b]
        alive[b] = False
        lab[lab == b] = a
    _, out = np.unique(lab, return_inverse=True)
    return out.astype(np.int64)


def cluster(L, thr=0.0):
    """Average linkage on logits L (n, n), cut where the mean logit between clusters falls to thr (logit 0 = affinity
    .5); a cluster index per unit. The nearest-neighbour chain (average linkage is reducible, so its merges form the
    same tree as greedy merging, cut at the same height): O(n^2) time, one n x n matrix kept by the Lance-Williams
    update (Fable's review 12-06: the greedy form took 0.34 s at 400 units and 3.9 s at 800)."""
    n = len(L)
    if n <= 1:
        return np.zeros(n, np.int64)
    M = L.astype(np.float64).copy()
    np.fill_diagonal(M, -np.inf)
    size = np.ones(n)
    alive = np.ones(n, bool)
    parent = np.arange(n)
    chain = []
    left = n
    while left > 1:
        if not chain:
            chain.append(int(np.flatnonzero(alive)[0]))
        x = chain[-1]
        row = np.where(alive, M[x], -np.inf)
        row[x] = -np.inf
        y = int(row.argmax())
        if len(chain) > 1 and row[chain[-2]] >= row[y]:
            y = chain[-2]
        if len(chain) > 1 and y == chain[-2]:
            chain.pop()
            chain.pop()
            h = M[x, y]
            nx, ny = size[x], size[y]
            M[x] = (nx * M[x] + ny * M[y]) / (nx + ny)
            M[:, x] = M[x]
            M[x, x] = -np.inf
            alive[y] = False
            M[y] = -np.inf
            M[:, y] = -np.inf
            size[x] = nx + ny
            left -= 1
            if h > thr:
                parent[y] = x
        else:
            chain.append(y)
    root = np.arange(n)
    for i in range(n):
        r = i
        while parent[r] != r:
            r = parent[r]
        root[i] = r
    _, out = np.unique(root, return_inverse=True)
    return out.astype(np.int64)


def collect(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    import torch

    from data import BLOCKS, Game, collate
    from model import ArmyNet, arch_of, load_widened
    dev = "cuda" if torch.cuda.is_available() and "--cpu" not in a else "cpu"
    mp = opt("--model", "")
    model = load_widened(ArmyNet(*arch_of(mp)), mp, dev).to(dev).eval()
    per = int(opt("--per-game", "80"))
    rng = np.random.default_rng(int(opt("--seed", "1")))
    H, XZ, GRP, SP, RG, DEF, EX = [], [], [], [], [], [], []
    ne = 0
    for p in [s.strip() for s in open(opt("--list", ""), encoding="utf-8") if s.strip()]:
        try:
            g = Game(p, neg_share=0.0)
            z = np.load(p)
            dec = pred_batches.decisions(p, z["decisions"])
        except Exception as e:  # noqa: BLE001
            print("skip %s: %s" % (Path(p).stem[:40], e), file=sys.stderr, flush=True)
            continue
        udef = dict(zip(g.units[:, 1].astype(np.int64).tolist(), g.units[:, 2].astype(np.int64).tolist()))
        armed = lambda d_: 0 <= d_ < len(g.d_cls) and g.d_cls[d_] == trickle.ARMY and g.d_g[d_] > 0  # noqa: E731
        keys = []
        for t in sorted(set(dec[:, 2].astype(np.int64).tolist())) if len(dec) else []:
            dt = dec[dec[:, 2] == t]
            dt = dt[np.argsort(dt[:, 0], kind="stable")]
            fr = np.unique((dt[:, 0] // 10 * 10).astype(np.int64))
            if len(fr) > per:
                fr = np.sort(rng.choice(fr, per, replace=False))
            cur, i = {}, 0
            for f in fr:
                while i < len(dt) and dt[i, 0] < f + 10:
                    r = dt[i]
                    if armed(udef.get(int(r[3]), -1)):
                        cur[int(r[3])] = (int(r[0]), int(r[0]) * 100000 + int(r[7]))
                    i += 1
                live = {u_: v[1] for u_, v in cur.items() if f + 10 - v[0] <= LIVE_S * 30}
                if len(live) >= 2 and len(set(live.values())) >= 2:
                    keys.append((int(t), int(f), live))
        if len(keys) > per:
            keys = [keys[i] for i in sorted(rng.choice(len(keys), per, replace=False))]
        for t, f, grp in keys:
            try:
                ex = g.example(t, f)
            except Exception:  # noqa: BLE001
                ex = None
            if ex is None or "uid" not in ex or not len(ex["tok"]):
                continue
            js = [j for j, v in enumerate(ex["uid"]) if int(v) in grp]
            if len(js) < 2:
                continue
            b = {k: tuple(torch.as_tensor(x).to(dev) for x in v) if isinstance(v, tuple) else torch.as_tensor(v).to(dev)
                 for k, v in collate([ex]).items()}
            with torch.no_grad():
                o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"),
                          pack=b.get("pack") if BLOCKS else None)
            h = o["h"][0, js].float().cpu().numpy().astype(np.float16)
            ds = [udef.get(int(ex["uid"][j]), -1) for j in js]
            H.append(h)
            XZ.append(np.stack([ex["tok"][js, 10] * g.mapx, ex["tok"][js, 11] * g.mapz], 1).astype(np.float32))
            gl = np.array([grp[int(ex["uid"][j])] for j in js])
            GRP.append(np.unique(gl, return_inverse=True)[1].astype(np.int16))
            SP.append(g.d_speed[ds].astype(np.float32))
            RG.append(g.d_range[ds].astype(np.float32))
            DEF.append(np.array(ds, np.int32))
            EX.append(len(js))
            ne += 1
        print("%s: %d examples so far" % (Path(p).stem[:40], ne), file=sys.stderr, flush=True)
    off = np.concatenate([[0], np.cumsum(EX)])
    np.savez_compressed(opt("--out", ""), h=np.concatenate(H), xz=np.concatenate(XZ), grp=np.concatenate(GRP),
                        sp=np.concatenate(SP), rg=np.concatenate(RG), defs=np.concatenate(DEF), off=off)
    print("collected %d examples, %d units" % (ne, off[-1]))
    return 0


def load_cache(p):
    z = np.load(p)
    off = z["off"]
    arr = {k: z[k] for k in ("h", "xz", "grp", "sp", "rg", "defs")}
    return [{k: v[off[i]:off[i + 1]] for k, v in arr.items()} for i in range(len(off) - 1)]


def train(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    import torch
    import torch.nn.functional as F
    dev = "cuda" if torch.cuda.is_available() and "--cpu" not in a else "cpu"
    tr, te = load_cache(opt("--train", "")), load_cache(opt("--test", ""))
    d, k = tr[0]["h"].shape[1], 32
    torch.manual_seed(1)
    P = {"wq": torch.nn.Parameter(torch.randn(d, k) / d ** 0.5), "bq": torch.nn.Parameter(torch.zeros(k)),
         "wk": torch.nn.Parameter(torch.randn(d, k) / d ** 0.5), "bk": torch.nn.Parameter(torch.zeros(k)),
         "wd": torch.nn.Parameter(torch.tensor(-1.0)), "b": torch.nn.Parameter(torch.tensor(0.0))}
    opt_ = torch.optim.Adam(P.values(), lr=3e-3, weight_decay=1e-4)

    def logits(e):
        h = torch.as_tensor(e["h"], dtype=torch.float32, device=dev)
        x = torch.as_tensor(e["xz"], device=dev)
        q, kk = h @ P["wq"].to(dev) + P["bq"].to(dev), h @ P["wk"].to(dev) + P["bk"].to(dev)
        s = q @ kk.T
        s = (s + s.T) / (2.0 * k ** 0.5)
        dd = torch.cdist(x, x)
        return s + P["wd"].to(dev) * torch.log1p(dd / DIST_S) + P["b"].to(dev)

    def loss_of(e):
        L = logits(e)
        g = torch.as_tensor(e["grp"].astype(np.int64), device=dev)
        y = (g[:, None] == g[None]).float()
        iu = torch.triu_indices(len(g), len(g), 1, device=dev)
        lv, yv = L[iu[0], iu[1]], y[iu[0], iu[1]]
        npos = yv.sum().clamp(min=1)
        nneg = (1 - yv).sum().clamp(min=1)
        w = torch.where(yv > 0, 0.5 / npos, 0.5 / nneg)
        return (F.binary_cross_entropy_with_logits(lv, yv, reduction="none") * w).sum(), lv, yv

    for p_ in P.values():
        p_.data = p_.data.to(dev)
    steps = int(opt("--steps", "4000"))
    rng = np.random.default_rng(1)
    for s in range(steps):
        tot = 0.0
        for i in rng.choice(len(tr), 32):
            l_, _, _ = loss_of(tr[i])
            tot = tot + l_
        opt_.zero_grad()
        (tot / 32).backward()
        opt_.step()
        if s % 500 == 0 or s == steps - 1:
            with torch.no_grad():
                acc = []
                for e in te[:2000]:
                    _, lv, yv = loss_of(e)
                    if len(yv):
                        acc.append(((lv > 0).float() == yv).float().mean().item())
            print("step %d loss %.4f test pair accuracy %.3f" % (s, float(tot) / 32, np.mean(acc)), flush=True)
    torch.save({k_: v.detach().cpu() for k_, v in P.items()}, opt("--out", ""))
    return 0


def mix(a):
    def opt(n, d):
        return a[a.index(n) + 1] if n in a else d
    import torch
    P = {k: v.numpy().astype(np.float64) for k, v in torch.load(opt("--head", ""), weights_only=True).items()}
    te = load_cache(opt("--test", ""))
    rows = {"players": [], "head": [], "one group": []}
    tp = fp = fn = 0
    for e in te:
        L = head_logits(P, e["h"].astype(np.float64), e["xz"][:, 0].astype(np.float64), e["xz"][:, 1].astype(np.float64))
        c = cluster(L)
        for name, lab in (("players", e["grp"]), ("head", c), ("one group", np.zeros(len(c), np.int64))):
            for gk in np.unique(lab):
                m = lab == gk
                if m.sum() < 2 or e["sp"][m].min() <= 0 or e["rg"][m].min() <= 0:
                    continue
                rows[name].append((e["sp"][m].max() / e["sp"][m].min(), e["rg"][m].max() / e["rg"][m].min(),
                                   len(set(e["defs"][m].tolist())), m.sum()))
        same_p = e["grp"][:, None] == e["grp"][None]
        same_c = c[:, None] == c[None]
        iu = np.triu_indices(len(c), 1)
        tp += int((same_p & same_c)[iu].sum())
        fp += int((~same_p & same_c)[iu].sum())
        fn += int((same_p & ~same_c)[iu].sum())
    print("held-out moments %d; pairs the players grouped that the head groups too: %.2f; head's pairs the players"
          " grouped: %.2f" % (len(te), tp / max(tp + fn, 1), tp / max(tp + fp, 1)))
    print("  %-10s %6s | %11s %11s | %9s %6s %6s" % ("groups", "n", "speed", "range", ">1.5x spd", "defs", "units"))
    for name, v in rows.items():
        if not v:
            continue
        v = np.array(v, np.float64)
        q = lambda c_: "%5.2f %5.2f" % (np.median(v[:, c_]), np.quantile(v[:, c_], 0.9))  # noqa: E731
        print("  %-10s %6d | %11s %11s | %8.1f%% %6.1f %6.1f" % (name, len(v), q(0), q(1), 100 * (v[:, 0] > 1.5).mean(),
                                                                 v[:, 2].mean(), v[:, 3].mean()))
    return 0


if __name__ == "__main__":
    cmd = sys.argv[1]
    sys.exit({"collect": collect, "train": train, "mix": mix}[cmd](sys.argv[2:]))
