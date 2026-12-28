#!/usr/bin/env python3
"""A commander drill: a headless game of under two minutes. Our commander stands forward, an enemy group comes at it, with or without an army of ours behind.

    python tools/drill.py [--kind bots|tanks|shells|both] [--list 1] [--busy 1] [--seed 1] [--foes 10] [--army 0] [--map "Comet Catcher Remake 1.8"] [--version latest]
    python tools/drill.py --rounds 12 [--fair | --raid | --walk] [--seed 1] [--map ...] [--version latest]      drill after drill in one game, all busy and on a list -> drill-rounds.jsonl
        -> G:/bar-ai-archive/native-smoke/drill-<stamp>/ and one line in G:/bar-ai-archive/drills.jsonl

--kind (12-25): bots (light and rocket bots), tanks (a pack of light tanks), shells (artillery behind a few light tanks), both (tanks, then artillery: how he
died in the watch game of 12-25 14:47). --list 1: he is part way through a long build list when they come (AI option drill_list; native-build-next37 and later).
--busy 1: a base at our start with labs, builders, extractors and a small army, so that there is much else to give orders to: alone he lived where in games he
was forgotten (12-25).

The units are placed by the installed dev_scenario gadget (bar-ai's; nothing is written into BAR). Ours belong to the network, which gives every order;
theirs are told once to fight their way to where our commander stood. Sight is normal, wrecks stay. The gadget keeps both banks full, so what is built in a drill says nothing.
Written down, not judged here: metal of theirs and of ours lost, is the commander alive, d-guns ordered. One engine, through native_smoke's memory check.
"""
import json
import os
import random
import re
import sys
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import native_smoke as ns  # noqa: E402

SECONDS, OUT, ROUNDS = 70, Path("G:/bar-ai-archive/drills.jsonl"), Path("G:/bar-ai-archive/drill-rounds.jsonl")
# 12-25, the user: too deadly to learn from (alone against 14 light tanks he lived 9% of the time). For practice: sizes he survives about half the time, in half of the
# rounds with something to fall back on; the test (KINDS, its seeds) stays as it was, so that versions compare. The sizes grow as he gets better.
FAIR = [("tanks", 4), ("tanks", 6), ("tanks", 8), ("tanks", 9), ("tanks", 11), ("shells", 9), ("both", 9), ("both", 12), ("both", 15)]
RAIDS = [("raid", n) for n in (8, 12, 16)]      # --raid: light units of ours, his extractors and builders guarded by light turrets
WALKS = [("walk", n) for n in (4, 7, 11, 16)]      # --walk (12-26, the user's 3v3): nobody comes; his list leads to a turret beside a group that stands there, seen just before
TOGETHER = os.environ.get("DRILL_TOGETHER") == "1"
TURRETS = {"armpw": (0.12, 0.25), "armflash": (0.2, 0.4)}      # light turrets for one raider
KINDS = [("tanks", 8), ("tanks", 14), ("tanks", 20), ("shells", 6), ("shells", 9), ("both", 12), ("both", 18), ("both", 26)]


def build_list(rng):
    """What he starts with: walls and light turrets in rows, as our games have it. For the drill's start only; every order after it is the network's."""
    dx, dz = rng.randint(60, 200), rng.randint(-250, 100)
    return "armllt:2:%d:%d:0:160|armdrag:%d:%d:%d:0:32|armllt:%d:%d:%d:0:192" % (dx, dz, rng.randint(12, 40), dx + 96, dz, rng.randint(2, 6), dx + 40, dz + 96)


def walk(rng, n):
    """His list: one turret near him, then one 100 to 260 short of a standing group of theirs, two more behind him. In the 3v3 of 12-26 each of three commanders died on such a walk."""
    far, side = rng.randint(750, 1150), rng.randint(-300, 300)
    x, z = rng.randint(-700, -300), rng.randint(-400, 400)
    who = [("armpw", n - n // 3 - n // 4), ("armrock", n // 3), ("armwar", n // 4)]
    g = ["0:armcom:1:c:%d:%d:48:ai" % (x, z)] + ["1:%s:%d:c:%d:%d:56:hold" % (k, m, x + far + rng.randint(100, 260), z + side + 90 * i - 90) for i, (k, m) in enumerate(who) if m]
    g.append("1:armflash:%d:c:%d:%d:48:wave:%d" % (rng.randint(3, 7), x + far + 1100, z + side, rng.randint(55, 75)))      # and later a few come for wherever he is
    g += ["0:armeyes:1:c:%d:%d:48:ai" % (x + far, z + side), "0:armrad:1:c:%d:%d:48:ai" % (x - 250, z)]
    return "|".join(g), "armllt:1:90:%d:0:0|armllt:1:%d:%d:0:0|armllt:2:-200:-100:0:200" % (rng.randint(-150, 150), far, side)


def base(rng):
    out = [("armmex", rng.randint(5, 9), 300, 0, "spots"), ("armlab", 1, 0, -300, "ai"), ("armvp", 1, 0, 350, "ai"), ("armsolar", 6, -350, 0, "ai"), ("armnanotc", 2, 150, -300, "ai"),
           ("armck", rng.randint(3, 6), 300, -200, "ai"), ("armcv", rng.randint(2, 4), 300, 250, "ai"), ("armpw", rng.randint(6, 14), 700, 0, "ai"), ("armllt", 3, 600, 300, "ai")]
    return ["0:%s:%d:s0:%d:%d:%d:%s" % (n, k, x, z, 128 if n in ("armsolar", "armnanotc", "armllt") else 48, o) for n, k, x, z, o in out]


def help_near(rng):
    """Something of ours behind him: light turrets, or a few army units."""
    if rng.random() < 0.5:
        return []
    return ["0:%s:%d:c:%d:%d:%d:ai" % (n, k, rng.randint(-1100, -600), rng.randint(-300, 300), sp) for n, k, sp in ([("armllt", rng.randint(2, 4), 160)] if rng.random() < 0.5 else [("armpw", rng.randint(4, 9), 48)])]


def raid(rng, n):
    """n light units of ours, and 900 to 1,400 from them his extractors, solars and builders with light turrets among them: enough that who trickles in or shoots from the edge dies
    and who goes in together wins (the user, 12-25). The place was looked at just before: a camera of ours stands there for the first five seconds (drill_widget.lua), and a radar
    stands behind the raiders. Our commander is at home."""
    who, x, z = rng.choice(["armpw", "armflash"]), rng.randint(-700, -300), rng.randint(-500, 500)
    tx, tz = x + rng.randint(900, 1400), z + rng.randint(-400, 400)
    guns = max(1, round(n * rng.uniform(*TURRETS[who])))
    g = ["0:armcom:1:s0:100:0:48:ai", "0:%s:%d:c:%d:%d:48:ai" % (who, n, x, z), "0:armrad:1:c:%d:%d:48:ai" % (x - 250, z), "0:armeyes:1:c:%d:%d:48:ai" % (tx - 60, tz - 60)]
    g += ["1:armmex:%d:c:%d:%d:%d:hold" % (rng.randint(2, 4), tx, tz, rng.choice([160, 240])), "1:armck:%d:c:%d:%d:64:hold" % (rng.randint(1, 3), tx + 200, tz + rng.randint(-150, 150)),
          "1:armsolar:%d:c:%d:%d:128:hold" % (rng.randint(1, 4), tx + 400, tz), "1:armllt:%d:c:%d:%d:%d:hold" % (guns, tx + rng.randint(-60, 200), tz + rng.randint(80, 140), rng.choice([96, 160, 224]))]
    g.append("1:armllt:4:c:%d:%d:%d:late:%d" % (tx + 20, tz - 260, rng.choice([110, 150]), rng.choice([12, 15, 18])))      # one more every so many seconds: going late costs
    if TOGETHER:      # a control with the network off: all of them sent in at once
        g[1] = "0:%s:%d:c:%d:%d:48:fight:c:%d:%d" % (who, n, x, z, tx + 100, tz + 100)
    return "|".join(g)


def units(rng, foes, army, kind="bots"):
    """The gadget's group list: side:def:n:ref:x:z:spacing:order[:ref:x:z], x from our start toward theirs, from the middle of the map."""
    x, z = rng.randint(-500, 0), rng.randint(-400, 400)
    bots = max(foes * 2 // 3, 1)
    g = ["0:armcom:1:c:%d:%d:48:ai" % (x, z)]
    if army:
        g.append("0:armpw:%d:c:%d:%d:48:ai" % (army, x - 250, z))
    guns = {"tanks": 0, "shells": max(foes * 2 // 3, 1), "both": max(foes // 3, 1)}.get(kind)
    # from further off than bots, so that they come into his sight on the way; artillery later and slower, as it does
    who = (("armpw", bots, 0), ("armrock", foes - bots, 150)) if guns is None else (("armflash", foes - guns, 400), ("armart", guns, 700))
    for name, n, back in who:
        if n:
            g.append("1:%s:%d:c:%d:%d:48:fight:c:%d:%d" % (name, n, x + 1100 + back, z + rng.randint(-250, 250), x, z))
    return "|".join(g)


def rounds(text):
    """What the widget wrote (tools/drill_widget.lua), a round each."""
    at = {int(r): int(f) for r, f in re.findall(r"\[DRILL_START\] round=(\d+) frame=(\d+)", text)}
    left = {int(r): int(n) for r, n in re.findall(r"\[DRILL_START\] round=(\d+) frame=\d+ left=(\d+)", text)}      # must be 0: the field was cleared
    worth = {int(r): int(n) for r, n in re.findall(r"\[DRILL_FOES\] round=(\d+) t=60 [^\n]*worth=(\d+)", text)}
    out = []
    for r, f, hp, died, th, ou in re.findall(r"\[DRILL_END\] round=(\d+) frame=(\d+) com=([\d.]+) died=(-?\d+) theirs=(\d+) ours=(\d+)", text):
        a = at.get(int(r), 90)
        out.append({"round": int(r), "worth": worth.get(int(r)), "left": left.get(int(r), 0), "from": a, "to": int(f), "health": float(hp), "com_alive": float(hp) > 0, "died_s": round((int(died) - a) / 30, 1) if int(died) >= 0 else None,
                    "theirs_lost": int(th), "ours_lost": int(ou), "dguns": sum(a <= int(x) < int(f) for x in re.findall(r"\] order f(\d+) [^\n]*cmd 105 [^\n]*taken 1", text))})
    return out


def many(n, seed, where, version, kinds, fair=False):
    """n rounds in one game: the field is cleared and the next one placed (tools/drill_widget.lua). A walk lasts 110 s, to see if he goes home hurt."""
    SECONDS = 110 if kinds is WALKS else globals()["SECONDS"]
    ns.AI_VERSION, ns.FOE, ns.SEAT = version, "easy", 0
    plan, plain, frames = [], ns.script, (SECONDS + 5) * 30
    for i in range(n):
        rng = random.Random(seed * 1000 + i)
        kind, foes = rng.choice(kinds)
        if kind == "walk":
            groups, todo = walk(rng, foes)
            plan.append({"kind": kind, "foes": foes, "list": todo, "groups": groups + "|" + "|".join(base(rng))})
            continue
        plan.append({"kind": kind, "foes": foes, "list": build_list(rng), "groups": raid(rng, foes) + "|" + "|".join(base(rng)) if kind == "raid" else units(rng, foes, 0, kind) + "|" + "|".join(base(rng) + (help_near(rng) if fair else []))})

    def script(*args):
        t = plain(*args).replace("ShortName=BARb;", "ShortName=NullAI;").replace("Version=stable;", "Version=0.1;")
        t = re.sub(r"debugcommands=\d+:", "debugcommands=%d:" % (90 + n * frames + 5), t)
        t = t.replace("dump_dir=", "drill_list=%s;\n\t\t\tdump_dir=" % "#".join(p["list"] for p in plan), 1)
        if TOGETHER:
            t = t.replace("dump_dir=", "net=0;\n\t\t\tdump_dir=", 1)      # BL_NET does not do it: the option's own default wins
        more = {"dev_scenario": "drill", "dev_scenario_units": "|".join(q for q in plan[0]["groups"].split("|") if ":late:" not in q and ":wave:" not in q), "dev_scenario_len": n * (SECONDS + 5) + 60, "dev_scenario_coms": "remove", "dev_scenario_los": "normal",
                "dev_scenario_clear": 0, "deathmode": "neverend"}
        return t.replace("dev_combatlog=1;", "dev_combatlog=1;\n" + "\n".join("\t\t%s=%s;" % kv for kv in more.items()))
    ns.script = script
    out = ns.ROOT / ("drill-" + datetime.now().strftime("%Y%m%d-%H%M%S-%f")[:-3] + "-%d" % (os.getpid() % 1000))
    (out / "wd/LuaUI/Widgets").mkdir(parents=True)
    (out / "wd/LuaUI/Config").mkdir(parents=True)
    (out / "wd/LuaUI/Widgets/drill_widget.lua").write_text(Path(__file__).with_name("drill_widget.lua").read_text())
    (out / "wd/LuaUI/Config/drill_plan.txt").write_text("\n".join([str(frames)] + [("W|" if p["kind"] in ("raid", "walk") or fair else "") + p["groups"] for p in plan]) + "\n")
    while ns.gate():
        time.sleep(15)
    ns.run(n * (SECONDS + 5) // 60 + 2, where, False, out=out, duel=True)
    log = out / "infolog.txt"
    text = log.read_text("utf-8", errors="replace") if log.exists() else ""
    R = [{"game": out.name, "version": version, "seed": seed, "map": where, "kind": plan[r["round"] - 1]["kind"], "foes": plan[r["round"] - 1]["foes"], "fair": fair, **r} for r in rounds(text)]
    with open(ROUNDS, "a", encoding="utf-8") as fh:
        fh.writelines(json.dumps(r) + "\n" for r in R)
    print("%s: %d rounds of %d, alive %d, all in %s" % (out.name, len(R), n, sum(r["com_alive"] for r in R), out), flush=True)
    return R


def read(text):
    d = {"theirs_lost": 0, "ours_lost": 0, "com_alive": True, "ended": "[BARAI_SCEN_END]" in text}
    d["placed"] = [int(n) for n in re.findall(r"\[BARAI_SCEN_SPAWN\][^\n]* n=(\d+)", text)]
    for line in re.findall(r"\[BARAI_SCEN_DEATH\][^\n]*", text):
        kv = dict(re.findall(r"(\w+)=(\S+)", line))
        d["ours_lost" if kv["side"] == "0" else "theirs_lost"] += int(float(kv["cost"]))
        if kv["def"] == "armcom":
            d["com_alive"], d["com_died_s"] = False, round(int(kv["frame"]) / 30, 1)
    d["orders"] = len(re.findall(r"\[BARLearned\] order f", text))
    d["dguns"] = len(re.findall(r"\[BARLearned\] order f\d+ [^\n]*cmd 105 [^\n]*taken 1", text))
    d["listed"] = len(re.findall(r"\[BARLearned\] test order f[^\n]*taken 1", text))
    d["errors"] = re.findall(r"\[BARAI_SCEN\] ERROR[^\n]*", text)
    return d


def main():
    a = sys.argv[1:]
    opt = lambda k, v: type(v)(a[a.index(k) + 1]) if k in a else v        # noqa: E731
    if "--rounds" in a and "--walk" in a:
        return many(opt("--rounds", 1), opt("--seed", 1), opt("--map", "Comet Catcher Remake 1.8"), opt("--version", "latest"), WALKS)
    if "--rounds" in a:
        return many(opt("--rounds", 1), opt("--seed", 1), opt("--map", "Comet Catcher Remake 1.8"), opt("--version", "latest"), FAIR if "--fair" in a else KINDS, "--fair" in a) if "--raid" not in a else many(opt("--rounds", 1), opt("--seed", 1), opt("--map", "Comet Catcher Remake 1.8"), opt("--version", "latest"), RAIDS)
    seed, foes, army, where = opt("--seed", 1), opt("--foes", 10), opt("--army", 0), opt("--map", "Comet Catcher Remake 1.8")
    ns.AI_VERSION, ns.FOE, ns.SEAT = opt("--version", "latest"), "easy", 0
    kind, listed, rng = opt("--kind", "bots"), opt("--list", 0), random.Random(seed)
    groups, plain = units(rng, foes, army, kind), ns.script
    busy = opt("--busy", 0)
    if busy:
        groups += "|" + "|".join(base(rng))
    start_list = build_list(rng) if listed else ""

    def script(*args):
        t = plain(*args).replace("ShortName=BARb;", "ShortName=NullAI;").replace("Version=stable;", "Version=0.1;")
        more = {"dev_scenario": "drill", "dev_scenario_units": groups, "dev_scenario_len": SECONDS, "dev_scenario_coms": "remove", "dev_scenario_los": "normal",
                "dev_scenario_clear": 0, "deathmode": "neverend"}
        if start_list:
            t = t.replace("dump_dir=", "drill_list=%s;\n\t\t\tdump_dir=" % start_list.replace(";", ","), 1)
        return t.replace("dev_combatlog=1;", "dev_combatlog=1;\n" + "\n".join("\t\t%s=%s;" % kv for kv in more.items()))
    ns.script = script
    out = ns.ROOT / ("drill-" + datetime.now().strftime("%Y%m%d-%H%M%S-%f")[:-3] + "-%d" % (os.getpid() % 1000))
    ns.run(2, where, False, out=out, duel=True)
    log = out / "infolog.txt"
    r = {"game": out.name, "seed": seed, "kind": kind, "list": listed, "busy": busy, "foes": foes, "army": army, "map": where, **read(log.read_text("utf-8", errors="replace") if log.exists() else "")}
    with open(OUT, "a", encoding="utf-8") as fh:
        fh.write(json.dumps(r) + "\n")
    print(json.dumps(r))


if __name__ == "__main__":
    main()
