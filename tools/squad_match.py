#!/usr/bin/env python3
"""The squad trial (12-26): Apex 0.5.29 whose attack squads ask our network where to go, against plain 0.5.29. 1v1, headless.

    python tools/squad_match.py deploy <native build> <onnx model dir or pointer.onnx>      the trial's folder: a copy of the installed 0.5.29 + our DLL, network
    python tools/squad_match.py play <out dir> [--games 4] [--first 0] [--minutes 30] [--at-once 3] [--speed 20] [--off] [--each 4]
        --each 4: 4 against 4 on TEAM_MAPS; a side is out when its last commander is
        maps and sides in turn; a line a game in <out>/games.jsonl. --off: the trial's build with the network off (does the build itself play the same?)
    python tools/squad_match.py watch [--speed 3] [--map <name>] [--each 4]   one game on his screen
    python tools/squad_match.py score <out dir>          every game by metal killed and built, won or not
    python tools/squad_match.py read <out dir>           results, and how often the network's place is not BARb's own

Commander death ends a game. Waits for memory; not while his game runs."""
import json, os, re, shutil, subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env, machine, native_smoke as ns   # noqa: E401,E402

TRIAL = Path("G:/bar-ai-archive/squad-trial")
MAPS = ["Comet Catcher Remake 1.8", "Isidis crack 1.1"]
TEAM_MAPS = ["All That Glitters v2.2.3", "Archsimkats_Valley_V1"]
NAME, VER = "Apexsquad", os.environ.get("SQUAD_VERSION", "lane-squad")      # lane-squad: always the likeliest place; lane-draw: drawn by its chance and held


def deploy(build, model):
    ai = Path(bar_env.load().engine_dir) / "AI/Skirmish"
    src, dst = ai / "Apex/v0.5.29", ai / NAME / VER
    shutil.copytree(src, dst, dirs_exist_ok=True, ignore=shutil.ignore_patterns("SkirmishAI.dll"))
    info = (dst / "AIInfo.lua").read_text(encoding="utf-8")
    for a, b in (("value  = 'Apex',", "value  = '%s'," % NAME), ("value  = 'v0.5.29',", "value  = '%s'," % VER)):
        assert info.count(a) == 1, a
        info = info.replace(a, b)
    (dst / "AIInfo.lua").write_text(info, encoding="utf-8")
    opts = (dst / "AIOptions.lua").read_text(encoding="utf-8")
    if "squad_net" not in opts:
        i = opts.rindex("}\n\nreturn options")
        opts = opts[:i] + "\t{\n\t\tkey = 'squad_net', name = 'Trial: our network picks where attack squads go', desc = '0 off, 1 it decides, 2 it leans on the AI.', type = 'string', def = '2',\n\t},\n" + opts[i:]
        (dst / "AIOptions.lua").write_text(opts, encoding="utf-8")
    shutil.copy2(TRIAL / "a529/out/AI/Skirmish/BARb/data/SkirmishAI.dll", dst)
    (dst / "learned").mkdir(exist_ok=True)
    for f in ("SkirmishAI.dll", "onnxruntime.dll"):
        shutil.copy2(Path(build) / f, dst / "learned")
    if Path(model).suffix == ".onnx": shutil.copy2(model, dst / "learned/pointer.onnx")       # the small pointer network (squad_net 4): nothing else is loaded
    else: shutil.copytree(model, dst / "learned/model", dirs_exist_ok=True)
    print("deployed", dst)


def ours_against(plain, seat, off=False, seed=1):
    """native_smoke.script, with the trial's AI in our seat and plain 0.5.29 in the other."""
    def script(*args):
        ns.SEAT, ns.FOE = seat, "x"
        s = plain(*args)
        ours = "ShortName=%s;" % NAME
        s = s.replace("ShortName=BARLearned;", ours).replace("Version=%s;" % ns.AI_VERSION, "Version=%s;" % VER)
        s = s.replace("ShortName=BARb;", "ShortName=Apex;").replace("Version=stable;", "Version=v0.5.29;").replace("profile=x;", "")
        s = s.replace("Name=BARLearned_", "Name=Squads_").replace("Name=BARb_", "Name=Plain0529_")
        s = re.sub(r"dump_frames=.*?think_cores=[^;]*;", "squad_net=%s;" % (0 if off else os.environ.get("SQUAD_MODE", "1")), s, flags=re.S)
        s = s.replace("FixedRNGSeed=1;", "FixedRNGSeed=%d;" % seed)
        assert ours in s and "squad_net=" in s and "Version=v0.5.29;" in s
        return s
    return script


def watch(speed, minutes, m, each=1):
    """One game on his screen; + and - change the speed, never under the one given."""
    import train_watch, watch_game      # noqa: E401
    ns.script = ours_against(ns.script, 0) if each == 1 else lambda *a: team_script(m, minutes, speed, each, 0, False, int(time.time()) % 1000)
    train_watch.as_in = lambda ref: m
    watch_game.main(VER, speed, minutes)


def team_script(name, minutes, speed, each, seat, off, seed):
    """each against each: the trial's AI on side `seat`, plain 0.5.29 on the other, no bonus for either."""
    import lag_game
    b = ["\tMapName=%s;" % name, "\tGameType=%s;" % ns.GAME, "\tStartPosType=2;", "\tGameStartDelay=0;", "\tIsHost=1;", "\tHostIP=127.0.0.1;", "\tHostPort=0;", "\tNumPlayers=1;",
         "\tNumUsers=1;", "\tMyPlayerName=TeamHost;", "\tRecordDemo=1;", "\tFixedRNGSeed=%d;" % seed, "\t[PLAYER0]\n\t{\n\t\tName=TeamHost;\n\t\tSpectator=1;\n\t}"]
    for t in range(2 * each):
        ours = t // each == seat
        b.append("\t[AI%d]\n\t{\n\t\tName=%s_%d;\n\t\tShortName=%s;\n\t\tVersion=%s;\n\t\tTeam=%d;\n\t\tHost=0;\n\t\t[OPTIONS]\n\t\t{\n%s\t\t}\n\t}" % (
            t, "Squads" if ours else "Plain0529", t, NAME if ours else "Apex", VER if ours else "v0.5.29", t, "\t\t\tsquad_net=%s;\n" % (0 if off else os.environ.get("SQUAD_MODE", "1")) if ours else ""))
        b.append("\t[TEAM%d]\n\t{\n\t\tTeamLeader=0;\n\t\tAllyTeam=%d;\n\t\tRGBColor=%s;\n\t\tSide=%s;\n\t\tHandicap=0;\n\t}" % (
            t, t // each, "0.2 0.4 0.9" if ours else "0.9 0.2 0.2", ("Armada", "Cortex")[t % 2]))
    for a, (l, r, top, low) in enumerate(lag_game.BOXES[name]):
        b.append("\t[ALLYTEAM%d]\n\t{\n\t\tNumAllies=0;\n\t\tStartRectTop=%s;\n\t\tStartRectBottom=%s;\n\t\tStartRectLeft=%s;\n\t\tStartRectRight=%s;\n\t}" % (a, top, low, l, r))
    b.append("\t[MODOPTIONS]\n\t{\n\t\tMinSpeed=%s;\n\t\tMaxSpeed=%s;\n\t\tmaxunits=2000;\n\t\tdeathmode=com;\n\t\tdev_combatlog=1;\n\t\tdev_stats=1;\n\t\tdebugcommands=%d:quitforce;\n\t}" % (speed, speed, minutes * 1800))
    return "[GAME]\n{\n" + "\n".join(b) + "\n}\n"


def start(out, i, minutes, speed, off, each=1):
    m, seat = (MAPS if each == 1 else TEAM_MAPS)[i % 2], (i // 2) % 2
    wd = out / ("g%02d" % i) / "wd"
    wd.mkdir(parents=True, exist_ok=True)
    s = ours_against(ns.script, seat, off, i + 1)(m, minutes, [], wd, False, speed, True) if each == 1 else team_script(m, minutes, speed, each, seat, off, i + 1)
    (wd.parent / "script.txt").write_text(s)
    shutil.copy2(ns.TOOLS / "headless.cfg", wd / "run.cfg")
    env = bar_env.load()
    p = subprocess.Popen([str(env.headless), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(wd.parent / "script.txt")],
                         cwd=str(env.engine_dir), stdout=open(wd.parent / "stdout.txt", "w"), stderr=subprocess.STDOUT,
                         env={**os.environ, "SPRING_DATADIR": str(env.data)}, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)
    print("game", i, m, "our seat", seat, "pid", p.pid, flush=True)
    return {"i": i, "map": m, "seat": seat, "p": p, "dir": wd.parent, "t": time.time()}


def play(out, games, first, minutes, at_once, speed, off, each=1):
    out.mkdir(parents=True, exist_ok=True)
    todo, on = list(range(first, first + games)), []
    while todo or on:
        for g in on[:]:
            if machine.his_game_running() or time.time() - g["t"] > 2400 * (1 if each == 1 else 2):
                g["p"].kill(); g["cut"] = True
            if g["p"].poll() is None:
                continue
            on.remove(g)
            demos = sorted((g["dir"] / "wd/demos").glob("*.sdfz"))
            w, last = ns.outcome(demos[-1]) if demos and demos[-1].stat().st_size > 400 else ([], 0)
            r = {"game": g["i"], "map": g["map"], "seat": g["seat"], "each": each, "off": off, "minutes": round((last or max(map(int, re.findall(r"\]\[f=0*(\d+)\]", (g["dir"] / "wd/infolog.txt").read_text("utf-8", errors="replace"))), default=0)) / 1800, 1), "wall": round(time.time() - g["t"]),
                 "exit": g["p"].returncode, "result": "cut" if g.get("cut") else ("won" if g["seat"] in w else "lost") if w else "time"}
            with open(out / "games.jsonl", "a") as fh:
                fh.write(json.dumps(r) + "\n")
            print("GAME", json.dumps(r), flush=True)
        if todo and len(on) < at_once and not ns.gate():
            on.append(start(out, todo.pop(0), minutes, speed, off, each))
            time.sleep(20)          # its memory shows before the next is started
        time.sleep(3)


def score(out):
    """Every game by metal: what we killed of all that was killed, the same for units that move, and what we built of all that was built (50 = even)."""
    R = {json.loads(x)["game"]: json.loads(x) for x in (out / "games.jsonl").read_text().splitlines()}
    rows = []
    for i, r in sorted(R.items()):
        t = (out / ("g%02d" % i) / "wd/barai-gadgets.log").read_text("utf-8", errors="replace")
        S = {}
        for m in re.finditer(r"BARAI_STATS\] team=(\d+) ([^\n]*)", t):
            S[int(m[1])] = {k: float(v) for k, v in re.findall(r"(\w+)=(-?[\d.]+)(?=\s|$)", m[2])}
        e = r.get("each", 1); us, foe = ({k: sum(S[t].get(k, 0) for t in S if t // e == a and t < 2 * e) for k in ("mKillReal", "mKillMobile", "mBuiltReal", "mArmy")} if any(t // e == a for t in S) else None for a in (r["seat"], 1 - r["seat"]))
        if not us or not foe:
            print(i, "no figures"); continue
        sh = lambda k: 100 * us[k] / max(us[k] + foe[k], 1)     # noqa: E731
        rows.append((sh("mKillReal"), sh("mKillMobile"), sh("mBuiltReal"), sh("mArmy")))
        print("%d %-26s %-5s minute %5.1f | killed %2.0f%% (moving units %2.0f%%)  built %2.0f%%  army built %2.0f%%" % (i, r["map"], r["result"], r["minutes"], *rows[-1]))
    n = len(rows)
    for k, w in enumerate(("killed", "moving units killed", "built", "army built")):
        v = [x[k] for x in rows]; mean = sum(v) / n
        sd = (sum((x - mean) ** 2 for x in v) / max(n - 1, 1)) ** .5
        print("   %-20s mean %.0f%% +- %.0f (one standard error), above half in %d of %d" % (w, mean, sd / n ** .5, sum(x > 50 for x in v), n))


def read(out):
    f = out / "games.jsonl"
    for x in f.read_text().splitlines() if f.exists() else []:
        print(x)
    pat = re.compile(r"squad-net t=(\d+) f=(\d+) seen=(\d+) lead=(\S+) id=(\d+) n=(\d+) pow=(\S+) at=(\S+) own=(\S+) net=(\S+) how=(\w+) rank=(-?\d+) p=(\S+) pgo=(\S+) takeable=(\d+)")
    xy = lambda s: tuple(map(float, s.split(",")))      # noqa: E731
    for d in sorted(out.glob("g[0-9]*")):
        text = "".join(p.read_text("utf-8", errors="replace") for p in [d / "wd/infolog.txt", *sorted((d / "wd").rglob("apex-t*.log"))] if p.exists())
        state = sorted(set(re.findall(r"squad-net t=\d+ (?:ON|off|FAILED|cannot)[^\n]*", text)))
        L = list({m.group(0): m for m in pat.finditer(text)}.values())
        n = len(L)
        print(d.name, "|", [s[:60] for s in state], "| picks", n)
        if not n:
            continue
        c = lambda k: sum(m[11] == k for m in L)        # noqa: E731
        far = sum(m[11] != "none" and (xy(m[9])[0] < 0 or ((xy(m[9])[0] - xy(m[10])[0]) ** 2 + (xy(m[9])[1] - xy(m[10])[1]) ** 2) ** .5 > 1000) for m in L)
        late = sorted(int(m[2]) - int(m[3]) for m in L)
        print("   fight %d%%  go to a place %d%%  none %d%%  | over 1000 from BARb's own pick (or it had none) %d%%  BARb had none %d%% | rank median %d | age median %d frames | squad size mean %.1f"
              % (100 * c("fight") / n, 100 * c("go") / n, 100 * c("none") / n, 100 * far / n, 100 * sum(xy(m[9])[0] < 0 for m in L) / n,
                 sorted(int(m[12]) for m in L)[n // 2], late[n // 2], sum(int(m[6]) for m in L) / n))


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    if not a or a[0] not in ("deploy", "play", "read", "watch", "score"):
        raise SystemExit(__doc__)
    if a[0] == "deploy":
        deploy(a[1], a[2])
    elif a[0] == "play":
        play(Path(a[1]), opt("--games", 4), opt("--first", 0), opt("--minutes", 30), opt("--at-once", 3), opt("--speed", 20), "--off" in a, opt("--each", 1))
    elif a[0] == "score":
        score(Path(a[1]))
    elif a[0] == "watch":
        watch(opt("--speed", 3), opt("--minutes", 60), opt("--map", MAPS[0]), opt("--each", 1))
    else:
        read(Path(a[1]))
