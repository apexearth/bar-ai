#!/usr/bin/env python3
"""ApexLanes: our lanes on Apex 0.5.30, as one version folder for hosted games (a hosted game sends only the short name; the highest version is loaded).

    python tools/lanes_online.py deploy <built SkirmishAI.dll> [<plain folder: Apex/v0.5.30>]     makes AI/Skirmish/ApexLanes/<VER>, checks every file
    python tools/lanes_online.py check                          three short 4v4s against the plain version, together as memory allows, as a lobby starts them
                                                                (no version, none of our settings): as it is; with unit sharing forbidden; without our network

Headless; waits for memory."""
import hashlib, os, re, shutil, subprocess, sys, time   # noqa: E401
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env, machine, native_smoke as ns, squad_match as sm   # noqa: E401,E402

NAME, VER, OUT = "ApexLanes", "v0.5.30-lanes1", Path("G:/bar-ai-archive/squad-trial/online-check")
AI = Path(bar_env.load().engine_dir) / "AI/Skirmish"
sha = lambda p: hashlib.sha256(Path(p).read_bytes()).hexdigest()[:16]      # noqa: E731


def make(dst, name, ver, dll, plain, net=True):
    if dst.exists(): sys.exit("%s is there already" % dst)
    shutil.copytree(plain, dst, ignore=shutil.ignore_patterns("SkirmishAI.dll"))
    p = dst / "AIInfo.lua"; info = p.read_text(encoding="utf-8")
    for key, v in (("shortName", name), ("version", ver), ("name", name), ("description", "Apex 0.5.30 whose bots each hold a lane of the front.")):
        info, n = re.subn(r"(key\s*=\s*'%s',\s*value\s*=\s*)'[^']*'" % key, lambda m: m[1] + "'%s'" % v, info); assert n == 1, key
    p.write_text(info, encoding="utf-8")
    shutil.copy2(dll, dst / "SkirmishAI.dll")
    m = dst / "script/standard/main.as"; t = m.read_bytes().decode("utf-8"); crlf = "\r\n" in t; t = t.replace("\r\n", "\n")     # the one change to the scripts: a unit given away is no loss
    mark = "// Attribution arrives on a separate optional callback"; assert t.count(mark) == 1
    t = t.replace(mark, Path("G:/bar-ai-archive/squad-trial/given_away.as").read_text(encoding="utf-8") + mark); m.write_bytes((t.replace("\n", "\r\n") if crlf else t).encode("utf-8"))
    if net: shutil.copytree(AI / "Apexsquad/lane-push/learned", dst / "learned")
    diff = [str(f.relative_to(plain)) for f in plain.rglob("*") if f.is_file() and sha(f) != sha(dst / f.relative_to(plain))]
    print("made", dst, "| differs from", plain.name, "in", diff, "| dll", sha(dst / "SkirmishAI.dll"), "built", sha(dll))


def deaths_at_loans(logs):
    """units in loans, and deaths the script wrote down in the same second by the same seat (a real fight has some)"""
    L = [(int(m[1]), int(m[2]), int(m[3])) for m in re.finditer(r"squad-lend t=(\d+) f=(\d+) to=\d+ why=\w+ n=(\d+)", logs)]
    D = [int(x) for x in re.findall(r"unit-destroyed [^\n]* frame=(\d+)", logs)]
    return "%d units lent, %d deaths written in those very frames" % (sum(x[2] for x in L), sum(D.count(x[1]) for x in L))


def check():
    dll, plain = AI / NAME / VER / "SkirmishAI.dll", AI / "Apex/v0.5.30"
    bare = AI / "Apexsquad/lane-nonet"
    if not bare.exists(): make(bare, "Apexsquad", "lane-nonet", dll, plain, net=False)
    on, todo = [], [("asis", "", NAME, ""), ("noshare", "\t\tdisable_unit_sharing=1;\n", NAME, ""), ("nonet", "", "Apexsquad", "lane-nonet")]
    env = bar_env.load()
    while todo or any(p.poll() is None for _, p in on):
        if todo and not ns.gate():
            tag, extra, name, ver = todo.pop(0)
            d = OUT / tag; wd = d / "wd"; shutil.rmtree(wd, ignore_errors=True); wd.mkdir(parents=True)
            sm.NAME, sm.VER = name, ver or VER
            s = sm.team_script(sm.TEAM_MAPS[0], 14, 30, 4, 0, False, 7)
            s = re.sub(r"\t*squad_net=[^\n]*\n", "", s).replace("Version=v0.5.29;", "Version=v0.5.30;").replace("[MODOPTIONS]\n\t{\n", "[MODOPTIONS]\n\t{\n" + extra)
            if not ver: s = s.replace("\t\tVersion=%s;\n" % VER, "\t\tVersion=;\n")
            (d / "script.txt").write_text(s); shutil.copy2(ns.TOOLS / "headless.cfg", wd / "run.cfg")
            on.append((tag, subprocess.Popen([str(env.headless), "--write-dir", str(wd), "--config", str(wd / "run.cfg"), str(d / "script.txt")], cwd=str(env.engine_dir),
                       stdout=open(d / "stdout.txt", "w"), stderr=subprocess.STDOUT, env={**os.environ, "SPRING_DATADIR": str(env.data)}, creationflags=subprocess.BELOW_NORMAL_PRIORITY_CLASS)))
            print("started", tag, flush=True); time.sleep(20)
        if machine.his_game_running(): [p.kill() for _, p in on]; sys.exit("his game is running")
        time.sleep(2)
    for tag, p in on:
        wd = OUT / tag / "wd"; info = (wd / "infolog.txt").read_text("utf-8", errors="replace")
        logs = "".join(f.read_text("utf-8", errors="replace") for i in range(4) for f in wd.rglob("apex-t%d.log" % i))
        both = info + logs; f = max(map(int, re.findall(r"\[f=0*(\d+)\]", info)), default=0)
        has = lambda r: len(re.findall(r, logs))      # noqa: E731
        print("%-8s exit %s, %.1f min | loaded %s | %s | net %s | lanes %d, pushes %d, loans %d (%s), refused %s | errors %s" % (
            tag, p.returncode, f / 1800, sorted(set(re.findall(r"AI/Skirmish/(Apex\w*/[^/\s]+)/", info)))[:3], sorted(set(re.findall(r"lane-mode t=\d+ ([^\n]*)", both))),
            sorted({x[:70] for x in re.findall(r"squad-net t=\d+ ((?:ON|on|off|FAILED|cannot)[^\n]*)", both)})[:2], has(r"apex: lane t=\d+ f=\d+ part=[1-9]"), has(r"lane-push t=\d+ f=\d+ go=1"),
            has(r"squad-lend t=\d+ f=\d+ to="), deaths_at_loans(logs), sorted(set(re.findall(r"refused by the game, (\d+)", logs))),
            sorted({x[:90] for x in re.findall(r"(?:asALREADY|ERR(?:OR)? ?:|[Ee]xception|access violation)[^\n]*", both)})[:4]))


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["deploy"]: make(AI / NAME / VER, NAME, VER, a[1], Path(a[2]) if len(a) > 2 else AI / "Apex/v0.5.30")
    elif a[:1] == ["check"]: check()
    else: print(__doc__)
