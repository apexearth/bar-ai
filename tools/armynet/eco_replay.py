#!/usr/bin/env python3
"""The economy a replay gives, in the bridge's terms (the Fable session 11-29, his ask: the model reads the economy).

From a recording's eco.txt.gz (R lines: team resources each second; Q lines: def kinds) and its orders.txt.gz
(D lines and the U samples), per team, at any frame f:
  B: metal income, pull, stored, storage; energy income, pull, stored; army spend per second -- as the bridge's
     B line: means of the 1-s samples in (f - 300, f], army spend the metal put into armed mobile units (finished at
     cost, building at cost x progress) over those 10 s;
  L: the team's buildings in flight (static, progress under 1): every factory and the ECO_TOP costliest others, with
     def, x, z, cost, share built, kind (lab, gantry = GANTRY_X x the cheapest factory, energy, other).
Ordered-not-started builds are not here (the bridge's built-0 lines); a reader comparing the two drops those.

    python tools/armynet/eco_replay.py validate <recording dir> --serve-log <serve log> --team N
    python tools/armynet/eco_replay.py kinds <recording dir> [...]   (runtime/armynet/def_kinds.json)
compares this against the serve log's 'economy: B ... | large builds: ...' lines and prints the error per field.
"""
import argparse
import gzip
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

ECO_TOP = 6
GANTRY_X = 8.0
B_FIELDS = ("metal income", "metal pull", "metal stored", "metal storage", "energy income", "energy pull",
            "energy stored", "army spend")


class EcoReplay:
    def __init__(self, rec_dir, with_units=True):
        d = Path(rec_dir)
        self.r = defaultdict(list)   # team -> rows (frame, mc, ms, mp, mi, me, ec, es, ep, ei, ee)
        self.q = {}                  # defid -> (factory, energy maker, metal storage, energy storage)
        self.n = defaultdict(list)   # team -> buildings under construction each second (frame, uid, def, x, z, bp)
        with gzip.open(d / "eco.txt.gz", "rt", encoding="utf-8", errors="replace") as fh:
            for ln in fh:
                p = ln.split()
                if not p:
                    continue
                if p[0] == "R":
                    self.r[int(p[2])].append([int(p[1])] + [float(v) for v in p[3:13]])
                elif p[0] == "N":
                    self.n[int(p[4])].append((int(p[1]), int(p[2]), int(p[3]), float(p[5]), float(p[6]),
                                              float(p[7])))
                elif p[0] == "Q":
                    self.q[int(p[1])] = (p[2] == "1", p[3] == "1", float(p[4]), float(p[5]))
        self.r = {t: np.array(v) for t, v in self.r.items()}
        self.units = None
        if with_units:
            self._read_units(d / "orders.txt.gz")

    def _read_units(self, path):
        self.dname, self.dcls, self.dmetal, self.darmed = {}, {}, {}, {}
        rows = defaultdict(list)     # team -> (frame, uid, def, x, z, build)
        with gzip.open(path, "rt", encoding="utf-8", errors="replace") as fh:
            for ln in fh:
                if ln[0] == "U":
                    p = ln.split()
                    rows[int(p[4])].append((int(p[1]), int(p[2]), int(p[3]), float(p[5]), float(p[6]), float(p[10])))
                elif ln[0] == "D":
                    p = ln.split()
                    i = int(p[1])
                    self.dname[i], self.dcls[i], self.dmetal[i] = p[2], p[3], float(p[4])
                    self.darmed[i] = float(p[8]) + float(p[9]) > 0
        self.units = {t: np.array(v) for t, v in rows.items()}
        labs = [self.dmetal[i] for i, k in self.q.items() if k[0] and self.dmetal.get(i, 0) > 0]
        self.min_lab = min(labs) if labs else 0.0

    def b(self, team, f):
        """The B fields at frame f, or None before the first second."""
        r = self.r.get(team)
        if r is None:
            return None
        w = r[(r[:, 0] > f - 300) & (r[:, 0] <= f)]
        if not len(w):
            return None
        m = w.mean(0)
        return [m[4], m[3], m[1], m[2], m[9], m[8], m[6], self.army_spend(team, f)]

    def _army_metal(self, team, f):
        """Metal in our armed mobile units by frame f: finished at cost (each once, kept after death), building at
        cost x progress (the latest sample at or before f)."""
        u = self.units.get(team)
        if u is None:
            return 0.0
        u = u[u[:, 0] <= f]
        done, prog = {}, {}
        for fr, uid, d, x, z, b in u:
            d = int(d)
            if self.dcls.get(d) in ("static", "builder", "com") or not self.darmed.get(d):
                continue
            if b >= 1.0:
                done[int(uid)] = self.dmetal[d]
                prog.pop(int(uid), None)
            elif int(uid) not in done:
                prog[int(uid)] = (fr, self.dmetal[d] * b)
        # a unit still building whose last sample is old has died or finished unseen: drop it
        live = sum(v for fr, v in prog.values() if f - fr <= 60)
        return sum(done.values()) + live

    def army_spend(self, team, f):
        if self.units is None:
            return float("nan")
        return (self._army_metal(team, f) - self._army_metal(team, f - 300)) / 10.0

    def l(self, team, f):
        """(def name, x, z, cost, built, kind) of the team's buildings in flight at frame f."""
        last = {}
        if self.n:
            # eco v2: the second's buildings under construction (N lines)
            s = f // 30 * 30
            for fr, uid, d, x, z, b in self.n.get(team, []):
                if fr == s:
                    last[uid] = (fr, d, x, z, b)
        else:
            u = self.units.get(team)
            if u is None:
                return []
            u = u[(u[:, 0] <= f) & (u[:, 0] > f - 330)]
            for fr, uid, d, x, z, b in u:
                last[int(uid)] = (fr, int(d), x, z, b)
        labs, other = [], []
        for uid, (fr, d, x, z, b) in last.items():
            if b >= 1.0 or self.dcls.get(d) != "static":
                continue
            fac, en = self.q.get(d, (False, False, 0, 0))[:2]
            cost = self.dmetal.get(d, 0.0)
            kind = (("gantry" if self.min_lab > 0 and cost >= GANTRY_X * self.min_lab else "lab") if fac
                    else "energy" if en else "other")
            row = (self.dname.get(d, str(d)), x, z, cost, b, kind)
            (labs if fac else other).append(row)
        other.sort(key=lambda r: -r[3])
        return labs + other[:ECO_TOP]


BLINE = re.compile(r"^frame (\d+) economy: B (\S+(?: \S+){8}) \| large builds: (.*)$")


def validate(a):
    e = EcoReplay(a.rec)
    got = defaultdict(list)
    lmatch = [0, 0, 0, []]   # bridge builds in flight, matched in the replay, replay-only, |built| errors
    n = 0
    for ln in open(a.serve_log, encoding="utf-8", errors="replace"):
        m = BLINE.match(ln.strip())
        if not m:
            continue
        v = [float(x) for x in m.group(2).split()]
        f = int(v[0])
        r = e.b(a.team, f)
        if r is None:
            continue
        n += 1
        for i, name in enumerate(B_FIELDS):
            got[name].append((v[i + 1], r[i]))
        lb = []
        if m.group(3).strip() != "none":
            for it in m.group(3).split(";"):
                p = it.split()
                if len(p) >= 6 and float(p[4]) > 0:
                    lb.append((p[0], float(p[1]), float(p[2]), float(p[3]), float(p[4]), p[5]))
        lr = e.l(a.team, f)
        used = set()
        for b in lb:
            lmatch[0] += 1
            j = next((k for k, r_ in enumerate(lr) if k not in used and r_[0] == b[0]
                      and np.hypot(r_[1] - b[1], r_[2] - b[2]) <= 96), None)
            if j is not None:
                used.add(j)
                lmatch[1] += 1
                lmatch[3].append(abs(lr[j][4] - b[4]))
        lmatch[2] += len(lr) - len(used)
    print("%d bridge B lines compared (team %d, %s)" % (n, a.team, a.rec))
    print("| field | bridge mean | replay mean | mean abs error | relative | corr |")
    print("|---|---|---|---|---|---|")
    for name in B_FIELDS:
        x = np.array(got[name])
        if not len(x):
            continue
        err = np.abs(x[:, 0] - x[:, 1])
        c = np.corrcoef(x[:, 0], x[:, 1])[0, 1] if x[:, 0].std() > 0 and x[:, 1].std() > 0 else float("nan")
        print("| %s | %.1f | %.1f | %.2f | %.3f | %.3f |" % (name, x[:, 0].mean(), x[:, 1].mean(), err.mean(),
                                                            err.mean() / max(abs(x[:, 0]).mean(), 1e-6), c))
    print("large builds in flight (built > 0): bridge %d, found in the replay %d (same def within 96), replay-only %d; "
          "share built mean abs error %s" % (lmatch[0], lmatch[1], lmatch[2],
                                             "%.3f" % np.mean(lmatch[3]) if lmatch[3] else "-"))


def kinds(rec_dirs, out="runtime/armynet/def_kinds.json"):
    """def name -> [factory, makes energy], from recordings' Q lines and their D names, merged into out (serve reads
    it in play, where the bridge gives names only)."""
    import json
    p = Path(out)
    have = json.load(open(p)) if p.exists() else {}
    for d in rec_dirs:
        e = EcoReplay(d, with_units=False)
        names = {}
        with gzip.open(Path(d) / "orders.txt.gz", "rt", encoding="utf-8", errors="replace") as fh:
            for ln in fh:
                if ln[0] == "D":
                    v = ln.split()
                    names[int(v[1])] = v[2]
                elif ln[0] == "U":
                    break
        for i, k in e.q.items():
            if i in names:
                have[names[i]] = [bool(k[0]), bool(k[1])]
    json.dump(have, open(p, "w"), indent=0, sort_keys=True)
    print("%s: %d defs, %d factories, %d energy makers" % (p, len(have), sum(v[0] for v in have.values()),
                                                         sum(v[1] for v in have.values())))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["validate", "kinds"])
    ap.add_argument("rec", nargs="+")
    ap.add_argument("--serve-log")
    ap.add_argument("--team", type=int)
    a = ap.parse_args()
    if a.cmd == "kinds":
        kinds(a.rec)
        return
    a.rec, a.serve_log = a.rec[0], a.serve_log
    validate(a)


if __name__ == "__main__":
    sys.exit(main())
