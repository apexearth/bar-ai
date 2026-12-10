#!/usr/bin/env python3
"""Why H's trunk does not use the history the probe finds (the Fable session 12-01). CPU, 2 threads, idle priority.

    BARAI_HIST=1 BARAI_ABSENT=1 python tools/armynet/hist_diag.py <H model.pt> <G2 model.pt> [--states 2000]
        [--games 153] [--per-game 25]

(a) weights: per-input column norms of the base-scalar projection (scal) and the history projection (hist_scal), and
    how far each layer moved from G2 (hist_scal from zero). The attack head reads the pooled state only.
(b) the 465 history inputs as the model gets them, on random training states from the cache: mean, sd, range.
(c) the probe's attack_60 fit on H's pooled trunk features (held-out games, 5 folds by game), alone, with the raw
    history block appended, and history alone; logistic regression and gradient boosting.
"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import yield_guard  # noqa: E402
from data import BASE_SCALARS, ECO_END, HIST_S, Game, collate, find_games  # noqa: E402
from history import cache_path, input_names, inputs_at  # noqa: E402
from model import ArmyNet, arch_of  # noqa: E402
from train import ROOTS, held_out  # noqa: E402

IN = ("grid", "scal", "tok", "mask", "etok", "emask")
OUT = Path(__file__).resolve().parents[2] / "runtime" / "armynet" / "hist-diag.txt"
lines = []


def say(s=""):
    print(s, flush=True)
    lines.append(s)


def weights(h_path, g2_path):
    h = torch.load(h_path, map_location="cpu")
    g = torch.load(g2_path, map_location="cpu")
    say("(a) weights, H against G2 (its init)")
    cs = h["scal.weight"].norm(dim=0)
    ch = h["hist_scal.weight"].norm(dim=0)
    say("  per-input column norm: base scalars mean %.3f (min %.3f, max %.3f); history mean %.4f (min %.4f, max %.4f)"
        % (cs.mean(), cs.min(), cs.max(), ch.mean(), ch.min(), ch.max()))
    say("  history columns by norm: top 5 %s" % ", ".join(
        "%s %.3f" % (input_names()[i] if i < len(input_names()) else "known", float(ch[i]))
        for i in ch.argsort(descending=True)[:5].tolist()))
    say("  hist_scal moved from zero: norm %.3f (the base projection's own norm %.3f)" % (
        h["hist_scal.weight"].norm(), h["scal.weight"].norm()))
    rel = []
    for k, v in h.items():
        if k in g and v.shape == g[k].shape and v.dtype.is_floating_point and g[k].norm() > 0:
            rel.append((float((v - g[k]).norm() / g[k].norm()), k))
    rel.sort()
    r = np.array([x for x, _ in rel])
    say("  relative change |H - G2| / |G2| over %d shared tensors: median %.3f, 90th pct %.3f, max %.3f (%s)" % (
        len(r), np.median(r), np.percentile(r, 90), r[-1], rel[-1][1]))
    say("  scal.weight %.3f; units.layers.0 in-proj %.3f; act.weight %.3f; query.weight %.3f" % tuple(
        float((h[k] - g[k]).norm() / g[k].norm()) for k in (
            "scal.weight", "units.layers.0.self_attn.in_proj_weight", "act.weight", "query.weight")))
    say("  att head: reads the pooled state only (512 = units mean + map tokens mean), no direct history columns; "
        "layer norms %s" % ", ".join("%s %.3f" % (k, float(v.norm())) for k, v in h.items() if k.startswith("att_head")
                                      and k.endswith("weight")))


def input_stats(n_states, rng):
    say("")
    say("(b) the history inputs as the model gets them, %d random training states from the cache" % n_states)
    pool = [p for p in find_games(ROOTS) if not held_out(p) and cache_path(p).exists()]
    xs = []
    while len(xs) < n_states:
        p = pool[rng.integers(len(pool))]
        z = np.load(cache_path(p))
        teams = sorted(int(k.split("_")[1]) for k in z.files if k.startswith("rows_"))
        if not teams:
            continue
        t = teams[rng.integers(len(teams))]
        rows = z["rows_%d" % t]
        if len(rows) < 240:
            continue
        s = int(rng.integers(180, len(rows)))
        v = inputs_at(rows, z["tail_%d" % t], s * 30)
        xs.append(np.append(v, 1.0))
    x = np.array(xs, np.float32)
    names = input_names() + ["known"]
    m, sd = x.mean(0), x.std(0)
    say("  %d inputs: mean of |mean| %.3f, max |mean| %.3f (%s); sd median %.3f, max %.3f (%s), min %.4f" % (
        x.shape[1], np.abs(m).mean(), np.abs(m).max(), names[int(np.abs(m).argmax())], np.median(sd), sd.max(),
        names[int(sd.argmax())], sd.min()))
    say("  near-constant (sd < 0.01): %d; sd < 0.05: %d; any |value| > 5: %d inputs; share of values exactly 0: %.3f" % (
        int((sd < 0.01).sum()), int((sd < 0.05).sum()), int((np.abs(x) > 5).any(0).sum()), float((x == 0).mean())))
    for lo, hi, label in ((0, 400, "windows"), (400, 450, "episodes"), (450, 464, "so far")):
        say("  %-9s mean |mean| %.3f, median sd %.3f, sd range %.4f-%.3f" % (
            label, np.abs(m[lo:hi]).mean(), np.median(sd[lo:hi]), sd[lo:hi].min(), sd[lo:hi].max()))
    say("  near-constant inputs: %s" % (", ".join(names[i] for i in np.where(sd < 0.01)[0][:20]) or "none"))
    return x


def trunk_fit(h_path, games, per_game, rng):
    say("")
    say("(c) attack_60 on H's pooled trunk features, held-out games")
    m = ArmyNet(*arch_of(h_path))
    m.load_state_dict(torch.load(h_path, map_location="cpu"))
    m.eval()
    cap = {}
    m.att_head.register_forward_hook(lambda mod, inp, out: cap.__setitem__("pooled", inp[0].detach()))
    pool = [p for p in find_games(ROOTS) if held_out(p) and cache_path(p).exists()][:games]
    P, Hh, B, Y, G = [], [], [], [], []
    for gi, p in enumerate(pool):
        try:
            g = Game(p)
        except Exception as e:  # noqa: BLE001
            print("skip", p, e, flush=True)
            continue
        ex = sorted({(f, t) for t, f in g.examples if f % 300 == 0 and f > 3 * 1800})
        if len(ex) > per_game:
            ex = [ex[i] for i in sorted(rng.choice(len(ex), per_game, replace=False))]
        for f, t in ex:
            b = collate([g.example(t, f)])
            y = float(b["att"][0, 0])
            if np.isnan(y):
                continue
            with torch.no_grad():
                m(*[b[k] for k in IN])
            P.append(cap["pooled"][0].numpy())
            Hh.append(b["scal"][0, ECO_END:].numpy())
            B.append(b["scal"][0, :BASE_SCALARS].numpy())
            Y.append(y)
            G.append(gi)
        if (gi + 1) % 25 == 0:
            print("games %d of %d, states %d" % (gi + 1, len(pool), len(Y)), flush=True)
    P, Hh, B, Y, G = map(np.array, (P, Hh, B, Y, G))
    np.savez_compressed(OUT.with_suffix(".npz"), P=P, H=Hh, B=B, Y=Y, G=G)
    fit(P, Hh, B, Y, G)


def fit(P, Hh, B, Y, G):
    # a state with none of our units has an all-masked unit attention in eval mode, so its units mean is NaN
    ok = np.isfinite(P).all(1)
    if (~ok).any():
        say("  dropped %d states with no units of ours (pooled units mean undefined)" % int((~ok).sum()))
    P, Hh, B, Y, G = P[ok], Hh[ok], B[ok], Y[ok], G[ok]
    say("  %d states from %d games, attack_60 rate %.3f" % (len(Y), len(np.unique(G)), Y.mean()))
    say("  base scalars as the model gets them: |mean| max %.2f, sd range %.3f-%.3f" % (
        np.abs(B.mean(0)).max(), B.std(0).min(), B.std(0).max()))
    from sklearn.ensemble import HistGradientBoostingClassifier
    from sklearn.linear_model import LogisticRegression
    from sklearn.metrics import log_loss
    from sklearn.model_selection import GroupKFold
    from sklearn.pipeline import make_pipeline
    from sklearn.preprocessing import StandardScaler
    folds = list(GroupKFold(5).split(P, groups=G))
    base = log_loss(Y.astype(int), np.full(len(Y), Y.mean()))
    say("  base logloss %.4f" % base)
    say("  | features | logistic | boosting |")
    say("  |---|---|---|")
    for name, X in (("pooled (512)", P), ("pooled + history (976)", np.concatenate([P, Hh], 1)),
                    ("history (465)", Hh)):
        r = []
        for mk in (lambda: make_pipeline(StandardScaler(), LogisticRegression(C=0.05, max_iter=2000)),
                   lambda: HistGradientBoostingClassifier(max_iter=300, learning_rate=0.05, random_state=0)):
            ll = []
            for tr, te in folds:
                c = mk()
                c.fit(X[tr], Y[tr].astype(int))
                ll.append(log_loss(Y[te].astype(int), np.clip(c.predict_proba(X[te])[:, 1], 1e-6, 1 - 1e-6),
                                   labels=[0, 1]))
            r.append(np.mean(ll))
        say("  | %s | %.4f | %.4f |" % (name, r[0], r[1]))


def main(a):
    def opt(name, default):
        return int(a[a.index(name) + 1]) if name in a else default
    if not HIST_S:
        raise SystemExit("BARAI_HIST=1 is not set")
    yield_guard.set_priority(0x40)
    torch.set_num_threads(2)
    rng = np.random.default_rng(0)
    if "--refit" in a:   # (c) again from the saved features; (a) and (b) kept from the last run
        head = OUT.read_text().split("\n")
        cut = [i for i, s in enumerate(head) if s.startswith("(c)")]
        lines.extend(head[:cut[0]] if cut else [s for s in head if s])
        say("")
        say("(c) attack_60 on H's pooled trunk features, held-out games")
        z = np.load(OUT.with_suffix(".npz"))
        fit(z["P"], z["H"], z["B"], z["Y"], z["G"])
        OUT.write_text("\n".join(lines) + "\n")
        return 0
    weights(a[0], a[1])
    input_stats(opt("--states", 2000), rng)
    OUT.write_text("\n".join(lines) + "\n")
    trunk_fit(a[0], opt("--games", 153), opt("--per-game", 25), rng)
    OUT.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
