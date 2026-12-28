#!/usr/bin/env python3
"""The lane drill (12-27): do four of our seats each hold their own stretch of the front? 150-second battles, headless; tools/lane_widget.lua places and measures.

    python tools/lane_drill.py play <out dir> [--arms off,lean,gather,lanes] [--rounds 8] [--seed 1]     the same rounds for each arm -> <out>/<arm>-<seed>/, <out>/rounds.jsonl
    python tools/lane_drill.py score <out dir>

Each seat has an outpost (extractors, solars, one light turret, a radar) before its start and an army behind it. 45 seconds of quiet: do they spread out over their lanes?
Then a group worth about 1.3 of one seat's army comes down one lane and a small one down another; at 85 seconds a second group comes down a lane far from the first.
Judged: metal killed and lost, buildings lost, and before the first group comes how much of the army stands in its own seat's lane and how many lanes have a guard.
off: the trial's build, network off. lean: squad_net 4. gather: and idle squads wait where it has the army. lanes: only within the seat's own stretch. SQUAD_VERSION as in squad_match."""
import json, os, random, re, shutil, subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env, machine, native_smoke as ns, squad_match as sm, squad_drill as sd   # noqa: E401,E402

MAP, EACH, SECONDS = "Comet Catcher Remake 1.8", 4, 150
ARMS = {"off": "0", "lean": "4", "gather": "4;squad_gather=1", "lanes": "4;squad_gather=2", "lanesonly": "4;squad_lean=0;squad_gather=2",
        "own3": "4;squad_gather=2;squad_lane=3", "own": "4;squad_gather=2;squad_lane=99", "strict": "4;squad_gather=2;squad_lane=200", "lend": "4;squad_gather=2;squad_lane=200;squad_lend=1", "line": "4;squad_gather=3;squad_lane=200;squad_lend=1", "leash": "4;squad_gather=3;squad_lane=200;squad_lend=1", "bold": "4;squad_gather=3;squad_lane=200;squad_lend=1;squad_push=1", "half": "4;squad_gather=3;squad_lane=200;squad_lend=1;squad_push=1.5", "push18": "4;squad_gather=3;squad_lane=200;squad_lend=1;squad_push=1", "push": "4;squad_gather=3;squad_lane=200;squad_lend=1;squad_push=1", "front": "4;squad_gather=3;squad_lane=200;squad_lend=1", "lend2": "4;squad_gather=2;squad_lane=200;squad_lend=1", "ownplain": "0;squad_lane=99", "ownnolean": "4;squad_lean=0;squad_gather=2;squad_lane=99"}


def group(rng, who, metal, lane, x, z, second, aim=0):
    pick = rng.sample(sd.MIX, 2)
    return ["%s:%s:%d:%d:%d:%d:%d:%d" % (who, k, max(1, round(metal / 2 / m)), lane, x, z + 140 * i - 70, second, aim) for i, (k, m) in enumerate(pick)]


def one(rng):
    m, g = rng.randint(900, 1800), []
    for lane in range(EACH):
        g += ["o:armmex:%d:%d:900:0:0" % (rng.randint(3, 4), lane), "o:armsolar:%d:%d:650:0:0" % (rng.randint(3, 5), lane), "o:armllt:1:%d:1100:0:0" % lane, "o:armrad:1:%d:1000:150:0" % lane]
        g += group(rng, "o", m, lane, rng.randint(100, 500), rng.randint(-150, 150), 1)
    a = rng.randrange(EACH)
    b = rng.choice([k for k in range(EACH) if abs(k - a) >= 2] or [(a + 2) % EACH])
    c = rng.choice([k for k in range(EACH) if k not in (a, b)])
    g += group(rng, "e", m * rng.uniform(1.1, 1.5), a, 3900, 0, 45, 1) + group(rng, "e", m * 0.35, c, 3900, 0, 45, 1) + group(rng, "e", m * rng.uniform(1.1, 1.5), b, 3900, 0, 85, 1)
    return "|".join(g)


def play(out, arm, n, seed):
    frames = (SECONDS + 5) * 30
    os.environ["SQUAD_MODE"] = ARMS[arm]
    speed, game = int(os.environ.get("DRILL_SPEED", 15)), out / ("%s-%d" % (arm, seed))
    wd = game / "wd"
    for d in ("Widgets", "Config"):
        (wd / "LuaUI" / d).mkdir(parents=True, exist_ok=True)
    s = sm.team_script(MAP, 99, speed, EACH, 0, False, seed)
    k = s.index("\t[AI%d]" % EACH)          # one seat of theirs, no AI in it
    e = s.index("\t[ALLYTEAM0]")
    s = s[:k] + "\t[AI%d]\n\t{\n\t\tName=Foe;\n\t\tShortName=NullAI;\n\t\tVersion=0.1;\n\t\tTeam=%d;\n\t\tHost=0;\n\t}\n\t[TEAM%d]\n\t{\n\t\tTeamLeader=0;\n\t\tAllyTeam=1;\n\t\tRGBColor=0.9 0.2 0.2;\n\t\tSide=Armada;\n\t\tHandicap=0;\n\t}\n" % (EACH, EACH, EACH) + s[e:]
    s = s.replace("deathmode=com;", "deathmode=neverend;")
    s = re.sub(r"debugcommands=\d+:", "debugcommands=%d:" % (90 + n * frames + 5), s)
    (game / "script.txt").write_text(s)
    (wd / "LuaUI/Widgets/lane_widget.lua").write_text(Path(__file__).with_name("lane_widget.lua").read_text())
    (wd / "LuaUI/Config/lane_plan.txt").write_text("\n".join(["%d %d %d" % (frames, EACH, EACH)] + [one(random.Random(seed * 1000 + i)) for i in range(n)]) + "\n")
    shutil.copy2(ns.TOOLS / "headless.cfg", wd / "run.cfg")
    while ns.gate():
        print("waiting:", ns.gate(), flush=True)
        time.sleep(20)
    env = bar_env.load()
    p = subprocess.Popen([str(env.headless), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(game / "script.txt")], cwd=str(env.engine_dir), stdout=open(game / "stdout.txt", "w"),
                         stderr=subprocess.STDOUT, env={**os.environ, "SPRING_DATADIR": str(env.data)}, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)
    print("engine pid", p.pid, arm, seed, flush=True)
    t0 = time.time()
    while p.poll() is None:
        time.sleep(2)
        if machine.his_game_running() or time.time() - t0 > 1200:
            p.kill()
    text = (wd / "infolog.txt").read_text("utf-8", errors="replace")
    A = {}
    for r, t, by in re.findall(r"\[LANE_ARMY\] round=(\d+) t=(\d+) by=(\S+)", text):
        A.setdefault(int(r), {})[int(t)] = [[int(x) for x in row.split(",")] for row in by.split("/")]
    R = [{"arm": arm, "seed": seed, "round": int(r), "theirs": int(a), "ours": int(b), "buildings": int(c), "army": A.get(int(r), {})}
         for r, a, b, c in re.findall(r"\[LANE_END\] round=(\d+) frame=\d+ theirs=(\d+) ours=(\d+) buildings=(\d+)", text)]
    with open(out / "rounds.jsonl", "a", encoding="utf-8") as fh:
        fh.writelines(json.dumps(r) + "\n" for r in R)
    print("%s seed %d: %d rounds of %d, exit %s, %.0f s%s" % (arm, seed, len(R), n, p.returncode, time.time() - t0, "  CRASH" if "Access violation" in text else ""), flush=True)


def score(out):
    R = [json.loads(x) for x in (out / "rounds.jsonl").read_text().splitlines()]
    arms = list(dict.fromkeys(r["arm"] for r in R))
    by = {(r["arm"], r["seed"], r["round"]): r for r in R}
    for a in arms:
        L = [r for r in R if r["arm"] == a]
        t, o, b = (sum(r[k] for r in L) / len(L) for k in ("theirs", "ours", "buildings"))
        own, guarded = [], []
        for r in L:
            M = r["army"].get("40")
            if M:
                al = sum(map(sum, M))
                own.append(sum(M[s][s] for s in range(EACH)) / max(al, 1))
                guarded.append(sum(sum(M[s][k] for s in range(EACH)) > 0.4 * al / EACH for k in range(EACH)))
        pile, empty = [], []         # while they attack: most of the team's army in one lane; how often three or four seats have most of their army in the same lane
        for r in L:
            for sec, M in r["army"].items():
                al = sum(map(sum, M))
                if int(sec) >= 50 and al:
                    pile.append(max(sum(M[s][k] for s in range(EACH)) for k in range(EACH)) / al)
                    where = [max(range(EACH), key=lambda k: M[s][k]) for s in range(EACH) if sum(M[s])]
                    empty.append(max(where.count(k) for k in range(EACH)) >= 3)
        D = [(r["theirs"] - r["ours"]) - (q["theirs"] - q["ours"]) for r in L if (q := by.get((arms[0], r["seed"], r["round"])))]
        m = sum(D) / max(len(D), 1)
        e = (sum((d - m) ** 2 for d in D) / max(len(D) - 1, 1) / max(len(D), 1)) ** .5
        print("%-9s %2d rounds | killed %5.0f lost %5.0f (buildings %4.0f), share %3.0f%% | against %s, same rounds: %+5.0f +- %.0f | after 40 s quiet: in its own lane %3.0f%%, lanes with a guard %.1f of %d | in the fighting: %.0f%% of the team in one lane, three seats or more in the same lane %.0f%% of the time"
              % (a, len(L), t, o, b, 100 * t / max(t + o, 1), arms[0], m, e, 100 * sum(own) / max(len(own), 1), sum(guarded) / max(len(guarded), 1), EACH, 100 * sum(pile) / max(len(pile), 1), 100 * sum(empty) / max(len(empty), 1)))


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    if a[:1] == ["play"]:
        for arm in opt("--arms", "off,lean,gather,lanes").split(","):
            play(Path(a[1]), arm, opt("--rounds", 8), opt("--seed", 1))
    elif a[:1] == ["score"]:
        score(Path(a[1]))
    else:
        print(__doc__)
