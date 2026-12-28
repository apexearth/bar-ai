#!/usr/bin/env python3
"""What our AIs cost the host in a big game: eight of one version against eight BARb on All That Glitters (12-26: apexearth's test).

    python tools/lag_game.py <version> [<version> ...] [--minutes 20] [--map "All That Glitters v2.2.3"] [--each 8] [--speed 3] [--units 5400]
    python tools/lag_game.py --read <infolog.txt> [...]

--units: that many given out at 20 s, a third of them buildings, so that a few minutes are the late game (12-26: with 5,000 and more any lag must come
from the game itself). One game after another, headless. Per minute: the game thread's worst frame and average of all our seats together (FrameCost in native/ai/ai.cpp;
the target is a worst frame under 8 ms), milliseconds a look by the clock and of the processor's own
work, looks a second of game time (cores = work x looks, all seats, at normal speed), and the longest the game stood waiting for a look to be read (ms). Judge versions side by side; other
engines running at the time slow both."""
import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import native_smoke as ns  # noqa: E402

W = re.compile(r"\[f=0*(\d+)\].*?<([^>]*)>.*?worst frame ([\d.]+) ms \(f(\d+)\), average ([\d.]+) ms, frames over 4 / 8 / 16 / 33 ms: (\d+) / (\d+) / (\d+) / (\d+) of")
N = re.compile(r"minute f(\d+): reader ([\d.]+) ms/frame, brain step ([\d.]+) ms.*?decisions (\d+) .*?net ([\d.]+) ms each(?:, work ([\d.]+) ms)?")


def read(log):
    t = Path(log).read_text("utf-8", errors="replace")
    worst = {}
    for m in W.finditer(t):
        worst[int(m[1]) // 1800] = m
    whole = {int(m[1]) // 1800: m for m in re.finditer(r"\[f=0*(\d+)\].*?the whole game thread: average ([\d.]+) ms, worst ([\d.]+); (\d+) units known", t)}
    looks = {}
    for m in N.finditer(t):
        looks.setdefault(int(m[1]) // 1800, []).append((int(m[4]), int(m[4]) * float(m[5]), int(m[4]) * float(m[6] or m[5])))
    print("%s\n minute  worst ms  average  over 4/8/16/33 ms (of 1800)   looks/s  ms a look  work ms  cores  longest wait  whole game thread, average / worst  units" % log)
    waits = {int(m[1]) // 1800: m[2] for m in re.finditer(r"\[f=0*(\d+)\].*?by part: waiting ([\d.]+) ms", t)}
    was = (0, 0.0, 0.0)
    for k in sorted(looks):
        n, ms, wk = (sum(x[i] for x in looks[k]) for i in range(3))
        d, dm, dw, m = n - was[0], ms - was[1], wk - was[2], worst.get(k)
        was = (n, ms, wk)
        print("%7d %9s %8s  %-28s %8.1f %10.0f %8.0f %6.2f %8s" % (k, m[3] if m else "-", m[5] if m else "-", "/".join(m.group(6, 7, 8, 9)) if m else "-",
                                                      d / 60, dm / max(d, 1), dw / max(d, 1), dw / 60000, waits.get(k, "-")), "%14s / %-8s %6s" % whole[k].group(2, 3, 4) if k in whole else "")


# each side's start area: left, right, top, bottom, as in the games played online
SIZE = {"All That Glitters v2.2.3": (6144, 10240), "Archsimkats_Valley_V1": (8192, 8192)}      # elmos
BOXES = {"All That Glitters v2.2.3": ((0, 1, 0, 0.2), (0, 1, 0.8, 1)), "Archsimkats_Valley_V1": ((0, 0.2, 0, 1), (0.8, 1, 0, 1)),
         "Comet Catcher Remake 1.8": ((0, 0.2, 0, 1), (0.8, 1, 0, 1))}


def give(name, units, each):
    """debugcommands that hand every player its share, spread over its side's start area."""
    w, h = SIZE[name]
    cmds, n = ["300:cheat 1"], units // (2 * each)
    kinds = (("armpw", 5), ("armstump", 4), ("armham", 3), ("armrock", 2), ("armck", 1), ("armwin", 4), ("armsolar", 2), ("armllt", 1))
    for t in range(2 * each):
        l, r, top, low = BOXES[name][t >= each]
        for k, (what, part) in enumerate(kinds):
            x = w * (l + (r - l) * ((t % each) + (k + 0.5) / len(kinds)) / each)
            z = h * (top + (low - top) * (0.3 + 0.4 * (k % 2)))
            cmds.append("%d:give %d %s %d @%d,200,%d" % (600 + 2 * len(cmds), n * part // 22, what, t, x, z))
    return "|".join(cmds) + "|"


def script(versions, name, minutes, speed, each, units=0):
    body = ["\tMapName=%s;" % name, "\tGameType=%s;" % ns.GAME, "\tStartPosType=2;", "\tGameStartDelay=0;", "\tIsHost=1;", "\tHostIP=127.0.0.1;",
            "\tHostPort=0;", "\tNumPlayers=1;", "\tNumUsers=1;", "\tMyPlayerName=LagHost;", "\tRecordDemo=1;", "\tFixedRNGSeed=1;",
            "\t[PLAYER0]\n\t{\n\t\tName=LagHost;\n\t\tSpectator=1;\n\t}"]
    for t in range(2 * each):
        ours = t < each or os.environ.get("LAG_BOTH") == "1"      # ours on both sides
        body.append("\t[AI%d]\n\t{\n\t\tName=%s_%d;\n\t\tShortName=%s;\n\t\tVersion=%s;\n\t\tTeam=%d;\n\t\tHost=0;\n\t\t[OPTIONS]\n\t\t{\n\t\t\t%s\n\t\t}\n\t}" % (
            t, "ours" if ours else "barb", t, os.environ.get("LAG_AI", "BARLearned") if ours else "BARb", versions if ours else "stable", t,
            "pace=%s;think_cores=1;%s" % (os.environ.get("LAG_PACE", "2"), os.environ.get("LAG_OPTS", "")) if ours else "profile=medium;"))
        body.append("\t[TEAM%d]\n\t{\n\t\tTeamLeader=0;\n\t\tAllyTeam=%d;\n\t\tRGBColor=%s;\n\t\tSide=%s;\n\t\tHandicap=%d;\n\t}" % (
            t, int(t >= each), "0.2 0.4 0.9" if ours else "0.9 0.2 0.2", ("Armada", "Cortex")[t % 2], 40 if ours else 20))
    for a, (l, r, t, b) in enumerate(BOXES[name]):
        body.append("\t[ALLYTEAM%d]\n\t{\n\t\tNumAllies=0;\n\t\tStartRectTop=%s;\n\t\tStartRectBottom=%s;\n\t\tStartRectLeft=%s;\n\t\tStartRectRight=%s;\n\t}" % (a, t, b, l, r))
    body.append("\t[MODOPTIONS]\n\t{\n\t\tMinSpeed=%s;\n\t\tMaxSpeed=%s;\n\t\tmaxunits=2000;\n\t\tdeathmode=killall;\n\t\tdebugcommands=%s%d:quitforce;\n\t}" % (speed, speed, give(name, units, each) if units else "", minutes * 1800))
    return "[GAME]\n{\n" + "\n".join(body) + "\n}\n"


def pointers(log):
    """The small pointer network (LAG_AI=Apexsquad LAG_OPTS="squad_net=4;"): its own share of the game thread and a look's time, and how fast the whole game ran by the clock."""
    t = Path(log).read_text("utf-8", errors="replace")
    by = {}
    for m in re.finditer(r"\[BARLearned\] pointer f(\d+) of .*?game thread worst ([\d.]+) ms, network ([\d.]+) ms", t):
        by.setdefault(int(m[1]) // 1800, []).append((float(m[2]), float(m[3])))
    clock = {}
    for m in re.finditer(r"\[t=(\d+):(\d+):([\d.]+)\]\[f=0*(\d+)\]", t):
        clock.setdefault(int(m[4]) // 1800, int(m[1]) * 3600 + int(m[2]) * 60 + float(m[3]))
    print("%s\n minute  seats  worst ms on the game thread  ms a look  seconds of clock for this minute" % log)
    for k in sorted(clock):
        v = by.get(k, [])
        print("%7d %6d %12s %18s %14s" % (k, len(v), "%.1f" % max(x[0] for x in v) if v else "-", "%.1f" % (sum(x[1] for x in v) / len(v)) if v else "-",
                                         "%.0f" % (clock[k + 1] - clock[k]) if k + 1 in clock else "-"))


def main():
    a = sys.argv[1:]
    if not a or "-h" in a:
        sys.exit(__doc__)
    if a[0] == "--read":
        for x in a[1:]:
            (pointers if os.environ.get("LAG_AI") else read)(x)
        return
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    names = [x for i, x in enumerate(a) if x[:2] != "--" and (i == 0 or a[i - 1][:2] != "--")]
    each, minutes, speed, name = opt("--each", 8), opt("--minutes", 20), opt("--speed", 3), opt("--map", "All That Glitters v2.2.3")
    ns.EACH = each      # no dumps
    for v in names:
        ns.AI_VERSION = v
        ns.script = lambda *_, **__: script(v, name, minutes, speed, each, opt("--units", 0))
        out = Path("G:/bar-ai-archive/tools-scratch/lag") / (v + os.environ.get("LAG_TAG", ""))
        ns.run(minutes, name, False, speed, out, True)
        (pointers if os.environ.get("LAG_AI") else read)(out / "wd" / "infolog.txt")


if __name__ == "__main__":
    main()
