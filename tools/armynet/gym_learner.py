#!/usr/bin/env python3
"""The scenario-gym learner (results/armynet/2026-11-27-scenario-gym-design.md): reads the actors' try files, trains
on the tries that beat their scenario's running mean (filtered imitation of the model's own orders there), with
player batches keeping their share, and publishes versioned weights the actors pick up between tries.

    python tools/armynet/gym_learner.py --init runtime/armynet/contact3m/model.pt [--tries runtime/armynet/gym/tries]
        [--out runtime/armynet/gym/weights] [--gym-share 0.3] [--steps-per-version 200] [--min-good 8] [--lr 1e-4]
        [--window 50] [--max-age 3]

A try file (serve.py --try-log, written by trylog.py) holds one try's decision steps of the model side, padded to one unit count, with the
keys train.losses reads (grid scal tok mask etok emask lossmask w_rating w_act w_out act kind tcell toff ttgt) plus
meta: scenario, try_, result, score, version. Unit heads (and the pointer and enemy embedding) learn, as contact3m's
recipe; the trunk and force heads stay frozen. Pauses while his game runs.
"""
import argparse
import functools
import hashlib
import json
import os
import random
import sys
import time
import zipfile
from collections import defaultdict, deque
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import collate  # noqa: E402
import trylog  # noqa: E402
from model import ArmyNet, arch_of, load_widened  # noqa: E402
from train import ROOTS, Stream, find_games, held_out, his_game, losses, save_atomic  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
LEARN = ("act.", "kind.", "query.", "offset.", "t_query.", "etok.", "at_enemy.", "cross_e.", "e_none")
STEP_KEYS = ("grid", "scal", "tok", "mask", "etok", "emask", "lossmask", "w_rating", "w_act", "w_out", "act", "kind",
             "tcell", "toff", "ttgt")


def scan(root, seen, ref, refused):
    """New try files as (path, scenario, score, version). A try whose game build, gadgets or AI scripts differ from
    this machine's (ref(scenario), trylog.provenance) is refused, and so is one with no provenance; refused counts them by
    machine."""
    out = []
    for p in sorted(Path(root).glob("*/try-*.npz")):
        if p in seen:
            continue
        try:
            with np.load(p, allow_pickle=False) as z:
                prov = json.loads(str(z["prov"])) if "prov" in z.files else {}
                row = (p, str(z["scenario"]), float(z["score"]), int(z["version"]))
        except (OSError, ValueError, KeyError, zipfile.BadZipFile):
            continue   # still being written, or broken
        seen.add(p)
        r_ = ref(row[1])
        if any(prov.get(k) != r_.get(k) for k in trylog.MATCH_KEYS):
            refused[prov.get("machine", "?")] += 1
            continue
        out.append(row)
    return out


def try_batch(path, n, rng):
    with np.load(path, allow_pickle=False) as z:
        steps = int(z["grid"].shape[0])
        pick = sorted(rng.sample(range(steps), min(n, steps)))
        return {k: torch.from_numpy(np.ascontiguousarray(z[k][pick])) for k in STEP_KEYS if k in z}


def main(a):
    ap = argparse.ArgumentParser()
    ap.add_argument("--init", required=True)
    ap.add_argument("--tries", default=str(REPO / "runtime" / "armynet" / "gym" / "tries"))
    ap.add_argument("--out", default=str(REPO / "runtime" / "armynet" / "gym" / "weights"))
    ap.add_argument("--gym-share", type=float, default=0.3)
    ap.add_argument("--steps-per-version", type=int, default=200)
    ap.add_argument("--min-good", type=int, default=8, help="above-mean tries needed before training")
    ap.add_argument("--window", type=int, default=50, help="tries per scenario in the running mean")
    ap.add_argument("--max-age", type=int, default=3, help="tries played more than this many versions ago drop out")
    ap.add_argument("--lr", type=float, default=1e-4)
    ap.add_argument("--batch", type=int, default=32)
    ap.add_argument("--workers", type=int, default=2)
    ap.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    ap.add_argument("--lane", default="armynet", help="whose deployed scripts are the reference a try must match")
    ap.add_argument("--thresholds", default=str(REPO / "runtime" / "armynet" / "gym" / "thresholds.json"),
                    help="per scenario, the score a try must also beat to be good (the floor-ceiling midpoint)")
    ap.add_argument("--oracle-tries", default="", help="the oracle's tries through the heads (training seeds only)")
    ap.add_argument("--oracle-share", type=float, default=0.0, help="share of batches drawn from --oracle-tries")
    o = ap.parse_args(a)
    thr = {k: float(v) for k, v in json.loads(Path(o.thresholds).read_text()).items() if not k.startswith("_")} \
        if Path(o.thresholds).exists() else {}
    print("learner: a try is good above max(its scenario's running mean, %s)" % thr, flush=True)
    out = Path(o.out)
    out.mkdir(parents=True, exist_ok=True)
    vf = out / "VERSION"
    version = int(vf.read_text().split()[0]) if vf.exists() else 0
    start = out / ("model-v%04d.pt" % version) if version else Path(o.init)
    model = ArmyNet(*arch_of(str(start))).to(o.device)
    load_widened(model, str(start), o.device, log=lambda s: None)
    model.train()
    named = list(model.named_parameters())
    mine = [p for k, p in named if k.startswith(LEARN)]
    for k, p in named:
        p.requires_grad_(k.startswith(LEARN))
    optim = torch.optim.AdamW(mine, lr=o.lr, weight_decay=0.01)
    games = [g for g in find_games(ROOTS) if not held_out(g)]
    players = iter(torch.utils.data.DataLoader(
        Stream(games, augment=True, late=True, rounds=True), batch_size=o.batch,
        collate_fn=functools.partial(collate, numpy=True), num_workers=o.workers, persistent_workers=o.workers > 0))
    print("learner: version %d from %s, %d player games, gym share %.2f" % (version, start, len(games), o.gym_share),
          flush=True)
    seen, tries = set(), []
    refs, refused = {}, defaultdict(int)

    def ref(scenario):
        # this machine's game, gadgets (arena + the scenario's file) and scripts, read once per scenario
        if scenario not in refs:
            refs[scenario] = trylog.provenance(o.lane, scenario)
            print("learner: %s tries must match game %s, gadgets %s, scripts %s" % (
                scenario, refs[scenario]["game"], refs[scenario]["gadgets"], refs[scenario]["scripts"]), flush=True)
        return refs[scenario]
    recent = defaultdict(lambda: deque(maxlen=o.window))
    rng = random.Random(7)
    step = 0
    oracle, oseen = [], set()
    while True:
        if his_game():
            time.sleep(120)
            continue
        for t in scan(o.tries, seen, ref, refused):
            tries.append(t)
            recent[t[1]].append(t[2])
        if o.oracle_tries:
            oracle += scan(o.oracle_tries, oseen, ref, refused)
        mean = {s: float(np.mean(v)) for s, v in recent.items() if v}
        bar = {s: max(mean.get(s, -1e9), thr.get(s, -1e9)) for s in set(mean) | set(thr)}
        good = [t for t in tries if t[2] > bar.get(t[1], 0.0) and version - t[3] <= o.max_age]
        # the share of each scenario's tries (all, of every version) that clear its bar: the supply of good examples
        qual = {s: "%d/%d" % (sum(1 for t in tries if t[1] == s and t[2] > thr.get(s, -1e9)),
                              sum(1 for t in tries if t[1] == s)) for s in sorted({t[1] for t in tries})}
        if len(good) < o.min_good and not (oracle and o.oracle_share > 0):
            time.sleep(60)
            continue
        agg = defaultdict(float)
        for _ in range(o.steps_per_version):
            r_ = rng.random()
            if r_ < o.gym_share and good:
                b = try_batch(rng.choice(good)[0], o.batch, rng)
                tag = "g_"
            elif r_ < o.gym_share + o.oracle_share and oracle:
                b = try_batch(rng.choice(oracle)[0], o.batch, rng)
                tag = "o_"
            else:
                b = {k: torch.from_numpy(v) for k, v in next(players).items()}
                tag = ""
            loss, parts = losses(model, b, o.device)
            optim.zero_grad()
            loss.backward()
            torch.nn.utils.clip_grad_norm_(mine, 1.0)
            optim.step()
            step += 1
            for k, v in parts.items():
                agg[tag + k] += v / o.steps_per_version
        version += 1
        path = out / ("model-v%04d.pt" % version)
        save_atomic(model.state_dict(), path)
        md5 = hashlib.md5(path.read_bytes()).hexdigest()
        tmp = out / "VERSION.tmp"
        tmp.write_text("%d %s\n" % (version, md5))
        os.replace(tmp, vf)
        print("version %d (step %d): %d tries, %d good (above their scenario's bar); means %s; clearing the "
              "midpoint %s; oracle tries %d; refused %s | %s" % (
                  version, step, len(tries), len(good), {s: round(m, 1) for s, m in mean.items()}, qual, len(oracle),
                  dict(refused), " ".join("%s %.3f" % kv for kv in sorted(agg.items()))), flush=True)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
