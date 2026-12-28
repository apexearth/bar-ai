#!/usr/bin/env python3
"""Two builds (or models) of the AI against each other in the same games, seats swapped each game (12-23).

    python tools/two_builds.py <a: build dir> <a: onnx dir> <b: build dir> <b: onnx dir> <games> <minutes> <out dir>
        (out dir: a folder the replay site reads, G:/bar-ai-archive/native-smoke, else he cannot watch them)
        -> <out dir>/<stamp>/ per game, games.jsonl: which seat a and b had, who won, the view made of it

Headless, one game at a time, through native_smoke's gate; its two version folders (test-a, test-b) are removed after."""
import json
import shutil
import sys
import time
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import game_view  # noqa: E402
import native_deploy  # noqa: E402
import native_smoke  # noqa: E402
import replay_orders  # noqa: E402
import start_boxes  # noqa: E402

MAPS = ("Comet Catcher Remake 1.8", "Isidis crack 1.1")


def main(ba, ma, bb, mb, games, minutes, out):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    env, real = bar_env.load(), native_smoke.script
    try:
        for v, b, m in (("test-a", ba, ma), ("test-b", bb, mb)):
            while native_smoke.gate():
                time.sleep(30)
            native_deploy.deploy(build=b, model=m, version=v)
        for i in range(games):
            order = ("test-a", "test-b") if i % 4 in (0, 3) else ("test-b", "test-a")

            def script(*a, **k):
                t, parts = real(*a, **k), None
                parts = t.split("Version=%s;" % native_smoke.AI_VERSION)
                assert len(parts) == 3, len(parts)
                return parts[0] + "Version=%s;" % order[0] + parts[1] + "Version=%s;" % order[1] + parts[2]
            native_smoke.script = script
            while True:
                while native_smoke.gate():
                    time.sleep(30)
                folder, ok = native_smoke.run(minutes, MAPS[i % 2], False, native_smoke.SPEED, str(out / datetime.now().strftime("%Y%m%d-%H%M%S")), True)
                if not native_smoke.CUT:
                    break
                native_smoke.CUT.clear()
            demo = next(Path(folder).glob("*.sdfz"))
            while native_smoke.gate():
                time.sleep(30)
            rec = Path(folder) / "rec" / demo.stem
            replay_orders.run(str(demo), str(rec), minutes)
            start_boxes.add([str(demo)])
            game_view.view_one((rec, None, 0, True, str(Path(folder) / "view")))
            res = json.loads((Path(folder) / "result.json").read_text())
            line = {"game": Path(folder).name, "map": MAPS[i % 2], "ok": bool(ok), "seats": order, "result": res.get("result", res),
                    "view": str(next((Path(folder) / "view").glob("*.npz")))}
            with open(out / "games.jsonl", "a") as fh:
                fh.write(json.dumps(line) + "\n")
            print(json.dumps(line)[:400], flush=True)
    finally:
        native_smoke.script = real
        for v in ("test-a", "test-b"):
            shutil.rmtree(Path(env.engine_dir) / "AI/Skirmish/BARLearned" / v, ignore_errors=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) != 7:
        raise SystemExit(__doc__)
    main(*a[:4], int(a[4]), int(a[5]), a[6])
