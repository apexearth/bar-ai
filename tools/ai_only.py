"""The trial set: only games of people against AI (12-25, apexearth's idea). Puts the views of G:/bar-ai-archive/ai-views and eco-views beside the others, their hits with them,
the people's sides to learn from in views-full/sides.json (those already named there stay), and writes the list.
    python tools/ai_only.py <out list>       then: python tools/senders.py <out list>
The winners come from the lists the games were picked by (the recordings do not say): ai-games.jsonl; the economy games were picked as won ones.
Sides: people, on a side that won, against sides of AIs only. A game with no known winner is left out."""
import json, os, sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).resolve().parent))
import hits  # noqa: E402
A = Path("G:/bar-ai-archive"); V = A / "views-full"; SF = V / "sides.json"
if __name__ == "__main__":
    S, out, why = json.loads(SF.read_text()), [], {}
    old = dict(S); W = {Path(d["file"]).stem: d["won"] for d in map(json.loads, open(A / "tools-scratch/ai-games.jsonl"))}
    picked = {Path(d["file"]).stem for d in json.load(open(A / "for-mac/eco/list.json", encoding="utf-8"))}
    for D, R in ((A / "ai-views", A / "ai-game-recordings"), (A / "eco-views", A / "eco-game-recordings"), (V, None)):
        for p in sorted(D.glob("2*.npz") if R else [V / n for n in old]):
            if p.name.endswith(".tmp.npz") or p.name in out: continue
            m = json.loads(str(np.load(p)["meta"])); T = {int(t): i for t, i in m["teams"].items() if i["ally"] in m["allies"]}
            ai = {i["ally"] for i in T.values() if i.get("ai")}; people = {i["ally"] for i in T.values() if not i.get("ai")}
            won = W.get(p.stem, sorted(people) if p.stem in picked and len(people) == 1 else [])
            win = [t for t, i in T.items() if not i.get("ai") and i["ally"] in won and i["ally"] not in ai]
            if p.name not in old:
                if not ai or people & ai or len(people) != 1 or not win:
                    why[p.stem[:60]] = "no AI" if not ai else "people beside AIs" if people & ai else "people against people" if len(people) != 1 else "people did not win"; continue
                S[p.name] = win
            if R:
                rec = R / p.stem / "orders.txt.gz"
                if not (V / p.name).exists():
                    z = dict(np.load(p)); [m["teams"][str(t)].__setitem__("won", i["ally"] in won) for t, i in T.items()]; z["meta"] = np.array(json.dumps(m)); np.savez_compressed(V / (p.stem + ".tmp.npz"), **z); os.replace(V / (p.stem + ".tmp.npz"), V / p.name)
                if not (hits.OUT / p.name).exists():
                    if not rec.exists(): why[p.stem[:60]] = "no recording"; S.pop(p.name, None) if p.name not in old else 0; continue
                    np.savez_compressed(hits.OUT / (p.stem + ".tmp.npz"), hits=hits.parse(rec)); os.replace(hits.OUT / (p.stem + ".tmp.npz"), hits.OUT / p.name)
            out.append(p.name)
    tmp = SF.with_suffix(".tmp"); tmp.write_text(json.dumps(S)); os.replace(tmp, SF); Path(sys.argv[1]).write_text("\n".join(out) + "\n", encoding="utf-8")
    print(len(out), "games,", sum(len(S[n]) for n in out), "sides of people; left out", len(why)); [print("  ", k, v) for k, v in why.items()]
