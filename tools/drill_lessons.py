#!/usr/bin/env python3
"""Rounds of tools/drill.py --rounds made fit to learn from, and what they show.

    python tools/drill_lessons.py show [version] ... [--test]   a table per version (--test: only seeds 101-108, the test): alive, killed, health, by kind and size of the attack
    python tools/drill_lessons.py make <drill folder> ...     recorded again, only orders the network chose, a score a round -> views-full/own_<folder>.npz + own-lessons

The score of a round: 0 when the commander died; else 0.5, +0.3 for the share of the attack killed, +0.2 for the health he has left. What counts for training is how much
better that is than the average round of the same kind and size by the same version (at least 4 of them): well above it is shown twice, about it half the time, below it or dead never
(opening_net.own_times). So a hard attack survived teaches more than an easy one, and hiding teaches less than killing."""
import json
import os
import re
import subprocess
import sys
from collections import defaultdict
from pathlib import Path

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent))
ROUNDS, SMOKE, FOES = Path("G:/bar-ai-archive/drill-rounds.jsonl"), Path("G:/bar-ai-archive/native-smoke"), {"tanks": (110, 0), "shells": (110, 135), "both": (110, 135)}


def score(r):
    if r["kind"] == "raid":      # what they wrecked of what was there, less what it cost of the raiders and all else of ours
        return min(r["theirs_lost"] / max(r["came"], 1), 1) - 0.5 * min(r["ours_lost"] / max(r["came"], 1), 1)
    return 0.0 if not r["com_alive"] else 0.5 + 0.3 * min(r["theirs_lost"] / max(r["came"], 1), 1) + 0.2 * r["health"]


def stood(game):
    """Rounds of a game whose attackers stood where they were put, without an order (a bug of 12-26): no attack, so no round."""
    p = SMOKE / game / "infolog.txt"
    t = p.read_text("utf-8", errors="replace") if p.exists() else ""
    return {int(r) for r, n, o in re.findall(r"\[DRILL_FOES\] round=(\d+) t=60 n=(\d+) away=-?\d+ ordered=(\d+)", t) if int(n) and not int(o)}


def load():
    out, idle = [], {}
    for x in ROUNDS.read_text(encoding="utf-8").splitlines():
        r = json.loads(x)
        guns = 0 if r["kind"] in ("raid", "walk") else {"tanks": 0, "shells": max(r["foes"] * 2 // 3, 1), "both": max(r["foes"] // 3, 1)}[r["kind"]]
        r["came"] = (r["foes"] - guns) * 110 + guns * 135      # metal; checked against what a wiped-out attack was worth
        r["came"] = r.get("worth") or r["came"]
        if r["kind"] not in ("raid", "walk"):
            if r["game"] not in idle:
                idle[r["game"]] = stood(r["game"])
            if r["round"] in idle[r["game"]]:
                continue
        if r["left"] == 0:
            r["score"] = score(r)
            out.append(r)
    return out


def average(R):
    t = defaultdict(list)
    for r in R:
        t[r["version"] + (" fair" if r.get("fair") else ""), r["kind"], r["foes"]].append(r["score"])
        t[r["version"] + (" fair" if r.get("fair") else ""), r["kind"], None].append(r["score"])
    return lambda r: float(np.mean(t[r["version"] + (" fair" if r.get("fair") else ""), r["kind"], r["foes"]] if len(t[r["version"] + (" fair" if r.get("fair") else ""), r["kind"], r["foes"]]) >= 4 else t[r["version"] + (" fair" if r.get("fair") else ""), r["kind"], None]))


def show(which, test=False):
    t = defaultdict(list)
    for r in load():
        if test and not 101 <= r["seed"] <= 108:
            continue
        for k in ((r["version"] + (" fair" if r.get("fair") else ""), r["kind"], r["foes"]), (r["version"] + (" fair" if r.get("fair") else ""), "all", 0)):
            t[k].append(r)
    for k, v in sorted(t.items()):
        if which and k[0].split()[0] not in which:
            continue
        m = lambda f: float(np.mean([f(r) for r in v]))       # noqa: E731
        p = m(lambda r: r["com_alive"])
        print("%-14s %-7s %2d: %3d rounds, alive %3.0f%% (+-%2.0f), killed %3.0f%% of the attack, health if alive %3.0f%%, d-guns %.1f, score %.2f" % (
            *k, len(v), 100 * p, 100 * np.sqrt(p * (1 - p) / len(v)), 100 * m(lambda r: min(r["theirs_lost"] / r["came"], 1)),
            100 * np.mean([r["health"] for r in v if r["com_alive"]] or [0]), m(lambda r: r["dguns"]), m(lambda r: r["score"])))


def make(folder):
    import examples as ex
    import own_lessons as ol
    import own_orders
    import replay_orders  # noqa: F401
    folder, tools = SMOKE / Path(folder).name, Path(__file__).parent
    name, R = "own_" + folder.name, load()
    avg, mine = average(R), [r for r in R if r["game"] == folder.name]
    assert mine, "no rounds of " + folder.name
    if not list(folder.glob("view-full/*.npz")):
        demo = next(folder.glob("*.sdfz"))
        subprocess.run([sys.executable, tools / "replay_orders.py", "one", demo, folder / "rec-full" / demo.stem], check=True, capture_output=True)
        import game_view
        game_view.view_one((folder / "rec-full" / demo.stem, None, 0, False, str(folder / "view-full")))
    z = dict(np.load(next(folder.glob("view-full/*.npz"))))
    m = json.loads(str(z["meta"]))
    keep = ol.chosen(z["orders"], 0, own_orders.logged(folder))
    z["chosen"] = keep
    m["teams"]["0"].update(ai=False, skill=55.0)
    m["map"] = m.get("map") or next(folder.glob("view-full/*.npz")).stem.split("_")[2]
    m["stem"] = name
    z["meta"], z["boxes"] = np.array(json.dumps(m)), ol.boxes((folder / "script.txt").read_text(errors="replace"))
    # to the commander's death or the round's end; not the second after the placing, which is the drill's
    st = [(r["from"] + 40, r["to"], 0.5, round(r["score"] - avg(r), 3) if r["com_alive"] else -1.0) for r in mine]      # a death is never a lesson, also where every try died
    tmp = ex.VIEWS / (name + ".tmp.npz")
    np.savez_compressed(tmp, **z)
    os.replace(tmp, ex.VIEWS / (name + ".npz"))
    # an order to several builders at once comes out as one a builder, and the log names the first: the others are left out, and their moments too (12-25)
    g, L = ex.Game(ex.VIEWS / (name + ".npz")), own_orders.logged(folder)
    D, M = own_orders.match(g, 0, L)
    odd = [q for q, x in zip(D, M) if x < 0]
    if len(odd) > 0.05 * len(D):
        raise SystemExit("%s: %d of %d decisions are not in the log" % (name, len(odd), len(D)))
    o = z["orders"]
    for q in odd:
        keep[(o[:, 1] == 0) & (np.abs(o[:, 0] - q[0]) <= 1) & (o[:, 4] == q[1][0, 4]) & np.isin(o[:, 2], q[1][:, 2])] = False
    if odd:
        z["chosen"] = keep
        np.savez_compressed(tmp, **z)
        os.replace(tmp, ex.VIEWS / (name + ".npz"))
    json.dump({"side": 0, "won": None, "stretches": st, "refused": sorted({int(q[1]) for q in L if q[7] <= 0} | {int(q[0]) for q in odd})}, open(ol.OUT / (name + ".json"), "w"))
    print("%s: left out %d of %d;" % (name, len(odd), len(D)), end=" ")
    print("%s: %d rounds, above %d, about %d, below %d" % (name, len(st), sum(d > 0.05 for *_, d in st), sum(abs(d) <= 0.05 for *_, d in st), sum(d < -0.05 for *_, d in st)))
    return ol.check(folder)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["show"]:
        show([x for x in a[1:] if x != "--test"], "--test" in a)
    elif a[:1] == ["make"]:
        for f in a[1:]:
            make(f)
    else:
        sys.exit(__doc__)
