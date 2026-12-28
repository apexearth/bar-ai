#!/usr/bin/env python3
"""Plays memo_test on each snapshot of a memorising run as it appears, oldest first, and appends the result to
<run>/memo_tests.txt; ends when the run is done and every snapshot is tested (12-22).

    python tools/memo_watch.py <run dir> <reference view.npz> [--minutes 5]"""
import json
import subprocess
import sys
import time
from pathlib import Path

TOOLS = Path(__file__).resolve().parent


def main(run, ref, minutes):
    run = Path(run)
    done = set()
    while True:
        snaps = [json.loads(ln)["name"] for ln in (run / "snaps.jsonl").read_text().splitlines() if ln.strip()] \
            if (run / "snaps.jsonl").exists() else []
        todo = [s for s in snaps if s not in done]
        if not todo:
            log = (run / "train.log").read_text(errors="replace") if (run / "train.log").exists() else ""
            if "\ndone " in log or "Traceback" in log:
                return
            time.sleep(5)
            continue
        s = todo[0]
        done.add(s)
        r = subprocess.run([sys.executable, str(TOOLS / "memo_test.py"), str(run / (s + ".pt")), str(ref),
                            "--minutes", str(minutes), "--version", run.name], capture_output=True, text=True, cwd=TOOLS.parent)
        text = r.stdout[r.stdout.find("memo test:"):] if "memo test:" in r.stdout else (r.stdout + r.stderr)[-1500:]
        with open(run / "memo_tests.txt", "a") as fh:
            fh.write(text + "\n\n")
        print(text, flush=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    main(a[0], a[1], int(a[a.index("--minutes") + 1]) if "--minutes" in a else 5)
