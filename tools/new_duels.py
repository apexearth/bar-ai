#!/usr/bin/env python3
"""The next long run's games: a run's list and the new one-against-one games of people beside it (12-28).

    python tools/new_duels.py candidates <base games.txt> <out.txt>     views of two people, one a side, not in the base list, on a map with metal spots
    python tools/new_duels.py join <base games.txt> <candidates.txt> <out.txt>     base + candidates that have a senders file and hits

A new game that the held-out rule would put into the exam is left out, so the exam stays the base run's own."""
import json, sys      # noqa: E401
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
A = Path("G:/bar-ai-archive"); V = A / "views-full"
rd = lambda p: [x.strip() for x in open(p, encoding="utf-8") if x.strip()]      # noqa: E731


def look(name):
    try:
        z = np.load(V / name); m = json.loads(str(z["meta"])); t = list(m["teams"].values())
        t = [x for x in t if x.get("name")]
        if len(m["teams"]) < 2 or len(t) != 2 or t[0]["ally"] == t[1]["ally"]: return name, "not one against one"
        if any(x.get("skill") is None for x in t): return name, "no rating"
        if not len(z["spots"]): return name, "metal everywhere"
        if not len(z["hits"]): return name, "no hits"
        if z["units"][-1, 0] < 1800 * 3: return name, "under three minutes"
        return name, min(float(x["skill"]) for x in t)
    except Exception as e:      # noqa: BLE001
        return name, "unreadable: " + type(e).__name__


def main(a):
    sys.path.insert(0, str(Path(__file__).resolve().parent)); import opening_net as on      # noqa: E401
    base = rd(a[1])
    if a[0] == "candidates":
        todo = sorted(p.name for p in V.glob("*.npz") if ".tmp" not in p.name and p.name not in set(base))
        with ProcessPoolExecutor(5) as p: R = list(p.map(look, todo, chunksize=8))
        ok = [(n, s) for n, s in R if isinstance(s, float)]; held = [n for n, _ in ok if on.held_out(Path(n), "game")]
        keep = [(n, s) for n, s in ok if n not in set(held)]
        Path(a[2]).write_text("\n".join(n for n, _ in keep) + "\n", encoding="utf-8")
        print(len(todo), "views outside the base list; left out:", dict(Counter(s for _, s in R if isinstance(s, str))), "| exam rule:", len(held))
        print("kept", len(keep), "| weaker player's rating, tenths:", np.percentile([s for _, s in keep], [10, 25, 50, 75, 90]).round(1).tolist())
        print("maps", len({n.split("_", 2)[2].rsplit("_", 1)[0] for n, _ in keep}), Counter(n.split("_", 2)[2].rsplit("_", 1)[0] for n, _ in keep).most_common(6))
    else:
        new = [n for n in rd(a[2]) if (A / "senders" / n).exists() and (A / "hits" / n).exists()]
        Path(a[3]).write_text("\n".join(base + new) + "\n", encoding="utf-8")
        print("base", len(base), "+ new", len(new), "(no senders or hits file, tools/senders.py and tools/hits.py:", len(rd(a[2])) - len(new), ") =", len(set(base + new)))


if __name__ == "__main__":
    main(sys.argv[1:]) if len(sys.argv) > 3 else print(__doc__)
