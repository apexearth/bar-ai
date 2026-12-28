"""Are attacks that wreck something but cost more than they wreck shown less in training? Fights of players, as opening_net.fights judges them (a minute; --metal: without the income lost),
split by whether an enemy building or builder died to them: python tools/costly_raids.py <views folder> <list of games> [--metal]"""
import sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex, opening_net as on  # noqa: E402
c = ex.STAT_NAMES.index


def one(p):
    g = ex.Game(p); R = g.raw; out = []
    for t in g.teams:
        o = g.orders[g.orders[:, 1] == t]
        if len(o) < 100: continue
        n = int(o[-1, 0] // ex.FPS) + 1; d = g.dead[g.dead[:, 3] == t]; bins = lambda q, w=None: np.bincount(np.clip(q[:, 0] // ex.FPS, 0, n - 1).astype(int), weights=w, minlength=n)  # noqa: E731
        lost = bins(d, R[d[:, 2].astype(int), 0]); F = on.fights(g, t, d, lost, n)
        foes = [x for x in g.teams if g.ally_of(x) != g.ally_of(t)]
        k = g.dead[(g.dead[:, 6] == t) & np.isin(g.dead[:, 3], foes)]; kd = k[:, 2].astype(int)
        eco = k[((R[kd, c("speed")] <= 0) & (R[kd, c("ground_dps")] <= 0)) | (R[kd, c("buildpower")] > 0)]; eco = bins(eco) > 0
        e = np.concatenate([[0], eco.cumsum()]); s = np.arange(n); near = e[np.minimum(s + on.TRADE, n)] - e[np.maximum(s - on.HOT_SECONDS, 0)] > 0
        out.append([((F == q) & (near == w)).sum() for w in (True, False) for q in (1, 2, 3)])
    return np.sum(out, 0) if out else np.zeros(6)


if __name__ == "__main__":
    V, L = Path(sys.argv[1]), [x.strip() for x in open(sys.argv[2]) if x.strip()]; P = [str(V / x) for x in L if (V / x).exists()]
    if "--metal" in sys.argv: on.OUT = 0       # as judged before 12-25 (one process only)
    T = np.sum([one(p) for p in P], 0)
    print(len(P), "games; seconds of fighting")
    for name, q in (("wrecked economy or builders", T[:3]), ("wrecked none", T[3:])): print("  %-28s %7d s: good trade (shown 4x-ish) %2.0f%%, even (2x) %2.0f%%, bad (half) %2.0f%%" % (name, q.sum(), *(100 * q / max(q.sum(), 1))))
