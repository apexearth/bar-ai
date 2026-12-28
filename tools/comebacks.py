"""The stretches where a losing player clawed back, from players' 1v1s scored by tools/stretch_value.py: comebacks.json {game: {side: [[from, to] frames]}}, read by opening_net.
    python tools/comebacks.py [BEHIND 0.35] [CLAWED 0.15]"""
import json, pickle, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import stretch_value as sv  # noqa: E402
V = Path("G:/bar-ai-archive/tools-scratch/value"); B, C = (float(x) for x in (sys.argv[1:] + [0.35, 0.15][len(sys.argv) - 1:])[:2])
M, out, n = pickle.load(open(V / "model.pkl", "rb")), {}, 0
for r in pickle.load(open(V / "players2.pkl", "rb")):
    for f, p, d in sv.stretches(M, r) if len(r[2]) > 2 else ():
        if f >= 5400 and p < B and d > C:
            out.setdefault(Path(r[0]).stem, {}).setdefault(str(r[1]), []).append([int(f), int(f + sv.STEP * sv.SPAN)]); n += 1
Path(__file__).with_name("comebacks.json").write_text(json.dumps(out)); print(n, "stretches in", len(out), "games")
