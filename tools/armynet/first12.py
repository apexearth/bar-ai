"""Our seat against the other seat over a game's first minutes, paired per game, from an h2h list.

python tools/armynet/first12.py <h2h.log>... [--ours rc5,rc6] [--minutes 12]

Per seat: metal built, army metal and its share of what was built, economy, defence, build power, extractors, income,
metal and energy stall share, kills over losses; the first enemy building and first enemy mobile killed; armed mobile
metal lost on our half against theirs. Means over games, ours vs theirs, and how many games ours was higher.
"""
import json
import re
import statistics
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
UNITS = json.loads((REPO / "runtime/armynet/defs.json").read_text())["units"]
STATS = re.compile(r"\[BARAI_STATS\] team=(\d+) [^\n]*?reason=periodic frame=(\d+) ([^\n]*)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\w+) cost=(\d+) x=(-?\d+) z=(-?\d+) [^\n]*?built=(\d) mob=(\d) atkteam=(-?\d+) atk=(\S+)")
CENSUS = re.compile(r"\[BARAI_ARMY\] frame=300 team=(\d+) [^\n]*? (\S*)$", re.M)
KEYS = ("mBuiltReal", "mArmy", "mEco", "mDefence", "mBP", "mFactories", "mex", "mInc", "mKillReal", "mLostReal", "mStall", "eStall", "resSamp")


def armed_mobile(u):
    d = UNITS.get(u, {})
    return d.get("speed", 0) > 0 and d.get("buildspeed", 0) == 0 and not re.match(r"^(arm|cor|leg)com", u)


def game(path, us, minutes):
    t = (REPO / path / "infolog.txt").read_text(encoding="utf-8", errors="replace")
    f12 = minutes * 1800
    home = {}
    for tm, body in CENSUS.findall(t):
        for e in body.split(","):
            p = e.split(":")
            if len(p) > 3 and re.match(r"^(arm|cor|leg)com", p[1]):
                home[int(tm)] = (float(p[2]), float(p[3]))
    if len(home) < 2:
        return None
    snap = {}
    for tm, fr, body in STATS.findall(t):
        tm, fr = int(tm), int(fr)
        if fr % 1800 == 0 and fr <= f12:
            kv = dict(x.split("=", 1) for x in body.split() if "=" in x)
            snap[(tm, fr // 1800)] = {k: float(kv.get(k, 0)) for k in KEYS}
    out = {}
    for tm in (0, 1):
        foe = 1 - tm
        hx, hz = home[tm]
        fx, fz = home[foe]
        ax, az = fx - hx, fz - hz
        L2 = ax * ax + az * az
        r = {}
        for m in (4, 8, minutes):
            s = snap.get((tm, m))
            if s is None:
                return None
            r["built%d" % m] = s["mBuiltReal"]
            r["army%d" % m] = s["mArmy"]
            r["share%d" % m] = s["mArmy"] / s["mBuiltReal"] if s["mBuiltReal"] else 0.0
            r["mex%d" % m] = s["mex"]
            r["inc%d" % m] = s["mInc"]
        s = snap[(tm, minutes)]
        for k in ("mEco", "mDefence", "mBP", "mFactories"):
            r[k] = s[k]
        r["kd"] = s["mKillReal"] / s["mLostReal"] if s["mLostReal"] else 0.0
        r["mstall"] = s["mStall"] / s["resSamp"] if s["resSamp"] else 0.0
        r["estall"] = s["eStall"] / s["resSamp"] if s["resSamp"] else 0.0
        firstB = firstM = None
        lostHome = lostFwd = 0.0
        for fr, vt, u, cost, x, z, built, mob, at, atk in DEATH.findall(t):
            fr, vt, at = int(fr), int(vt), int(at)
            if fr > f12 or built != "1":
                continue
            if vt == foe and at == tm:
                if mob == "0" and firstB is None and armed_mobile(atk):
                    firstB = fr / 30
                if mob == "1" and firstM is None:
                    firstM = fr / 30
            if vt == tm and mob == "1" and armed_mobile(u):
                along = ((float(x) - hx) * ax + (float(z) - hz) * az) / L2 if L2 else 0.0
                if along < 0.5:
                    lostHome += float(cost)
                else:
                    lostFwd += float(cost)
        r["firstBld_s"] = firstB if firstB is not None else minutes * 60
        r["firstMob_s"] = firstM if firstM is not None else minutes * 60
        r["lostHome"] = lostHome
        r["lostFwd"] = lostFwd
        out[tm] = r
    return out[us], out[1 - us]


def main():
    args = sys.argv[1:]
    ours = {"rc5", "rc6"}
    minutes = 12
    if "--ours" in args:
        i = args.index("--ours")
        ours = set(args[i + 1].split(","))
        del args[i:i + 2]
    if "--minutes" in args:
        i = args.index("--minutes")
        minutes = int(args[i + 1])
        del args[i:i + 2]
    rows = []
    for lst in args:
        for line in Path(lst).read_text().splitlines():
            p = line.split()
            if len(p) < 6:
                continue
            us = 0 if p[3] in ours else 1
            g = game(p[6] if len(p) > 6 else p[5], us, minutes)
            if g is None:
                print("skip", line)
                continue
            rows.append((us, g))
    if not rows:
        return
    keys = list(rows[0][1][0].keys())
    for label, sel in (("all", rows), ("ours t0", [r for r in rows if r[0] == 0]), ("ours t1", [r for r in rows if r[0] == 1])):
        if not sel:
            continue
        print("== %s, %d games (ours vs theirs, games ours higher)" % (label, len(sel)))
        for k in keys:
            a = [g[0][k] for _, g in sel]
            b = [g[1][k] for _, g in sel]
            hi = sum(1 for x, y in zip(a, b) if x > y)
            fmt = "%10.2f %10.2f" if max(map(abs, a + b)) < 10 else "%10.0f %10.0f"
            print("  %-12s " % k + fmt % (statistics.mean(a), statistics.mean(b)) + "  %d/%d" % (hi, len(sel)))


if __name__ == "__main__":
    main()
