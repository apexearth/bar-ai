#!/usr/bin/env python3
"""A snapshot against BARb: a fixed opponent, so versions can be compared (12-23; our own duels only say how it plays itself).

    python tools/vs_barb.py <run dir> [--snap <name>] [--games easy,medium] [--minutes 25] [--end killall] [--each 2]
        one game per difficulty named, no bonus, on Comet Catcher and Isidis in turn, our side swapped each game
        -> a line per game in <run dir>/vs-barb.jsonl, and printed

--each: players a side (2: a 2v2). --end killall: a dead commander does not end it, only the loss of everything (12-24, for long games: ours lost his by minute 8 to 17).

Exports and deploys the snapshot as version "barbtest" with the run's frozen tools and build, and removes it after. The game
ends when a commander dies, or on time (nobody won). Headless; waits for memory; not while his game runs."""
import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import native_smoke  # noqa: E402
import train_watch  # noqa: E402
import examples as ex  # noqa: E402

VERSION = os.environ.get("BARB_VERSION", "barbtest")      # its own name for each of two sets played at once
REFS = [train_watch.ALSO, "G:/bar-ai-archive/views-full/2026-11-17_06-24-37-772_Isidis crack 1.1_2026.09.03.npz"]

TEAMS = {2: "G:/bar-ai-archive/views-full/2026-11-22_00-40-55-685_Pinewood_Derby_V1_2026.09.03.npz"}       # players a side: a recorded game of that size


def sh(*a):
    r = subprocess.run([sys.executable, *map(str, a)], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit("%s failed: %s" % (a[0], (r.stdout + r.stderr)[-500:]))


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    run = Path(a[0])
    pts = sorted([p for p in run.glob("*.pt") if p.stem[:5] in ("save-", "snap-")], key=lambda p: int(p.stem.split("-")[1]))
    snap = run / (opt("--snap", "") + ".pt") if "--snap" in a else pts[-1]
    onnx = run / ("onnx-" + VERSION)
    sh(run / "frozen/tools/opening_export.py", "export", snap, onnx)
    sh(Path(__file__).parent / "native_deploy.py", "--model", onnx, "--version", VERSION, "--build", opt("--build", str(run / "frozen/native-build")))
    log = run / "vs-barb.jsonl"
    done = len(log.read_text().splitlines()) if log.exists() else 0
    native_smoke.AI_VERSION = VERSION
    end, plain, native_smoke.EACH = opt("--end", "com"), native_smoke.script, opt("--each", 1)
    if end != "com":
        def script(*args):
            s = plain(*args)
            assert s.count("dev_combatlog=1;") == 1
            return s.replace("dev_combatlog=1;", "dev_combatlog=1;\n\t\tdeathmode=%s;" % end)
        native_smoke.script = script
    try:
        for i, foe in enumerate(opt("--games", "easy,medium").split(","), done):
            native_smoke.FOE, native_smoke.SEAT = foe, (i // 2) % 2
            m = train_watch.as_in(TEAMS[native_smoke.EACH] if native_smoke.EACH > 1 else REFS[(i // 2 + i) % 2])
            if native_smoke.EACH > 1:       # the start places of a recorded team game, side by side
                g = ex.Game(TEAMS[native_smoke.EACH])
                native_smoke.STARTS = [g.start[q] for q in sorted(g.start, key=lambda q: (g.teams[q]["ally"], q))]
                assert len(native_smoke.STARTS) == 2 * native_smoke.EACH
            while native_smoke.gate():
                time.sleep(30)
            folder, ok = native_smoke.run(opt("--minutes", 25), m, False, native_smoke.SPEED, None, True)
            r = json.loads((Path(folder) / "result.json").read_text())["result"]
            w = r["winners"]
            g = {"snap": snap.stem, "options": {k: v for k, v in os.environ.items() if k.startswith("BL_")}, "foe": foe, "map": m, "seat": native_smoke.SEAT, "end": end, "each": native_smoke.EACH, "game": Path(folder).name, "minutes": r["game_minutes"],
                 "result": r["reason"] if not w else "won" if native_smoke.SEAT in w else "lost", "ok": bool(ok)}
            with open(log, "a") as fh:
                fh.write(json.dumps(g) + "\n")
            print("GAME", json.dumps(g), flush=True)
    finally:
        env = bar_env.load()
        shutil.rmtree(Path(env.engine_dir) / "AI/Skirmish/BARLearned" / VERSION, ignore_errors=True)
