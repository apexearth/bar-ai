"""CPU checks for the 12-04 review of the group-model training path (runtime/armynet/group-model-review-1.md). Each
prints PASS or FAIL with its numbers.

    BARAI_BLOCKS=1 BARAI_OUTCOME=1 BARAI_BAL=1 BARAI_ABSENT=1 BARAI_BLOCK_MIN=48 [BARAI_GROUPS=1] \\
        python tools/armynet/review_checks.py --s1 <s1.pt> --g2 <g2.pt> --game <new npz> --old <npz built before 12-04>
        [--own <an own game npz>]
"""
import json
import math
import os
import sys
import tempfile
from pathlib import Path

import numpy as np
import torch

import data
import train
from data import G, Game, collate, mirror
from model import ArmyNet, arch_of, load_widened

RES = []


def report(name, ok, detail):
    RES.append(ok)
    print("%s  %s: %s" % ("PASS" if ok else "FAIL", name, detail), flush=True)


def tens(b):
    return {k: tuple(torch.as_tensor(t) for t in v) if isinstance(v, tuple) else torch.as_tensor(v) for k, v in b.items()}


def examples(g, teams, n):
    picks = [(t, f) for t, f in g.examples if t in teams]
    out = []
    for t, f in picks[::max(1, len(picks) // (3 * n))]:
        e = g.example(t, f)
        if e is not None and len(e["tok"]) and e["f_click"].any():
            out.append(e)
        if len(out) >= n:
            break
    return out


def check_mirror(exs):
    """Blocker 1: o_cell follows f_cell under every flip; the other o_ arrays do not move."""
    bad = 0
    for e in exs:
        for fx, fz in ((1, 0), (0, 1), (1, 1)):
            m = mirror(e, fx, fz)
            bad += int(not np.array_equal(m["o_cell"], np.where(e["o_cell"] >= 0, m["f_cell"], -1)))
            bad += sum(int(not np.array_equal(m[k], e[k], equal_nan=True)) for k in ("o_kind", "o_val", "o_w", "o_contact"))
            back = mirror(m, fx, fz)
            bad += int(not np.array_equal(back["o_cell"], e["o_cell"]))
    report("mirror flips o_cell with f_cell", bad == 0, "%d examples x 3 flips, %d mismatches" % (len(exs), bad))


def check_ai_seats(g, model, s1):
    """Blocker 2: AI seats are sampled, read their own orders, carry oo, and add nothing but the outcome loss."""
    ai = list(g.ai_seats)
    hum = sorted({t for t, _ in g.examples} - set(ai))
    if not ai:
        report("AI seats sampled", False, "no AI seat in %s" % g.path.name)
        return
    ae, he = examples(g, ai, 6), examples(g, hum, 6)
    clicked = sum(int((e["o_kind"] == 0).sum()) for e in ae)
    report("AI seats sampled with their own clicks", bool(ae) and clicked > 0 and all(bool(e["oo"]) for e in ae)
           and not any(bool(e["oo"]) for e in he),
           "seats %s (%s); %d AI examples with %d clicked forces; human examples oo=False" % (
               ai, ",".join(sorted(set(g.ai_seats.values()))), len(ae), clicked))
    b = tens(collate(he + ae))
    n_ai = len(ae)
    rng = np.random.default_rng(5)
    for teacher in (None, s1):
        train.TEACHER = teacher
        torch.manual_seed(0)   # the same dropout draws in both calls
        tot, logs = train.losses(model, b, "cpu")
        base = tot.item() - train.OUT_W * logs.get("o_out", 0.0)
        b2 = {k: (v.clone() if torch.is_tensor(v) else v) for k, v in b.items()}
        rows = slice(len(he), len(he) + n_ai)
        for k in ("grid", "tok", "etok", "scal"):
            b2[k][rows] = torch.as_tensor(rng.normal(size=b2[k][rows].shape), dtype=b2[k].dtype)
        for k in ("act", "toff", "f_click", "f_member", "w_rating", "f_w"):
            b2[k][rows] = torch.as_tensor(rng.random(b2[k][rows].shape), dtype=b2[k].dtype)
        for k in ("kind", "tcell", "f_kind", "f_cell"):
            b2[k][rows] = torch.where(b2[k][rows] >= 0, (b2[k][rows] + 3) % (G * G if "cell" in k else 2), b2[k][rows])
        torch.manual_seed(0)
        tot2, logs2 = train.losses(model, b2, "cpu")
        other = tot2.item() - train.OUT_W * logs2.get("o_out", 0.0)
        report("AI rows add nothing but the outcome loss (%s)" % ("kd" if teacher is not None else "labels"),
               abs(base - other) < 1e-5 and abs(logs["o_out"] - logs2["o_out"]) > 1e-6,
               "imitation%s part %.6f vs %.6f with the AI rows' inputs and labels scrambled; outcome %.4f vs %.4f" % (
                   "+kd" if teacher is not None else "", base, other, logs["o_out"], logs2["o_out"]))
    train.TEACHER = None


def check_absent_forces(g, model):
    """12-05 (Mac crash, train.py force_losses): a batch whose highest forces have no member in the unit tensor."""
    hum = sorted({t for t, _ in g.examples} - set(g.ai_seats))
    b = tens(collate(examples(g, hum, 6)))
    width = b["f_mask"].shape[1]
    top = int(b["force"].max().item())
    b["force"] = torch.where(b["force"] >= top - 1, torch.full_like(b["force"], -1), b["force"])
    try:
        train.TEACHER = None
        tot, logs = train.losses(model, b, "cpu")
        ok, why = bool(torch.isfinite(tot)), "loss %.4f" % tot.item()
    except Exception as e:
        ok, why = False, repr(e)[:160]
    report("forces with every member absent", ok, "f_mask width %d, members of forces >= %d dropped; %s" % (
        width, top - 1, why))


def check_real_loop(g, s1_path, teacher, steps=50):
    """12-05 (Fable, after the Mac's all-nan losses): the training step itself (losses, backward, clip, AdamW) for
    `steps` steps with kd on, the outcome head through the trunk, cycling a mixed batch, one with no outcome labels
    and one of AI seats only. Every loss, gradient norm and parameter must stay finite; a batch with nothing to learn
    must not stop the loop."""
    hum = sorted({t for t, _ in g.examples} - set(g.ai_seats))
    mixed = tens(collate(examples(g, hum, 4) + examples(g, list(g.ai_seats), 2)))
    nolab = tens(collate(examples(g, hum, 4)))
    nolab["o_val"] = torch.full_like(nolab["o_val"], float("nan"))
    ai = tens(collate(examples(g, list(g.ai_seats), 4))) if g.ai_seats else None
    kinds = [("mixed", mixed), ("no outcome labels", nolab)] + ([("AI seats only", ai)] if ai is not None else [])
    if ai is not None:
        ai0 = dict(ai, o_val=torch.full_like(ai["o_val"], float("nan")))
        kinds.append(("AI seats only, no outcome labels", ai0))
    net = load_widened(ArmyNet(*arch_of(s1_path)), s1_path, "cpu", log=lambda s: None).train()
    net.outcome_detach = False
    opt = torch.optim.AdamW(net.parameters(), lr=4.5e-4)
    train.TEACHER = teacher
    bad, skipped = [], {k: 0 for k, _ in kinds}
    try:
        for step in range(steps):
            name, b = kinds[step % len(kinds)]
            loss, parts = train.losses(net, b, "cpu")
            opt.zero_grad()
            if not loss.requires_grad:
                skipped[name] += 1
                continue
            loss.backward()
            gn = torch.nn.utils.clip_grad_norm_(net.parameters(), 1.0)
            opt.step()
            nonfin = [k for k, v in parts.items() if not math.isfinite(float(v))]
            if not torch.isfinite(loss) or not torch.isfinite(gn) or nonfin:
                bad.append("step %d %s: loss %.4g, grad %.4g, parts %s" % (step, name, float(loss), float(gn), nonfin))
                break
        pbad = [n for n, p_ in net.named_parameters() if not torch.isfinite(p_).all()]
        why = "; ".join(bad) or ("parameters not finite: %s" % pbad[:3] if pbad else "")
    except Exception as e:
        why = "%s at step %d (%s)" % (repr(e)[:160], step, name)
    train.TEACHER = None
    report("%d real training steps: %s" % (steps, ", ".join(k for k, _ in kinds)), not why,
           why or "every loss, gradient and parameter finite; steps with nothing to learn: %s" % skipped)


def check_own_game(path):
    """12-05: an own game (both seats AI, ALL_TEAMS, idle forces given a synthetic click) builds examples whose
    forces carry outcome labels; the first own example under BARAI_OUTCOME had crashed on a click with no target."""
    try:
        g = Game(path, neg_share=0.0)
        exs = [g.example(t, f) for t, f in g.examples[::max(1, len(g.examples) // 40)]]
        exs = [e for e in exs if e is not None]
        lab = sum(bool(np.isfinite(e["o_val"]).any()) for e in exs)
        ok, why = bool(exs) and lab > len(exs) // 2, "%d examples sampled, %d with outcome labels; end %s" % (
            len(exs), lab, g.end_reason)
    except Exception as e:
        ok, why = False, repr(e)[:160]
    report("own game examples with outcome labels", ok, why)


def check_refusal(old):
    """Blocker 3, option (b): a game the frozen builder did not make keeps its imitation rows under BARAI_OUTCOME but
    gives no outcome label (every o_val NaN), and is counted."""
    g = Game(old, neg_share=0.0)
    exs = examples(g, {t for t, _ in g.examples}, 6)
    labelled = sum(int(np.isfinite(e["o_val"]).sum()) for e in exs)
    report("old game: imitation rows, no outcome label", bool(exs) and labelled == 0 and g.no_outcome is not None
           and not g.ai_seats and str(g.path) in data.REFUSED,
           "%s: %s; %d examples drawn, %d finite outcome values, AI seats %d" % (
               g.path.name, g.no_outcome, len(exs), labelled, len(g.ai_seats)))


def check_place(g):
    """Item 4: place_outcome at a human click's target agrees with the builder's near and eco_near at 60 s."""
    hj = 2
    d = g.decisions
    # the builder measures a click group once, at its first order's target, and gives every order of it that value
    _, first = np.unique(d[:, 7], return_index=True)
    idx = first[np.isfinite(g.outcome[first, hj, 4])][::max(1, len(first) // 400)]
    dt = de = 0
    for i in idx:
        t, f, x, z = int(d[i, 2]), int(d[i, 0]), float(d[i, 5]), float(d[i, 6])
        terr, eco = g.place_outcome(g.ally_of[t], f, x, z, 60)
        dt += int(abs(terr - g.outcome[i, hj, 4]) > 1e-5)
        de += int(abs(eco - g.outcome[i, hj, 5]) > 1e-3)
    report("place_outcome = builder near / eco_near", dt == 0 and de <= len(idx) // 50,
           "%d clicks: territory differs %d, extractors differ %d (death position: last sample vs the K line)" % (
               len(idx), dt, de))


def check_trade_index(g):
    """Item 12: the per-unit index gives the per-window scan's numbers."""
    th, kl = g.trade_hits[np.argsort(g.trade_hits[:, 0], kind="stable")], g.kills[np.argsort(g.kills[:, 0], kind="stable")]
    rng = np.random.default_rng(3)
    worst = 0.0
    uids = np.unique(g.uid)
    for _ in range(200):
        mem = set(rng.choice(uids, size=int(rng.integers(1, 40)), replace=False).tolist())
        f = int(rng.integers(0, int(g.frames.max()) - 1800))
        end = f + 1800
        lo, hi = np.searchsorted(th[:, 0], [f, end], "right")
        w = th[lo:hi]
        ref = (w[np.isin(w[:, 1], list(mem)), 3].sum(), w[np.isin(w[:, 2], list(mem)), 3].sum())
        lo, hi = np.searchsorted(kl[:, 0], [f, end], "right")
        kw = kl[lo:hi]
        ref = ref + (kw[np.isin(kw[:, 1], list(mem)), 4].sum(),)
        got = g._group_trade_scaled(mem, f, end)
        worst = max(worst, max(abs(a - b) for a, b in zip(ref, got)))
    report("trade index = scan", worst < 1e-6, "200 random groups and windows, largest difference %.2e" % worst)


def check_one_block(s1_path, g):
    """Item 9: with trained (random) link layers, a state of one block is still the unblocked model bit for bit."""
    torch.manual_seed(0)
    net = load_widened(ArmyNet(*arch_of(s1_path)), s1_path, "cpu", log=lambda s: None).eval()
    for mod in (net.blk, net.blk_out):
        for p_ in mod.parameters():
            torch.nn.init.normal_(p_, std=0.1)
    keep_min, data.BLOCK_MIN = data.BLOCK_MIN, 0   # the play limit (160), so every state here is one block
    try:
        exs = [e for e in (g.example(t, f) for t, f in g.examples[::max(1, len(g.examples) // 60)])
               if e is not None and 0 < len(e["tok"]) <= 160][:24]
    finally:
        data.BLOCK_MIN = keep_min
    zero = load_widened(ArmyNet(*arch_of(s1_path)), s1_path, "cpu", log=lambda s: None).eval()
    worst = pad = 0.0
    for e in exs:
        b = tens(collate([e]))
        args = (b["grid"], b["scal"], b["tok"], b["mask"], b["etok"], b["emask"])
        with torch.no_grad():
            a, c, z0 = net(*args)["h"], net(*args, pack=b["pack"])["h"], zero(*args, pack=b["pack"])["h"]
        worst = max(worst, float((c - z0).abs().max()))
        pad = max(pad, float((a - c).abs().max()))
    report("one block takes no link", worst == 0.0,
           "%d states of 160 or fewer: random link layers vs zero ones, largest difference %g (blocked vs unblocked "
           "%.1e, the 160-wide padding's rounding)" % (len(exs), worst, pad))


def check_switches(s1_path):
    """Item 13: switches are saved beside a checkpoint; a mismatch is refused, a widening is allowed."""
    with tempfile.TemporaryDirectory() as d:
        p = Path(d) / "m.pt"
        net = ArmyNet(*arch_of(s1_path))
        train.save_atomic(net.state_dict(), p)
        side = json.loads(Path(str(p) + ".switches.json").read_text())
        ok1 = side == data.switches()
        keep = os.environ.get("BARAI_BAL", "")
        os.environ["BARAI_BAL"] = ""
        try:
            load_widened(ArmyNet(*arch_of(s1_path)), p, "cpu", log=lambda s: None)
            refused = False
        except ValueError:
            refused = True
        finally:
            os.environ["BARAI_BAL"] = keep
        side["BARAI_HIST"] = ""
        Path(str(p) + ".switches.json").write_text(json.dumps(side))
        try:
            load_widened(net, p, "cpu", log=lambda s: None)
            allowed = True
        except ValueError:
            allowed = False
    report("switches saved and checked", ok1 and refused and allowed,
           "saved %s; BAL off refused %s; same switches loaded %s" % (ok1, refused, allowed))


def glayer_examples(g, n):
    keep, data.GLAYER = data.GLAYER, True
    try:
        exs = [(t, f, e) for t, f, e in ((t, f, g.example(t, f)) for t, f in g.examples[::max(1, len(g.examples) // (3 * n))])
               if e is not None and len(e["tok"]) and "front" in e][:n]
    finally:
        data.GLAYER = keep
    return exs


def check_front_mirror(g):
    """Design (i): the front inputs computed on the mirrored map equal data.mirror's flip of them (one flip reverses
    the order along the front and the force's place on it, a half turn keeps both), and a flip twice is the original."""
    import front
    exs = glayer_examples(g, 24)
    bad = worst = 0.0
    known = 0
    for t, f, e in exs:
        x = e["tok"][:, 10] * g.mapx
        z = e["tok"][:, 11] * g.mapz
        p = front.parts(g, t, f, x, z, e["force"], len(e["f_click"]))
        base = front.from_parts(p, g.mapx, g.mapz)
        known += int(base["front"][-1] > 0)
        same = np.allclose(base["front"], e["front"], atol=1e-5) and np.allclose(base["f_front"], e["f_front"], atol=1e-5)
        bad += int(not same)
        for fx, fz in ((1, 0), (0, 1), (1, 1)):
            want = front.from_parts(front.mirror_parts(p, g.mapx, g.mapz, fx, fz), g.mapx, g.mapz)
            m = mirror(e, fx, fz)
            d = max(float(np.abs(m["front"] - want["front"]).max()), float(np.abs(m["f_front"] - want["f_front"]).max()))
            worst = max(worst, d)
            bad += int(d > 1e-3)
            back = mirror(m, fx, fz)
            bad += int(not (np.array_equal(back["front"], e["front"]) and np.array_equal(back["f_front"], e["f_front"])))
    # review 12-05: the sign where the front runs along the normal, alone and in whole synthetic fronts
    rng = np.random.default_rng(5)
    mxz = 8192.0
    flips = ((1, 0), (0, 1), (1, 1))
    def fl(v, fx, fz, point):
        v = np.array(v, float)
        if fx:
            v[0] = (mxz - v[0]) if point else -v[0]
        if fz:
            v[1] = (mxz - v[1]) if point else -v[1]
        return v
    obad = 0
    for _ in range(200):
        a = rng.uniform(0, 2 * np.pi)
        n = np.array([np.cos(a), np.sin(a)])
        b_ = a + rng.uniform(-0.09, 0.09) + (np.pi if rng.random() < 0.5 else 0)
        L = np.array([np.cos(b_), np.sin(b_)])
        o, c = rng.uniform(0, mxz, 2), rng.uniform(0, mxz, 2)
        r0 = front.orient(L, n, o, c)
        for fx, fz in flips:
            r1 = front.orient(fl(L, fx, fz, False), fl(n, fx, fz, False), fl(o, fx, fz, True), fl(c, fx, fz, True))
            want = (1 if fx and fz else -1) * fl(r0, fx, fz, False)   # one flip reverses, a half turn keeps
            obad += int(not np.allclose(r1, want))
    def blob(cx, cz, k, metal):
        return (cx + 16 * rng.integers(-16, 16, k).astype(float), cz + 16 * rng.integers(-16, 16, k).astype(float),
                np.full(k, float(metal)))
    def cat(*bs):
        return tuple(np.concatenate([b[i] for b in bs]) for i in range(3))
    cases = []
    for case in range(40):
        if case < 10:
            # crossed quadrants on a tall map (4096 x 16384): ours heavy at bottom-left and light at top-right, theirs
            # heavy at top-left and light at bottom-right. Our centroid and theirs share an x (0.8 x 1024 + 0.2 x 3072
            # both), so the normal runs straight up the map; the front is a cross whose upright (between the left and
            # right quadrants, 16,384 long, kept upright because both rows shift it the same way) outweighs its
            # crossbar (4,096), so its principal axis is upright too: front along the normal, |sin| near 0
            mx_, mz_ = 4096.0, 16384.0
            own_b = cat(blob(1024, 4096, 8, 1600), blob(3072, 12288, 8, 100))
            foe_b = cat(blob(1024, 12288, 8, 1600), blob(3072, 4096, 8, 100))
        else:
            mx_, mz_ = mxz, mxz
            k1, k2 = rng.integers(3, 30, 2)
            own_b = (16 * rng.integers(0, 256, k1).astype(float), 16 * rng.integers(0, 512, k1).astype(float), rng.uniform(50, 3000, k1))
            foe_b = (16 * rng.integers(256, 512, k2).astype(float), 16 * rng.integers(0, 512, k2).astype(float), rng.uniform(50, 3000, k2))
        arm = lambda k: (rng.uniform(0, mx_, k), rng.uniform(0, mz_, k), rng.uniform(50, 2000, k))
        cases.append(({"own_b": own_b, "foe_b": foe_b, "own_a": arm(12), "ally_a": arm(8), "foe_a": arm(10), "hint": None,
                       "cx": rng.uniform(0, mx_, 6), "cz": rng.uniform(0, mz_, 6), "has": np.ones(6, bool)}, mx_, mz_))
    # the built fronts at the played PAR, then the same fronts with the along-the-normal rule taking every one of them
    # (PAR above 1), so the rule runs through frame() and from_parts() on fronts of every shape
    sbad, along = {}, {}
    keep_par = front.PAR
    try:
        for par in (keep_par, 1.01):
            front.PAR = par
            sbad[par] = along[par] = 0
            for p, mx_, mz_ in cases:
                fr0 = front.frame(p["own_b"], p["foe_b"], mx_, mz_)
                along[par] += int(fr0["known"] and abs(float(np.dot(fr0["L"], [-fr0["n"][1], fr0["n"][0]]))) < par)
                base = front.from_parts(p, mx_, mz_)
                for fx, fz in flips:
                    want = front.from_parts(front.mirror_parts(p, mx_, mz_, fx, fz), mx_, mz_)
                    got = front.mirror(base["front"], base["f_front"], fx, fz)
                    sbad[par] += int(not (np.allclose(got[0], want["front"], atol=1e-5)
                                          and np.allclose(got[1], want["f_front"], atol=1e-5)))
    finally:
        front.PAR = keep_par
    report("front sign along the normal", obad == 0 and sum(sbad.values()) == 0 and along[keep_par] > 0,
           "orient alone: 200 axes within 0.09 rad of the normal x 3 flips, %d wrong; 40 built fronts x 3 flips: %d "
           "mismatches, %d on the along rule (10 built for it); the rule taking every front: %d mismatches (%d on it)" % (
               obad, sbad[keep_par], along[keep_par], sbad[1.01], along[1.01]))
    report("front input mirrors with the map", len(exs) > 0 and bad == 0,
           "%d examples (%d with a front found) x 3 flips, map %dx%d (exact only on whole 256 cells), %d mismatches, "
           "largest difference %.2g" % (len(exs), known, g.mapx, g.mapz, bad, worst))


def check_glayer_start(s1_path, g):
    """Design (i): with the group layer added and its out-projection at zero, every force head is s1's exactly
    (fh' = fh at step 0); with the out-projection drawn at random, the heads move and stay finite (the layer is wired)."""
    exs = [e for _, _, e in glayer_examples(g, 16)]
    arch = arch_of(s1_path)
    quiet = lambda s: None
    ref = load_widened(ArmyNet(*arch, glayer=False), s1_path, "cpu", log=quiet).eval()
    net = load_widened(ArmyNet(*arch, glayer=True), s1_path, "cpu", log=quiet).eval()
    net.load_state_dict(ref.state_dict(), strict=False)   # layers new to s1 (blk, o_q, o_alt) drawn once, shared
    zero = float(net.g_out.weight.abs().max()) == 0.0 and float(net.g_out.bias.abs().max()) == 0.0
    worst = 0.0
    for e in exs:
        b = tens(collate([e]))
        args = (b["grid"], b["scal"], b["tok"], b["mask"], b["etok"], b["emask"])
        pk = b.get("pack") if data.BLOCKS else None
        with torch.no_grad():
            o0, o1 = ref(*args, pack=pk), net(*args, pack=pk)
            f0 = ref.forces(o0["h"], o0["u64"], b["force"])
            f1 = net.forces(o1["h"], o1["u64"], b["force"], g=net.glayer_inputs(o1, b))
        worst = max([worst] + [float((f0[k].float() - f1[k].float()).abs().max()) for k in f0 if k != "present"])
    torch.manual_seed(0)
    torch.nn.init.normal_(net.g_out.weight, std=0.1)
    moved, finite = 0.0, True
    for e in exs:
        b = tens(collate([e]))
        args = (b["grid"], b["scal"], b["tok"], b["mask"], b["etok"], b["emask"])
        with torch.no_grad():
            o1 = net(*args, pack=b.get("pack") if data.BLOCKS else None)
            f1 = net.forces(o1["h"], o1["u64"], b["force"], g=net.glayer_inputs(o1, b))
            o0 = ref(*args, pack=b.get("pack") if data.BLOCKS else None)
            f0 = ref.forces(o0["h"], o0["u64"], b["force"])
        moved = max(moved, float((f0["act"] - f1["act"]).abs().max()))
        finite &= all(bool(torch.isfinite(v.float()).all()) for v in f1.values())
    report("group layer starts as s1", len(exs) > 0 and zero and worst == 0.0 and moved > 0 and finite,
           "%d states: out-projection zero %s, largest head difference %g; drawn at random, click logit moves %.3g, "
           "finite %s" % (len(exs), zero, worst, moved, finite))


def check_attn(g):
    """Design (j): on a human seat the clicked forces keep weight 1 and the unclicked ones get min(1, ATTN_N0 / forces),
    or under BARAI_ATTN_TABLE the near or far weight of the table's cell for the seat's force count and the minute;
    with many forces and one click the unclicked weight is under 1 (formula only); the weights survive every mirror;
    AI-seat rows stay 1."""
    keep, data.ATTN = data.ATTN, True
    try:
        exs = [(t, f, g.example(t, f)) for t, f in g.examples[::max(1, len(g.examples) // 400)]]
    finally:
        data.ATTN = keep
    exs = [(t, f, e) for t, f, e in exs if e is not None and len(e["tok"]) and "f_attn" in e]
    busy = bad = ai_rows = ai_bad = 0
    tab = data.ATTN_TABLE
    for t, f, e in exs:
        w, clk = e["f_attn"], e["f_click"] > 0
        n = len(np.unique(e["force"][e["force"] >= 0]))
        if g.is_ai.get(t):
            ai_rows += 1
            ai_bad += int(not np.all(w == 1))
            continue
        bad += int(not np.all(w[clk] == 1))
        if tab is None:
            bad += int(not np.allclose(w[~clk], min(1.0, data.ATTN_N0 / max(n, 1))))
        else:
            fb = max(int(np.searchsorted(tab["force_edges"], n, "right")) - 1, 0)
            mb = min(max(int(np.searchsorted(tab["minute_edges"], f / 1800.0, "right")) - 1, 0),
                     len(tab["minute_edges"]) - 1)
            cell = np.asarray(tab["w"][fb][min(mb, len(tab["w"][fb]) - 1)], np.float32)
            bad += int(not np.all(np.isin(w[~clk], cell)))
        if n >= 4 and clk.sum() == 1:
            busy += 1
            bad += int(tab is None and not np.all(w[~clk] < 1))
        for fx, fz in ((1, 0), (0, 1), (1, 1)):
            bad += int(not np.array_equal(mirror(e, fx, fz)["f_attn"], w))
    report("attention weight on unclicked forces", busy > 0 and bad == 0 and ai_rows > 0 and ai_bad == 0,
           "%d states, %d of them a human seat with 4+ forces and one click; %d mismatches; AI-seat rows %d, %d not "
           "all 1" % (len(exs), busy, bad, ai_rows, ai_bad))


def check_attn_kd(g):
    """Design (j) on the teacher (Fable 12-05): the force act kd is a per-force Bernoulli, so a no-click weight w on the
    label term moves its optimum from the click rate c to c / (c + w (1 - c)); the teacher's act target gets that shift
    with the force's no-click weight whether or not the player clicked it, and AI seats keep w = 1 (target unchanged).
    (1) a human seat with 17 forces, teacher p .01, w .09: target about .10; (2) the shifted target is where the kd
    term's gradient is zero; (3) it equals the label term's weighted optimum; (4) on the game's examples f_attn_t is the
    no-click weight on every force of a human seat, 1 on AI seats, and survives every mirror."""
    p, w = torch.tensor([0.01]), torch.tensor([0.09])
    t17 = float(train.attn_shift(p, w))
    s = torch.logit(train.attn_shift(p, w)).clone().requires_grad_(True)
    train._bce_p(s, train.attn_shift(p, w), torch.ones(1)).backward()
    grad0 = abs(float(s.grad))
    qs = torch.linspace(1e-4, 0.5, 200001)
    lab = -(0.01 * torch.log(qs) + 0.09 * 0.99 * torch.log(1 - qs))
    q_opt = float(qs[lab.argmin()])
    ai_same = bool(train.attn_shift(torch.tensor([0.3]), torch.tensor([1.0])) == torch.tensor([0.3]))
    keep, data.ATTN = data.ATTN, True
    try:
        exs = [(t, g.example(t, f)) for t, f in g.examples[::max(1, len(g.examples) // 400)]]
    finally:
        data.ATTN = keep
    exs = [(t, e) for t, e in exs if e is not None and len(e["tok"]) and "f_attn_t" in e]
    bad = human = ai_rows = 0
    for t, e in exs:
        wt = e["f_attn_t"]
        n = len(np.unique(e["force"][e["force"] >= 0]))
        if g.is_ai.get(t):
            ai_rows += 1
            bad += int(not np.all(wt == 1))
            continue
        human += 1
        bad += int(not np.allclose(wt, min(1.0, data.ATTN_N0 / max(n, 1))) if data.ATTN_TABLE is None else
                   not np.allclose(wt[e["f_click"] <= 0], e["f_attn"][e["f_click"] <= 0]))
        for fx, fz in ((1, 0), (0, 1), (1, 1)):
            bad += int(not np.array_equal(mirror(e, fx, fz)["f_attn_t"], wt))
    ok = abs(t17 - 0.1009) < 0.001 and grad0 < 1e-5 and abs(q_opt - t17) < 1e-4 and ai_same
    report("teacher act target shifted by the attention weight", ok and human > 0 and ai_rows > 0 and bad == 0,
           "p .01 w .09 -> %.4f, kd gradient there %.1e, label-term optimum %.4f, AI seat unchanged %s; %d human-seat and "
           "%d AI-seat states, %d mismatches (no-click weight on every force, mirrors)" % (
               t17, grad0, q_opt, ai_same, human, ai_rows, bad))


def check_commit_lossmem(s1_path, g):
    """Designs (k) and (l), under BARAI_COMMIT=1 BARAI_LOSSMEM=1: (1) anchor: s1 widened with the new planes gives s1's
    heads exactly at step 0; (2) mirror: the planes of a mirrored example are the mirrored planes; (3) commit: the plane
    holds exactly our team's finished armed mobile metal that has an order target; (4) loss memory is our side's only:
    the planes are empty when only the enemy's losses are kept, and carry our side's metal lost in each window."""
    if not (data.COMMIT and data.LOSSMEM):
        report("commit and loss-memory planes", False, "run with BARAI_COMMIT=1 BARAI_LOSSMEM=1")
        return
    import model as model_mod
    picks = g.examples[::max(1, len(g.examples) // 60)]
    exs = [(t, f, g.example(t, f)) for t, f in picks]
    exs = [(t, f, e) for t, f, e in exs if e is not None and len(e["tok"])]
    quiet = lambda s: None
    arch = arch_of(s1_path)
    keep = model_mod.CHANNELS
    model_mod.CHANNELS = data.COMMIT_C
    try:
        ref = load_widened(ArmyNet(*arch), s1_path, "cpu", log=quiet).eval()
    finally:
        model_mod.CHANNELS = keep
    net = load_widened(ArmyNet(*arch), s1_path, "cpu", log=quiet).eval()
    net.load_state_dict({k: v for k, v in ref.state_dict().items() if not k.startswith("bal_map")}, strict=False)
    worst, lit = 0.0, 0
    for _, _, e in exs[:12]:
        b = tens(collate([e]))
        lit += int(float(b["grid"][:, data.COMMIT_C:].abs().sum()) > 0)
        pk = b.get("pack") if data.BLOCKS else None
        with torch.no_grad():
            o0 = ref(b["grid"][:, :data.COMMIT_C], b["scal"], b["tok"], b["mask"], b["etok"], b["emask"], pack=pk)
            o1 = net(b["grid"], b["scal"], b["tok"], b["mask"], b["etok"], b["emask"], pack=pk)
        worst = max([worst] + [float((o0[k].float() - o1[k].float()).abs().max()) for k in o0
                               if torch.is_tensor(o0[k]) and o0[k].shape == o1[k].shape])
    report("commit/loss planes start as s1", worst == 0.0 and lit > 0,
           "%d states (%d with a new plane lit), largest output difference %g" % (min(len(exs), 12), lit, worst))
    bad = 0
    for _, _, e in exs[:10]:
        for fx, fz in ((1, 0), (0, 1), (1, 1)):
            m = mirror(e, fx, fz)["grid"][data.COMMIT_C:]
            ref_ = e["grid"][data.COMMIT_C:]
            ref_ = ref_[:, :, ::-1] if fx else ref_
            ref_ = ref_[:, ::-1, :] if fz else ref_
            bad += int(not np.allclose(m, ref_))
    report("commit/loss planes mirror", bad == 0, "%d examples x 3 flips, %d mismatches" % (min(len(exs), 10), bad))
    bad = 0
    for t, f, e in exs:
        idx = g.rows_at(f)
        u = g.units[idx]
        d = g.udef[idx]
        sel = ((g.uteam[idx] == t) & np.isin(g.ucls[idx], (3, 4)) & (u[:, 9] >= 1.0)
               & ((g.d_g[d] + g.d_a[d]) > 0) & (u[:, 12] >= 0))
        want = float(g.d_metal[d][sel].sum())
        got = float(np.expm1(e["grid"][data.COMMIT_C].astype(np.float64)).sum())
        bad += int(abs(got - want) > 1e-3 * max(want, 1.0) + 0.5)
    report("commit plane is our team's ordered armed metal", bad == 0, "%d states, %d mismatches" % (len(exs), bad))
    lr = g._loss_rows()
    bad = lit = 0
    for t, f, e in exs:
        ally = g.ally_of[t]
        for c_, s_ in enumerate(data.LOSS_S):
            q = lr[(lr[:, 0] > f - s_ * 30) & (lr[:, 0] <= f) & (lr[:, 1] == ally) & np.where(lr[:, 5] == t, lr[:, 6] > 0, lr[:, 7] > 0)]
            got = float(np.expm1(e["grid"][data.LOSS_C + c_].astype(np.float64)).sum())
            bad += int(abs(got - float(q[:, 4].sum())) > 1e-3 * max(float(q[:, 4].sum()), 1.0) + 0.5)
            lit += int(len(q) > 0)
    g._lossr = lr[lr[:, 1] != g.ally_of[exs[0][0]]] if exs else lr
    t0, f0 = exs[0][0], exs[0][1]
    for t, f, _ in exs:
        if g.ally_of[t] == g.ally_of[t0]:
            bad += int(float(np.abs(g.example(t, f)["grid"][data.LOSS_C:data.LOSS_C + 2]).sum()) != 0.0)
    g._lossr = lr
    report("loss planes hold our side's losses only", bad == 0 and lit > 0,
           "%d states x 2 windows, %d with losses, %d mismatches (incl. enemy-only rows giving a lit plane)" % (
               len(exs), lit, bad))
    check_loss_serve_form(g)


def check_loss_serve_form(g, teams=None):
    """(l), training equals serve by construction: the recording's states replayed through serve.track_losses, each
    side's first team as serve's own seat, give the same losses (frame, place, metal) as the rows the training
    planes read for that team: our own team's by the hit test, the allies' by the health test."""
    import serve
    cls_by_def = {d: int(g.d_cls[d]) for d in range(len(g.d_cls))}
    metal_by_def = {d: float(g.d_metal[d]) for d in range(len(g.d_metal))}
    ally_by_team = {int(t): int(a) for t, a in g.ally_of.items() if t >= 0}
    teams = teams or [min(t for t in ally_by_team if ally_by_team[t] == a) for a in sorted(set(ally_by_team.values()))]
    lr, uf, h = g._loss_rows(), np.unique(g.frames), g.hits
    miss = extra = n = n_al = 0
    for t in teams:
        a = ally_by_team[t]
        alive, got = {}, []
        for f in uf:
            lo, hi = np.searchsorted(g.frames, [f, f + 1])
            h0, h1 = np.searchsorted(h[:, 0], [f - 300, f], "right")
            tmp = []
            serve.track_losses(g.units[lo:hi], int(f), alive, tmp, [h[h0:h1]], ally_by_team, cls_by_def,
                               metal_by_def, [(t, t)])
            got += tmp
        want = lr[(lr[:, 1] == a) & np.where(lr[:, 5] == t, lr[:, 6] > 0, lr[:, 7] > 0)]
        key = lambda r: (int(r[0]), round(float(r[2]), 1), round(float(r[3]), 1), round(float(r[4]), 1))  # noqa: E731
        s_got = sorted(key(r) for r in got)
        s_want = sorted(key(r) for r in want)
        from collections import Counter
        cg, cw = Counter(s_got), Counter(s_want)
        miss += sum((cw - cg).values())
        extra += sum((cg - cw).values())
        for k_ in list((cg - cw).elements())[:4] + list((cw - cg).elements())[:4]:
            print("   loss row differs, team %d: frame %d x %.1f z %.1f metal %.1f (%s)" % ((t,) + k_ + ("serve only" if k_ in cg else "training only",)))
        n += len(s_want)
        n_al += int(((want[:, 5] != t)).sum())
    report("loss rows equal serve's rule", n > 0 and miss == 0 and extra == 0,
           "%d teams, %d losses in the training rows (%d of them allies', kept by the health test); %d not found by "
           "serve's replay, %d found only by it" % (
               len(teams), n, n_al, miss, extra))


def check_late_big():
    """Minor: --late and BIG_W weigh together (the picks' weights are their product)."""
    src = Path(train.__file__).read_text(encoding="utf-8")
    report("--late with BIG_W", "wl = [late_weight(f) if self.late else 1.0" in src, "weights multiplied")


def main(a):
    def opt(name):
        return a[a.index(name) + 1]
    g = Game(opt("--game"), neg_share=0.0)
    s1 = load_widened(ArmyNet(*arch_of(opt("--s1"))), opt("--s1"), "cpu", log=lambda s: None).eval()
    g2 = load_widened(ArmyNet(*arch_of(opt("--g2"))), opt("--g2"), "cpu", log=lambda s: None).eval()
    for p_ in list(s1.parameters()) + list(g2.parameters()):
        p_.requires_grad_(False)
    student = load_widened(ArmyNet(*arch_of(opt("--s1"))), opt("--s1"), "cpu", log=lambda s: None).train()
    hum = sorted({t for t, _ in g.examples} - set(g.ai_seats))
    print("game %s: %d examples, human seats %s, AI seats %s; groups %s" % (
        g.path.name, len(g.examples), hum, g.ai_seats, data.GROUPS), flush=True)
    check_mirror(examples(g, hum, 10) + examples(g, list(g.ai_seats), 6))
    check_ai_seats(g, student, g2)
    check_absent_forces(g, student)
    check_real_loop(g, opt("--s1"), g2)
    if "--own" in a:
        check_own_game(opt("--own"))
    check_refusal(opt("--old"))
    check_place(g)
    check_trade_index(g)
    check_one_block(opt("--s1"), g)
    check_switches(opt("--s1"))
    check_front_mirror(g)
    check_glayer_start(opt("--s1"), g)
    check_attn(g)
    check_attn_kd(g)
    if data.COMMIT or data.LOSSMEM:
        check_commit_lossmem(opt("--s1"), g)
    check_late_big()
    print("%d of %d PASS" % (sum(RES), len(RES)))
    return 0 if all(RES) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
