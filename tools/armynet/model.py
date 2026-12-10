"""The army model: the side's map grid and its units in, per unit keep-or-new-order, kind and place out."""
import json
from pathlib import Path

import torch
import torch.nn as nn
import torch.nn.functional as F

from data import BAL_C, BASE_CHANNELS, BASE_SCALARS, BLOCKS, CHANNELS, E2, E2_NEXT, ECO_END, E_TOKEN_F, G, GLAYER, HIST_GROUPS, HIST_S, HIST_TOK, N_ATT, N_KIND, OUTCOME, OUTCOME_DETACH, SCALARS, STAT_F, TOKEN_F, VALUE_H, switches
from front import NF_FORCE, NF_SIDE

# HT: each history input's mean and spread over training states (hist_norm.py); the model keeps them as buffers, so a
# checkpoint carries the numbers it was trained with
HIST_NORM = Path(__file__).resolve().parents[2] / "runtime" / "armynet" / "hist-norm.json"


def load_widened(model, path, dev, log=print):
    """Load a checkpoint into a model that may have more inputs than it did (map layers into the first
    convolution, unit features into the first unit layer): the old weights kept, the new inputs' weights zero, so
    it plays exactly as before until those inputs are learned."""
    side = Path(str(path) + ".switches.json")
    if side.exists():
        # review 12-04 (item 13): a switch the checkpoint was trained with must be the same now; one it had off may be
        # on now (its new inputs and layers start at zero or fresh, as for any widening)
        then, now = json.loads(side.read_text()), switches()
        bad = {k: (v, now.get(k, "")) for k, v in then.items() if v and now.get(k, "") != v}
        if bad:
            raise ValueError("checkpoint %s was trained with switches %s; set them as they were" % (path, bad))
        new = [k for k, v in then.items() if not v and now.get(k)]
        if new:
            log("init: switches on that the checkpoint had off: %s" % ", ".join(new))
    state = torch.load(path, map_location=dev)
    own = model.state_dict()
    for k, v in state.items():
        if k in own and v.dim() in (2, 4) and own[k].shape[1] > v.shape[1] and own[k].shape[0] == v.shape[0]:
            pad = torch.zeros_like(own[k])
            pad[:, :v.shape[1]] = v
            state[k] = pad
            log("init: %s widened %d -> %d inputs" % (k, v.shape[1], own[k].shape[1]))
    missing = [k for k in own if k not in state]
    if missing:
        log("init: %d new parameters start fresh (%s)" % (len(missing), ", ".join(sorted({k.split(".")[0] for k in missing}))))
    # E2's label heads (e2_*) teach the trunk in training only; a model built without them plays the same
    for k in [k for k in state if k not in own and k.startswith(("e2_", "att_"))]:
        del state[k]
    unknown = [k for k in state if k not in own]
    if unknown:
        raise KeyError("checkpoint has parameters this model lacks: %s" % unknown[:5])
    model.load_state_dict(state, strict=False)
    return model


def arch_of(path):
    """(d, c, layers) of a checkpoint, read from its weight shapes; the defaults when there is no file."""
    if not path:
        return 128, 64, 3
    state = torch.load(path, map_location="cpu")
    layers = len({k.split(".")[2] for k in state if k.startswith("units.layers.")})
    return state["scal.weight"].shape[0], state["query.weight"].shape[0], layers


def conv(i, o, s=1):
    return nn.Sequential(nn.Conv2d(i, o, 3, s, 1), nn.GroupNorm(8, o), nn.GELU())


class ArmyNet(nn.Module):
    def __init__(self, d=128, c=64, layers=3, heads=4, glayer=None):
        super().__init__()
        glayer = GLAYER if glayer is None else glayer
        self.enc64 = nn.Sequential(conv(BASE_CHANNELS, c), conv(c, c))
        self.enc32 = nn.Sequential(conv(c, 2 * c, 2), conv(2 * c, 2 * c))
        self.enc16 = nn.Sequential(conv(2 * c, d, 2), conv(d, d), conv(d, d))
        self.up32 = conv(d + 2 * c, 2 * c)
        self.up64 = conv(2 * c + c, c)
        self.scal = nn.Linear(BASE_SCALARS, d)
        self.tok = nn.Sequential(nn.Linear(TOKEN_F, d), nn.GELU(), nn.Linear(d, d))
        self.at_unit = nn.Linear(d + c, d)
        self.map_tokens = nn.Linear(d, d)
        layer = nn.TransformerEncoderLayer(d, heads, 4 * d, 0.1, batch_first=True, norm_first=True)
        self.units = nn.TransformerEncoder(layer, layers)
        self.cross = nn.MultiheadAttention(d, heads, batch_first=True)
        # the enemy units this side sees or remembers (his 11-22: the model must see enemy units and their stats):
        # each enemy token reads the map where it stands, then our units attend to them. A learned "none" token keeps
        # the attention defined with no enemy in view; the output projection starts at zero, so a checkpoint from
        # before this plays exactly as it did until the enemy inputs are learned.
        self.etok = nn.Sequential(nn.Linear(E_TOKEN_F, d), nn.GELU(), nn.Linear(d, d))
        self.at_enemy = nn.Linear(d + c, d)
        self.e_none = nn.Parameter(torch.zeros(1, 1, d))
        self.cross_e = nn.MultiheadAttention(d, heads, batch_first=True)
        nn.init.zeros_(self.cross_e.out_proj.weight)
        nn.init.zeros_(self.cross_e.out_proj.bias)
        # the attack's target (roadmap item 3, 11-27: the AI's fight logic picks which building or unit; the cell head
        # can only name a place): a pointer over the embedded enemy tokens, index 0 = the "none" token; asked only when
        # the kind is attack, learned from the rules army's in-contact attacks (contact_data.py ttgt)
        self.t_query = nn.Linear(d, d)
        self.act = nn.Linear(d, 1)
        self.kind = nn.Linear(d, N_KIND)
        self.query = nn.Linear(d, c)
        self.offset = nn.Sequential(nn.Linear(d + c, d), nn.GELU(), nn.Linear(d, 2))
        # forces (his 11-20: one order per group, as a player clicks it): a force reads its members' mean and the most
        # pressing member (max), then decides click / kind / place / point-or-line and the line's shape, and where it
        # will be in 60 s (the hindsight goal)
        self.f_in = nn.Sequential(nn.Linear(2 * d, d), nn.GELU(), nn.Linear(d, d))
        self.f_act = nn.Linear(d, 1)
        self.f_kind = nn.Linear(d, N_KIND)
        self.f_query = nn.Linear(d, c)
        self.f_goalq = nn.Linear(d, c)
        # the move judge (his 11-25 "let the model propose"): per cell, how the click would score if this force went
        # there (the order's rating against the side's other orders in the same window), so proposals can be ranked
        self.f_judgeq = nn.Linear(d, c)
        self.f_judge_b = nn.Parameter(torch.zeros(1))
        self.f_spread = nn.Linear(d, 1)
        self.f_shape = nn.Linear(d, 3)
        self.f_alive = nn.Linear(d, 1)
        # which members a force's click takes (his 11-22; players' clicks on a force of 10+ in a fight order a median
        # 62% of it): per member, from the member and its force
        self.f_member = nn.Sequential(nn.Linear(2 * d, d), nn.GELU(), nn.Linear(d, 1))
        # how this side does from here (VALUE_H trades and map-share changes, then the result): a label head, the base
        # for crediting a click by what followed it
        self.v_head = nn.Sequential(nn.Linear(2 * d, d), nn.GELU(), nn.Linear(d, 2 * len(VALUE_H) + 1))
        # where the enemy's economy stands now, seen or not (his 11-21: players assume it); a label head
        self.b_eco = nn.Conv2d(c, 1, 1)
        # BARAI_ECO (the Fable session 11-29): the economy's map layers and scalars come in through their own layers,
        # zero at the start and added to the first convolution and to the scalar projection, so a checkpoint from
        # before plays bit-for-bit as it did until they are learned. Made last, so every other layer's initial draw is
        # the same as without them
        self.eco_map = self.eco_scal = None
        if BAL_C > BASE_CHANNELS:
            self.eco_map = nn.Conv2d(BAL_C - BASE_CHANNELS, c, 3, 1, 1, bias=False)
            nn.init.zeros_(self.eco_map.weight)
        if ECO_END > BASE_SCALARS:
            self.eco_scal = nn.Linear(ECO_END - BASE_SCALARS, d, bias=False)
            nn.init.zeros_(self.eco_scal.weight)
        # BARAI_E2 (the Fable session 11-29): from the pooled state, the side's order rate and army spend share over
        # the next 60 s and the class of its next build (data.Game.e2_labels); made last for the same reason
        self.e2_head = None
        if E2:
            # the pooled state and the raw economy scalars (the Fable session 11-30: trained alone on a frozen G2, so
            # the economy reaches the head even with the trunk's economy layers at zero)
            self.e2_head = nn.Sequential(nn.Linear(2 * d + ECO_END - BASE_SCALARS, d), nn.GELU(),
                                         nn.Linear(d, 2 + len(E2_NEXT)))
        # BARAI_HIST (the Fable session 11-30): the history inputs through their own projection, zero at the start
        # and added to the scalar projection, so a checkpoint from before plays as it did until they are learned. Made
        # last, so every other layer's initial draw is the same as without them
        self.hist_scal = None
        if HIST_S and not HIST_TOK:
            self.hist_scal = nn.Linear(HIST_S, d, bias=False)
            nn.init.zeros_(self.hist_scal.weight)
        # the attack-commitment head (Fable 11-30): from the pooled state, an attack launched in 60 / 120 s (logits);
        # HT adds contact share and losses over 120 s (data.N_ATT). A label head only: its input is detached, so it
        # learns to read the trunk without moving it (E2's heads, trained through the trunk, hurt the orders); not used
        # in play
        self.att_head = None
        if HIST_S:
            self.att_head = nn.Sequential(nn.Linear(2 * d, d), nn.GELU(), nn.Linear(d, N_ATT))
        # HT (BARAI_HIST_TOK, the Fable session 12-01): the history block standardised (H's inputs spread 0.02-2.2,
        # unscaled), then one token per group of data.HIST_GROUPS, which every unit attends to after the map. The
        # attention's output projection starts at zero, as cross_e's does, so the model plays as its init until the
        # tokens are learned. Made last, so every other layer's initial draw is the same as without them
        self.hist_tok = self.cross_h = None
        if HIST_TOK:
            mu, sd = torch.zeros(HIST_S), torch.ones(HIST_S)
            if HIST_NORM.exists():
                z = json.loads(HIST_NORM.read_text())
                if len(z["mean"]) == HIST_S - 1:
                    mu[:-1] = torch.tensor(z["mean"])
                    sd[:-1] = torch.tensor(z["sd"]).clamp(min=0.01)
            self.register_buffer("hist_mu", mu)
            self.register_buffer("hist_sd", sd)
            for i, g_ in enumerate(HIST_GROUPS):
                self.register_buffer("hist_idx%d" % i, torch.tensor(g_, dtype=torch.long), persistent=False)
            self.hist_tok = nn.ModuleList(nn.Sequential(nn.Linear(len(g_), d), nn.GELU(), nn.Linear(d, d))
                                          for g_ in HIST_GROUPS)
            self.cross_h = nn.MultiheadAttention(d, heads, batch_first=True)
            nn.init.zeros_(self.cross_h.out_proj.weight)
            nn.init.zeros_(self.cross_h.out_proj.bias)
        # BARAI_BLOCKS (Fable 12-04, runtime/armynet/group-model-design.md): the unit layers attend inside blocks of
        # nearby joint groups (tasks.blocks_at), so an army of any size costs n x 160, and one layer over the blocks'
        # means links them, added back through a projection that starts at zero. At 160 units or fewer the army is one
        # block and the model is the unblocked one exactly. Made last, so every other layer's initial draw is the same
        self.blk = self.blk_out = None
        if BLOCKS:
            self.blk = nn.TransformerEncoderLayer(d, heads, 4 * d, 0.1, batch_first=True, norm_first=True)
            self.blk_out = nn.Linear(d, d)
            nn.init.zeros_(self.blk_out.weight)
            nn.init.zeros_(self.blk_out.bias)
        # BARAI_OUTCOME (design (g)2): per force, what follows over 60 s if it is ordered to each cell, kept on its
        # standing order, or left with none, as [trade, territory, extractors]. A head beside the others: it reads fh
        # and the map and changes no other output. Made last, so every other layer's initial draw is the same
        # BARAI_BAL: the balance planes through their own conv, zero at the start (it plays as before until learned)
        self.bal_map = None
        if CHANNELS > BAL_C:
            self.bal_map = nn.Conv2d(CHANNELS - BAL_C, c, 3, 1, 1, bias=False)
            nn.init.zeros_(self.bal_map.weight)
        self.o_q = self.o_alt = None
        self.outcome_detach = OUTCOME_DETACH   # train.py may switch it after a warm-up (BARAI_OUTCOME_WARMUP)
        if OUTCOME:
            self.o_q = nn.Linear(d, 3 * c)
            self.o_alt = nn.Linear(d, 6)
        # BARAI_GLAYER (design (i)): each force, with the side's army along the front and its own place on it, reads
        # the side's other forces and the enemy tokens in one layer before every force head; added back through a
        # projection that starts at zero, so the model is its init exactly until learned. Made last, so every other
        # layer's initial draw is the same
        self.g_in = self.g_layer = self.g_out = None
        if glayer:
            self.g_in = nn.Sequential(nn.Linear(NF_SIDE + NF_FORCE, d), nn.GELU(), nn.Linear(d, d))
            self.g_layer = nn.TransformerDecoderLayer(d, heads, 4 * d, 0.1, batch_first=True, norm_first=True)
            self.g_out = nn.Linear(d, d)
            nn.init.zeros_(self.g_out.weight)
            nn.init.zeros_(self.g_out.bias)

    def blocked_units(self, h, mask, pack):
        """self.units inside blocks. pack: (P, L) indices into the flattened (B * n) units, -1 for padding, each row
        one block's units in token order; pack_b: (P,) its batch row. Each block's mean then goes through self.blk
        among the blocks of its own state, and comes back to its units through blk_out."""
        idx, pb = pack
        B, n, d = h.shape
        flat = h.reshape(B * n, d)
        ok = idx >= 0
        hp = self.units(flat[idx.clamp(min=0)], src_key_padding_mask=~ok)
        out = torch.zeros_like(flat).index_put_((idx[ok],), hp[ok])
        okf = ok[..., None].to(hp.dtype)
        mean = (hp * okf).sum(1) / okf.sum(1).clamp(min=1)          # (P, d)
        if B == 1:                                                    # play (and export): one state, its blocks in order
            slot = torch.arange(pb.shape[0], device=pb.device)
            nb = pb.shape[0]
        else:
            slot = torch.zeros_like(pb)
            for b in range(B):                                        # a block's place among its state's blocks
                m = pb == b
                slot[m] = torch.arange(int(m.sum()), device=pb.device)
            nb = int(slot.max().item()) + 1 if len(slot) else 1
        bt = torch.zeros(B, nb, d, dtype=hp.dtype, device=hp.device).index_put_((pb, slot), mean)
        bm = torch.zeros(B, nb, dtype=torch.bool, device=hp.device).index_put_(
            (pb, slot), torch.ones_like(pb, dtype=torch.bool))
        bm[:, 0] = True   # a state with no units keeps one (zero) slot, so its attention row is never all padding
        link = self.blk_out(self.blk(bt, src_key_padding_mask=~bm))[pb, slot]   # (P, d)
        # a state of one block takes no link (review 12-04): at 160 units or fewer it stays the unblocked model
        link = link * (bm.sum(1)[pb] > 1)[:, None].to(link.dtype)
        add =torch.zeros_like(flat).index_put_((idx[ok],), link[:, None, :].expand(-1, idx.shape[1], -1)[ok])
        return (out + add).reshape(B, n, d)

    def history_tokens(self, scal):
        """HT: (B, tokens, d) from the history block of the scalars, standardised and clipped to +-5."""
        x = scal[:, ECO_END:SCALARS].float()
        x = ((x - self.hist_mu) / self.hist_sd).clamp(-5.0, 5.0)
        return torch.stack([m(x[:, getattr(self, "hist_idx%d" % i)]) for i, m in enumerate(self.hist_tok)], 1)

    def glayer_inputs(self, o, b):
        """forces()'s g from forward's output o and the batch b; None when this model has no group layer."""
        if self.g_layer is None:
            return None
        return {"front": b["front"], "f_front": b["f_front"], "e": o.get("e"), "em": o.get("em")}

    def group_link(self, fh, present, g):
        if g is None:
            raise ValueError("BARAI_GLAYER: forces() needs g=model.glayer_inputs(o, b)")
        B, nf, d = fh.shape
        ff = g["f_front"].to(fh.dtype)
        if ff.shape[1] < nf:
            ff = F.pad(ff, (0, 0, 0, nf - ff.shape[1]))
        x = fh + self.g_in(torch.cat([g["front"].to(fh.dtype)[:, None, :].expand(B, nf, -1), ff[:, :nf]], -1))
        e, em = g["e"], g["em"]
        if e is None:
            e = self.e_none.expand(B, 1, -1).to(fh.dtype)
            em = torch.ones(B, 1, dtype=torch.bool, device=fh.device)
        keep = present.clone()
        keep[~keep.any(1), 0] = True   # a state with no present force keeps one key, so no attention row is all padding
        y = self.g_layer(x, e.to(fh.dtype), tgt_key_padding_mask=~keep, memory_key_padding_mask=~em)
        return fh + self.g_out(y)

    def forces(self, h, u64, force, nf=None, g=None):
        """force: (B, n) member's force index, -1 for none. Returns per force (B, F): its features and heads. nf: the
        batch's force width (its f_mask), so forces whose members are all absent still have a (not present) slot.
        g: glayer_inputs(o, b), needed when the model has the group layer."""
        B, n, d = h.shape
        nf = max(int(force.max().item()) + 1 if force.numel() else 0, nf or 0, 1)
        idx = torch.where(force >= 0, force, torch.full_like(force, nf))[..., None].expand(B, n, d)  # nf: no force
        hf = h.float()
        sm = torch.zeros(B, nf + 1, d, device=h.device).scatter_add_(1, idx, hf)
        cnt = torch.zeros(B, nf + 1, 1, device=h.device).scatter_add_(1, idx[..., :1], torch.ones_like(hf[..., :1]))
        mx = torch.full((B, nf + 1, d), -1e4, device=h.device).scatter_reduce_(1, idx, hf, "amax", include_self=True)
        sm, cnt, mx = sm[:, :nf], cnt[:, :nf], mx[:, :nf]
        mean = sm / cnt.clamp(min=1)
        mx = torch.where(cnt > 0, mx, torch.zeros_like(mx))
        fh = self.f_in(torch.cat([mean, mx], -1))
        if self.g_layer is not None:
            fh = self.group_link(fh, cnt[..., 0] > 0, g)
        c = u64.shape[1]
        cells = torch.einsum("bfc,bchw->bfhw", self.f_query(fh), u64).reshape(B, nf, G * G) / c ** 0.5
        goal = torch.einsum("bfc,bchw->bfhw", self.f_goalq(fh), u64).reshape(B, nf, G * G) / c ** 0.5
        judge = torch.einsum("bfc,bchw->bfhw", self.f_judgeq(fh), u64).reshape(B, nf, G * G) / c ** 0.5 + self.f_judge_b
        fh_u = torch.gather(fh, 1, force.clamp(min=0).clamp(max=nf - 1)[..., None].expand(B, n, fh.shape[-1]))
        member = self.f_member(torch.cat([hf, fh_u], -1))[..., 0]
        out = {"fh": fh, "act": self.f_act(fh)[..., 0], "kind": self.f_kind(fh), "cells": cells, "goal": goal,
               "judge": judge,
               "member": member,
               "spread": self.f_spread(fh)[..., 0], "shape": self.f_shape(fh), "alive": self.f_alive(fh)[..., 0],
               "present": cnt[..., 0] > 0}
        if self.o_q is not None:
            oh, om = (fh.detach(), u64.detach()) if self.outcome_detach else (fh, u64)
            q = self.o_q(oh).reshape(B, nf, 3, c)
            out["o_cells"] = torch.einsum("bfkc,bchw->bfkhw", q, om).reshape(B, nf, 3, G * G) / c ** 0.5
            out["o_alt"] = self.o_alt(oh).reshape(B, nf, 2, 3)   # [keep, none] x [trade, territory, extractors]
        return out

    def enemies(self, h, u64, etok, emask):
        """Our unit states h attend to the enemy tokens (B, m, E_TOKEN_F) with mask (B, m); the "none" token first."""
        B = h.shape[0]
        exy = etok[:, :, STAT_F + 8:STAT_F + 10] * 2 - 1
        ehere = F.grid_sample(u64, exy[:, :, None, :], align_corners=False)[:, :, :, 0].transpose(1, 2)
        e = self.at_enemy(torch.cat([self.etok(etok), ehere], -1))
        e = torch.cat([self.e_none.expand(B, 1, -1).to(e.dtype), e], 1)
        em = torch.cat([torch.ones(B, 1, dtype=torch.bool, device=emask.device), emask], 1)
        return h + self.cross_e(h, e, e, key_padding_mask=~em, need_weights=False)[0], e, em

    def forward(self, grid, scal, tok, mask, etok=None, emask=None, pack=None):
        B = grid.shape[0]
        if self.eco_map is None and self.bal_map is None:
            f64 = self.enc64(grid)
        else:
            c0 = self.enc64[0]
            x = c0[0](grid[:, :BASE_CHANNELS].contiguous())
            if self.eco_map is not None:
                x = x + self.eco_map(grid[:, BASE_CHANNELS:BAL_C].contiguous())
            if self.bal_map is not None:
                x = x + self.bal_map(grid[:, BAL_C:].contiguous())
            f64 = self.enc64[1](c0[2](c0[1](x)))
        f32 = self.enc32(f64)
        if self.eco_scal is None and self.hist_scal is None and self.hist_tok is None:
            s = self.scal(scal)
        else:
            s = self.scal(scal[:, :BASE_SCALARS].contiguous())
            if self.eco_scal is not None:
                s = s + self.eco_scal(scal[:, BASE_SCALARS:ECO_END].contiguous())
            if self.hist_scal is not None:
                s = s + self.hist_scal(scal[:, ECO_END:SCALARS].contiguous())
        f16 = self.enc16(f32) + s[:, :, None, None]
        u32 = self.up32(torch.cat([F.interpolate(f16, scale_factor=2), f32], 1))
        u64 = self.up64(torch.cat([F.interpolate(u32, scale_factor=2), f64], 1))
        # each unit reads the map where it stands
        xy = tok[:, :, 10:12] * 2 - 1
        here = F.grid_sample(u64, xy[:, :, None, :], align_corners=False)[:, :, :, 0].transpose(1, 2)
        h = self.at_unit(torch.cat([self.tok(tok), here], -1))
        h = self.units(h, src_key_padding_mask=~mask) if pack is None else self.blocked_units(h, mask, pack)
        mt = self.map_tokens(f16.flatten(2).transpose(1, 2))
        h = h + self.cross(h, mt, mt, need_weights=False)[0]
        if self.hist_tok is not None:
            ht = self.history_tokens(scal).to(h.dtype)
            h = h + self.cross_h(h, ht, ht, need_weights=False)[0]
        tgt = None
        if etok is not None and emask is not None:
            h, e, em = self.enemies(h, u64, etok, emask)
            tgt = torch.einsum("bnd,bmd->bnm", self.t_query(h), e) / h.shape[-1] ** 0.5
            tgt = tgt.masked_fill(~em[:, None, :], -1e4)
        q = self.query(h)
        cells = torch.einsum("bnc,bchw->bnhw", q, u64).reshape(B, q.shape[1], G * G) / q.shape[-1] ** 0.5
        mk = mask[..., None].to(h.dtype)
        pooled = torch.cat([(h * mk).sum(1) / mk.sum(1).clamp(min=1), mt.mean(1)], -1)
        out = {"h": h, "act": self.act(h)[..., 0], "kind": self.kind(h), "cells": cells, "u64": u64,
               "value": self.v_head(pooled), "b_eco": self.b_eco(u64)[:, 0]}
        if tgt is not None:
            out["tgt"] = tgt   # (B, n units, 1 + m enemy tokens); index 0 is "none"
            if self.g_layer is not None:
                out["e"], out["em"] = e, em
        if self.att_head is not None:
            out["att"] = self.att_head(pooled.detach())
        if self.e2_head is not None:
            out["e2"] = self.e2_head(torch.cat([pooled, scal[:, BASE_SCALARS:ECO_END].to(pooled.dtype)], -1))
        return out

    def offset_at(self, h, u64, cell):
        B, n = cell.shape
        flat = u64.flatten(2).transpose(1, 2)
        feat = torch.gather(flat, 1, cell.clamp(min=0)[..., None].expand(B, n, flat.shape[-1]))
        return torch.sigmoid(self.offset(torch.cat([h, feat], -1)))
