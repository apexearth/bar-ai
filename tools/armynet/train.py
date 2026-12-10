#!/usr/bin/env python3
"""Train the army model on replay examples; evaluate on whole held-out games against plain rules.

    python tools/armynet/train.py [--roots DIR ...] [--steps 20000] [--batch 32] [--out runtime/armynet/<name>]
    python tools/armynet/train.py --eval-only <model.pt> [--roots ...]

Roots default to both recording sets on G:. Every 10th game (by name hash) is held out. The evaluation reports, on
held-out examples: the keep/new log loss against the base rate; the kind accuracy against "always move"; and the
median distance in elmos from the predicted place to the player's, against "keep the current target or stand" and
"go to the nearest enemy in sight".
"""
import functools
import hashlib
import json
import math
import os
import random
import sys
import threading
import time
from pathlib import Path

import numpy as np
import torch
import torch.nn.functional as F

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import (E5_PATH, GROUPS, G, MAX_ETOKENS, STAT_F, VALUE_H, Game, base_axis, collate, find_games, mirror,  # noqa: E402
                  reveal, switches)
from model import ArmyNet, arch_of, load_widened  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
# BARAI_BIG_W (Fable 12-04: under 3% of play is over 160 units): a state whose side has over 160 army and air units
# is drawn this many times as often (1: off)
BIG_W = float(os.environ.get("BARAI_BIG_W", "1") or 1)
# BARAI_OUTCOME_W: the outcome head's loss weight (with BARAI_OUTCOME=1)
OUT_W = float(os.environ.get("BARAI_OUTCOME_W", "1") or 1)
# BARAI_NAN_HUNT=1: stop at the first step whose loss or gradient norm is not finite (nan_report)
NAN_HUNT = os.environ.get("BARAI_NAN_HUNT", "") == "1"
NAN_HUNT_STEPS = int(os.environ.get("BARAI_NAN_HUNT_STEPS", "0") or 0)   # 0: the whole run


def big_weights(g):
    """Per example of game g: BIG_W where its team had over 160 army and air units at that frame, else 1."""
    sel = np.isin(g.ucls, (3, 4))
    keys, cnt = np.unique(g.uteam[sel].astype(np.int64) * (1 << 32) + g.frames[sel].astype(np.int64),
                          return_counts=True)
    big = {(int(k >> 32), int(k & 0xFFFFFFFF)) for k in keys[cnt > 160]}
    return [BIG_W if (t, f) in big else 1.0 for t, f in g.examples]
ROOTS = ["G:/bar-ai-archive/public-replays/recordings", "G:/bar-ai-archive/replay-orders"]


def his_game():
    sys.path.insert(0, str(REPO / "tools"))
    import mp_archive
    return mp_archive.his_game_running()


# set within 10 s of his online game starting (yield_guard, started by main): training and its held-out passes pause
HIS_GAME = threading.Event()


def held_out(path):
    return int(hashlib.md5(Path(path).name.encode()).hexdigest(), 16) % 10 == 0


# Players' orders per 3-minute band in 80 public duels (players_by_minute.py, 11-19): 70,860 at 9-11 min, 24,130 at
# 18-20, 9,320 at 21-23, 5,684 at 24-26, fewer after. Our games run 25-40 min, where the held-out place error trails
# keep-or-stand by 76 elmos against 37 before minute 18. --late samples a moment at minute 18+ by how much rarer its
# band is than the peak, at most 4x (a few long games must not dominate).
LATE_BANDS = ((18, 70860 / 24130), (21, 70860 / 9320))


def late_weight(frame):
    minute = frame / 1800.0
    w = 1.0
    for start, ratio in LATE_BANDS:
        if minute >= start:
            w = ratio
    return min(w, 4.0)


class Stream(torch.utils.data.IterableDataset):
    """Examples from random training games; with roots given, the game list is re-read every 10 minutes so new
    recordings join a running training (held-out games stay out)."""

    def __init__(self, games, per_game=64, seed=0, roots=None, augment=False, late=False, rounds=False, own=(),
                 own_share=0.0, eco_share=0.0, fixed=False):
        self.games, self.per_game, self.seed, self.roots, self.augment = games, per_game, seed, roots, augment
        self.fixed = fixed
        self.late, self.rounds = late, rounds
        # our own games (data._pick_examples learns every side of them): drawn at own_share whatever their count
        self.own, self.own_share = list(own), own_share
        # BARAI_ECO (the Fable session 11-29): the training games that already have their economy (eco.txt.gz v2) are
        # drawn at eco_share, the list re-read every 10 minutes as the playback adds games; the rest of the draws are
        # the whole set, as before (without a sidecar a game's economy inputs are zero and 'known' 0)
        self.eco_share = eco_share

    def __iter__(self):
        info = torch.utils.data.get_worker_info()
        # --seed: the same draws on every run (E5's two arms, the Fable session 11-29); otherwise new each start
        rng = random.Random(self.seed * 1000 + (info.id if info else 0) + (0 if self.fixed else int(time.time())))
        if self.fixed:
            import data as data_
            data_._block_rng = np.random.default_rng(self.seed * 1000 + (info.id if info else 0))
        buf = []
        games, scanned = self.games, time.time()
        eco, eco_scanned = (eco_games(games) if self.eco_share > 0 else []), time.time()
        while True:
            if self.roots and time.time() - scanned > 600:
                fresh = [p for p in find_games(self.roots) if not held_out(p)]
                if fresh:
                    games = fresh
                scanned = time.time()
            if self.eco_share > 0 and time.time() - eco_scanned > 600:
                eco, eco_scanned = eco_games(games), time.time()
            if self.own and rng.random() < self.own_share:
                path = rng.choice(self.own)
            elif eco and rng.random() < self.eco_share:
                path = rng.choice(eco)
            else:
                path = rng.choice(games)
            try:
                g = Game(path, rng=np.random.default_rng(rng.randrange(1 << 30)))
            except Exception as e:
                print("skip", path, e, flush=True)
                continue
            if not g.examples:
                continue
            if self.late or BIG_W != 1.0:
                wl = [late_weight(f) if self.late else 1.0 for _, f in g.examples]
                wb = big_weights(g) if BIG_W != 1.0 else [1.0] * len(wl)
                picks = rng.choices(g.examples, weights=[x * y for x, y in zip(wl, wb)],
                                    k=min(self.per_game, len(g.examples)))
            else:
                picks = rng.sample(g.examples, min(self.per_game, len(g.examples)))
            for t, f in picks:
                ex = g.example(t, f)
                if len(ex["tok"]):
                    if self.rounds:
                        ex = reveal(ex, rng)
                    buf.append(mirror(ex, self.augment and rng.random() < 0.5, self.augment and rng.random() < 0.5))
            rng.shuffle(buf)
            while len(buf) > 256:
                yield buf.pop()


def eco_games(games):
    """The games whose folder holds an eco.txt.gz of version 2 (with the N lines)."""
    import gzip
    out = []
    for p in games:
        e = Path(p).parent / "eco.txt.gz"
        if e.exists():
            try:
                with gzip.open(e, "rt") as fh:
                    if fh.readline().strip() == "E 2":
                        out.append(p)
            except OSError:
                pass
    return out


def save_atomic(state, path):
    """Write beside, then rename into place; on Windows the rename fails while a test game's serve.py has the file
    open (11-20: the trainer died at its first checkpoint), so it retries for up to a minute."""
    tmp = path.with_suffix(".tmp")
    if path.suffix == ".pt":
        Path(str(path) + ".switches.json").write_text(json.dumps(switches(), indent=1))
    torch.save(state, tmp)
    for _ in range(300):
        try:
            os.replace(tmp, path)
            return
        except PermissionError:
            time.sleep(0.2)
    print("could not replace %s (in use); kept %s" % (path, tmp), flush=True)


# --hide (the Fable session's E1, 11-29): per example, at random, the own army's map layers, the enemy's moving units'
# layers or the base scalars read zero, so the model has to fall back on what is never hidden (the economy inputs,
# the incomes, the buildings, the unit tokens)
HIDE_OWN = (2, 5, 30)
HIDE_FOE = (7, 9, 10, 11, 12, 20, 21, 22, 27, 29)
HIDE_SCAL = (0, 1, 2, 3, 4, 5, 8, 9)


def hide_inputs(b, p, rng):
    B = b["grid"].shape[0]
    for chans, key in ((HIDE_OWN, "grid"), (HIDE_FOE, "grid"), (HIDE_SCAL, "scal")):
        rows = torch.from_numpy(np.flatnonzero(rng.random(B) < p))
        if len(rows):
            ix = torch.tensor(chans)
            if key == "grid":
                b["grid"][rows[:, None], ix[None, :]] = 0
            else:
                b["scal"][rows[:, None], ix[None, :]] = 0
    return b


def _rows(o, b, sel):
    """The model output and batch cut to the rows sel (the block pack is the forward's alone)."""
    n = len(sel)
    return ({k: v[sel] for k, v in o.items() if torch.is_tensor(v) and v.dim() > 0 and v.shape[0] == n},
            {k: v[sel] for k, v in b.items() if torch.is_tensor(v) and v.dim() > 0 and v.shape[0] == n})


def nan_report(step, loss, gn, parts, b, model, out):
    """BARAI_NAN_HUNT: the non-finite loss parts, the inputs and labels holding non-finite values (count per key), the
    parameters already non-finite, and the batch saved to <out>/nan-batch-<step>.npz."""
    print("NAN HUNT step %d: loss %s, grad norm %s" % (step, float(loss), float(gn)), flush=True)
    bad = {k: v for k, v in parts.items() if not math.isfinite(float(v))}
    print("  loss parts not finite: %s" % (bad or "none (the gradient alone)"), flush=True)
    flat = {}
    for k, v in b.items():
        for i, t in enumerate(v if isinstance(v, tuple) else (v,)):
            name = k if not isinstance(v, tuple) else "%s.%d" % (k, i)
            t = t.detach().cpu()
            flat[name] = t.numpy()
            if t.is_floating_point():
                n = int((~torch.isfinite(t)).sum())
                if n:
                    print("  input %s: %d of %d not finite" % (name, n, t.numel()), flush=True)
    for nm, p_ in model.named_parameters():
        if not torch.isfinite(p_).all():
            print("  parameter %s not finite" % nm, flush=True)
        elif p_.grad is not None and not torch.isfinite(p_.grad).all():
            print("  gradient of %s not finite" % nm, flush=True)
    Path(out).mkdir(parents=True, exist_ok=True)
    np.savez_compressed(Path(out) / ("nan-batch-%06d.npz" % step), **flat)
    print("  batch saved: %s" % (Path(out) / ("nan-batch-%06d.npz" % step)), flush=True)


def losses(model, b, dev):
    """One forward, then the losses by row (review 12-04): an AI seat's state (b['oo']) takes the outcome loss only;
    with a teacher, a state of 160 units or fewer takes kd plus the labels at LABEL_W, a larger one the labels at 1;
    the outcome loss runs over every state."""
    b = {k: tuple(t.to(dev) for t in v) if isinstance(v, tuple) else v.to(dev) for k, v in b.items()}
    o = model(b["grid"], b["scal"], b["tok"], b["mask"], b.get("etok"), b.get("emask"), pack=b.get("pack"))
    oo = b["oo"].bool() if "oo" in b else torch.zeros(len(b["mask"]), dtype=torch.bool, device=b["mask"].device)
    z = torch.zeros((), device=b["mask"].device)
    total, logs = z, {}
    if TEACHER is None:
        if not oo.any():
            total, logs = labels_loss(model, o, b, dev)
        elif (~oo).any():
            total, logs = labels_loss(model, *_rows(o, b, ~oo), dev)
    else:
        cnt = b["mask"].sum(1)
        kd_rows = (cnt <= 160) & (cnt > 0) & ~oo
        big = (cnt > 160) & ~oo
        if kd_rows.any():
            ro, rb = _rows(o, b, kd_rows)
            kd = kd_losses(model, ro, rb, dev)
            lab, logs = labels_loss(model, ro, rb, dev)
            logs.update({k: v.item() for k, v in kd.items()})
            total = sum(kd.values()) + LABEL_W * lab
        if big.any():
            lab, lg = labels_loss(model, *_rows(o, b, big), dev)
            logs.update({"big_" + k: v for k, v in lg.items()})
            total = total + lab
    if "o_kind" in b and getattr(model, "o_q", None) is not None:
        fo = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
        l_o = outcome_loss(fo, b)
        total = total + OUT_W * l_o
        logs["o_out"] = l_o.item()
    logs["oo_share"] = float(oo.float().mean())
    return total, logs


def labels_loss(model, o, b, dev):
    """The players' labels (imitation, value and the label-only heads) on the rows given."""
    m = (b["mask"] & b["lossmask"]).float()  # revealed units are inputs this time, not predictions
    wr = b["w_rating"][:, None]
    e5_sd = None
    if E5_PATH:  # E5's advantage weight moves weight between states, never the batch's total
        e5_sd = wr.std().item()  # logged as w_e5_sd: 0 would mean the weights never reached the batch
        wr = wr / wr.mean().clamp(min=1e-6)
    wa = b["w_act"][:, None]
    l_act = (F.binary_cross_entropy_with_logits(o["act"], b["act"], reduction="none") * m * wr * wa).sum() /         (m * wa).sum().clamp(min=1e-6)
    new = (b["act"] > 0) & b["mask"] & b["lossmask"]
    w = (b["w_out"] * wr)[new]
    if new.any():
        l_kind = (F.cross_entropy(o["kind"][new], b["kind"][new].clamp(min=0), reduction="none") * w).sum() / w.sum().clamp(min=1e-6)
        l_cell = (F.cross_entropy(o["cells"][new], b["tcell"][new].clamp(min=0), reduction="none") * w).sum() / w.sum().clamp(min=1e-6)
        off = model.offset_at(o["h"], o["u64"], b["tcell"])[new]
        l_off = ((off - b["toff"][new]).abs().sum(-1) * w).sum() / w.sum().clamp(min=1e-6)
    else:
        l_kind = l_cell = l_off = torch.zeros((), device=dev)
    total = l_act + l_kind + l_cell + l_off
    logs = {"act": l_act.item(), "kind": l_kind.item(), "cell": l_cell.item(), "off": l_off.item()}
    if e5_sd is not None:
        logs["w_e5_sd"] = e5_sd
    if "ttgt" in b and "tgt" in o:
        # the attack's target among the enemy tokens (index 0 is "none"; contact_data.py labels the rules army's)
        sel = (b["ttgt"] >= 0) & b["mask"] & b["lossmask"]
        if sel.any():
            l_t = F.cross_entropy(o["tgt"][sel].float(), b["ttgt"][sel] + 1)
            total = total + l_t
            logs["tgt"] = l_t.item()
    if "force" in b:
        fl = force_losses(model, o, b, wr, dev)
        total = total + sum(fl.values())
        logs.update({k: v.item() for k, v in fl.items()})
    if "v_t" in b:
        l_v = value_loss(o["value"], b["v_t"])
        total = total + l_v
        logs["value"] = l_v.item()
    if "b_eco" in b:
        l_b = 10.0 * F.binary_cross_entropy_with_logits(o["b_eco"].float(), b["b_eco"])
        total = total + l_b
        logs["b_eco"] = l_b.item()
    if "e2" in b and "e2" in o:
        parts = e2_losses(o["e2"].float(), b["e2"])
        total = total + E2_W * sum(parts.values())
        logs.update({k: v.item() for k, v in parts.items()})
    if "att" in b and "att" in o:
        # the attack-commitment head (Fable 11-30): label only, its input detached in the model, so this trains the
        # head and nothing else
        t, p = b["att"], o["att"].float()
        ok = ~torch.isnan(t[:, :2])
        if ok.any():
            l_a = F.binary_cross_entropy_with_logits(p[:, :2][ok], t[:, :2][ok])
            total = total + l_a
            logs["att"] = l_a.item()
        if t.shape[1] > 2:
            # HT: contact share and losses over 120 s, squared error (the same detached head)
            ok = ~torch.isnan(t[:, 2:])
            if ok.any():
                l_c = F.mse_loss(p[:, 2:][ok], t[:, 2:][ok])
                total = total + l_c
                logs["att_risk"] = l_c.item()
    return total, logs


# E2 (the Fable session 11-29): targets standardised by their spread over E0's 46,271 player states, so each term starts
# near 1; E2_W (--e2-w) brings the three to about a third of the order losses
E2_SCALE = ((2.3427, 0.9232), (0.4588, 0.2727))
E2_W = 1.5


def e2_losses(p, t):
    out = {}
    for j, name in ((0, "e2_rate"), (1, "e2_spend")):
        ok = ~torch.isnan(t[:, j])
        mu, sd = E2_SCALE[j]
        out[name] = F.mse_loss(p[ok, j], (t[ok, j] - mu) / sd) if ok.any() else p.sum() * 0
    ok = t[:, 2] >= 0
    out["e2_next"] = F.cross_entropy(p[ok, 2:], t[ok, 2].long()) if ok.any() else p.sum() * 0
    return out


def belief_eval(rows):
    """Held-out: where the enemy's economy stands, on the cells out of our sight only. Per example the k cells it
    really holds there; the share of them among the head's top k unseen cells, against the same for the rule a player
    could use with no model (metal spots, ranked by how far toward the enemy side they lie: the side of the map
    facing ours across the centre) and for what the side last saw (layer 23). Plus the BCE there."""
    hit_m, hit_r, hit_s, hit_x, n, bce = 0.0, 0.0, 0.0, 0.0, 0, []
    zz, xx = np.mgrid[0:G, 0:G]
    for logit, lab, grid in rows:
        out = grid[14] <= 0
        k = int((lab[out] > 0).sum())
        if k == 0:
            continue
        lab_o = lab[out]

        def top(score):
            s = np.where(out, score, -np.inf).ravel()
            pick = np.argpartition(-s, k - 1)[:k]
            return float(lab.ravel()[pick].sum()) / k

        w = np.expm1(np.clip(grid[3], 0, 20))
        if w.sum() > 0:
            ox, oz = (xx * w).sum() / w.sum(), (zz * w).sum() / w.sum()
        else:
            ox, oz = G / 2, G / 2
        fx, fz = G - 1 - ox, G - 1 - oz
        ax, az = fx - ox, fz - oz
        fwd = ((xx - ox) * ax + (zz - oz) * az) / max(ax * ax + az * az, 1.0)
        rule = (grid[1] > 0) * (1.0 - np.abs(fwd - 1.0)) + 1e-3 * np.random.default_rng(0).random((G, G))
        hit_m += top(logit) * k
        hit_r += top(rule) * k
        hit_s += top(grid[23] + 1e-3 * np.random.default_rng(1).random((G, G))) * k
        # his 11-21: a player assumes the enemy does about what he does -- our own economy, mirrored through the centre
        # (spots near where the mirror of our economy stands: the mirror is ~800 elmos off their real start, 6 cells)
        mo = grid[24][::-1, ::-1]
        ker = np.ones(13) / 13
        mo = np.apply_along_axis(lambda v: np.convolve(v, ker, "same"), 0, mo)
        mo = np.apply_along_axis(lambda v: np.convolve(v, ker, "same"), 1, mo)
        hit_x += top((grid[1] > 0) * mo + 1e-3 * rule) * k
        n += k
        p = 1 / (1 + np.exp(-logit[out]))
        bce.append(-np.mean(lab_o * np.log(p + 1e-7) + (1 - lab_o) * np.log(1 - p + 1e-7)))
    if not n:
        return {}
    return {"b_top_model": round(hit_m / n, 3), "b_top_rule": round(hit_r / n, 3), "b_top_seen": round(hit_s / n, 3),
            "b_top_mirror": round(hit_x / n, 3),
            "b_bce_unseen": round(float(np.mean(bce)), 4), "b_cells": n}


def value_loss(pred, t):
    """Huber on the trades and map-share changes (map share x10: its changes are a tenth the trades'), BCE on the
    result; only where the label is known."""
    pred = pred.float()
    nh = (t.shape[1] - 1) // 2
    scale = torch.ones(t.shape[1] - 1, device=t.device)
    scale[nh:] = 10.0
    reg, okr = t[:, :-1] * scale, ~torch.isnan(t[:, :-1])
    l = F.smooth_l1_loss(pred[:, :-1][okr], reg[okr]) if okr.any() else pred.sum() * 0
    res, oks = t[:, -1], ~torch.isnan(t[:, -1])
    if oks.any():
        l = l + 0.3 * F.binary_cross_entropy_with_logits(pred[:, -1][oks], res[oks])
    return l


# the kd recipe (Workhorse's kd-recipe/, how s1-30k and s2-30k were made from g2): --teacher <g2> --label-w 0.1; the
# student learns the teacher's outputs on every head serve reads, plus the players' labels at --label-w. With
# BARAI_BLOCKS the student runs blocked and the teacher whole, on the states of 160 units or fewer (the teacher's own
# regime): the sampled block limit makes those states the distillation signal for the blocked layout. Larger states
# learn from the labels alone.
TEACHER, LABEL_W = None, 0.1


def _kl(s, t, w=None):
    """KL(teacher || student) over the last axis, rows weighted by w (mean if none)."""
    pt = torch.softmax(t.float(), -1)
    kl = (pt * (torch.log_softmax(t.float(), -1) - torch.log_softmax(s.float(), -1))).sum(-1)
    return kl.mean() if w is None else (kl * w).sum() / w.sum().clamp(min=1e-6)


def _bce(s, t, w):
    l_ = F.binary_cross_entropy_with_logits(s.float(), torch.sigmoid(t.float()), reduction="none")
    pt = torch.sigmoid(t.float()).clamp(1e-6, 1 - 1e-6)
    l_ = l_ + pt * torch.log(pt) + (1 - pt) * torch.log(1 - pt)
    return (l_ * w).sum() / w.sum().clamp(min=1e-6)


def attn_shift(p, w):
    """Design (j) on the teacher: weighting a no-click by w moves the label term's optimum from p to p / (p + w (1-p));
    the teacher's act target gets the same shift (w = 1: unchanged)."""
    return p / (p + w * (1 - p)).clamp(min=1e-6)


def _bce_p(s, pt, w):
    """_bce against a target probability."""
    pt = pt.float().clamp(1e-6, 1 - 1e-6)
    l_ = F.binary_cross_entropy_with_logits(s.float(), pt, reduction="none")
    l_ = l_ + pt * torch.log(pt) + (1 - pt) * torch.log(1 - pt)
    return (l_ * w).sum() / w.sum().clamp(min=1e-6)


def _per_joint(ft, js):
    """The teacher's per-force outputs taken at each student force's joint group js (B, nf_s), -1 none."""
    out = {}
    ix = js.clamp(min=0)
    for k, v in ft.items():
        if torch.is_tensor(v) and v.dim() >= 2 and v.shape[:2] == ft["present"].shape:
            g = ix.reshape(ix.shape + (1,) * (v.dim() - 2)).expand(ix.shape + v.shape[2:])
            out[k] = v.gather(1, g)
        else:
            out[k] = v
    out["present"] = out["present"] & (js >= 0)
    return out


def kd_losses(model, o, b, dev):
    """The kd recipe's losses on rows of 160 units or fewer (losses cuts them); the teacher sees the enemy tokens it
    was trained on (the first MAX_ETOKENS) and, with BARAI_GROUPS, gives each class group its joint group's force."""
    et = b.get("etok")
    em = b.get("emask")
    if et is not None:
        et, em = et[:, :MAX_ETOKENS], em[:, :MAX_ETOKENS]
    with torch.no_grad():
        t = TEACHER(b["grid"], b["scal"], b["tok"], b["mask"], et, em)
    out = {}
    m = (b["mask"] & b["lossmask"]).float()
    out["k_act"] = _bce(o["act"], t["act"], m)
    pu = (torch.sigmoid(t["act"].float()) + 0.1) * m
    out["k_kind"] = _kl(o["kind"][m > 0], t["kind"][m > 0], pu[m > 0])
    out["k_cell"] = _kl(o["cells"][m > 0], t["cells"][m > 0], pu[m > 0])
    tc = t["cells"].argmax(-1)
    with torch.no_grad():
        toff = TEACHER.offset_at(t["h"], t["u64"], tc)
    off = model.offset_at(o["h"], o["u64"], tc)
    out["k_off"] = ((off.float() - toff.float()).abs().sum(-1) * pu).sum() / pu.sum().clamp(min=1e-6)
    if "force" in b:
        fs = model.forces(o["h"], o["u64"], b["force"], g=model.glayer_inputs(o, b))
        with torch.no_grad():
            if GROUPS and "joint" in b:
                ft = TEACHER.forces(t["h"], t["u64"], b["joint"], g=TEACHER.glayer_inputs(t, b))
                nfs = fs["present"].shape[1]
                js = torch.full((len(b["force"]), nfs), -1, dtype=torch.long, device=b["force"].device)
                um = b["force"] >= 0
                rr = torch.arange(len(b["force"]), device=um.device)[:, None].expand_as(b["force"])
                js[rr[um], b["force"][um]] = b["joint"][um]
                ft = _per_joint(ft, js)
            else:
                ft = TEACHER.forces(t["h"], t["u64"], b["force"], g=TEACHER.glayer_inputs(t, b))
        fm = (b["f_mask"][:, :ft["present"].shape[1]] & ft["present"]).float()
        tp = torch.sigmoid(ft["act"].float())
        if "f_attn_t" in b:   # design (j): the teacher's click odds divided by the force's no-click weight, rows at 1
            tp = attn_shift(tp, b["f_attn_t"][:, :fm.shape[1]].float())
        out["k_f_act"] = _bce_p(fs["act"], tp, fm)
        pf = (tp + 0.1) * fm
        sel = fm > 0
        if sel.any():
            out["k_f_kind"] = _kl(fs["kind"][sel], ft["kind"][sel], pf[sel])
            out["k_f_cell"] = _kl(fs["cells"][sel], ft["cells"][sel], pf[sel])
            out["k_f_goal"] = 0.3 * _kl(fs["goal"][sel], ft["goal"][sel])
            top = ft["cells"].float().topk(16, -1).indices
            jt, js = ft["judge"].float().gather(2, top), fs["judge"].float().gather(2, top)
            out["k_f_judge"] = 0.3 * F.smooth_l1_loss(js[sel], jt[sel])
            out["k_f_spread"] = _bce(fs["spread"], ft["spread"], pf)
            out["k_f_shape"] = (((fs["shape"].float() - ft["shape"].float()) ** 2).sum(-1) * pf).sum() / pf.sum()
            fc = ft["cells"].argmax(-1)
            with torch.no_grad():
                tfo = TEACHER.offset_at(ft["fh"], t["u64"], fc)
            fo_ = model.offset_at(fs["fh"], o["u64"], fc)
            out["k_f_off"] = ((fo_.float() - tfo.float()).abs().sum(-1) * pf).sum() / pf.sum()
        inf = ((b["force"] >= 0) & b["mask"]).float()
        out["k_f_member"] = _bce(fs["member"], ft["member"], inf)
    return out


def force_losses(model, o, b, wr, dev):
    """The force heads (his 11-20, one order per group): click or not on every force (quiet steps up-weighted like the
    unit act head); for clicked forces the kind, place, offset, point-or-line and the line's shape, weighted by the
    click's rating; the 60-s hindsight goal on every force that has one."""
    fo = model.forces(o["h"], o["u64"], b["force"], nf=b["f_mask"].shape[1], g=model.glayer_inputs(o, b))
    z = torch.zeros((), device=dev)
    fm = (b["f_mask"] & fo["present"]).float()
    wa = b["w_act"][:, None]
    fa = fm * b["f_attn"] if "f_attn" in b else fm   # design (j): a no-click weighted by the attention it could have had
    out = {"f_act": (F.binary_cross_entropy_with_logits(fo["act"], b["f_click"], reduction="none") * fa * wr * wa).sum()
           / (fa * wa).sum().clamp(min=1e-6)}
    # a synthetic click (data._wake_idle: own games, parked idle) teaches the click head only: it has no place
    clicked = (b["f_click"] > 0) & (fm > 0) & (b["f_cell"] >= 0)
    if clicked.any():
        w = (b["f_w"] * wr)[clicked]
        ws = w.sum().clamp(min=1e-6)
        out["f_kind"] = (F.cross_entropy(fo["kind"][clicked], b["f_kind"][clicked].clamp(min=0), reduction="none") * w).sum() / ws
        out["f_cell"] = (F.cross_entropy(fo["cells"][clicked], b["f_cell"][clicked].clamp(min=0), reduction="none") * w).sum() / ws
        off = model.offset_at(fo["fh"], o["u64"], b["f_cell"])[clicked]
        out["f_off"] = ((off - b["f_off"][clicked]).abs().sum(-1) * w).sum() / ws
        out["f_spread"] = (F.binary_cross_entropy_with_logits(fo["spread"][clicked], b["f_spread"][clicked], reduction="none") * w).sum() / ws
        line = clicked & (b["f_spread"] > 0)
        out["f_shape"] = (((fo["shape"][line] - b["f_shape"][line]) ** 2).sum(-1) * (b["f_w"] * wr)[line]).sum() \
            / (b["f_w"] * wr)[line].sum().clamp(min=1e-6) if line.any() else z
        # his 11-20, "penalize such a position hard": a clicked force whose order rated clearly bad (score under -1,
        # e.g. a minute or more parked idle) also pushes its place down, not only out of the copying
        if "f_neg" in b:
            neg = clicked & (b["f_neg"] > 0)
            if neg.any():
                pc = torch.softmax(fo["cells"][neg].float(), -1).gather(1, b["f_cell"][neg].clamp(min=0)[:, None])[:, 0]
                out["f_unlike"] = (-torch.log((1 - pc).clamp(min=1e-4)) * b["f_neg"][neg]).sum() / ws
            else:
                out["f_unlike"] = z
    else:
        out.update(f_kind=z, f_cell=z, f_off=z, f_spread=z, f_shape=z, f_unlike=z)
    # which members the click took (his 11-22: players split a force in a fight), weighted by the click's rating
    if "f_member" in b and (b["f_member"] >= 0).any():
        lab = b["f_member"] >= 0
        fw = torch.gather(b["f_w"] * wr, 1, b["force"].clamp(min=0))
        mw = fw[lab]
        out["f_member"] = (F.binary_cross_entropy_with_logits(fo["member"][lab].float(), b["f_member"][lab],
                                                              reduction="none") * mw).sum() / mw.sum().clamp(min=1e-6)
    else:
        out["f_member"] = z
    # the move judge learns the rating of the place each real click chose (synthetic clicks carry no rating: f_raw 0)
    if "f_raw" in b:
        jl = (b["f_click"] > 0) & (fm > 0) & (b["f_cell"] >= 0) & (b["f_raw"] != 0)
        if jl.any():
            jp = fo["judge"].float().gather(2, b["f_cell"].clamp(min=0)[..., None])[..., 0]
            out["f_judge"] = 0.3 * F.smooth_l1_loss(jp[jl], b["f_raw"][jl].clamp(-3, 3))
        else:
            out["f_judge"] = z
    hasg = (b["f_goal"] >= 0) & (fm > 0)
    # 0.3: the goal is an aid, and its 4,096-cell CE on every force was the largest term (11-20 review)
    out["f_goal"] = 0.3 * F.cross_entropy(fo["goal"][hasg], b["f_goal"][hasg]) if hasg.any() else z
    hasa = (b["f_alive"] >= 0) & (fm > 0)
    out["f_alive"] = 0.3 * F.binary_cross_entropy_with_logits(fo["alive"][hasa], b["f_alive"][hasa]) if hasa.any() else z
    return out


def outcome_loss(fo, b):
    """The outcome head (design (g)2): Huber between the predicted [trade, territory, extractors] of the action each
    force took (its clicked cell, keep, or no order) and what followed; unknown measures, unlabelled forces (f_mask)
    left out; weighted by the force's metal."""
    nf = fo["present"].shape[1]
    k, v, w = b["o_kind"][:, :nf], b["o_val"][:, :nf], b["o_w"][:, :nf]
    ocell = b["o_cell"][:, :nf]
    cell = ocell.clamp(min=0)
    pc = torch.gather(fo["o_cells"], 3, cell[:, :, None, None].expand(-1, -1, 3, 1))[..., 0]
    pred = torch.where((k == 0)[..., None], pc, torch.where((k == 1)[..., None], fo["o_alt"][:, :, 0], fo["o_alt"][:, :, 1]))
    ok = (k >= 0) & fo["present"] & b["f_mask"][:, :nf] & ((k != 0) | (ocell >= 0))
    m = torch.isfinite(v) & ok[..., None]
    if not m.any():
        return torch.zeros((), device=v.device)
    # each force weighted by its metal (o_w, capped at 1): a lone cheap unit trading nothing counts little
    wm = w[..., None].expand_as(v)[m]
    return (F.smooth_l1_loss(pred[m], v[m], reduction="none") * wm).sum() / wm.sum().clamp(min=1e-6)




@torch.no_grad()
def force_eval(model, o, bd, b, st):
    """Held-out force measures: the click rate per force-step (players, weighted for quiet-step sampling, vs the
    model's mean chance); for clicked forces, how far the model's best place is from the player's click target
    against just staying at the force's centre; the same for the 60-s goal; point-or-line accuracy."""
    fo = model.forces(o["h"], o["u64"], bd["force"], nf=b["f_mask"].shape[1], g=model.glayer_inputs(o, bd))
    fm = (b["f_mask"] & fo["present"].cpu()).numpy()
    wa = np.broadcast_to(b["w_act"].numpy()[:, None], fm.shape)
    pc = torch.sigmoid(fo["act"]).cpu().numpy()
    cl = b["f_click"].numpy()
    st.setdefault("f_rate_player", []).append(float((cl * wa)[fm].sum() / max(wa[fm].sum(), 1e-6)))
    st.setdefault("f_rate_model", []).append(float((pc * wa)[fm].sum() / max(wa[fm].sum(), 1e-6)))
    mapx = b["scal"].numpy()[:, 3] * 16000
    mapz = b["scal"].numpy()[:, 4] * 16000
    tok, force = b["tok"].numpy(), b["force"].numpy()
    best = fo["cells"].argmax(-1).cpu().numpy()
    bestg = fo["goal"].argmax(-1).cpu().numpy()
    spr = (fo["spread"] > 0).cpu().numpy()
    if "f_member" in b:
        # which members a click took: the model's accuracy against taking every member (the old play)
        lab = b["f_member"].numpy()
        pm = (fo["member"] > 0).cpu().numpy()
        ok = lab >= 0
        if ok.any():
            st.setdefault("f_member_acc", []).append(float((pm[ok] == (lab[ok] > 0)).mean()))
            st.setdefault("f_member_all", []).append(float((lab[ok] > 0).mean()))
            # 11-24: in contact the model's clicks carry ~3 units against players' ~8; the head's mean chance per labelled
            # member against the share players took
            pmem = torch.sigmoid(fo["member"].float()).cpu().numpy()
            st.setdefault("f_member_pmean", []).append(float(pmem[ok].mean()))
            if "f_contact" in b:
                # members of in-contact forces: units the model would take per click vs the player's click
                fc = np.take_along_axis(b["f_contact"].numpy(), np.clip(b["force"].numpy(), 0, None), 1) > 0
                okc = ok & fc & (b["force"].numpy() >= 0)
                if okc.any():
                    st.setdefault("f_member_p_contact", []).append(float(pmem[okc].mean()))
                    st.setdefault("f_member_lab_contact", []).append(float((lab[okc] > 0).mean()))
    if "f_raw" in b:
        # his 11-24 "what not to do": the model's log-chance of the player's kind and place, on clicks rated better
        # than the side's other orders vs worse; the gap (better minus worse) is what rating-aware training should widen
        clk = (b["f_click"] > 0) & (b["f_cell"] >= 0) & b["f_mask"]
        raw = b["f_raw"]
        lk = torch.log_softmax(fo["kind"].float(), -1).gather(2, bd["f_kind"].clamp(min=0)[..., None])[..., 0].cpu()
        lc = torch.log_softmax(fo["cells"].float(), -1).gather(2, bd["f_cell"].clamp(min=0)[..., None])[..., 0].cpu()
        pk = torch.softmax(fo["kind"].float(), -1).cpu()
        if clk.any():
            st.setdefault("f_p_fight", []).extend((pk[..., 2] + pk[..., 3])[clk].tolist())
            st.setdefault("f_fight_label", []).extend(((bd["f_kind"].cpu() == 2) | (bd["f_kind"].cpu() == 3))[clk].float().tolist())
        jsel = clk & (raw != 0)
        if jsel.any():
            jp = fo["judge"].float().gather(2, bd["f_cell"].clamp(min=0)[..., None])[..., 0].cpu()
            st.setdefault("_judge_p", []).extend(jp[jsel].tolist())
            st.setdefault("_judge_t", []).extend(raw[jsel].clamp(-3, 3).tolist())
        for name, sel in (("good", clk & (raw > 0.25)), ("bad", clk & (raw < -0.25))):
            if sel.any():
                st.setdefault("f_lk_" + name, []).extend(lk[sel].tolist())
                st.setdefault("f_lc_" + name, []).extend(lc[sel].tolist())
    for i in range(fm.shape[0]):
        sx, sz = mapx[i] / G, mapz[i] / G
        for k in np.where(fm[i])[0]:
            mem = force[i] == k
            if not mem.any():
                continue
            cx, cz = tok[i, mem, 10].mean() * mapx[i], tok[i, mem, 11].mean() * mapz[i]
            for lab, pred, key in ((b["f_cell"][i, k].item(), best[i, k], "cell"), (b["f_goal"][i, k].item(), bestg[i, k], "goal")):
                if lab < 0 or (key == "cell" and cl[i, k] <= 0):
                    continue
                lx, lz = (lab % G + .5) * sx, (lab // G + .5) * sz
                px, pz = (pred % G + .5) * sx, (pred // G + .5) * sz
                st.setdefault("d_f_%s_model" % key, []).append(float(np.hypot(px - lx, pz - lz)))
                st.setdefault("d_f_%s_stay" % key, []).append(float(np.hypot(cx - lx, cz - lz)))
            if cl[i, k] > 0:
                st.setdefault("f_spread_acc", []).append(float(spr[i, k] == (b["f_spread"][i, k].item() > 0)))
            lab = b["f_cell"][i, k].item()
            if cl[i, k] > 0 and lab >= 0 and "f_contact" in b and b["f_contact"][i, k].item() > 0:
                # 11-24 kite: an in-contact click that steps back (its target 100+ farther from the nearest enemy than
                # the force stands); the model's best cell judged the same way
                ev = np.argwhere(b["grid"][i, 7].numpy() > 0)
                if len(ev):
                    ex_ = (ev[:, 1] + .5) * sx
                    ez_ = (ev[:, 0] + .5) * sz
                    e0 = int(np.argmin((ex_ - cx) ** 2 + (ez_ - cz) ** 2))
                    d0 = math.hypot(ex_[e0] - cx, ez_[e0] - cz)
                    back = lambda c: math.hypot(ex_[e0] - (c % G + .5) * sx, ez_[e0] - (c // G + .5) * sz) > d0 + 100
                    lb, pb = back(lab), back(int(best[i, k]))
                    st.setdefault("f_back_player", []).append(float(lb))
                    st.setdefault("f_back_model", []).append(float(pb))
                    if lb:
                        st.setdefault("f_back_recall", []).append(float(pb))


def value_eval(p, t):
    """Held-out: per horizon, the share of the label's variance the value head explains (1 - MSE / variance; 0 is no
    better than the mean), trades and map share; the result's accuracy against always guessing the more common one."""
    nh = (t.shape[1] - 1) // 2
    out = {}
    for j in range(t.shape[1] - 1):
        ok = ~np.isnan(t[:, j])
        if ok.sum() < 20:
            continue
        pj = p[ok, j] / (10.0 if j >= nh else 1.0)
        var = float(np.var(t[ok, j]))
        out["v_r2_%s%d" % ("trade" if j < nh else "share", VALUE_H[j % nh])] = \
            round(1 - float(np.mean((pj - t[ok, j]) ** 2)) / max(var, 1e-9), 3)
    ok = ~np.isnan(t[:, -1])
    if ok.sum() >= 20:
        out["v_result_acc"] = round(float(np.mean((p[ok, -1] > 0) == (t[ok, -1] > 0.5))), 3)
        out["v_result_base"] = round(float(max(t[ok, -1].mean(), 1 - t[ok, -1].mean())), 3)
    return out


@torch.no_grad()
def evaluate(model, games, dev, n_games=40, per_game=40, only=None):
    """only: {path: teams}, to score only those teams' orders (the rules sides of own games)."""
    model.eval()
    rng = random.Random(1)
    import data as data_
    data_._block_rng = np.random.default_rng(1)   # the sampled block limit, the same at every eval
    reveal_rng = random.Random(11) if os.environ.get("BARAI_EVAL_REVEAL") == "1" else None
    games = games[:]
    rng.shuffle(games)
    acts, preds, kinds_t, kinds_p = [], [], [], []
    d_model, d_keep, d_enemy, d_order = [], [], [], []
    fwd_model, fwd_player = [], []
    resp_hit = []  # per player order aimed at an enemy near our buildings: did the model aim there too
    resp_p, p_new, p_keep = [], [], []  # the model's chance of a new order then; on ordered / unordered units
    contact_p, contact_l, contact_w = [], [], []
    early_m, early_k, late_m, late_k = [], [], [], []  # place error, model / keep-or-stand, before / from minute 18
    retreat_hit, retreat_p, retreat_mass, stay_mass, back_axis = [], [], [], [], {}
    spot_player, spot_model, spot_mass_yes, spot_mass_no = [], [], [], []
    f_stats = {}
    v_pred, v_true = [], []
    b_rows, e2_rows, att_rows = [], [], []
    for path in games[:n_games]:
        if HIS_GAME.is_set():  # a held-out pass pauses too, between games
            while his_game():
                time.sleep(30)
        g = Game(path, rng=np.random.default_rng(7))
        if not g.examples:
            continue
        pool = g.examples if only is None else [e for e in g.examples if e[0] in only.get(path, ())]
        exs = [g.example(t, f) for t, f in rng.sample(pool, min(per_game, len(pool)))]
        exs = [e for e in exs if len(e["tok"])]
        if not exs:
            continue
        if reveal_rng is not None:
            # BARAI_EVAL_REVEAL=1: as serve's rounds show the state (a random share of units marked as decided, the
            # same draws for every model); the shown units are scored no more than the loss scores them
            exs = [reveal(e, reveal_rng) for e in exs]
        b = collate(exs)
        if os.environ.get("BARAI_EVAL_SKILL"):
            # ask the model to play at one skill (data.py's skill scalars), as serve --skill does
            b["scal"][:, 8], b["scal"][:, 9] = 1.0, float(os.environ["BARAI_EVAL_SKILL"]) / 50
        bd = {k: tuple(t.to(dev) for t in v) if isinstance(v, tuple) else v.to(dev) for k, v in b.items()}
        o = model(bd["grid"], bd["scal"], bd["tok"], bd["mask"], bd.get("etok"), bd.get("emask"), pack=bd.get("pack"))
        if "force" in bd:
            force_eval(model, o, bd, b, f_stats)
        if "v_t" in b:
            v_pred.append(o["value"].float().cpu().numpy())
            v_true.append(b["v_t"].numpy())
        if "b_eco" in b and "b_eco" in o:
            bl, bt, bg = o["b_eco"].float().cpu().numpy(), b["b_eco"].numpy(), b["grid"].numpy()
            b_rows.extend((bl[i], bt[i], bg[i]) for i in range(len(bl)))
        if "e2" in b and "e2" in o:
            e2_rows.append((o["e2"].float().cpu().numpy(), b["e2"].numpy()))
        if "att" in b and "att" in o:
            att_rows.append((o["att"].float().cpu().numpy(), b["att"].numpy()))
        msk = (b["mask"] & b["lossmask"]).numpy() if reveal_rng is not None else b["mask"].numpy()
        acts.append(b["act"].numpy()[msk])
        pact = torch.sigmoid(o["act"]).cpu().numpy()
        preds.append(pact[msk])
        p_new.extend(pact[msk & (b["act"].numpy() > 0)].tolist())
        p_keep.extend(pact[msk & (b["act"].numpy() == 0)].tolist())
        if "etok" in b:
            # in contact as serve's --unit-contact reads it: a visible enemy army unit within 600
            et, em, tk_ = b["etok"].numpy(), b["emask"].numpy(), b["tok"].numpy()
            for i in range(len(tk_)):
                ae = em[i] & (et[i, :, STAT_F + 3] > 0) & (et[i, :, STAT_F + 13] > 0) & (et[i, :, STAT_F + 15] <= 0)
                if not ae.any():
                    continue
                d2 = ((tk_[i, :, 10:11] - et[i, ae, STAT_F + 8][None]) * g.mapx) ** 2 + \
                     ((tk_[i, :, 11:12] - et[i, ae, STAT_F + 9][None]) * g.mapz) ** 2
                c_ = msk[i] & (d2.min(1) <= 600.0 ** 2)
                contact_p.extend(pact[i][c_].tolist())
                contact_l.extend(b["act"].numpy()[i][c_].tolist())
                contact_w.extend([float(b["w_act"][i])] * int(c_.sum()))
        new = (b["act"].numpy() > 0) & msk
        if not new.any():
            continue
        kinds_t.append(b["kind"].numpy()[new])
        kinds_p.append(o["kind"].argmax(-1).cpu().numpy()[new])
        cell = o["cells"].argmax(-1)
        off = model.offset_at(o["h"], o["u64"], cell).cpu().numpy()
        cell = cell.cpu().numpy()
        tok = b["tok"].numpy()
        grid = b["grid"].numpy()
        axes, threats, back_axis, far_spots, far_cells = {}, {}, {}, {}, {}
        for i, j in zip(*np.where(new)):
            sx, sz = g.mapx / G, g.mapz / G
            if i not in axes:
                axes[i] = base_axis(grid[i], sx, sz, g.mapx, g.mapz)
                # threat cells (11-19 overnight, raid answers): enemy units in sight within 1,200 of a building of ours
                foe = np.argwhere(grid[i][7] > 0)
                ours = np.argwhere((grid[i][3] > 0) | (grid[i][24] > 0))
                if len(foe) and len(ours):
                    d2 = (((foe[:, None, :] - ours[None, :, :]) * np.array([sz, sx])) ** 2).sum(-1).min(1)
                    threats[i] = (foe[d2 <= 1200 ** 2] + 0.5) * np.array([sz, sx])
                else:
                    threats[i] = np.zeros((0, 2))
            tc = int(b["tcell"][i, j])
            tx = (tc % G + float(b["toff"][i, j, 0])) * sx
            tz = (tc // G + float(b["toff"][i, j, 1])) * sz
            px = (cell[i, j] % G + off[i, j, 0]) * sx
            pz = (cell[i, j] // G + off[i, j, 1]) * sz
            ux, uz = tok[i, j, 10] * g.mapx, tok[i, j, 11] * g.mapz
            if tok[i, j, 21] > 0:
                kx, kz = ux + tok[i, j, 22] * 2000, uz + tok[i, j, 23] * 2000
            else:
                kx, kz = ux, uz
            ev = np.argwhere(np.expm1(grid[i, 7]) > 0)
            if len(ev):
                cz_, cx_ = ev[np.argmin(((ev[:, 1] + .5) * sx - ux) ** 2 + ((ev[:, 0] + .5) * sz - uz) ** 2)]
                ex_, ez_ = (cx_ + .5) * sx, (cz_ + .5) * sz
            else:
                ex_, ez_ = kx, kz
            d_model.append(math.hypot(px - tx, pz - tz))
            d_keep.append(math.hypot(kx - tx, kz - tz))
            d_enemy.append(math.hypot(ex_ - tx, ez_ - tz))
            d_order.append(math.hypot(ux - tx, uz - tz))
            late = float(b["scal"][i, 0]) * 30 >= 18  # the first scalar is game minutes / 30
            (late_m if late else early_m).append(d_model[-1])
            (late_k if late else early_k).append(d_keep[-1])
            fwd_model.append(axes[i](px, pz))
            # retreats out of fights (his 11-19: "we kept engaging when we probably should have stopped"): the player
            # sent the unit back by 0.1+ of the way while enemy weapons reached its cell
            cxu = int(min(max(tok[i, j, 10] * G, 0), G - 1))
            czu = int(min(max(tok[i, j, 11] * G, 0), G - 1))
            fu = axes[i](ux, uz)
            if grid[i][11][czu, cxu] > 0:
                # the probability the model puts behind the unit (cells 0.1+ back toward our buildings)
                if i not in back_axis:
                    zz, xx = np.mgrid[0:G, 0:G]
                    back_axis[i] = axes[i]((xx + .5) * sx, (zz + .5) * sz).ravel()
                probs = torch.softmax(o["cells"][i, j].float(), -1).cpu().numpy()
                mass = float(probs[back_axis[i] < fu - 0.1].sum())
                if axes[i](tx, tz) < fu - 0.1:
                    retreat_hit.append(axes[i](px, pz) < fu - 0.1)
                    retreat_p.append(float(pact[i, j]))
                    retreat_mass.append(mass)
                else:
                    stay_mass.append(mass)
            fwd_player.append(axes[i](tx, tz))
            # metal spots past the middle (his 11-19, raid points): players' targets there vs the model's, and the
            # probability the model puts within 500 of one
            if i not in far_spots:
                sp = np.argwhere(grid[i][1] > 0)
                sp = (sp + 0.5) * np.array([sz, sx])
                sp = sp[np.array([axes[i](c[1], c[0]) > 0.5 for c in sp], bool)] if len(sp) else sp
                far_spots[i] = sp
                zz, xx = np.mgrid[0:G, 0:G]
                cc = np.stack([(zz.ravel() + .5) * sz, (xx.ravel() + .5) * sx], 1)
                far_cells[i] = (((cc[:, None, :] - sp[None, :, :]) ** 2).sum(-1).min(1) <= 500 ** 2) if len(sp) \
                    else np.zeros(G * G, bool)
            sp = far_spots[i]
            if len(sp):
                at = lambda x_, z_: bool((((sp[:, 1] - x_) ** 2 + (sp[:, 0] - z_) ** 2) <= 500 ** 2).any())
                spot_player.append(at(tx, tz))
                spot_model.append(at(px, pz))
                sm = float(torch.softmax(o["cells"][i, j].float(), -1).cpu().numpy()[far_cells[i]].sum())
                (spot_mass_yes if spot_player[-1] else spot_mass_no).append(sm)
            th = threats[i]
            if len(th):
                near = lambda x_, z_: bool((((th[:, 1] - x_) ** 2 + (th[:, 0] - z_) ** 2) <= 600 ** 2).any())
                if near(tx, tz):
                    resp_hit.append(near(px, pz))
                    resp_p.append(float(pact[i, j]))
    model.train()
    a, p = np.concatenate(acts), np.clip(np.concatenate(preds), 1e-6, 1 - 1e-6)
    base = a.mean()
    ll = -np.mean(a * np.log(p) + (1 - a) * np.log(1 - p))
    ll0 = -np.mean(a * np.log(base) + (1 - a) * np.log(1 - base))
    kt, kp = np.concatenate(kinds_t), np.concatenate(kinds_p)
    med = lambda v: float(np.median(v)) if v else float("nan")
    fs = {k: round(float(np.median(v)), 3) if k.startswith("d_") else round(float(np.mean(v)), 4)
          for k, v in f_stats.items() if v and not k.startswith("_")}
    if len(f_stats.get("_judge_p", [])) > 20:
        jp, jt = np.array(f_stats["_judge_p"]), np.array(f_stats["_judge_t"])
        fs["judge_r"] = round(float(np.corrcoef(jp, jt)[0, 1]), 4)
        good, bad = jp[jt > 0.25][:4000], jp[jt < -0.25][:4000]
        if len(good) and len(bad):
            # chance a better-rated click is judged above a worse-rated one (0.5 = no skill)
            fs["judge_auc"] = round(float((good[:, None] > bad[None, :]).mean()), 4)
        fs["judge_n"] = len(jp)
    for h in ("lk", "lc"):
        if "f_%s_good" % h in fs and "f_%s_bad" % h in fs:
            fs["f_%s_gap" % h] = round(fs["f_%s_good" % h] - fs["f_%s_bad" % h], 4)
    if v_pred:
        fs.update(value_eval(np.concatenate(v_pred), np.concatenate(v_true)))
    if b_rows:
        fs.update(belief_eval(b_rows))
    if e2_rows:
        p, t = np.concatenate([r[0] for r in e2_rows]), np.concatenate([r[1] for r in e2_rows])
        for j, name in ((0, "e2_rate_r2"), (1, "e2_spend_r2")):
            ok = ~np.isnan(t[:, j])
            if ok.sum() > 2:
                mu, sd = E2_SCALE[j]
                y = (t[ok, j] - mu) / sd
                fs[name] = round(float(1 - np.mean((p[ok, j] - y) ** 2) / max(np.var(y), 1e-9)), 4)
        ok = t[:, 2] >= 0
        if ok.any():
            lg = p[ok, 2:] - p[ok, 2:].max(1, keepdims=True)
            lp = lg - np.log(np.exp(lg).sum(1, keepdims=True))
            fs["e2_next_ll"] = round(float(-lp[np.arange(ok.sum()), t[ok, 2].astype(int)].mean()), 4)
    if att_rows:
        # held-out logloss of the attack-commitment head, and of the base rate (the probe and the ceiling are the bar)
        p, t = np.concatenate([r[0] for r in att_rows]), np.concatenate([r[1] for r in att_rows])
        for j, h in ((0, 60), (1, 120)):
            ok = ~np.isnan(t[:, j])
            if ok.sum() > 10:
                y, q = t[ok, j], np.clip(1 / (1 + np.exp(-p[ok, j])), 1e-6, 1 - 1e-6)
                r = np.clip(y.mean(), 1e-6, 1 - 1e-6)
                fs["att%d_ll" % h] = round(float(-(y * np.log(q) + (1 - y) * np.log(1 - q)).mean()), 4)
                fs["att%d_ll_base" % h] = round(float(-(y * np.log(r) + (1 - y) * np.log(1 - r)).mean()), 4)
                fs["att%d_rate" % h] = round(float(y.mean()), 3)
        for j, name in ((2, "contact120"), (3, "lost120")):
            if t.shape[1] > j:
                ok = ~np.isnan(t[:, j])
                if ok.sum() > 10:
                    y, q = t[ok, j], p[ok, j]
                    fs["%s_r2" % name] = round(float(1 - ((y - q) ** 2).sum() / max(((y - y.mean()) ** 2).sum(), 1e-9)), 4)
    return {**fs, "tokens": len(a), "new_rate": round(float(base), 4), "act_logloss": round(float(ll), 4),
            "act_logloss_base": round(float(ll0), 4), "kind_acc": round(float((kt == kp).mean()), 3),
            "kind_acc_always_move": round(float((kt == 1).mean()), 3), "orders": len(d_model),
            "dist_model": round(med(d_model)), "dist_keep_or_stand": round(med(d_keep)),
            "dist_nearest_enemy": round(med(d_enemy)), "order_length": round(med(d_order)),
            "forward_model": round(med(fwd_model), 2), "forward_player": round(med(fwd_player), 2),
            "forward_model_q75": round(float(np.percentile(fwd_model, 75)), 2) if fwd_model else None,
            "forward_player_q75": round(float(np.percentile(fwd_player, 75)), 2) if fwd_player else None,
            # raids (his 11-19): of the players' orders past 0.7 of the way to their base, the share the model also
            # sends past 0.7; and how often each sends units that deep at all
            "deep_recall": round(float(np.mean([m > 0.7 for m, p in zip(fwd_model, fwd_player) if p > 0.7])), 3)
            if any(p > 0.7 for p in fwd_player) else None,
            "deep_model": round(float(np.mean(np.array(fwd_model) > 0.7)), 3) if fwd_model else None,
            "deep_player": round(float(np.mean(np.array(fwd_player) > 0.7)), 3) if fwd_player else None,
            "response_orders": len(resp_hit),
            "response_recall": round(float(np.mean(resp_hit)), 3) if resp_hit else None,
            "p_act_response": round(float(np.mean(resp_p)), 3) if resp_p else None,
            "p_act_ordered": round(float(np.mean(p_new)), 3) if p_new else None,
            "p_act_unordered": round(float(np.mean(p_keep)), 3) if p_keep else None,
            "contact_p_act": round(float(np.average(contact_p, weights=contact_w)), 4) if contact_p else None,
            "contact_act_rate": round(float(np.average(contact_l, weights=contact_w)), 4) if contact_l else None,
            "contact_n": len(contact_p),
            "dist_early": [len(early_m), round(med(early_m)), round(med(early_k))] if early_m else None,
            "dist_late": [len(late_m), round(med(late_m)), round(med(late_k))] if late_m else None,
            "retreat_orders": len(retreat_hit),
            # of ordered units under enemy weapons, the share the label sends back
            "retreat_share": round(len(retreat_hit) / max(len(retreat_hit) + len(stay_mass), 1), 3),
            "retreat_recall": round(float(np.mean(retreat_hit)), 3) if retreat_hit else None,
            "p_act_retreat": round(float(np.mean(retreat_p)), 3) if retreat_p else None,
            "retreat_mass": round(float(np.mean(retreat_mass)), 3) if retreat_mass else None,
            "far_spot_player": round(float(np.mean(spot_player)), 3) if spot_player else None,
            "far_spot_model": round(float(np.mean(spot_model)), 3) if spot_model else None,
            "far_spot_mass_when_player": round(float(np.mean(spot_mass_yes)), 3) if spot_mass_yes else None,
            "far_spot_mass_when_not": round(float(np.mean(spot_mass_no)), 3) if spot_mass_no else None,
            "retreat_mass_when_not": round(float(np.mean(stay_mass)), 3) if stay_mass else None}


def main(a):
    def opt(name, default):
        return a[a.index(name) + 1] if name in a else default
    roots = [a[i + 1] for i, x in enumerate(a) if x == "--roots"] or ROOTS
    games = find_games(roots)
    train = [g for g in games if not held_out(g)]
    test = [g for g in games if held_out(g)] or train[:2]
    dev = opt("--device", "cuda" if torch.cuda.is_available() else ("mps" if torch.backends.mps.is_available() else "cpu"))
    print("games: %d train, %d held out; device %s" % (len(train), len(test), dev), flush=True)
    if "--seed" in a:
        torch.manual_seed(int(opt("--seed", "0")))
    model = ArmyNet(*arch_of(opt("--init", "") or opt("--eval-only", ""))).to(dev)
    if "--teacher" in a and "--eval-only" not in a:
        global TEACHER, LABEL_W
        LABEL_W = float(opt("--label-w", "0.1"))
        TEACHER = load_widened(ArmyNet(*arch_of(opt("--teacher", ""))).to(dev), opt("--teacher", ""), dev).eval()
        for p_ in TEACHER.parameters():
            p_.requires_grad_(False)
        print("kd: teacher %s (unblocked, states of 160 units or fewer), label weight %g" % (
            opt("--teacher", ""), LABEL_W), flush=True)
    if "--eval-only" in a:
        load_widened(model, opt("--eval-only", ""), dev)
        print(evaluate(model, games if "--eval-all" in a else test, dev, per_game=int(opt("--per-game", "40"))))
        return 0
    steps = int(opt("--steps", "20000"))
    out = Path(opt("--out", str(REPO / "runtime" / "armynet" / time.strftime("%Y%m%d-%H%M"))))
    out.mkdir(parents=True, exist_ok=True)
    # --resume: continue this --out run from its last checkpoint (train-state.pt: step, optimizer, schedule, written
    # beside every model-<step>.pt), so a crash costs at most one save interval
    resumed = torch.load(out / "train-state.pt", map_location=dev, weights_only=False) if "--resume" in a else None
    if resumed is not None:
        model.load_state_dict(torch.load(out / ("model-%06d.pt" % resumed["step"]), map_location=dev))
        print("resumed from %s at step %d" % (out / ("model-%06d.pt" % resumed["step"]), resumed["step"]), flush=True)
    elif "--init" in a:
        load_widened(model, opt("--init", ""), dev, log=lambda s: print(s, flush=True))
    if getattr(model, "hist_tok", None) is not None:
        # HT standardises the history block with runtime/armynet/hist-norm.json (hist_norm.py); without it the
        # buffers stay 0 / 1 and the run would train on unscaled inputs
        if float(model.hist_sd[:-1].sub(1).abs().sum()) == 0:
            raise SystemExit("HT: runtime/armynet/hist-norm.json not loaded (model.HIST_NORM); run hist_norm.py")
        print("HT: %d history tokens, standardised (sd %.3f-%.3f)" % (
            len(model.hist_tok), float(model.hist_sd[:-1].min()), float(model.hist_sd[:-1].max())), flush=True)
    save_every = int(opt("--save-every", "0"))
    start = int(opt("--start-step", "0"))  # a continued run keeps its place on the rate's decay
    dl = torch.utils.data.DataLoader(Stream(train, roots=roots if "--refresh" in a else None, augment="--mirror" in a, late="--late" in a,
                                            rounds="--rounds" in a, own=[g for g in find_games(opt("--own", "").split(",")) if not held_out(g)] if "--own" in a else (),
                                            own_share=float(opt("--own-share", "0.25")),
                                            eco_share=float(opt("--eco-share", "0")),
                                            seed=int(opt("--seed", "0")) + (resumed["step"] if resumed else 0),
                                            fixed="--seed" in a),
                                     batch_size=int(opt("--batch", "32")), collate_fn=functools.partial(collate, numpy=True),
                                     num_workers=int(opt("--workers", "4")), persistent_workers=int(opt("--workers", "4")) > 0)
    contact_it, contact_share = None, float(opt("--contact-share", "0.0"))
    if "--contact" in a:
        # roadmap item 3 (11-27): the rules army's in-contact orders teach the unit heads only (contact_data.py);
        # every other head keeps learning from player batches
        from contact_data import ContactExamples, held_out_contact, sets_games
        cg = sets_games(opt("--contact", "").split(","))
        ctrain = [x for x in cg if not held_out_contact(x[0])]
        print("contact games: %d train, %d held out; share %.2f" % (len(ctrain), len(cg) - len(ctrain), contact_share),
              flush=True)
        contact_it = iter(torch.utils.data.DataLoader(
            ContactExamples(ctrain), batch_size=int(opt("--batch", "32")), collate_fn=functools.partial(collate, numpy=True),
            num_workers=int(opt("--contact-workers", "2")), persistent_workers=int(opt("--contact-workers", "2")) > 0))
    crng = random.Random(7)
    import yield_guard
    his_game_flag = HIS_GAME
    yield_guard.start(on_game=his_game_flag.set)
    hide_p, hrng = float(opt("--hide", "0")), np.random.default_rng(11)
    global E2_W
    E2_W = float(opt("--e2-w", str(E2_W)))
    eval_every = int(opt("--eval-every", "2000"))
    # --learn-only: these parameter prefixes learn at the full rate, the rest at --rest-lr times it, 0 = frozen
    learn = tuple(filter(None, opt("--learn-only", "").split(",")))
    lr0 = float(opt("--lr", "3e-4"))  # the peak rate (OneCycle) or the held one before decay (--constant-lr)
    groups = [{"params": list(model.parameters()), "lr": lr0}]
    if learn:
        rest_lr = float(opt("--rest-lr", "0"))
        named = list(model.named_parameters())
        groups = [{"params": [p_ for k, p_ in named if k.startswith(learn)], "lr": lr0}]
        rest = [p_ for k, p_ in named if not k.startswith(learn)]
        for p_ in rest:
            p_.requires_grad_(rest_lr > 0)
        if rest_lr > 0:
            groups.append({"params": rest, "lr": lr0 * rest_lr})
        print("learning %d tensors (%d weights) at the full rate, %d at x%g" % (
            len(groups[0]["params"]), sum(p_.numel() for p_ in groups[0]["params"]), len(rest), rest_lr), flush=True)
    optim = torch.optim.AdamW(groups, lr=lr0, weight_decay=0.01)
    if "--constant-lr" in a:  # an open-ended run: warm up, then decay as 1/sqrt(steps) past 5000
        # (11-19: at a held 2e-4 the held-out place error drifted 668 -> 680 -> 701 over 30k steps)
        sched = torch.optim.lr_scheduler.LambdaLR(
            optim, lambda s: min(1.0, (s + 1) / 500) * 0.67 / math.sqrt(max(1.0, (s + start) / 5000.0)))
    else:
        sched = torch.optim.lr_scheduler.OneCycleLR(optim, [g["lr"] for g in groups], total_steps=steps, pct_start=0.05)
    step0 = 0
    if resumed is not None:
        optim.load_state_dict(resumed["optim"])
        sched.load_state_dict(resumed["sched"])
        step0 = resumed["step"]
    t0, agg = time.time(), {}
    # heads new to a checkpoint learn alone first: their early errors would otherwise reach the trained trunk (11-20:
    # 30 steps of fresh force heads raised the unit act loss 0.06 -> 0.23)
    fresh_steps = int(opt("--fresh-steps", "0"))
    fresh = [p_ for k, p_ in model.named_parameters() if k.startswith(tuple(opt("--fresh-prefix", "f_").split(",")))]
    if getattr(model, "g_layer", None) is not None:
        # review 12-05 of the group layer: settings that would leave it unlearned without a word
        if not any(p_.requires_grad for k, p_ in model.named_parameters() if k.startswith("g_")):
            raise SystemExit("BARAI_GLAYER: --learn-only freezes the group layer (g_in, g_layer, g_out); add g_ to it")
        if fresh_steps and "g_" not in opt("--fresh-prefix", "f_").split(","):
            raise SystemExit("BARAI_GLAYER: a warm-up (--fresh-steps) needs --fresh-prefix f_,g_")
        if hide_p > 0:
            raise SystemExit("BARAI_GLAYER: no --hide (the front input reads the side's units directly, around it)")
        if model.outcome_detach or int(os.environ.get("BARAI_OUTCOME_WARMUP", "0") or 0):
            print("BARAI_GLAYER: the outcome head reads fh detached, so the outcome loss does not teach the group layer "
                  "while detached", flush=True)
    # workers hand back numpy arrays: on Windows a batch of ~30 tensors through the worker queue cost more than
    # building it (6 workers: 1.9 batches/s as tensors, 3.3 as arrays)
    warm = int(os.environ.get("BARAI_OUTCOME_WARMUP", "0"))   # the outcome head reads the trunk detached this long
    # --accum A: each step sums the gradients of A batches (the Mac: batch 16 x 2); --empty-cache-every N: release the
    # allocator's cache every N steps (MPS)
    accum = max(int(opt("--accum", "1")), 1)
    ec_every = int(opt("--empty-cache-every", "0"))
    has_grad = False
    for mstep, b in enumerate(dl, 1):
        step = step0 + (mstep - 1) // accum + 1
        first, last_m = (mstep - 1) % accum == 0, mstep % accum == 0
        if warm and getattr(model, "o_q", None) is not None:
            if model.outcome_detach != (step <= warm):
                print("outcome head %s at step %d" % ("detached" if step <= warm else "through the trunk", step), flush=True)
            model.outcome_detach = step <= warm
        if contact_it is not None and crng.random() < contact_share:
            b = next(contact_it)   # this step learns from the rules army in contact instead of the player batch
            b = {k: tuple(torch.from_numpy(t) for t in v) if isinstance(v, tuple) else torch.from_numpy(v) for k, v in b.items()}
            loss, parts = losses(model, b, dev)
            parts = {"c_" + k: v for k, v in parts.items()}
        else:
            b = {k: tuple(torch.from_numpy(t) for t in v) if isinstance(v, tuple) else torch.from_numpy(v) for k, v in b.items()}
            if hide_p > 0:
                b = hide_inputs(b, hide_p, hrng)
            loss, parts = losses(model, b, dev)
        if first:
            optim.zero_grad()
            has_grad = False
        if loss.requires_grad:   # else nothing to learn in this batch (AI seats only, none with an outcome label)
            (loss / accum).backward()
            has_grad = True
        if last_m and has_grad:
            if step <= fresh_steps:
                keep = {id(p_) for p_ in fresh}
                for p_ in model.parameters():
                    if id(p_) not in keep:
                        p_.grad = None
            gn = torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
            if NAN_HUNT and (not NAN_HUNT_STEPS or step <= NAN_HUNT_STEPS) and not (torch.isfinite(loss) and torch.isfinite(gn)):
                nan_report(step, loss, gn, parts, b, model, out)
                return 1
            optim.step()
        if last_m:
            sched.step()
        for k, v in parts.items():
            agg[k] = agg.get(k, 0) + v / accum
        if not last_m:
            continue
        if ec_every and step % ec_every == 0:
            if dev == "mps":
                torch.mps.empty_cache()
            elif dev == "cuda":
                torch.cuda.empty_cache()
        if his_game_flag.is_set():  # set within 10 s of his game starting (yield_guard)
            print("his game is running: paused at step %d" % step, flush=True)
            while his_game():
                time.sleep(30)
            his_game_flag.clear()
            print("his game is over: resumed", flush=True)
        if step % 200 == 0:
            gpu = (" gpu_peak_gb %.2f" % (torch.cuda.max_memory_allocated() / 2 ** 30)) if dev == "cuda" else ""
            print("step %d %.0fs " % (step, time.time() - t0) + " ".join("%s %.3f" % (k, v / 200) for k, v in agg.items())
                  + gpu, flush=True)
            agg = {}
        if step % eval_every == 0 or step == steps:
            save_atomic(model.state_dict(), out / "model.pt")
            print("eval", evaluate(model, test, dev), flush=True)
        if save_every and step % save_every == 0:
            save_atomic(model.state_dict(), out / ("model-%06d.pt" % step))
            save_atomic({"step": step, "optim": optim.state_dict(), "sched": sched.state_dict()}, out / "train-state.pt")
            print("checkpoint", step, flush=True)
        if step >= steps:
            break
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
