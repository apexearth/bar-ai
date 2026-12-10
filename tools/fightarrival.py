"""How each side arrives at its big fights: together, or a trickle.

His complaint (2026-10-01): "when we do have some of them on the front line, it's
usually a smaller group... one squad versus five squads... we just trickle in one
by one and die." Team games: ally team 0 is "us", any other is "them".

Big fights are deaths of mobile units clustered in space (LINK elmos) and time
(GAP seconds) whose metal lost totals at least --min. For each, every BARAI_ARMY
sample from 30 s before its first death to its last: each side's army metal within
R elmos of the fight's centre, and the metal each side lost in that slice. Then one
summary line: each side's units (and metal) near at first contact, our peak, and how
ours that were not there at first contact came in (units added per 10 s sample), and
how much of ours left it: our metal near falling by more than we lost in that sample.

--us-team N takes team N's alliance as "us" (a mirror: the model seat). --serve-log
tags a fight as a break-in answer when a serve --breach line ("frame F breach: ... at
x,z ... sent N units") falls within LINK of its centre from 60 s before its first death
to its last; otherwise it is the model's own target.

usage: python tools/fightarrival.py <match-dir> [--min 4000] [--from 6] [--to 20]
           [--us-team N] [--serve-log <mvr-...-sN.log>]
"""
import argparse
import math
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from battles import load_cost_table  # noqa: E402

LINK = 1200.0
GAP = 25 * 30
R = 1500.0
RETREAT_HP = 55             # our AI's fighter retreat (behaviour.json retreat.fighter, 0.5-0.55)
DEATH_RE = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=(\S+) cost=(\d+) x=(-?[\d.]+) z=(-?[\d.]+) .*? mob=(\d)")
ARMY_RE = re.compile(r"\[BARAI_ARMY\] frame=(\d+) team=(\d+) n=\d+ part=\d+/\d+ (\S*)")
BROKE_RE = re.compile(r"frame (\d+) fight-guards: .*\| broke off ids ([\d ]+)$")
BREACH_RE = re.compile(r"frame (\d+) breach: (?:bare|met) \S+ metal at (-?[\d.]+),(-?[\d.]+) .*?sent (\d+) units")


def allies_of(md):
    txt = (md / "_script.txt") if (md / "_script.txt").exists() else (md / "script.txt")
    out, cur = {}, None
    for ln in txt.read_text(errors="replace").splitlines():
        m = re.match(r"\s*\[team(\d+)\]", ln, re.I)
        if m:
            cur = int(m.group(1))
            continue
        m = re.match(r"\s*allyteam=(\d+)", ln, re.I)
        if m and cur is not None:
            out[cur] = int(m.group(1))
            cur = None
    return out


def leavers(samples, frames, cx, cz, broke=None):
    """Our units near the fight in one sample and out of R in the next while still alive: their hp at leaving
    (our AI's fighter retreat takes a unit back at RETREAT_HP; a model-held unit has no retreat of its own, so one
    leaving healthy left on an order), whether it had shot in the last 10 s, and whether it was back within 30 s.
    broke: {uid: [frames]} of the fight guards' break-offs (serve --fight-guards); a healthy leaver broken off
    within the 10 s before it left counts as the guards', the rest as the model's own."""
    out = {"low": [0, 0.0], "healthy": [0, 0.0]}
    shot = back = 0
    guard = [0, 0.0]
    for i, (f, g) in enumerate(zip(frames, frames[1:])):
        now = {u[3]: u for u in samples[f][0] if math.hypot(u[0] - cx, u[1] - cz) <= R}
        nxt = {u[3]: u for u in samples[g][0]}
        later = [{u[3] for u in samples[h][0] if math.hypot(u[0] - cx, u[1] - cz) <= R} for h in frames[i + 2:i + 5]]
        for uid, u in now.items():
            v = nxt.get(uid)
            if v is None or math.hypot(v[0] - cx, v[1] - cz) <= R:
                continue
            k = "low" if 0 <= u[4] <= RETREAT_HP else "healthy"
            out[k][0] += 1
            out[k][1] += u[2]
            shot += k == "healthy" and u[5]
            back += k == "healthy" and any(uid in s for s in later)
            if k == "healthy" and broke and any(f - 300 <= b <= g for b in broke.get(uid, ())):
                guard[0] += 1
                guard[1] += u[2]
    return ("leavers: hp <= %d%%: %d units %.0f m; healthy: %d units %.0f m (%d had shot in the last 10 s, %d back "
            "within 30 s)%s" % (RETREAT_HP, out["low"][0], out["low"][1], out["healthy"][0], out["healthy"][1], shot,
                                back, ("; of the healthy, broken off by the fight guards %d units %.0f m, the model's "
                                       "own %d units %.0f m" % (guard[0], guard[1], out["healthy"][0] - guard[0],
                                                                out["healthy"][1] - guard[1])) if broke is not None
                                else ""))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("match")
    ap.add_argument("--min", type=float, default=4000.0)
    ap.add_argument("--from", dest="lo", type=float, default=6.0)
    ap.add_argument("--to", type=float, default=20.0)
    ap.add_argument("--us-team", type=int, default=None)
    ap.add_argument("--serve-log", default=None)
    a = ap.parse_args()
    md = Path(a.match)
    log = md / "barai-gadgets.log"
    if not log.exists():
        log = md / "infolog.txt"
    text = log.read_text(errors="replace")
    ally = allies_of(md)
    costs = load_cost_table()
    us_ally = 0 if a.us_team is None else ally.get(a.us_team, 0)
    side = lambda t: 0 if ally.get(t, -1) == us_ally else 1  # noqa: E731
    answers = []
    broke = None
    if a.serve_log:
        for ln in Path(a.serve_log).read_text(errors="replace").splitlines():
            m = BREACH_RE.match(ln)
            if m:
                answers.append((int(m.group(1)), float(m.group(2)), float(m.group(3)), int(m.group(4))))
            m = BROKE_RE.match(ln)
            if m:
                broke = broke or {}
                for u_ in m.group(2).split():
                    broke.setdefault(int(u_), []).append(int(m.group(1)))
            elif broke is None and "fight-guards:" in ln:
                broke = {}
    deaths = []
    for f, t, u, c, x, z, mob in DEATH_RE.findall(text):
        f = int(f)
        if mob != "1" or not (a.lo * 1800 <= f <= a.to * 1800) or u.endswith("com"):
            continue
        deaths.append((f, side(int(t)), float(c), float(x), float(z)))
    deaths.sort()
    fights = []
    for d in deaths:
        for fi in fights:
            if d[0] - fi["last"] <= GAP and math.hypot(d[3] - fi["cx"], d[4] - fi["cz"]) <= LINK:
                fi["d"].append(d)
                fi["last"] = d[0]
                w = sum(x[2] for x in fi["d"])
                fi["cx"] = sum(x[3] * x[2] for x in fi["d"]) / max(w, 1)
                fi["cz"] = sum(x[4] * x[2] for x in fi["d"]) / max(w, 1)
                break
        else:
            fights.append({"d": [d], "last": d[0], "cx": d[3], "cz": d[4]})
    samples = {}
    for f, t, data in ARMY_RE.findall(text):
        f = int(f)
        s = side(int(t))
        b = samples.setdefault(f, [[], []])[s]
        for tok in data.split(","):
            p = tok.split(":")
            if len(p) < 4 or p[1].endswith("com"):
                continue
            try:
                b.append((float(p[2]), float(p[3]), float(costs.get(p[1], 0) or 0), int(p[0]),
                          float(p[4]) if len(p) > 4 else -1.0, p[5] == "1" if len(p) > 5 else False))
            except ValueError:
                pass
    frames = sorted(samples)
    for fi in fights:
        lost = [sum(x[2] for x in fi["d"] if x[1] == s) for s in (0, 1)]
        if sum(lost) < a.min:
            continue
        f0, f1 = fi["d"][0][0], fi["last"]
        print(f"== fight {f0 / 1800:.1f}-{f1 / 1800:.1f} min at {fi['cx']:.0f},{fi['cz']:.0f}"
              f"   us lost {lost[0]:.0f}  them lost {lost[1]:.0f}")
        print("     t(s) |  us near  them near | us lost  them lost")
        rows = []
        for f in frames:
            if f < f0 - 900 or f > f1 + 1:
                continue
            nearby = [[m for x, z, m, *_ in samples[f][s] if math.hypot(x - fi["cx"], z - fi["cz"]) <= R]
                      for s in (0, 1)]
            near = [sum(v) for v in nearby]
            sl = [sum(x[2] for x in fi["d"] if x[1] == s and f - 300 < x[0] <= f) for s in (0, 1)]
            rows.append((f, len(nearby[0]), near[0], len(nearby[1]), near[1], sl[0]))
            print(f"   {(f - f0) / 30:6.0f} | {near[0]:7.0f}  {near[1]:8.0f} | {sl[0]:7.0f}  {sl[1]:8.0f}")
        if rows:
            at = [r for r in rows if r[0] <= f0] or rows[:1]
            c = at[-1]
            later = [r for r in rows if r[0] > c[0]]
            adds, prev = [], c[1]
            for r in later:
                if r[1] > prev:
                    adds.append(r[1] - prev)
                prev = r[1]
            peak = max(r[1] for r in rows)
            ans = [b for b in answers if f0 - 1800 <= b[0] <= f1 and math.hypot(b[1] - fi["cx"], b[2] - fi["cz"]) <= LINK]
            # leaving: our metal near the fight falling by more than we lost in that 10 s, from first contact on
            fight_rows = [c] + later
            left = [max(0.0, p[2] - r[2] - r[5]) for p, r in zip(fight_rows, fight_rows[1:])]
            print(f"   left without loss: {sum(left):.0f} m (largest 10 s {max(left, default=0):.0f} m, "
                  f"{sum(1 for v in left if v >= 500)} samples of 500+)")
            print("   " + leavers(samples, [r[0] for r in fight_rows], fi["cx"], fi["cz"], broke))
            print(f"   first contact: us {c[1]} units ({c[2]:.0f} m) vs them {c[3]} units ({c[4]:.0f} m); our peak "
                  f"{peak} units; ours arriving later, units per 10 s: {'+'.join(map(str, adds)) or 'none'}; "
                  + (f"break-in answer ({len(ans)} decisions, up to {max(b[3] for b in ans)} units sent)" if ans
                     else ("the model's own target" if a.serve_log else "")))


if __name__ == "__main__":
    main()
