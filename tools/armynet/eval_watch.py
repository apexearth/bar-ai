#!/usr/bin/env python3
"""Run outcome_eval.py on each checkpoint a training run saves, once, as it appears: <out>/outcome-<step>.txt.
Run it with the training's switches in the environment. Stops when <out>/model-<last>.pt has been evaluated.
--pred-list <npz list>: also pred_batches.py on that list into <out>/pred-<step>/ with its churn report in
<out>/pred-<step>.txt (design (j): the model's own batches and click rate by force count, beside the recorded ones).
--no-outcome: skip outcome_eval (a run without BARAI_OUTCOME).
--trickle (with --pred-list): then trickle.py on the predicted batches (BARAI_PRED_DIR) into <out>/trickle-<step>.txt.

    python tools/armynet/eval_watch.py <run dir> <last step> --ref <s1.pt> --own <root> --human <root>
        [--games 20] [--per-game 40] [--device cpu] [--pred-list <npz list>] [--no-outcome] [--trickle]
"""
import os
import re
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent


def main(a):
    run, last, rest = Path(a[0]), int(a[1]), a[2:]
    pred = None
    if "--pred-list" in rest:
        i = rest.index("--pred-list")
        pred = rest[i + 1]
        rest = rest[:i] + rest[i + 2:]
    outcome = "--no-outcome" not in rest
    trick = "--trickle" in rest and pred is not None
    rest = [x for x in rest if x not in ("--no-outcome", "--trickle")]
    dev = rest[rest.index("--device") + 1] if "--device" in rest else "cpu"
    while True:
        for ck in sorted(run.glob("model-*.pt")):
            m = re.fullmatch(r"model-(\d+)\.pt", ck.name)
            if not m:
                continue
            step = int(m.group(1))
            dest = run / ("outcome-%06d.txt" % step)
            pdest = run / ("pred-%06d.txt" % step)
            tdest = run / ("trickle-%06d.txt" % step)
            done = (dest.exists() or not outcome) and (pdest.exists() or pred is None) and (tdest.exists() or not trick)
            if done or time.time() - ck.stat().st_mtime < 30:   # let the save finish
                continue
            if outcome and not dest.exists():
                r = subprocess.run([sys.executable, str(HERE / "outcome_eval.py"), "--model", str(ck)] + rest,
                                   capture_output=True, text=True, cwd=str(HERE.parents[1]))   # paths from the repo root
                dest.write_text(r.stdout + ("\n" + r.stderr[-3000:] if r.returncode else ""))
                print("%s step %d outcome evaluated (exit %d)" % (time.strftime("%H:%M"), step, r.returncode), flush=True)
            if pred is not None and not pdest.exists():
                r = subprocess.run([sys.executable, str(HERE / "pred_batches.py"), "--model", str(ck), "--list", pred,
                                    "--out", str(run / ("pred-%06d" % step)), "--device", dev],
                                   capture_output=True, text=True, cwd=str(HERE.parents[1]))
                pdest.write_text(r.stdout + ("\n" + r.stderr[-3000:] if r.returncode else ""))
                print("%s step %d predicted batches (exit %d)" % (time.strftime("%H:%M"), step, r.returncode), flush=True)
            if trick and pdest.exists() and not tdest.exists():
                r = subprocess.run([sys.executable, str(HERE / "trickle.py"), "--list", pred, "--save",
                                    str(run / ("trickle-%06d.npz" % step))], capture_output=True, text=True,
                                   cwd=str(HERE.parents[1]),
                                   env=dict(os.environ, BARAI_PRED_DIR=str(run / ("pred-%06d" % step))))
                tdest.write_text(r.stdout + ("\n" + r.stderr[-3000:] if r.returncode else ""))
                print("%s step %d predicted trickle (exit %d)" % (time.strftime("%H:%M"), step, r.returncode), flush=True)
            if step >= last:
                return 0
        time.sleep(60)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
