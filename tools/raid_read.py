"""How each round of tools/drill.py --raid went, from its recording: did the raiders go in, how many together, did they leave with more to wreck and enough of them alive?
    python tools/raid_read.py <drill folder> ...
In: a raider within its own range (+60) of something of theirs. Left early: at the end of being in, half or more of those that went in alive, a quarter or more of the place standing,
and they were 400 further off within 10 s. Together: the most of them in at one time, as a share of all."""
import glob, json, subprocess, sys
from pathlib import Path
import numpy as np
T = Path(__file__).resolve().parent; sys.path.insert(0, str(T))
import examples as ex, game_view as gv  # noqa: E402
ROUNDS = [json.loads(x) for x in open("G:/bar-ai-archive/drill-rounds.jsonl")]; c = ex.STAT_NAMES.index


def read(name):
    d = Path("G:/bar-ai-archive/native-smoke") / name
    if not glob.glob(str(d / "view-full/*.npz")):
        demo = next(d.glob("*.sdfz")); subprocess.run([sys.executable, T / "replay_orders.py", "one", demo, d / "rec-full" / demo.stem], check=True, capture_output=True)
        gv.view_one((d / "rec-full" / demo.stem, None, 0, False, str(d / "view-full")))
    g = ex.Game(glob.glob(str(d / "view-full/*.npz"))[0]); R, out = g.raw, []; metal = R[:, c("metal")]
    for r in [r for r in ROUNDS if r["game"] == name and r["kind"] == "raid"]:
        a, b = r["from"], r["to"]; s = g.snapshot(a + 70); k = s[:, 2].astype(int)
        w = s[(s[:, 3] == 1)]; mine = s[(s[:, 3] == 0) & (R[k, c("speed")] > 60) & (R[k, c("buildpower")] <= 0) & (R[k, c("ground_dps")] > 0)]
        far = np.hypot(mine[:, None, 4] - w[None, :, 4], mine[:, None, 5] - w[None, :, 5]).min(1); ids = mine[(far > 500) & (far < 1700), 1]; reach = float(R[int(mine[0, 2]), c("range")]) if len(mine) else 0
        n, most, first, last, alive_then = len(ids), 0, None, None, 0; near = {}
        for f in range(a + 70, b, 30):
            q = g.snapshot(f); me = q[np.isin(q[:, 1], ids)]; t = q[(q[:, 3] == 1)]
            if not len(me) or not len(t): break
            m = np.hypot(me[:, None, 4] - t[None, :, 4], me[:, None, 5] - t[None, :, 5]).min(1); near[f] = float(np.median(m)); i = int((m < reach + 60).sum()); most = max(most, i)
            if i:
                first = first or f; last, alive_then, left = f, len(me), float(metal[t[:, 2].astype(int)].sum())
        o = g.orders[(g.orders[:, 1] == 0) & np.isin(g.orders[:, 2], ids) & (g.orders[:, 0] >= a + 40) & (g.orders[:, 0] < b)]
        early = last is not None and alive_then >= n / 2 and left >= r["worth"] / 4 and last < b - 330 and near.get(last + 300, 0) > near[last] + 400
        out.append({"n": n, "worth": r["worth"], "wrecked": r["theirs_lost"], "in": first is not None, "in_s": None if first is None else (first - a) / 30, "together": most / max(n, 1), "early": early, "orders": len(np.unique(o[:, 0])), "lost": r["ours_lost"]})
    return out


if __name__ == "__main__":
    for x in sys.argv[1:]:
        L = read(Path(x).name); N = max(len(L), 1); print("%s: %d raids; went in %d, never %d; left early %d; at most %.0f%% of them in at once; wrecked %.0f%% of the place" % (Path(x).name, len(L), sum(q["in"] for q in L), sum(not q["in"] for q in L), sum(q["early"] for q in L), 100 * np.mean([q["together"] for q in L]), 100 * np.mean([min(q["wrecked"] / q["worth"], 1) for q in L])))
        for q in L: print("   %2d raiders, place worth %4d: wrecked %4d, ours lost %4d, %s, at most %3.0f%% in at once, ordered %d times%s" % (q["n"], q["worth"], q["wrecked"], q["lost"], "in after %2.0f s" % q["in_s"] if q["in"] else "NEVER IN", 100 * q["together"], q["orders"], ", LEFT EARLY" if q["early"] else ""))
