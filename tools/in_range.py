"""Do our units go where they can shoot? Army units on the ground sent (move, fight) to within 1,400 of an enemy their side had in sight in the last 10 s: how far from the nearest one
the place is, in shares of the unit's own range; and 5 s spells with a visible enemy near: in range of it, or standing just short of it. Ours against players (1v1s, Isidis and Comet).
    python tools/in_range.py "<glob of our views>" ... [--seconds 45]"""
import glob, sys, time
from collections import Counter
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
from approach import barb  # noqa: E402
a = sys.argv[1:]; G = [x for x in a if "*" in x or x.endswith(".npz")]; S = int(a[a.index("--seconds") + 1]) if "--seconds" in a else 45; c = ex.STAT_NAMES.index


def side(g, t, O, H):
    R = g.raw; arm = (R[:, c("speed")] > 0) & (R[:, c("fly")] <= 0) & (R[:, c("ground_dps")] > 0) & (R[:, c("buildpower")] <= 0) & (R[:, c("range")] > 0); end = min(int(g.ufr.max()), g.gave_up.get(t, 1 << 30)); al = g.ally_of(t); e = g.eview[al]; ef = g.eframes[al]
    e_ok = R[:, c("fly")] <= 0

    def foes(f):
        i, j = np.searchsorted(ef, [f - 300, f], side="right"); r = ex.last_per_uid(e[i:j]) if j > i else e[:0]; return r[e_ok[r[:, 2].astype(int)] & ~g.died_between(r[:, 1], r[:, 0], np.full(len(r), f))] if len(r) else r
    o = g.orders[(g.orders[:, 1] == t) & np.isin(g.orders[:, 4], (10, 16)) & (g.orders[:, 16] >= 3) & (g.orders[:, 0] < end) & arm[g.orders[:, 3].astype(int)] & ((g.orders[:, 5].astype(int) & 9) == 0)]
    for r in o[np.random.default_rng(1).permutation(len(o))[:250]]:
        q = foes(r[0])
        if not len(q): continue
        d = np.hypot(q[:, 4] - r[8], q[:, 5] - r[10]); k = d.argmin()
        if d[k] < 1400: O.append((d[k] / R[int(r[3]), c("range")], r[4], R[int(r[3]), c("range")], R[int(q[k, 2]), c("range")] if R[int(q[k, 2]), c("ground_dps")] > 0 else 0))
    oo = g.orders[(g.orders[:, 1] == t) & (g.orders[:, 0] < end)]; when = {int(u): oo[oo[:, 2] == u, 0] for u in np.unique(oo[:, 2])}

    def stuck(u, f, yes, H):
        """Standing where he is shot at and cannot answer: his movement setting, and an order in the next 3 and 10 s."""
        H["hold, all"] += u[15] == 0
        if yes:
            w = when.get(int(u[1]), np.zeros(0)); i = np.searchsorted(w, f); n = w[i] - f if i < len(w) else 1e9; b = f - w[i - 1] if i else 1e9
            H["stuck"] += 1; H["stuck on hold"] += u[15] == 0; H["stuck, order in 3 s"] += n <= 90; H["stuck, order in 10 s"] += n <= 300; H["stuck, last order over 20 s ago"] += b > 600
    for f in range(5400, end, 300):
        q = foes(f); s = g.snapshot(f); m = s[(s[:, 3] == t) & arm[s[:, 2].astype(int)] & (s[:, 9] >= 1)]
        q = q[q[:, 0] >= f - 60] if len(q) else q
        if not len(q) or not len(m): continue
        d = np.hypot(m[:, None, 4] - q[None, :, 4], m[:, None, 5] - q[None, :, 5]); r0 = R[m[:, 2].astype(int), c("range")]; er = np.where(R[q[:, 2].astype(int), c("ground_dps")] > 0, R[q[:, 2].astype(int), c("range")], 0); near = d.min(1); still = np.hypot(m[:, 6], m[:, 7]) < .2
        hit = (d < er[None] * .97).any(1)
        for x in np.nonzero(near < np.maximum(r0 * 2, 800))[0]: H["all"] += 1; H["in range"] += near[x] < r0[x] * 1.02; H["short, standing"] += near[x] >= r0[x] * 1.02 and still[x]; H["short, standing, under his guns"] += near[x] >= r0[x] * 1.02 and still[x] and hit[x]; H["under his guns, cannot answer"] += near[x] >= r0[x] * 1.02 and hit[x]; stuck(m[x], f, near[x] >= r0[x] * 1.02 and still[x] and hit[x], H)


def show(n, k, O, H):
    O = np.array(O, float); x = O[:, 0]; print("%s: %d sides, %d orders near a seen enemy: place inside own range %.0f%%, up to 1.5 of it %.0f%%, beyond %.0f%%; plain moves %.0f%%" % (n, k, len(x), 100 * (x < 1).mean(), 100 * ((x >= 1) & (x < 1.5)).mean(), 100 * (x >= 1.5).mean(), 100 * (O[:, 1] == 10).mean()))
    print("   unit moments near an enemy in view %d: " % H["all"] + ", ".join("%s %.1f%%" % (q, 100 * H[q] / max(H["all"], 1)) for q in ("in range", "short, standing", "short, standing, under his guns", "under his guns, cannot answer"))); print("   on hold position: all %.0f%%; standing under his guns without an answer (%d): on hold %.0f%%, an order within 3 s %.0f%%, 10 s %.0f%%, the last one over 20 s ago %.0f%%" % (100 * H["hold, all"] / H["all"], H["stuck"], *[100 * H[q] / max(H["stuck"], 1) for q in ("stuck on hold", "stuck, order in 3 s", "stuck, order in 10 s", "stuck, last order over 20 s ago")]))


O, H, k = [], Counter(), 0
for p in sorted(q for x in G for q in glob.glob(x)):
    g = ex.Game(p)
    for t in g.players():
        if t not in barb(p): side(g, t, O, H); k += 1
show("ours", k, O, H); O, H, k, t0, zero, n = [], Counter(), 0, time.time(), 0, 0; L = sorted({x.strip() for x in open("G:/bar-ai-archive/tools-scratch/next-games.txt", encoding="utf-8") if "Isidis" in x or "Comet" in x})
for x in np.random.default_rng(4).permutation(L):
    if time.time() - t0 > S: break
    g = ex.Game(ex.VIEWS / x); T = [t for t in g.players() if not g.teams[t].get("ai")]; n += 1; zero += (g.raw[:, c("range")] > 0).sum() < 50
    if len(T) == 2 and (g.raw[:, c("range")] > 0).sum() >= 50:
        for t in T: side(g, t, O, H); k += 1
print("player games with no ranges in them: %d of %d" % (zero, n)); show("players", k, O, H)
