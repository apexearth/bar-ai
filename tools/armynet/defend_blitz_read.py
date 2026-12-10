#!/usr/bin/env python3
"""What the defend rule did in real games (the Fable session 11-30, after the grid rule lost the Blitz reading
against the G2 mirror; his guess to test, not assume: it answers too often and gives up fights it was winning).

Per game of a grid-vs-G2 set, from the grid seat's serve log (one 'defend:' line per decision), its recording
(own-games/<set>/<game>/<game>.npz) and both infologs:
  threats seen      runs of decisions with a threat (gap under 2 s); answered: runs with an answer at one building
  sent              army metal on the answer's first line; its units are found in the recording as ours that close on
                    the building by 25% and 300 or more in the next 20 s, the most-closing first, as many as were sent
                    (the log has no unit ids)
  doing before      over the 10 s before: in contact (an enemy armed unit within its range + 150); of those, winning
                    their fight (our armed metal within 800 over theirs, ground truth, above 1.2); else forward (in
                    their half of the base axis) or home
  exchange          the grid team's mobile metal killed minus mobile and building metal lost over 120 s from the
                    answer (BARAI_DEATH), against the mirror game's same seed, team and window
    python tools/armynet/defend_blitz_read.py --sets grid-vs-g2,gridswap-vs-g2 --mirror runtime/armynet/mac/c2loss
"""
import argparse
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from lab_exposure import Rec  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
LINE = re.compile(r"^frame (\d+) defend: \d+ costly \(bar \d+\), (\d+) threats; (.*)$")
ANS = re.compile(r"answer (\d+) units (\d+) vs (\d+) at (\d+),(\d+)")
DEATH = re.compile(r"\[BARAI_DEATH\] frame=(\d+) team=(\d+) unit=\S+ cost=([\d.]+) .*?built=(\d) mob=(\d) atkteam=(-?\d+)")
GAP = 60
WIN = 3600


def runs(frames, gap=GAP):
    out = []
    for f in frames:
        if out and f - out[-1][1] <= gap:
            out[-1][1] = f
        else:
            out.append([f, f])
    return out


def episodes(log):
    threat_f, ans = [], defaultdict(list)
    first = {}
    for ln in open(log, encoding="utf-8", errors="replace"):
        m = LINE.match(ln.strip())
        if not m:
            continue
        f, nt = int(m.group(1)), int(m.group(2))
        if nt:
            threat_f.append(f)
        for a in ANS.finditer(m.group(3)):
            key = (int(a.group(4)), int(a.group(5)))
            ans[key].append(f)
            first.setdefault((key, f), (int(a.group(1)), float(a.group(2)), float(a.group(3))))
    eps = []
    for key, fs in ans.items():
        for r in runs(fs):
            n, got, gm = first[(key, r[0])]
            eps.append(dict(f=r[0], end=r[1], x=key[0], z=key[1], n=n, sent=got, threat=gm))
    eps.sort(key=lambda e: e["f"])
    tr = runs(threat_f)
    answered_runs = sum(any(r[0] <= e["f"] <= r[1] for e in eps) for r in tr)
    return tr, eps, answered_runs


def exchange(infolog, team, f0, f1):
    k = l = 0.0
    if not Path(infolog).exists():
        return None
    for ln in open(infolog, encoding="utf-8", errors="replace"):
        if "[BARAI_DEATH]" not in ln:
            continue
        m = DEATH.search(ln)
        if not m:
            continue
        f, t, c, built, mob, at = (int(m.group(1)), int(m.group(2)), float(m.group(3)), m.group(4), m.group(5),
                                   int(m.group(6)))
        if not f0 <= f < f1 or built != "1":
            continue
        if t == team:
            l += c
        elif at == team and mob == "1":
            k += c
    return k - l


class View:
    def __init__(self, r, team):
        self.r, self.team = r, team
        self.ally = r.ally_of[team]
        self.frames = np.unique(r.f)

    def at(self, f):
        i = np.searchsorted(self.frames, f, "right") - 1
        fr = int(self.frames[max(i, 0)])
        lo, hi = np.searchsorted(self.r.f, fr, "left"), np.searchsorted(self.r.f, fr, "right")
        return np.arange(lo, hi)

    def ours(self, rows):
        return rows[self.r.army_row[rows] & (self.r.team[rows] == self.team)]

    def foes(self, rows):
        al = np.array([self.r.ally_of.get(int(t), -9) for t in self.r.team[rows]])
        return rows[self.r.armed_row[rows] & (al != self.ally) & (al >= 0)]

    def axis(self, rows):
        r = self.r
        st = rows[r.static_row[rows] & (r.u[rows, 9] >= 1.0)]
        al = np.array([r.ally_of.get(int(t), -9) for t in r.team[st]])
        own, foe = st[al == self.ally], st[(al != self.ally) & (al >= 0)]
        if not len(own) or not len(foe):
            return None
        w = r.metal[r.d]
        o = np.array([np.average(r.u[own, 4], weights=w[own] + 1), np.average(r.u[own, 5], weights=w[own] + 1)])
        e = np.array([np.average(r.u[foe, 4], weights=w[foe] + 1), np.average(r.u[foe, 5], weights=w[foe] + 1)])
        return o, e - o


def sent_units(v, ep):
    r = v.r
    a, b = v.at(ep["f"]), v.at(ep["f"] + 600)
    oa, ob = v.ours(a), v.ours(b)
    pa = {int(r.uid[i]): (r.u[i, 4], r.u[i, 5]) for i in oa}
    pb = {int(r.uid[i]): (r.u[i, 4], r.u[i, 5]) for i in ob}
    cl = []
    for u, (x, z) in pa.items():
        if u not in pb:
            continue
        d0 = np.hypot(x - ep["x"], z - ep["z"])
        d1 = np.hypot(pb[u][0] - ep["x"], pb[u][1] - ep["z"])
        if d0 - d1 >= max(300.0, 0.25 * d0):
            cl.append((d0 - d1, u))
    cl.sort(reverse=True)
    return [u for _, u in cl[:ep["n"]]]


def before(v, uids, f):
    """Per sent unit over the 10 s before: 'contact-win', 'contact-lose', 'forward' or 'home'; and its metal."""
    r = v.r
    out = {}
    ax = v.axis(v.at(f))
    for fb in (f - 300, f - 150, f):
        rows = v.at(fb)
        own_all, foe = v.ours(rows), v.foes(rows)
        fx, fz = r.u[foe, 4], r.u[foe, 5]
        fm = r.metal[r.d[foe]]
        ox, oz = r.u[own_all, 4], r.u[own_all, 5]
        om = r.metal[r.d[own_all]]
        for i in own_all:
            u = int(r.uid[i])
            if u not in uids or out.get(u, ("",))[0].startswith("contact"):
                continue
            x, z = r.u[i, 4], r.u[i, 5]
            reach = r.rng[r.d[i]] + 150.0
            if len(fx) and (np.hypot(fx - x, fz - z) <= reach).any():
                e = fm[np.hypot(fx - x, fz - z) <= 800].sum()
                o = om[np.hypot(ox - x, oz - z) <= 800].sum()
                out[u] = ("contact-win" if o > 1.2 * e else "contact-lose", r.metal[r.d[i]])
            elif u not in out:
                fwd = False
                if ax is not None:
                    o0, a_ = ax
                    fwd = ((x - o0[0]) * a_[0] + (z - o0[1]) * a_[1]) / max(a_ @ a_, 1.0) > 0.5
                out[u] = ("forward" if fwd else "home", r.metal[r.d[i]])
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sets", default="grid-vs-g2,gridswap-vs-g2")
    ap.add_argument("--mirror", default=str(REPO / "runtime" / "armynet" / "mac" / "c2loss"))
    ap.add_argument("--mirror-set", default="blitz-g2-vs-g2")
    a = ap.parse_args()
    tot = defaultdict(float)
    diffs = []
    print("| game | grid seat | result | threats seen | answered | share | metal sent | sent from: contact-win / "
          "contact-lose / forward / home (metal) | exchange 120 s after, grid / mirror / diff (mean per answer) |")
    print("|---|---|---|---|---|---|---|---|---|")
    for st in a.sets.split(","):
        log = REPO / "runtime" / "armynet" / ("mvr-%s.log" % st)
        if not log.exists():
            continue
        for ln in log.read_text().splitlines():
            m = re.match(r"seed (\d+) model t(\d) \S+ \S+ (\S+)", ln)
            if not m:
                continue
            s, team, mdir = int(m.group(1)), int(m.group(2)), REPO / m.group(3)
            res = mdir / "result.json"
            if not res.exists():
                continue
            import json
            w = json.loads(res.read_text())["result"].get("winners") or []
            result = "cap" if not w else ("W" if team in w else "L")
            serve = REPO / "runtime" / "armynet" / ("mvr-%s-s%d.log" % (st, s))
            tr, eps, nans = episodes(serve)
            npz = REPO / "runtime" / "armynet" / "own-games" / st / mdir.name / (mdir.name + ".npz")
            kinds = defaultdict(float)
            if npz.exists():
                r = Rec(npz)
                v = View(r, team)
                for ep in eps:
                    for u, (k, mm) in before(v, set(sent_units(v, ep)), ep["f"]).items():
                        kinds[k] += mm
            mir = Path(a.mirror) / ("%s-s%d" % (a.mirror_set, s)) / "infolog.txt"
            gx, mx = [], []
            for ep in eps:
                g = exchange(mdir / "infolog.txt", team, ep["f"], ep["f"] + WIN)
                mm = exchange(mir, team, ep["f"], ep["f"] + WIN) if mir.exists() else None
                gx.append(g)
                if mm is not None:
                    mx.append(mm)
                    diffs.append(g - mm)
            sent = sum(e["sent"] for e in eps)
            for k in ("contact-win", "contact-lose", "forward", "home"):
                tot[k] += kinds[k]
            tot["threats"] += len(tr)
            tot["answered"] += len(eps)
            tot["runs_answered"] += nans
            tot["sent"] += sent
            kk = " / ".join("%.0f" % kinds[k] for k in ("contact-win", "contact-lose", "forward", "home")) \
                if npz.exists() else "no recording yet"
            ex = ("%+.0f / %+.0f / %+.0f" % (np.mean(gx), np.mean(mx), np.mean(gx) - np.mean(mx))) if mx and gx \
                else (("%+.0f / no mirror log" % np.mean(gx)) if gx else "-")
            print("| %s s%d | t%d | %s | %d | %d | %.0f%% | %.0f | %s | %s |" % (
                st, s, team, result, len(tr), len(eps), 100.0 * nans / max(len(tr), 1), sent, kk, ex))
    tm = sum(tot[k] for k in ("contact-win", "contact-lose", "forward", "home"))
    print("\nall: threats %d, answered %d (%d of the threat runs, %.0f%%), metal sent %.0f" % (
        tot["threats"], tot["answered"], tot["runs_answered"], 100 * tot["runs_answered"] / max(tot["threats"], 1),
        tot["sent"]))
    if tm:
        print("sent metal found in the recordings, by what it was doing before: " + ", ".join(
            "%s %.0f%%" % (k, 100 * tot[k] / tm) for k in ("contact-win", "contact-lose", "forward", "home")))
    if diffs:
        d = np.array(diffs)
        rng = np.random.default_rng(0)
        bs = [rng.choice(d, len(d)).mean() for _ in range(2000)]
        print("exchange 120 s after an answer, grid minus mirror same window: mean %+.0f [90%% %+.0f, %+.0f], n %d "
              "(answers overlap in time, so the interval is optimistic)" % (d.mean(), np.percentile(bs, 5),
                                                                           np.percentile(bs, 95), len(d)))


if __name__ == "__main__":
    main()
