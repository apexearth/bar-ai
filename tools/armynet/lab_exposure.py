#!/usr/bin/env python3
"""The first higher-tier lab and the army around it, players vs our games (the Fable session 11-29, his reading: players
build army before the lab and will not lose it while the lab builds; our AI goes up thin and the lab is killed).

Per side, the first factory under construction costing HT_X times the game's cheapest factory (unit samples, every
10 s; a lab never finished and gone before the game's end was killed). Ground truth throughout (counting, not inputs).
Army: armed mobile units built (commanders out). Income: the metal-equivalent income of the side's finished buildings
(the defs' income column: extraction, converters, energy at its metal price), the same measure for every dataset.
Matched moments: the same dataset, same game minute, same income band, the side with no factory of any kind in flight.

  (a) army metal at lab start, and army metal over income (seconds of income), vs matched
  (b) army metal lost per minute and the share of army metal in contact (an enemy armed unit within own range + 150)
      in the PRE_S before the start vs during the build, each vs matched (matched loss: the next 60 s)
  (c) exchange of fights: metal value of damage dealt by the army over damage taken by it, pre vs during (pooled)
  (d) attacked during the build (enemy armed mobile metal within NEAR_R of the site at least ATTACK_M, or the lab hit),
      and the end: lab killed / survived with army near (own army within NEAR_R at least the enemy's there) / away

    BARAI_ECO=1 python tools/armynet/lab_exposure.py [--players N] [--own-only] [--players-only]
"""
import json
import math
import re
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from data import find_games  # noqa: E402
from train import ROOTS, eco_games  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
HT_X = 2.5
PRE_S = 120
NEAR_R = 1500.0
ATTACK_M = 300.0
CONTACT_PAD = 150.0
MIN_CTRL = 5
G2_SETS = {"mvr-g2", "smoke-g2", "watch-g2", "watch-g2-noair"}


def kinds():
    return json.loads((REPO / "runtime" / "armynet" / "def_kinds.json").read_text())


KINDS = kinds()


class Rec:
    def __init__(self, path):
        z = np.load(path)
        self.path = Path(path)
        defs, names = z["defs"], z["def_names"] if "def_names" in z.files else []
        nd = int(defs[:, 0].max()) + 1
        self.cls = np.zeros(nd, np.int64)
        self.metal, self.hp, self.rng, self.arm, self.inc = (np.zeros(nd) for _ in range(5))
        self.fac = np.zeros(nd, bool)
        for i, r in enumerate(defs):
            d = int(r[0])
            self.cls[d], self.metal[d], self.hp[d], self.rng[d] = int(r[1]), r[2], r[3], r[5]
            self.arm[d] = r[6] + r[7]
            self.inc[d] = r[17] if len(r) > 17 else 0.0
            if i < len(names):
                self.fac[d] = bool(KINDS.get(str(names[i]), (False, False))[0])
        fc = self.metal[self.fac & (self.metal > 0)]
        self.ht = self.fac & (self.metal >= HT_X * (fc.min() if len(fc) else 1e9))
        self.names = {int(r[0]): str(names[i]) for i, r in enumerate(defs) if i < len(names)}
        u = z["units"]
        u = u[np.argsort(u[:, 0], kind="stable")]
        self.u = u
        self.f = u[:, 0].astype(np.int64)
        self.uid = u[:, 1].astype(np.int64)
        self.d = np.clip(u[:, 2].astype(np.int64), 0, nd - 1)
        self.team = u[:, 3].astype(np.int64)
        self.ally_of = {int(t[0]): int(t[1]) for t in z["teams"]}
        self.is_ai = {int(t[0]): bool(t[2]) for t in z["teams"]}
        dec, res = z["decisions"], z["result"]
        self.won = {}
        for t in self.ally_of:
            m = dec[:, 2] == t if len(dec) else np.zeros(0, bool)
            if m.any():
                self.won[t] = int(int(res[m][0]) == 1)
        self.end = int(self.f.max()) if len(self.f) else 0
        c = self.cls[self.d]
        self.army_row = np.isin(c, (3, 4)) & (self.arm[self.d] > 0) & (u[:, 9] >= 1.0)
        self.armed_row = (self.arm[self.d] > 0) & (u[:, 9] >= 1.0) & (c != 2) | (c == 2)
        self.static_row = c == 0
        # each uid: last frame, def, team, last build share
        o = np.lexsort((self.f, self.uid))
        uo, last_i = self.uid[o], o[np.r_[np.nonzero(np.diff(self.uid[o]))[0], len(o) - 1]]
        self.last = {int(self.uid[i]): (int(self.f[i]), int(self.d[i]), int(self.team[i]), float(u[i, 9]))
                     for i in last_i}
        first_i = o[np.r_[0, np.nonzero(np.diff(uo))[0] + 1]]
        self.utd = {int(self.uid[i]): (int(self.team[i]), int(self.d[i])) for i in first_i}
        self.hits = z["hits"] if "hits" in z.files else np.zeros((0, 4))
        self._index_flows()

    def _index_flows(self):
        """Per team: army deaths (frame, metal) and damage value dealt by / taken by its army, in frame order."""
        self.deaths = defaultdict(list)
        for uid, (lf, d, t, bp) in self.last.items():
            if lf < self.end - 300 and np.isin(self.cls[d], (3, 4)) and self.arm[d] > 0 and bp >= 1.0:
                self.deaths[t].append((lf, self.metal[d]))
        self.deaths = {t: np.array(sorted(v)) for t, v in self.deaths.items()}
        dealt, taken = defaultdict(list), defaultdict(list)
        for fr, a, v, dmg in self.hits:
            va = self.utd.get(int(v))
            if va is None:
                continue
            vt, vd = va
            val = min(dmg / max(self.hp[vd], 1.0), 1.0) * self.metal[vd]
            if np.isin(self.cls[vd], (3, 4)) and self.arm[vd] > 0:
                taken[vt].append((fr, val))
            aa = self.utd.get(int(a)) if a >= 0 else None
            if aa is not None:
                at, ad = aa
                if np.isin(self.cls[ad], (3, 4)) and self.arm[ad] > 0 and self.ally_of.get(at) != self.ally_of.get(vt):
                    dealt[at].append((fr, val))
        self.dealt = {t: self._cum(v) for t, v in dealt.items()}
        self.taken = {t: self._cum(v) for t, v in taken.items()}
        self.lab_hits = defaultdict(float)
        for fr, a, v, dmg in self.hits:
            self.lab_hits[(int(v), int(fr) // 300)] += dmg

    @staticmethod
    def _cum(v):
        v = np.array(sorted(v))
        return v[:, 0], np.cumsum(v[:, 1])

    @staticmethod
    def window(cum, lo, hi):
        if cum is None:
            return 0.0
        fr, cs = cum
        i, j = np.searchsorted(fr, [lo, hi], "right")
        return float((cs[j - 1] if j else 0.0) - (cs[i - 1] if i else 0.0))

    def lost(self, t, lo, hi):
        a = self.deaths.get(t)
        if a is None or not len(a):
            return 0.0
        s = (a[:, 0] > lo) & (a[:, 0] <= hi)
        return float(a[s, 1].sum())


def scan(rec, sides):
    """Moments (every 10-s building sample) and lab cases for the given sides."""
    u, f = rec.u, rec.f
    sframes = np.unique(f[rec.static_row])
    moments, cases = [], []
    first = {}
    track = {}
    for fr in sframes:
        lo, hi = np.searchsorted(f, fr, "left"), np.searchsorted(f, fr, "right")
        x, z, d, team, bp = u[lo:hi, 4], u[lo:hi, 5], rec.d[lo:hi], rec.team[lo:hi], u[lo:hi, 9]
        uid = rec.uid[lo:hi]
        ar, st = rec.army_row[lo:hi], rec.static_row[lo:hi]
        armed = (rec.arm[d] > 0) & (bp >= 1.0)
        ally = np.array([rec.ally_of.get(int(t_), -9) for t_ in team])
        for t in sides:
            a = rec.ally_of[t]
            mine = team == t
            m = ar & mine
            M = float(rec.metal[d[m]].sum())
            inc = float(rec.inc[d[st & mine & (bp >= 1.0)]].sum())
            foe = (ally != a) & (ally >= 0)
            fa = armed & foe
            contact = 0.0
            if M > 0 and fa.any():
                dist = np.hypot(x[m][:, None] - x[fa][None], z[m][:, None] - z[fa][None]).min(1)
                w = rec.metal[d[m]]
                contact = float(w[dist <= rec.rng[d[m]] + CONTACT_PAD].sum() / M)
            facfl = bool((st & mine & rec.fac[d] & (bp < 1.0)).any())
            mo = dict(t=t, f=int(fr), M=M, I=inc, contact=contact, facfl=facfl)
            moments.append(mo)
            # the first higher-tier lab
            if t not in first:
                h = np.nonzero(st & mine & rec.ht[d] & (bp < 1.0))[0]
                if len(h):
                    i = h[0]
                    first[t] = dict(t=t, uid=int(uid[i]), f0=int(fr), x=float(x[i]), z=float(z[i]), d=int(d[i]),
                                    M0=M, I0=inc, samples=[])
                    track[t] = first[t]
            c = track.get(t)
            if c is not None:
                k = np.nonzero(uid == c["uid"])[0]
                if len(k) and bp[k[0]] < 1.0:
                    fm = mobile_foe = foe & np.isin(rec.cls[d], (3, 4)) & armed
                    de = np.hypot(x - c["x"], z - c["z"])
                    c["samples"].append((int(fr), float(rec.metal[d[mobile_foe & (de <= NEAR_R)]].sum()),
                                         float(rec.metal[d[m & (de <= NEAR_R)]].sum()), fm.sum()))
                else:
                    c["f1"] = int(fr)
                    del track[t]
    for t, c in first.items():
        lf, _, _, lbp = rec.last.get(c["uid"], (0, 0, 0, 0.0))
        if "f1" not in c:
            c["f1"] = lf
        done = lbp >= 1.0 or any(True for _ in [0] if rec.last[c["uid"]][3] >= 1.0)
        c["killed"] = (not done) and lf < rec.end - 300
        c["unfinished_end"] = (not done) and lf >= rec.end - 300
        c["killed_after"] = done and lf < min(rec.end - 300, c["f1"] + 5400)
        c["lab_hit"] = any(rec.lab_hits.get((c["uid"], k_), 0) > 0 for k_ in range(c["f0"] // 300, c["f1"] // 300 + 1))
        c["won"] = rec.won.get(t)
        c["name"] = rec.names.get(c["d"], str(c["d"]))
        c["minute"] = c["f0"] / 1800.0
        cases.append(c)
    return moments, cases


def ibin(I):
    return int(np.clip(math.floor(math.log2(max(I, 0.5) / 5.0)), -2, 8))


def report(label, games):
    """games: list of (rec, sides)."""
    allm, allc = [], []
    for rec, sides in games:
        ms, cs = scan(rec, sides)
        for mo in ms:
            mo["rec"] = rec
            mo["loss60"] = rec.lost(mo["t"], mo["f"], mo["f"] + 1800)
            mo["dealt60"] = Rec.window(rec.dealt.get(mo["t"]), mo["f"], mo["f"] + 1800)
            mo["taken60"] = Rec.window(rec.taken.get(mo["t"]), mo["f"], mo["f"] + 1800)
        for c in cs:
            c["rec"] = rec
            c["moments"] = [mo for mo in ms if mo["t"] == c["t"]]
        allm += ms
        allc += [c for c in cs if c["f0"] >= PRE_S * 30]
    print("\n=== %s: %d games, %d sides with a first higher-tier lab (minute 2+), %d moments" %
          (label, len(games), len(allc), len(allm)))
    if not allc:
        return
    ctrl = defaultdict(list)
    for mo in allm:
        if not mo["facfl"] and mo["M"] >= 0:
            ctrl[(mo["f"] // 1800, ibin(mo["I"]))].append(mo)
    cm = {k: dict(M=np.mean([m["M"] for m in v]), MI=np.mean([m["M"] / max(m["I"], 1.0) for m in v]),
                  loss=np.mean([m["loss60"] for m in v]), contact=np.mean([m["contact"] for m in v]),
                  dealt=np.sum([m["dealt60"] for m in v]), taken=np.sum([m["taken60"] for m in v]))
          for k, v in ctrl.items() if len(v) >= MIN_CTRL}

    def key(f, I):
        return (f // 1800, ibin(I))

    # (a)
    a_rows = [(c["M0"], c["M0"] / max(c["I0"], 1.0), cm[key(c["f0"], c["I0"])]["M"], cm[key(c["f0"], c["I0"])]["MI"])
              for c in allc if key(c["f0"], c["I0"]) in cm]
    if a_rows:
        a = np.array(a_rows)
        print("(a) at lab start (n %d, minute median %.1f, income median %.1f): army %.0f vs matched %.0f (ratio %.2f, "
              "median ratio %.2f); army/income %.0f s vs %.0f s"
              % (len(a), np.median([c["minute"] for c in allc]), np.median([c["I0"] for c in allc]), a[:, 0].mean(),
                 a[:, 2].mean(), a[:, 0].mean() / max(a[:, 2].mean(), 1), np.median(a[:, 0] / np.maximum(a[:, 2], 1)),
                 a[:, 1].mean(), a[:, 3].mean()))
        below = np.mean(a[:, 0] < 0.5 * a[:, 2])
        print("    sides with under half the matched army at the start: %.0f%%" % (100 * below))
    # (b), (c)
    for win in ("pre", "during"):
        loss, closs, cont, ccont, dealt, taken, mins = [], [], [], [], 0.0, 0.0, 0.0
        cdealt, ctaken = 0.0, 0.0
        for c in allc:
            rec, t = c["rec"], c["t"]
            lo, hi = (c["f0"] - PRE_S * 30, c["f0"]) if win == "pre" else (c["f0"], max(c["f1"], c["f0"] + 300))
            dur = (hi - lo) / 1800.0
            loss.append(rec.lost(t, lo, hi) / dur)
            dealt += Rec.window(rec.dealt.get(t), lo, hi)
            taken += Rec.window(rec.taken.get(t), lo, hi)
            mins += dur
            ws = [mo for mo in c["moments"] if lo <= mo["f"] < hi or (win == "during" and mo["f"] == lo)]
            ks = [key(mo["f"], mo["I"]) for mo in ws if key(mo["f"], mo["I"]) in cm]
            if ws:
                cont.append(np.mean([mo["contact"] for mo in ws]))
            if ks:
                closs.append(np.mean([cm[k]["loss"] for k in ks]))
                ccont.append(np.mean([cm[k]["contact"] for k in ks]))
                cdealt += np.mean([cm[k]["dealt"] for k in ks])
                ctaken += np.mean([cm[k]["taken"] for k in ks])
        print("(b) %-6s army lost %.0f metal/min vs matched %.0f; in contact %.3f vs matched %.3f"
              % (win, np.mean(loss), np.mean(closs) if closs else float("nan"), np.mean(cont) if cont else float("nan"),
                 np.mean(ccont) if ccont else float("nan")))
        print("(c) %-6s exchange dealt/taken %.2f (dealt %.0f, taken %.0f over %.0f side-minutes); matched %.2f"
              % (win, dealt / max(taken, 1.0), dealt, taken, mins, cdealt / max(ctaken, 1.0)))
    # (d)
    rows = []
    for c in allc:
        s = c["samples"]
        att = [x for x in s if x[1] >= ATTACK_M]
        attacked = bool(att) or c["lab_hit"]
        if att:
            worst = max(att, key=lambda x: x[1])
            near = worst[2] >= worst[1]
        elif s:
            near = max(x[2] for x in s) > 0
        else:
            near = False
        rows.append((attacked, near, c["killed"], c["won"], c["unfinished_end"], c["killed_after"],
                     c["M0"], c["I0"]))
    r = rows
    n = len(r)
    print("(d) build median %.0f s; attacked during the build: %d of %d (%.0f%%); lab hit %d"
          % (np.median([(c["f1"] - c["f0"]) / 30 for c in allc]), sum(x[0] for x in r), n,
             100 * sum(x[0] for x in r) / n, sum(c["lab_hit"] for c in allc)))
    for lab, sel in (("attacked, army near", lambda x: x[0] and x[1]), ("attacked, army away", lambda x: x[0] and not x[1]),
                     ("not attacked", lambda x: not x[0])):
        q = [x for x in r if sel(x)]
        if q:
            w = [x[3] for x in q if x[3] is not None]
            print("    %-22s n %3d: lab killed %3d (%.0f%%), killed within 3 min of finishing %d, side won %s"
                  % (lab, len(q), sum(x[2] for x in q), 100 * sum(x[2] for x in q) / len(q), sum(x[5] for x in q),
                     "%.0f%%" % (100 * np.mean(w)) if w else "-"))
    k = [x for x in r if x[2]]
    print("    labs killed %d of %d (%.0f%%); unfinished at game end %d" % (len(k), n, 100 * len(k) / n,
                                                                         sum(x[4] for x in r)))
    if a_rows:
        thin = [x for x, c in zip(r, allc) if key(c["f0"], c["I0"]) in cm and c["M0"] < 0.5 * cm[key(c["f0"], c["I0"])]["M"]]
        thick = [x for x, c in zip(r, allc) if key(c["f0"], c["I0"]) in cm and c["M0"] >= 0.5 * cm[key(c["f0"], c["I0"])]["M"]]
        for lab, q in (("thin at start (<half matched)", thin), ("not thin", thick)):
            if q:
                w = [x[3] for x in q if x[3] is not None]
                print("    %-30s n %3d: attacked %.0f%%, lab killed %.0f%%, side won %s"
                      % (lab, len(q), 100 * np.mean([x[0] for x in q]), 100 * np.mean([x[2] for x in q]),
                         "%.0f%%" % (100 * np.mean(w)) if w else "-"))
    names = defaultdict(int)
    for c in allc:
        names[c["name"]] += 1
    print("    labs: " + ", ".join("%s %d" % kv for kv in sorted(names.items(), key=lambda kv: -kv[1])[:10]))


def own_sets():
    """Our games on normal maps: each side labelled rules / G2 / other model (the set log's model seat)."""
    root = REPO / "runtime" / "armynet" / "own-games"
    out = defaultdict(list)
    for sd in sorted(root.iterdir()):
        s = sd.name
        if not sd.is_dir() or not (s.startswith("mvr-") or s in G2_SETS):
            continue
        log = REPO / "runtime" / "armynet" / ("mvr-%s.log" % s)
        seat = {}
        if log.exists():
            for ln in log.read_text(errors="replace").splitlines():
                m = re.match(r"seed (\d+) model t(\d)", ln)
                if m:
                    seat[int(m.group(1))] = int(m.group(2))
        for p in sorted(sd.rglob("*.npz")):
            m = re.search(r"-s(\d+)$", p.parent.name)
            sd_ = int(m.group(1)) if m else None
            mt = seat.get(sd_) if sd_ is not None else (seat[next(iter(seat))] if len(seat) == 1 else None)
            if mt is None:
                continue
            out[p].append((mt, "G2" if s in G2_SETS else "other model"))
            out[p].append((1 - mt, "rules"))
    return out


def main(a):
    if "--own-only" not in a:
        ps = eco_games(find_games(ROOTS))
        if "--players" in a:
            ps = ps[:int(a[a.index("--players") + 1])]
        games = []
        for p in ps:
            try:
                rec = Rec(p)
            except Exception as e:  # noqa: BLE001
                print("skip", p, e, file=sys.stderr)
                continue
            games.append((rec, [t for t, al in rec.ally_of.items() if t >= 0 and not rec.is_ai.get(t, False)]))
        report("players (all sidecar games)", games)
    if "--players-only" not in a:
        by_kind = defaultdict(list)
        for p, seats in own_sets().items():
            rec = Rec(p)
            for t, kind in seats:
                by_kind[kind].append((rec, [t]))
        for kind in ("rules", "G2", "other model"):
            report("ours: %s seats (normal maps, vs the other seat)" % kind, by_kind[kind])


if __name__ == "__main__":
    main(sys.argv[1:])
