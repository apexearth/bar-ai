#!/usr/bin/env python3
"""Squad drills (12-27): short battles with a ready army, radar and bases, to see whether the small network helps BARb place its squads. Headless, 1v1, no builders.

    python tools/squad_drill.py play <out dir> [--arms plain,off,lean,gather] [--rounds 12] [--seed 1] [--kinds base,flank,soft]
        one game an arm, the same rounds in each -> <out>/<arm>-<seed>/ and a line a round in <out>/rounds.jsonl
    python tools/squad_drill.py score <out dir>          per arm and scene: metal killed of all that was killed, against the first arm round by round

plain: the installed 0.5.29. off: the trial's build, network off. lean: attack and defence squads lean on it (squad_net 4). gather: and idle squads wait where it has the army.
base:  our two outposts, the army at neither; light groups scout, then a real one comes for one of the two (bots or tanks). Is the army there?
flank: a slow group holds in front of our army, a fast one comes round the side for the outpost behind.
soft:  their two outposts, one full of turrets, one nearly bare. Which does the army go for, and together?
Their units are told once to fight their way to a place (no AI). Placed by dev_scenario and drill_widget.lua, as tools/drill.py; sight is normal. SQUAD_VERSION as in squad_match."""
import json, os, random, re, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import native_smoke as ns, squad_match as sm   # noqa: E401,E402

SECONDS, GAME, PLAIN_SCRIPT = 100, "Comet Catcher Remake 1.8", ns.script
ARMS = {"plain": None, "off": "0", "lean": "4", "gather": "4;squad_gather=1", "gatheronly": "4;squad_lean=0;squad_gather=1"}
MIX = [("armpw", 54), ("armrock", 120), ("armham", 130), ("armstump", 210), ("armflash", 120)]      # who, about what it costs


def army(rng, side, metal, x, z, order, only=None, skip=()):
    """Some units for about this much metal, two or three kinds of them. A kind has one aim a side (the widget's), so a second group takes other kinds: skip."""
    kinds = [m for m in MIX if m[0] not in skip and (only is None or m[0] in only)]
    pick = rng.sample(kinds, min(len(kinds), rng.randint(2, 3)))
    return ["%d:%s:%d:c:%d:%d:48:%s" % (side, k, max(1, round(metal / len(pick) / m)), x, z + 130 * (i - 1), order) for i, (k, m) in enumerate(pick)], [k for k, _ in pick]


def outpost(rng, side, x, z, towers, order):
    out = ["%d:armmex:%d:c:%d:%d:160:%s" % (side, rng.randint(3, 4), x, z, order), "%d:armsolar:%d:c:%d:%d:112:%s" % (side, rng.randint(4, 7), x + (-260 if side == 0 else 260), z, order)]
    return out + (["%d:armllt:%d:c:%d:%d:130:%s" % (side, towers, x + (160 if side == 0 else -160), z, order)] if towers else [])


def scene(rng, kind):
    m = rng.randint(1500, 3500)
    if kind == "base":
        x, up = rng.randint(-1500, -1000), rng.choice((-1, 1))
        z = rng.randint(1000, 1500)
        g = outpost(rng, 0, x, z, 1, "ai") + outpost(rng, 0, x, -z, 1, "ai") + ["0:armrad:1:c:%d:%d:48:ai" % (x + 100, s * z) for s in (-1, 1)]
        g += army(rng, 0, m, x - rng.randint(200, 700), rng.randint(-500, 500), "ai")[0]
        a, used = army(rng, 1, m * rng.uniform(0.7, 1.1), rng.randint(900, 1500), rng.randint(-600, 600), "fight:c:%d:%d" % (x, up * z))
        return g + a
    if kind == "flank":
        x, up = rng.randint(-1700, -1300), rng.choice((-1, 1))
        g = outpost(rng, 0, x, 0, 1, "ai") + ["0:armrad:1:c:%d:0:48:ai" % (x + 100)] + army(rng, 0, m, x + 700, 0, "ai")[0]
        a, used = army(rng, 1, m * 0.7, x + 2100, 0, "hold", only=("armrock", "armham", "armstump"))
        b, _ = army(rng, 1, m * 0.45, x + 1900, up * rng.randint(1700, 2100), "fight:c:%d:%d" % (x - 100, up * 100), only=("armpw", "armflash"))
        return g + a + b
    x, up = rng.randint(700, 1200), rng.choice((-1, 1))
    z = rng.randint(1000, 1500)
    g = outpost(rng, 1, x, up * z, rng.randint(7, 10), "hold") + outpost(rng, 1, x, -up * z, 1, "hold")
    g += ["0:armrad:1:c:-900:0:48:ai", "0:armeyes:1:c:%d:%d:48:ai" % (x - 200, z), "0:armeyes:1:c:%d:%d:48:ai" % (x - 200, -z)]      # a scout's look: gone after five seconds
    return g + outpost(rng, 0, -1700, 0, 1, "ai") + army(rng, 0, m, -900, rng.randint(-400, 400), "ai")[0]


def play(out, arm, n, seed, kinds):
    frames, plain, mode = (SECONDS + 5) * 30, PLAIN_SCRIPT, ARMS[arm]
    plan = []
    for i in range(n):
        k = kinds[i % len(kinds)]
        plan.append({"kind": k, "groups": "|".join(scene(random.Random(seed * 1000 + i), k))})
    if mode is not None:
        os.environ["SQUAD_MODE"] = mode

    def script(*args):
        t = sm.ours_against(plain, 0, False, seed)(*args)
        if mode is None:
            t = t.replace("ShortName=%s;" % sm.NAME, "ShortName=Apex;").replace("Version=%s;" % sm.VER, "Version=v0.5.29;")
            t = re.sub(r"squad_net=[^\n]*\n", "\n", t)
        i = t.index("Name=Plain0529_1")
        t = t[:i] + t[i:].replace("ShortName=Apex;", "ShortName=NullAI;", 1).replace("Version=v0.5.29;", "Version=0.1;", 1)
        t = re.sub(r"debugcommands=\d+:", "debugcommands=%d:" % (90 + n * frames + 5), t)
        more = {"dev_scenario": "drill", "dev_scenario_units": plan[0]["groups"], "dev_scenario_len": n * (SECONDS + 5) + 60, "dev_scenario_coms": "remove", "dev_scenario_los": "normal",
                "dev_scenario_clear": 0, "deathmode": "neverend"}
        assert "dev_combatlog=1;" in t
        return t.replace("dev_combatlog=1;", "dev_combatlog=1;\n" + "\n".join("\t\t%s=%s;" % kv for kv in more.items()))
    ns.script, ns.FOE, ns.SEAT = script, "x", 0
    game = out / ("%s-%d" % (arm, seed))
    for d in ("Widgets", "Config"):
        (game / "wd/LuaUI" / d).mkdir(parents=True, exist_ok=True)
    (game / "wd/LuaUI/Widgets/drill_widget.lua").write_text(Path(__file__).with_name("drill_widget.lua").read_text())
    (game / "wd/LuaUI/Config/drill_plan.txt").write_text("\n".join([str(frames)] + [p["groups"] for p in plan]) + "\n")
    while ns.gate():
        print("waiting:", ns.gate(), flush=True)
        time.sleep(20)
    ns.run(n * (SECONDS + 5) // 60 + 2, GAME, False, speed=int(os.environ.get("DRILL_SPEED", 15)), out=game, duel=True)
    text = (game / "infolog.txt").read_text("utf-8", errors="replace")
    R = [{"arm": arm, "seed": seed, "round": int(r), "kind": plan[int(r) - 1]["kind"], "theirs": int(a), "ours": int(b)}
         for r, a, b in re.findall(r"\[DRILL_END\] round=(\d+) .*?theirs=(\d+) ours=(\d+)", text)]
    with open(out / "rounds.jsonl", "a", encoding="utf-8") as fh:
        fh.writelines(json.dumps(r) + "\n" for r in R)
    print("%s seed %d: %d rounds of %d" % (arm, seed, len(R), n), flush=True)


def score(out):
    R = [json.loads(x) for x in (out / "rounds.jsonl").read_text().splitlines()]
    by = {(r["arm"], r["seed"], r["round"]): r for r in R}
    arms = list(dict.fromkeys(r["arm"] for r in R))
    net = lambda r: r["theirs"] - r["ours"]      # noqa: E731
    for k in list(dict.fromkeys(r["kind"] for r in R)) + ["all"]:
        for a in arms:
            L = [r for r in R if r["arm"] == a and k in (r["kind"], "all")]
            t, o = sum(r["theirs"] for r in L), sum(r["ours"] for r in L)
            D = [net(r) - net(by[arms[0], r["seed"], r["round"]]) for r in L if (arms[0], r["seed"], r["round"]) in by]
            m = sum(D) / max(len(D), 1)
            e = (sum((d - m) ** 2 for d in D) / max(len(D) - 1, 1) / max(len(D), 1)) ** .5
            print("%-6s %-11s %3d rounds | killed %6d lost %6d a round, share %3.0f%% | against %s, same rounds: %+5.0f +- %.0f metal" % (k, a, len(L), t / max(len(L), 1), o / max(len(L), 1), 100 * t / max(t + o, 1), arms[0], m, e))


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    if a[:1] == ["play"]:
        for arm in opt("--arms", "off").split(","):
            play(Path(a[1]), arm, opt("--rounds", 12), opt("--seed", 1), opt("--kinds", "base,flank,soft").split(","))
    elif a[:1] == ["score"]:
        score(Path(a[1]))
    else:
        print(__doc__)
