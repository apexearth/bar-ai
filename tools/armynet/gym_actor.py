#!/usr/bin/env python3
"""A scenario-gym actor (results/armynet/2026-11-27-scenario-gym-design.md): one headless engine playing a scenario
of game-patches/arena_scenarios/ try after try, the model's side (ally 0) served by serve.py with the newest
published weights and --try-log, so every try becomes a file the learner reads. Stops for his games; one engine.

    python tools/armynet/gym_actor.py --scenario s1_standoff [--minutes 30] [--seed 1] [--weights runtime/armynet/gym/weights]
        [--init <model.pt>] [--flags "<serve flags>"] [--control walkin|standoff|...]   (a control: no serve, ally 0 scripted)

The tries land in runtime/armynet/gym/tries/<actor>/; the engine run in matches/gym-<scenario>-<stamp>.
"""
import argparse
import json
import os
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import mp_archive  # noqa: E402
sys.path.insert(0, str(REPO / "tools" / "armynet"))
import trylog  # noqa: E402

KEEP = "armawac,armfav,armflea,armpeep,armpt,armsh,armspy,corawac,corfav,corfink,corpt,corsh,corspy"


def newest_weights(wdir, init):
    v = wdir / "VERSION"
    if v.exists():
        num = v.read_text().split()[0]
        p = wdir / ("model-v%04d.pt" % int(num))   # the learner names them model-v0004.pt
        if p.exists():
            return p, num
    return Path(init), "0"


BLITZ_TWEAKS = ("tweakdefs", "tweakunits") + tuple("tweakunits%d" % k for k in range(1, 10))


def is_blitz(scenario):
    """The scenario file says blitz = true (it spawns Blitz units: Legion, the lobby's tweaked stats)."""
    p = REPO / "game-patches" / "arena_scenarios" / (scenario + ".lua")
    return p.exists() and any(ln.strip().startswith("blitz = true") for ln in p.read_text().splitlines())


def main(a):
    ap = argparse.ArgumentParser()
    ap.add_argument("--scenario", required=True)
    ap.add_argument("--minutes", type=int, default=30, help="engine minutes per run (tries come every 1-3 min)")
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--lane", default=os.environ.get("BARAI_LANE", "armynet"))
    ap.add_argument("--weights", default=str(REPO / "runtime" / "armynet" / "gym" / "weights"))
    ap.add_argument("--init", default=str(REPO / "runtime" / "armynet" / "contact3m" / "model.pt"))
    ap.add_argument("--flags", default="--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle "
                                       "--absent --unit-contact --pointer --contact-buildings")
    ap.add_argument("--pin", default="", help="play exactly these weights (no reload between tries), tries to the eval "
                                              "folder, never the learner's: for scoring a version on held-out seeds")
    ap.add_argument("--pin-version", type=int, default=0, help="the version number --pin's weights are")
    ap.add_argument("--debug", action="store_true", help="the gadget's per-try LOS and command-queue line")
    ap.add_argument("--tries-root", default="", help="where this actor's tries go (default gym/tries, or gym/eval with --pin)")
    ap.add_argument("--label", default="", help="an eval arm's name: the run is listed in runtime/armynet/gym/eval/runs.txt")
    ap.add_argument("--control", default="", help="a scripted plan for ally 0 from the scenario file; no model")
    ap.add_argument("--speed", type=float, default=0, help="default 4 with the model (serve keeps up, as model_vs_rules.sh), 20 for a scripted control")
    ap.add_argument("--serve", default="serve_gym.py", help="the serve script in tools/armynet: serve_gym.py (tries for "
                                                           "the learner) or serve_guards.py (a played model and its "
                                                           "guard flags, scored by the gadget's lines; --init is the model)")
    ap.add_argument("--rules", action="store_true", help="our AI's own army commands ally 0: no model, no control")
    o = ap.parse_args(a)
    if mp_archive.his_game_running():
        print("his game is running: no engines")
        return 1
    # --lane name:suffix runs a second engine on a lane's deployed AI in its own write dir (_engine-<name>-<suffix>)
    lane, _, wsuf = o.lane.partition(":")
    engine_dir = "_engine-" + lane + ("-" + wsuf if wsuf else "")
    env = dict(os.environ, BARAI_LANE=lane, BARAI_ABSENT="1")
    stamp = time.strftime("%Y%m%d-%H%M%S")
    actor = "%s-%s-%s" % (os.environ.get("COMPUTERNAME", "pc").lower(), o.scenario, stamp)
    out = REPO / "matches" / ("gym-%s-%s" % (o.scenario, stamp))
    tries = (Path(o.tries_root) if o.tries_root else REPO / "runtime" / "armynet" / "gym" / ("eval" if o.pin else "tries")) / actor
    mods = ["dev_arena=1", "dev_arena_pure=1", "dev_arena_scenario=" + o.scenario, "dev_arena_seed=%d" % o.seed]
    if o.control:
        mods.append("dev_arena_control0=" + o.control)
    if o.label:
        mods.append("dev_arena_label=" + o.label)   # the arm's name in the defend scenario's lines
    if o.debug:
        mods.append("dev_arena_debug=1")
    cmd = [sys.executable, str(REPO / "tools" / "run_match.py"), "--a", "Apex%s:lane-%s" % (lane, lane),
           "--b", "Apex%s:lane-%s" % (lane, lane), "--map", "Red Comet Remake 1.8", "--minutes", str(o.minutes),
           "--seed", str(o.seed), "--speed", str(o.speed or (20 if (o.control or o.rules) else 4)), "--sides", "Armada,Armada",
           "--out", str(out)]
    if wsuf:
        cmd += ["--write-dir", str(REPO / "matches" / engine_dir)]
    if is_blitz(o.scenario):
        # a Battle Blitz scenario (s5): the lobby's tweaks and settings as tools/armynet/blitz_games.sh, and the
        # Blitz unit stats for the model's tokens
        live = REPO / "runtime" / "battleblitz" / "live"
        mods += ["experimentallegionfaction=1", "multiplier_energyconversion=0.5", "multiplier_energyproduction=0.8"]
        mods += ["%s=@%s" % (f, live / (f + ".b64")) for f in BLITZ_TWEAKS]
        env["ARMYNET_DEFS"] = str(REPO / "runtime" / "armynet" / "defs-blitz.json")
    for m in mods:
        cmd += ["--modoption", m]
    model = not (o.control or o.rules)
    if model:
        cmd += ["--ai-option", "armynet=1", "--ai-option-b", "armynet=0"]
    t0 = time.time()
    match = subprocess.Popen(cmd, env=env, stdout=open(str(out) + ".log", "w"), stderr=subprocess.STDOUT)
    serve = None
    if model and o.serve != "serve_gym.py":
        bridge = REPO / "matches" / engine_dir / "AI" / "Skirmish" / ("Apex" + lane) / ("lane-" + lane) / "armynet-t0"
        while match.poll() is None and not ((bridge / "armynet_static.txt").exists()
                                            and (bridge / "armynet_static.txt").stat().st_mtime >= t0):
            time.sleep(1)
        print("actor %s: %s %s %s" % (actor, o.serve, o.init, o.flags), flush=True)
        serve = subprocess.Popen([sys.executable, "-u", str(REPO / "tools" / "armynet" / o.serve), "--dir", str(bridge),
                                  "--model", o.init, "--keep", KEEP] + o.flags.split(),
                                 env=env, stdout=open(str(out) + ".serve.log", "w"), stderr=subprocess.STDOUT)
    elif model:
        bridge = REPO / "matches" / engine_dir / "AI" / "Skirmish" / ("Apex" + lane) / ("lane-" + lane) / "armynet-t0"
        while match.poll() is None and not ((bridge / "armynet_static.txt").exists()
                                            and (bridge / "armynet_static.txt").stat().st_mtime >= t0):
            time.sleep(1)
        if o.pin:
            weights, ver, reload = Path(o.pin), str(o.pin_version), []
        else:
            weights, ver = newest_weights(Path(o.weights), o.init)
            reload = ["--try-weights", o.weights]
        tries.mkdir(parents=True, exist_ok=True)
        print("actor %s: weights %s (version %s)%s" % (actor, weights, ver, " pinned" if o.pin else ""), flush=True)
        serve = subprocess.Popen([sys.executable, "-u", str(REPO / "tools" / "armynet" / "serve_gym.py"), "--dir", str(bridge),
                                  "--model", str(weights), "--keep", KEEP, "--try-log", str(tries),
                                  "--try-scenario", o.scenario, "--weights-version", ver,
                                  "--try-prov", json.dumps(trylog.provenance(lane, o.scenario))] + reload + o.flags.split(),
                                 env=env, stdout=open(str(tries) + ".serve.log", "w"), stderr=subprocess.STDOUT)
    # serve reads only the bridge folder, so the try boundaries go there: the gadget's [BARAI_SCENARIO] lines become
    # armynet_try.txt ("start N" / "end N <result> <score>"), rewritten whole each time. They are read from the gadgets'
    # own log (dev_log_sink.lua), written as they happen; the infolog holds them back until it flushes (11-28: all of a
    # 30-minute run's lines arrived at its end)
    live = REPO / "matches" / engine_dir / "barai-gadgets.log"
    pos, ntry = 0, 0
    while match.poll() is None:
        time.sleep(1)
        if serve is None or not live.exists() or live.stat().st_mtime < t0:
            continue
        with open(live, encoding="utf-8", errors="replace") as fh:
            fh.seek(pos)
            chunk = fh.read()
            pos = fh.tell()
        for ln in chunk.splitlines():
            if "[BARAI_SCENARIO] try=" in ln:
                ntry = int(ln.split("try=")[1].split()[0])
                msg = "start %d" % ntry
            elif "[BARAI_SCENARIO_END]" in ln:
                kv = dict(p.split("=", 1) for p in ln.split("[BARAI_SCENARIO_END]")[1].split() if "=" in p)
                msg = "end %s %s %s" % (kv.get("try"), kv.get("result"), kv.get("score"))
            else:
                continue
            tmp = bridge / "armynet_try.tmp"
            tmp.write_text(msg + "\n")
            for _ in range(50):   # Windows refuses the rename while serve has the file open to read it
                try:
                    os.replace(tmp, bridge / "armynet_try.txt")
                    break
                except PermissionError:
                    time.sleep(0.02)
            time.sleep(0.5)       # serve polls every step: give it each boundary before the next one
    rc = match.returncode
    if o.label:
        runs = REPO / "runtime" / "armynet" / "gym" / "eval" / "runs.txt"
        runs.parent.mkdir(parents=True, exist_ok=True)
        with open(runs, "a") as fh:
            fh.write("%s %s %d %s %s\n" % (o.label, o.scenario, o.seed, out.name, rc))
    if serve is not None:
        serve.terminate()
    print("actor %s done (engine rc %s); tries in %s" % (actor, rc, tries), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
