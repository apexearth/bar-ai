#!/usr/bin/env python3
"""Can the pointer network tell a place where fighting pays from one where it costs (12-27)? Held-out games.

    python tools/pointer_worth.py <run dir> [<run dir> ...]

A fight: a place (3 cells round) where 300 metal or more dies in the next minute. Good: we kill more there than we lose. Asked of each guess: how often does it
rank a good fight over a bad one (0.5 = by chance): over all fights, and between fights of the same moment (that is the choice a squad has)."""
import sys
from pathlib import Path
import numpy as np, torch                   # noqa: E401
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pointer_net import C, Data, N, Pointer, blur, metal, plain     # noqa: E402

R = 1.5


def auc(p, t):
    o = np.empty(len(p)); o[np.argsort(p, kind="stable")] = np.arange(1, len(p) + 1); a, b = t.sum(), (~t).sum()
    return (o[t].sum() - a * (a + 1) / 2) / max(a * b, 1)


@torch.no_grad()
def main(runs):
    D = Data("cuda"); ix = np.sort(np.random.default_rng(3).choice(D.held, min(len(D.held), 8000), replace=False)); nets = {}
    for r in runs:
        ck = torch.load(Path(r) / "best.pt", map_location="cuda"); nets[Path(r).name] = n = Pointer(ck["width"], ck["net"]["maps.weight"].shape[0] > 4).cuda().eval(); n.load_state_dict(ck["net"])
    got, good, who, gain = {}, [], [], []
    for i in range(0, len(ix), 256):
        x, y, s, m = D.batch(ix[i:i + 256]); q = metal(y); k, l = blur(q[:, 1], R), blur(q[:, 2], R); tot = k + l
        top = torch.nn.functional.max_pool2d(tot[:, None], 5, 1, 2)[:, 0] == tot; f = (tot >= 300) & top & (x[:, 0] > .5)      # one place a fight
        P = {}
        for name, n in nets.items():
            a, nums = n(x, s); W = torch.sigmoid(a[:, 4].float()) if a.shape[1] > 4 else None; a = a[:, :4]; e = torch.softmax(a.float().flatten(2), -1).reshape(a.shape); A, T = blur(e[:, 1], R), blur(e[:, 2], R)
            P[name + " attack"] = A; P[name + " attack/trouble"] = A / (T + 1e-4); P[name + " no trouble"] = -T
            if W is not None: P[name + " worth"] = W; P[name + " worth x attack"] = W / (1 - W).clamp_min(1e-3) * A; P[name + " worth + attack/trouble"] = torch.logit(W, 1e-4) + .5 * torch.log(A / (T + 1e-4) + 1e-6)
            P[name + " trade number"] = nums[:, 1].float()[:, None, None].expand_as(A)
        b = lambda k: metal(x[:, C[k]] * 255)      # noqa: E731
        own, his = blur(b("army") + b("a_army") + b("guns") + b("a_guns"), 2), blur(b("e_army") + b("e_army_mem") + b("e_guns"), 2)
        P["known strength, ours over his"] = (own + 100) / (his + 100); P["nearness to enemy (plain)"] = plain(x)[:, 1]
        for n, v in P.items(): got.setdefault(n, []).append(v[f].cpu().numpy())
        good.append((k > l)[f].cpu().numpy()); gain.append((k - l)[f].cpu().numpy()); who.append((torch.nonzero(f)[:, 0] + i).cpu().numpy())
    t, w, net = np.concatenate(good), np.concatenate(who), np.concatenate(gain)
    print("%d fights at %d moments, %.0f%% good" % (len(t), len(np.unique(w)), 100 * t.mean()))
    st = np.r_[0, np.flatnonzero(np.diff(w)) + 1, len(w)]; G = [(a, b) for a, b in zip(st, st[1:]) if 0 < t[a:b].sum() < b - a]
    for n, v in got.items():
        v = np.concatenate(v); s = [np.mean((v[a:b][t[a:b]][:, None] > v[a:b][~t[a:b]][None]) + .5 * (v[a:b][t[a:b]][:, None] == v[a:b][~t[a:b]][None])) for a, b in G]
        J = [(a, b) for a, b in zip(st, st[1:]) if b - a > 1]; best = np.mean([net[a + int(np.argmax(v[a:b]))] for a, b in J]); any_ = np.mean([net[a:b].mean() for a, b in J])
        print("%-36s all %.3f   same moment %.3f (%d moments) | metal won less lost at its first choice %+5.0f, at any %+5.0f (%d moments)" % (n, auc(v, t), np.mean(s), len(G), best, any_, len(J)))


if __name__ == "__main__":
    main(sys.argv[1:]) if len(sys.argv) > 1 else print(__doc__)
