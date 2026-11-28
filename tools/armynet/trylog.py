"""Scenario-gym try files for serve.py --try-log (results/armynet/2026-11-27-scenario-gym-design.md).

gym_actor.py writes the try boundaries to the bridge folder as armynet_try.txt ("start N" / "end N <result> <score>").
Between them serve hands every decision step's example and the orders it took to record(); on "end" the steps go to
<dir>/try-<n>.npz, padded to one unit count by data.collate, with the keys train.losses reads and the meta the learner
filters on (scenario, try, result, score, version). Only units the unit heads decided (the contact units) carry
labels; the rest are inputs (lossmask off), so the frozen force heads are not trained toward their own clicks.
"""
import json
import os
from pathlib import Path

import numpy as np

from data import collate

LABEL_KEYS = ("grid", "scal", "tok", "mask", "etok", "emask", "lossmask", "w_rating", "w_act", "w_out", "act", "kind",
              "tcell", "toff", "ttgt")


MATCH_KEYS = ("game", "gadgets", "scripts")   # a try counts for learning only when these equal the learner's own


def provenance(lane, scenario):
    """What a try was played on (the Fable session 11-28: a try from another machine counts only when its game build,
    gadgets and AI scripts are the learner machine's): machine, engine version, game build (BAR.sdd's sync source),
    an md5 over the arena gadget and this scenario's file (so tuning another scenario does not refuse this one's
    tries), and the lane's deployed script digest and DLL hash."""
    import hashlib
    import json
    import platform
    import sys as _sys
    _sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    import bar_env
    env = bar_env.load()
    sdd = env.game_sdd
    synced = sdd / "SYNCED_FROM.txt"
    h = hashlib.md5()
    for p in (sdd / "luarules" / "gadgets" / "dev_arena.lua",
              sdd / "luarules" / "configs" / "arena_scenarios" / (scenario + ".lua")):
        if p.exists():
            h.update(p.name.encode())
            h.update(p.read_bytes())
    prov_f = env.engine_dir / "AI" / "Skirmish" / ("Apex" + lane) / ("lane-" + lane) / "provenance.json"
    lp = json.loads(prov_f.read_text()) if prov_f.exists() else {}
    return {"machine": platform.node(), "engine": env.engine_version,
            "game": synced.read_text().split(" (")[0].strip() if synced.exists() else "?",
            "gadgets": h.hexdigest()[:12], "scripts": str(lp.get("game_digest", "?")), "dll": str(lp.get("dll_sha", "?"))}


def newest(wdir):
    """(path, version) of the newest published weights in wdir, or (None, None)."""
    v = Path(wdir) / "VERSION"
    if not v.exists():
        return None, None
    num = v.read_text().split()[0]
    p = Path(wdir) / ("model-v%04d.pt" % int(num))   # the learner names them model-v0004.pt
    return (p, num) if p.exists() else (None, None)


def sample(logits, rng):
    """One draw from softmax(logits) per row."""
    z = logits - logits.max(-1, keepdims=True)
    p = np.exp(z)
    p /= p.sum(-1, keepdims=True)
    return (rng.random((p.shape[0], 1)) > np.cumsum(p, -1)).sum(-1).clip(max=p.shape[-1] - 1)


class TryLog:
    def __init__(self, out, bridge, scenario, version, prov=None):
        self.out, self.bridge = Path(out), Path(bridge)
        self.out.mkdir(parents=True, exist_ok=True)
        self.scenario, self.version = scenario, int(version)
        self.cur, self.steps, self.last_msg = None, [], ""
        self.written = 0
        self.prov = prov or {}

    def poll(self):
        """Read the boundary file. Returns "start" when a try begins, "end" when one was written, else None."""
        f = self.bridge / "armynet_try.txt"
        try:
            msg = f.read_text().strip()
        except OSError:
            return None
        if not msg or msg == self.last_msg:
            return None
        self.last_msg = msg
        parts = msg.split()
        if parts[0] == "start":
            self.cur, self.steps = int(parts[1]), []
            return "start"
        if parts[0] == "end" and self.cur is not None and len(parts) >= 4 and int(parts[1]) == self.cur:
            self._write(parts[2], float(parts[3]))
            self.cur, self.steps = None, []
            return "end"
        return None

    def record(self, ex, act, kind, cell, off, ttgt, decided):
        """One decision step: ex from Game.example, the orders taken (per token), decided = units the unit heads
        decided this step. Steps with none are skipped: nothing in them trains."""
        if self.cur is None or not decided.any():
            return
        n = len(ex["tok"])
        acted = act & decided
        self.steps.append({
            "grid": ex["grid"], "scal": ex["scal"], "tok": ex["tok"], "etok": ex.get("etok", np.zeros((0, 1))),
            "act": acted.astype(np.float32),
            "kind": np.where(acted, kind, -1).astype(np.int64),
            "tcell": np.where(acted, cell, -1).astype(np.int64),
            "toff": np.where(acted[:, None], off, 0).astype(np.float32),
            "ttgt": np.where(acted, ttgt, -1).astype(np.int64),
            "w_out": acted.astype(np.float32), "w_rating": 1.0, "w_act": 1.0,
            "revealed": ~decided.astype(bool), "uid": ex["uid"][:n]})

    def _write(self, result, score):
        if not self.steps:
            return
        b = collate(self.steps, numpy=True)
        arrs = {k: b[k] for k in LABEL_KEYS if k in b}
        p = self.out / ("try-%d.npz" % self.cur)
        tmp = self.out / ("tmp-try-%d.npz" % self.cur)   # outside the readers' try-*.npz glob while it is written
        np.savez_compressed(tmp, scenario=np.array(self.scenario), try_=np.array(self.cur), result=np.array(result),
                            score=np.array(score), version=np.array(self.version),
                            prov=np.array(json.dumps(self.prov, sort_keys=True)), **arrs)
        os.replace(tmp, p)
        self.written += 1
        print("try-log: try %d %s score %.1f, %d steps -> %s" % (self.cur, result, score, len(self.steps), p), flush=True)
