#!/usr/bin/env python3
"""The pointer network (12-26): from a coarse map of what a side knows to "over here" for the next minute. Small enough for every seat of an 8v8.

    python tools/pointer_net.py train <run dir> [--minutes 30] [--width 48]     from G:/bar-ai-archive/pointer (tools/pointer_data.py)
    python tools/pointer_net.py export <run dir>                  best.pt -> pointer.onnx, and the time of one look on one processor thread

Maps out, each a chance over the cells: go, attack, trouble, foe (tools/pointer_data.py). Numbers out: forward (share of the army past the middle), trade (metal
killed of all killed and lost in the next minute), fight and hurt (will there be any killing / losing at all), foe_army (his army's true size).
One more map, worth (12-27): at a place, were it fought over, the share of the metal that is his and not ours. Learned only where fighting was; tools/pointer_worth.py
judges it. Whole games are held out. Winners' lessons count double in go, attack and forward; what happens to a side (trouble, foe, trade) is learned from all.
Beside every score stands a plain guess that uses no learning: go = where the army is, attack = the known enemy nearest the army, trouble = his own
buildings and army nearest a known enemy, foe = the enemy army known. The measure: the share of the truth within 1,500 elmos of the best place named, and
the same for the three best places."""
import json, sys, time     # noqa: E401
from pathlib import Path
import numpy as np, torch                   # noqa: E401
import torch.nn as nn, torch.nn.functional as F     # noqa: E401
sys.path.insert(0, str(Path(__file__).resolve().parent))
from pointer_data import CHANNELS, N, OUT, OUTS, SCALARS     # noqa: E402
C = {k: i for i, k in enumerate(CHANNELS)}


class Res(nn.Module):
    def __init__(self, w):
        super().__init__()
        self.a, self.b, self.n = nn.Conv2d(w, w, 3, padding=1, groups=w), nn.Conv2d(w, 2 * w, 1), nn.GroupNorm(8, w)
        self.c, self.s = nn.Conv2d(2 * w, w, 1), nn.Linear(64, w)

    def forward(self, x, g):
        return x + self.c(F.gelu(self.b(self.n(self.a(x)) + self.s(g)[:, :, None, None])))


class Pointer(nn.Module):
    """A small U-net: 32, 16, 8, 4 cells a side and back; the numbers and the whole map's mean go into every block."""
    def __init__(self, w=48, worth=True):
        super().__init__()
        ws = [w, int(1.5 * w) // 8 * 8, 2 * w, 2 * w]
        self.inp = nn.Conv2d(len(CHANNELS) + 2, w, 3, padding=1)
        self.g = nn.Sequential(nn.Linear(len(SCALARS), 64), nn.GELU(), nn.Linear(64, 64))
        self.down = nn.ModuleList(nn.Conv2d(a, b, 2, stride=2) for a, b in zip(ws, ws[1:]))
        self.enc = nn.ModuleList(nn.ModuleList([Res(x), Res(x)]) for x in ws)
        self.pool = nn.Linear(ws[-1], 64)
        self.up = nn.ModuleList(nn.Conv2d(b, a, 1) for a, b in zip(ws, ws[1:]))
        self.dec = nn.ModuleList(nn.ModuleList([Res(x), Res(x)]) for x in ws[:-1])
        self.maps = nn.Conv2d(w, len(OUTS) + worth, 1)
        self.nums = nn.Sequential(nn.Linear(64 + ws[-1], 64), nn.GELU(), nn.Linear(64, 5))

    def forward(self, x, s):        # x [B, CH, N, N] in 0..1, s [B, numbers]
        r = torch.linspace(-1, 1, N, device=x.device, dtype=x.dtype)
        on = x[:, :1]
        mid = x[:, C["start"]:C["start"] + 1]       # places are told from the own start, never as a place on the map
        px, pz = (mid.sum(2) * r).sum(-1), (mid.sum(3) * r).sum(-1)
        dx = (r[None, :] - px).abs()[:, None, None, :].expand(-1, 1, N, N); dz = (r[None, :] - pz).abs()[:, None, :, None].expand(-1, 1, N, N)
        h, g, keep = self.inp(torch.cat([x, dx, dz], 1)), self.g(s), []
        for i, bs in enumerate(self.enc):
            if i: h = self.down[i - 1](h)
            for b in bs: h = b(h, g)
            keep.append(h)
        v = h.mean((2, 3)); g = g + self.pool(v)
        nums = self.nums(torch.cat([g, v], 1))
        for i in range(len(self.dec) - 1, -1, -1):
            h = keep[i] + F.interpolate(self.up[i](h), scale_factor=2.0, mode="nearest")
            for b in self.dec[i]: h = b(h, g)
        return self.maps(h).masked_fill(on < .5, -1e4), nums


def metal(b): return torch.exp2(b.float() / 255 * 12) - 1


def blur(p, r):     # share within r cells of each cell
    d = torch.arange(-3, 4, device=p.device).float(); k = ((d[None] ** 2 + d[:, None] ** 2) <= r * r).float()[None, None]
    return F.conv2d(p.reshape(-1, 1, N, N), k, padding=3).reshape(p.shape)


class Data:
    def __init__(self, dev):
        z = np.load(OUT / "side.npz"); self.s, self.m, self.names = z["s"], z["m"], z["names"]
        self.x = np.fromfile(OUT / "x.u8", np.uint8).reshape(-1, len(CHANNELS), N, N); self.y = np.fromfile(OUT / "y.u8", np.uint8).reshape(-1, len(OUTS), N, N)
        assert len(self.x) == len(self.y) == len(self.s) == len(self.m)
        g = self.m[:, 7].astype(int); rng = np.random.default_rng(5)
        held = rng.permutation(len(self.names))[:max(8, len(self.names) // 12)]
        self.held = np.flatnonzero(np.isin(g, held)); self.train = np.flatnonzero(~np.isin(g, held)); self.dev = dev
        n = np.bincount(g, minlength=len(self.names)); self.p = 1 / np.sqrt(n[g[self.train]]); self.p /= self.p.sum()      # a long team game is not twenty duels

    def batch(self, ix, turn=None):
        t = lambda a: torch.from_numpy(a[ix]).to(self.dev, non_blocking=True)      # noqa: E731
        x, y = t(self.x).float() / 255, t(self.y)
        if turn is not None:        # turned and mirrored: no side of the map is special
            if turn & 1: x, y = x.flip(3), y.flip(3)
            if turn & 2: x, y = x.flip(2), y.flip(2)
            if turn & 4: x, y = x.transpose(2, 3), y.transpose(2, 3)
        return x, y, t(self.s), t(self.m)


def loss(out, y, m):
    maps, nums = out; worth, maps = maps[:, len(OUTS):], maps[:, :len(OUTS)]
    p = metal(y) * (maps > -5e3); tot = p.sum((2, 3)); lp = F.log_softmax(maps.flatten(2), -1)
    q = p.flatten(2) / tot.clamp_min(1)[..., None]
    ce = -(q * lp).sum(-1)
    won = 1 + m[:, 2]; w = torch.stack([won, won, torch.ones_like(won), torch.ones_like(won)], 1) * (tot > 20)
    R = {k: (ce[:, i] * w[:, i]).sum() / w[:, i].sum().clamp_min(1) for i, k in enumerate(OUTS)}
    ok = (m[:, 3] >= 0).float() * won
    R["forward"] = (F.binary_cross_entropy_with_logits(nums[:, 0], m[:, 3].clamp(0, 1), reduction="none") * ok).sum() / ok.sum().clamp_min(1)
    ok = (m[:, 4] >= 0).float() * (m[:, 5] / 500).clamp(0, 2)
    R["trade"] = (F.binary_cross_entropy_with_logits(nums[:, 1], m[:, 4].clamp(0, 1), reduction="none") * ok).sum() / ok.sum().clamp_min(1)
    R["fight"] = F.binary_cross_entropy_with_logits(nums[:, 2], (tot[:, 1] > 20).float()); R["hurt"] = F.binary_cross_entropy_with_logits(nums[:, 3], (tot[:, 2] > 20).float())
    R["foe_army"] = (nums[:, 4] - torch.log2(1 + tot[:, 3]) / 12).abs().mean() * 4
    k, l = blur(p[:, 1], 1.5), blur(p[:, 2], 1.5); f = ((k + l) / 300).clamp(0, 2) * (k + l > 60) * (worth[:, 0] > -5e3); f = f / f.sum((1, 2), keepdim=True).clamp_min(1) ** .5      # a moment full of fights is not fifty lessons
    R["worth"] = (F.binary_cross_entropy_with_logits(worth[:, 0].clamp(-20, 20), k / (k + l).clamp_min(1), reduction="none") * f).sum() / f.sum().clamp_min(1)
    return R["worth"] * 3 + sum(R[k] for k in OUTS) + .5 * sum(R[k] for k in ("forward", "trade", "fight", "hurt", "foe_army")), R


def plain(x):
    """The guesses without learning, as maps of chance."""
    ar = metal(x[:, C["army"]] * 255); known = sum(metal(x[:, C[k]] * 255) for k in ("e_army", "e_guns", "e_eco", "e_army_mem"))
    e_ar = metal(x[:, C["e_army"]] * 255) + metal(x[:, C["e_army_mem"]] * 255); own = sum(metal(x[:, C[k]] * 255) for k in ("army", "guns", "eco", "builders"))
    r = torch.arange(N, device=x.device).float(); zz, xx = torch.meshgrid(r, r, indexing="ij")

    def near(a, b):     # a, weighed by nearness to the middle of b
        t = b.sum((1, 2)).clamp_min(1); cz, cx = (b * zz).sum((1, 2)) / t, (b * xx).sum((1, 2)) / t
        d = torch.hypot(zz[None] - cz[:, None, None], xx[None] - cx[:, None, None])
        return (a > 0) * torch.exp(-d / 2)
    e_st = x[:, C["e_start"]]; none = known.sum((1, 2), keepdim=True) == 0
    return torch.stack([blur(ar, 1) + 1e-6 * e_st, torch.where(none, e_st, near(known, ar)), near(own, torch.where(none, e_st, known)), torch.where(e_ar.sum((1, 2), keepdim=True) == 0, e_st, blur(e_ar, 1))], 1)


def hits(p, y, k):
    """Share of the truth's metal within 1,500 (3 cells) of the k best places of p, places at least 3 cells apart."""
    q = metal(y); q = q / q.sum((2, 3), keepdim=True).clamp_min(1); left, got = q.clone(), 0
    p = blur(p, 2).clone(); r = torch.arange(N, device=p.device); zz, xx = torch.meshgrid(r, r, indexing="ij")
    for _ in range(k):
        i = p.flatten(2).argmax(-1); near = ((zz[None, None] - (i // N)[..., None, None]) ** 2 + (xx[None, None] - (i % N)[..., None, None]) ** 2) <= 9
        got = got + (left * near).sum((2, 3)); left = left * ~near; p = p.masked_fill(near, -1)
    return got


@torch.no_grad()
def check(net, D, most=6000):
    net.eval(); ix = D.held if len(D.held) <= most else np.sort(np.random.default_rng(3).choice(D.held, most, replace=False))
    A, L, P = [], [], []
    for i in range(0, len(ix), 256):
        x, y, s, m = D.batch(ix[i:i + 256])
        with torch.autocast("cuda", torch.bfloat16): out = net(x, s)
        out = (out[0].float(), out[1].float()); _, R = loss(out, y, m); L.append([float(v) for v in R.values()])
        o4 = out[0][:, :len(OUTS)]; p = torch.softmax(o4.flatten(2), -1).reshape(o4.shape); b = plain(x); ok = metal(y).sum((2, 3)) > 20
        A.append(torch.stack([hits(p, y, 1), hits(p, y, 3), hits(b, y, 1), hits(b, y, 3), ok.float()], -1).cpu()); P.append(torch.cat([torch.sigmoid(out[1][:, :4]), out[1][:, 4:], m, (metal(y).sum((2, 3)) > 20)[:, 1:3], torch.log2(1 + metal(y)[:, 3].sum((1, 2)))[:, None] / 12, s[:, 7:8]], 1).cpu())
    net.train(); A, P = torch.cat(A), torch.cat(P).numpy(); r = {}
    for j, k in enumerate(OUTS): ok = A[:, j, 4] > 0; r[k] = [round(100 * float(A[ok, j, q].mean())) for q in range(4)]
    auc = lambda p, t: float(((np.argsort(np.argsort(p))[t > 0] + 1).sum() - (t > 0).sum() * ((t > 0).sum() + 1) / 2) / max((t > 0).sum() * (t == 0).sum(), 1))     # noqa: E731
    f, t = P[:, 8] >= 0, (P[:, 9] >= 0) & (P[:, 10] > 200)
    r["forward r"] = round(float(np.corrcoef(P[f, 0], P[f, 8])[0, 1]), 2); r["trade auc"] = round(auc(P[t, 1], (P[t, 9] > .5) * 1), 2)
    r["fight auc"], r["hurt auc"] = round(auc(P[:, 2], P[:, 13]), 2), round(auc(P[:, 3], P[:, 14]), 2)
    r["foe army off by x"], r["known only"] = [round(float(2 ** (12 * np.abs(v - P[:, 15]).mean())), 1) for v in (P[:, 4], P[:, 16])]
    v = np.mean(L, 0); return float(v[:4].sum() + 3 * v[-1]), dict(zip(OUTS + ["forward", "trade", "fight", "hurt", "foe_army", "worth"], np.mean(L, 0).round(3).tolist())), r


def train(run, minutes, w):
    run.mkdir(parents=True, exist_ok=True); torch.manual_seed(1); rng = np.random.default_rng(1); D = Data("cuda")
    net = Pointer(w).cuda(); n = sum(p.numel() for p in net.parameters())
    say = lambda s: (print(s, flush=True), open(run / "train.log", "a").write(s + "\n"))        # noqa: E731
    say("%d weights; %d games, %d lessons, %d held out" % (n, len(D.names), len(D.x), len(D.held)))
    opt = torch.optim.AdamW(net.parameters(), 2e-3, weight_decay=.05); t0, step, best, last = time.time(), 0, 1e9, 0.
    while (el := (time.time() - t0) / 60) < minutes:
        lr = 2e-3 * min(1, step / 500) * (.02 + .98 * .5 * (1 + np.cos(np.pi * min(el / minutes, 1))))
        for g in opt.param_groups: g["lr"] = lr
        x, y, s, m = D.batch(np.sort(rng.choice(D.train, 384, p=D.p)) if step % 8 else rng.choice(D.train, 384), int(rng.integers(8)))
        with torch.autocast("cuda", torch.bfloat16): out = net(x, s)
        l, R = loss((out[0].float(), out[1].float()), y, m)
        opt.zero_grad(); l.backward(); torch.nn.utils.clip_grad_norm_(net.parameters(), 1); opt.step(); step += 1
        if el - last > min(3, minutes / 10) or step == 200:
            last = el; v, parts, r = check(net, D)
            say("%.1f min step %d train %.3f held %.4f %s\n    [ours best 1, best 3 | plain guess 1, 3] %s" % (el, step, float(l), v, parts, r))
            if v < best: best = v; torch.save({"net": net.state_dict(), "width": w, "held": v, "step": step, "scores": r}, run / "best.pt")
    v, parts, r = check(net, D); say("end %.4f %s %s" % (v, parts, r))
    if v < best: torch.save({"net": net.state_dict(), "width": w, "held": v, "step": step, "scores": r}, run / "best.pt")


def export(run):
    ck = torch.load(run / "best.pt", map_location="cpu"); has = ck["net"]["maps.weight"].shape[0] > len(OUTS); net = Pointer(ck["width"], has).eval(); net.load_state_dict(ck["net"])
    x, s = torch.rand(1, len(CHANNELS), N, N), torch.rand(1, len(SCALARS)); x[:, 0] = 1; x[:, 1:] *= (torch.rand(1, len(CHANNELS) - 1, N, N) < .02)
    class Out(nn.Module):       # noqa: E306
        def __init__(self): super().__init__(); self.net = net
        def forward(self, x, s):
            a, b = self.net(x, s); p = torch.softmax(a[:, :len(OUTS)].flatten(2), -1).reshape(-1, len(OUTS), N, N)
            if has:     # the game's "attack" map becomes: near enemies he knows of, the odds that a fight there pays (attack alone is only where fighting comes: tools/pointer_worth.py)
                w = torch.sigmoid(a[:, len(OUTS):].clamp(-4, 4)); foe = sum(x[:, C[k]:C[k] + 1] for k in ("e_army", "e_guns", "e_eco", "e_army_mem"))
                v = w / (1 - w) * (F.max_pool2d(foe, 5, 1, 2) > 0).float() * (x[:, :1] > .5).float()
                p = torch.cat([p[:, :1], v / v.sum((2, 3), keepdim=True).clamp_min(1e-6), p[:, 2:]], 1)
            return p, torch.cat([torch.sigmoid(b[:, :4]), b[:, 4:]], 1)
    torch.onnx.export(Out(), (x, s), str(run / "pointer.onnx"), input_names=["x", "s"], output_names=["maps", "nums"], opset_version=17, dynamo=False)
    import onnxruntime as ort
    o = ort.SessionOptions(); o.intra_op_num_threads = 1; q = ort.InferenceSession(str(run / "pointer.onnx"), o, providers=["CPUExecutionProvider"])
    a = q.run(None, {"x": x.numpy(), "s": s.numpy()}); b = Out()(x, s); t = time.perf_counter()
    for _ in range(200): q.run(None, {"x": x.numpy(), "s": s.numpy()})
    print("largest difference %.1e; one look %.2f ms on one thread; %.1f MB; %s" % (max(np.abs(u - v.detach().numpy()).max() for u, v in zip(a, b)), (time.perf_counter() - t) * 5, (run / "pointer.onnx").stat().st_size / 1e6, json.dumps(ck["scores"])))


if __name__ == "__main__":
    a = sys.argv[1:]
    o = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    if a[:1] == ["train"]: train(Path(a[1]), o("--minutes", 30.0), o("--width", 48))
    elif a[:1] == ["export"]: export(Path(a[1]))
    else: print(__doc__)
