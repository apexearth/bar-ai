#!/usr/bin/env python3
"""Our own games made fit to learn from (12-25, apexearth's yes; results/opening/2026-12-22-bug-hunt.md).

    python tools/own_lessons.py make <game folder> ...      <game>/view-full -> views-full/own_<game>.npz and own-lessons/own_<game>.json
    python tools/own_lessons.py check <game folder> ...     what of it does not hold

1. Only orders the network chose: the recording also holds what helpers, the engine and the game gave. An order row counts as chosen when the AI's log has
   that choice (tools/own_orders.py): same command (an insert's is inside it), its unit among those ordered in that frame. The others stay in the file, marked:
   units' states come from them too (review 12-25).
2. Only our seat teaches: BARb's stays marked as an AI, ours is not.
3. A score per 2-minute stretch (tools/stretch_value.py: how much it raised the chance to win), from minute 3; opening_net.OWN reads it: good ones are shown
   more, bad ones and the first three minutes not at all."""
import json
import os
import pickle
import re
import sys
from collections import Counter
from pathlib import Path

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import own_orders  # noqa: E402
import stretch_value as sv  # noqa: E402
from approach import barb  # noqa: E402

OUT, VALUE = Path("G:/bar-ai-archive/own-lessons"), "G:/bar-ai-archive/tools-scratch/value/model.pkl"
BACK = 40        # frames from a choice to its last order row


def boxes(script):
    """[ally team, left, top, right, bottom] as shares of the map, from a start script."""
    out = []
    for m in re.finditer(r"\[allyteam(\d+)\]\s*\{(.*?)\}", script, re.I | re.S):
        q = {k.lower(): float(v) for k, v in re.findall(r"startrect(\w+)\s*=\s*([\d.]+)", m[2], re.I)}
        if len(q) == 4:
            out.append([int(m[1]), q["left"], q["top"], q["right"], q["bottom"]])
    return np.array(out, np.float32).reshape(-1, 5)


def chosen(o, t, L):
    """Rows of raw orders to keep: all of other sides, and of ours those the log has."""
    keep = o[:, 1] != t
    want = {}
    for r in L:
        if r[7] > 0:
            want.setdefault(int(r[4]), []).append((int(r[1]), int(r[2])))
    mine = np.nonzero(~keep)[0]
    group = {}
    for i in mine:
        c = int(o[i, 4])
        group.setdefault((int(o[i, 0]), int(o[i, 9]) if c == 1 and o[i, 16] >= 3 else c), []).append(i)      # an insert: the order in it
    for (f, c), ix in group.items():
        u = set(o[ix, 2].astype(int).tolist())
        if any(f - BACK <= h <= f + 2 and w in u for h, w in want.get(c, ())):
            keep[ix] = True
    return keep


def make(folder):
    folder = Path(folder)
    v = next(folder.glob("view-full/*.npz"))
    z = dict(np.load(v))
    m = json.loads(str(z["meta"]))
    foe = barb(v)
    ours = [int(t) for t, i in m["teams"].items() if i.get("ai") and int(t) not in foe]
    assert len(ours) == 1 and len(foe) == 1, "one seat of ours against one of BARb"
    t, name = ours[0], "own_" + folder.name
    L = own_orders.logged(folder)
    assert len(L) > 50, "no choices in the log"
    keep = chosen(z["orders"], t, L)
    n = int((z["orders"][:, 1] == t).sum())
    z["chosen"] = keep
    r = json.loads((folder / "result.json").read_text())["result"]
    m["teams"][str(t)]["ai"] = False
    m["teams"][str(t)]["skill"] = 55.0           # what the live AI is told of itself (log: skill)
    if r["winners"]:
        for k in (t, *foe):
            m["teams"][str(k)]["won"] = m["teams"][str(k)]["ally"] in [m["teams"][str(w)]["ally"] for w in r["winners"]]
    m["stem"] = name
    m["map"] = m.get("map") or v.stem.split("_")[2]
    z["meta"] = np.array(json.dumps(m))
    z["boxes"] = boxes((folder / "script.txt").read_text(errors="replace"))
    side = [q for q in sv.one((str(v), 1)) if q[0] != "error"]
    M = pickle.load(open(VALUE, "rb"))
    if side and r["winners"]:
        side[0] = (*side[0][:4], bool(m["teams"][str(t)]["won"]))
    if side and side[0][4] is None:      # no end known: a last stretch cut short says nothing
        k = (len(side[0][2]) - 1) // sv.SPAN * sv.SPAN + 1
        side[0] = (*side[0][:2], side[0][2][:k], side[0][3][:k], None)
    st = [(f, f + sv.STEP * sv.SPAN, round(float(p), 3), round(float(d), 3)) for f, p, d in sv.stretches(M, side[0]) if f >= 3 * 1800] if side else []
    OUT.mkdir(exist_ok=True)
    tmp = ex.VIEWS / (name + ".tmp.npz")
    np.savez_compressed(tmp, **z)
    os.replace(tmp, ex.VIEWS / (name + ".npz"))
    json.dump({"side": t, "won": m["teams"][str(t)].get("won"), "stretches": st, "refused": sorted({int(q[1]) for q in L if q[7] <= 0})}, open(OUT / (name + ".json"), "w"))
    print("%s: side %d, %s; order rows kept %d of %d; %d stretches, good %d, bad %d" % (name, t, {None: "undecided", True: "won", False: "lost"}[m["teams"][str(t)].get("won")], keep[z["orders"][:, 1] == t].sum(), n, len(st), sum(s[3] > .05 for s in st), sum(s[3] < -.05 for s in st)))


def check(folder):
    folder = Path(folder)
    name = "own_" + folder.name
    g, d = ex.Game(ex.VIEWS / (name + ".npz")), json.load(open(OUT / (name + ".json")))
    t, bad = d["side"], []
    D, M = own_orders.match(g, t, own_orders.logged(folder))
    if (M < 0).mean() > 0.005:      # one or two a game: a choice the recording cut or joined otherwise
        bad.append("%d decisions not chosen: %s" % ((M < 0).sum(), Counter(own_orders.NAME.get(int(q[1][0, 4]), str(int(q[1][0, 4]))) for q, x in zip(D, M) if x < 0).most_common(4)))
    got, L = set(M[M >= 0].tolist()), own_orders.logged(folder)
    lost = [i for i in range(len(L)) if L[i, 7] > 0 and i not in got and L[i, 4] not in (10, 16, 45, 50, 115)]      # drawn paths and repeated states join: not counted
    lost = [i for i in lost if not any(j in got and L[j, 2] == L[i, 2] and L[j, 4] == L[i, 4] and abs(L[j, 1] - L[i, 1]) <= BACK for j in range(max(0, i - 6), min(len(L), i + 7)))]      # beside one alike that is there: joined with it
    if len(lost) > 0.05 * len(L):
        bad.append("%d of %d choices are in no decision: %s" % (len(lost), len(L), Counter(own_orders.NAME.get(int(L[i, 4]), "build" if L[i, 4] < 0 else str(int(L[i, 4]))) for i in lost).most_common(4)))
    lag = np.array([q[0] - L[x, 1] for q, x in zip(D, M) if x >= 0])
    if len(lag) and np.percentile(lag, 90) > 10:       # training would show it what came after its choice
        bad.append("orders recorded late: middle %d frames, 90%% within %d" % (np.median(lag), np.percentile(lag, 90)))
    teach = [q for q in g.players() if not g.teams[q].get("ai")]
    if teach != [t]:
        bad.append("teachers %s, not our seat %d" % (teach, t))
    if g.boxes.shape != (2, 5):
        bad.append("start boxes %s" % (g.boxes.shape,))
    if not len(g.hits):
        bad.append("no hits")
    if g.ground is None:
        bad.append("no ground map")
    com = [r for r in g.dead if g.raw[int(r[2]), ex.STAT_NAMES.index("commander")] > 0]
    if d["won"] is not None and any((int(r[3]) == t) == d["won"] for r in com):
        bad.append("winner does not fit the commander that fell")
    print("%s: %d decisions, all right" % (name, len(D)) if not bad else "%s: %s" % (name, "; ".join(bad)))
    f = OUT / (name + ".json")
    d["fit"] = not bad
    json.dump(d, open(f, "w"))
    return not bad


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) < 2 or a[0] not in ("make", "check"):
        sys.exit(__doc__)
    for f in a[1:]:
        {"make": make, "check": check}[a[0]](f)
