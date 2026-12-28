#!/usr/bin/env python3
"""Every snapshot a training run writes, made a version of the AI to play by hand: BARLearned <run>-<step>, in a lobby
or bar-ai's dashboard ("Other AIs"). Takes snap-*.pt (each check) and save-*.pt (opening_net train --save, between
checks) as they appear, exports each to ONNX and deploys it with native_deploy --version; the newest --keep stay.

    python tools/snap_deploy.py <run dir> [--keep 12] [--build G:/bar-ai-archive/native-build] [--tools <dir>] [--once]
                                [--latest V] [--single latest]

--latest V: version V (his BARLearned 0.1) is kept on the newest snapshot deployed, once no game of his holds it.
--single V: no version per step: version V alone, replaced by each newer snapshot (12-22: one he can try any time;
while one of his games holds it, tried again each minute).

--build: the native AI build the run's inputs match (a run on older inputs needs the build frozen with it).
--tools: the tools whose opening_export reads the run's checkpoints (default these). Polls each minute; waits
while his game runs (native_deploy refuses then). Written to <run dir>/deployed.txt, one version a line.
"""
import re
import subprocess
import sys
import time
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))


def sh(*args, cwd):
    r = subprocess.run([sys.executable, *map(str, args)], cwd=cwd, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError("%s failed: %s" % (args[0], (r.stdout + r.stderr)[-600:]))


def pending(run, done):
    snaps = [p for p in run.glob("*.pt") if re.match(r"^(snap|save)-\d+$", p.stem)
             and time.time() - p.stat().st_mtime > 30]       # the trainer may still be writing a newer one
    snaps.sort(key=lambda p: int(p.stem.split("-")[1]))
    return [p for p in snaps if version(run, p) not in done]


def version(run, p):
    return "%s-%d" % (run.name, int(p.stem.split("-")[1]))


def main(run, keep, build, tools, once, latest=None, single=None):
    log = run / "deployed.txt"
    done = set(log.read_text().split()) if log.exists() else set()
    tries, newest, on_latest = {}, None, None
    while True:
        todo = pending(run, done)
        if todo:      # native_deploy decides what may go in beside a game
            p = todo[-1]                      # only the newest: older ones would be pruned at once
            v = single or version(run, p)
            onnx = run / "onnx-deploy" / p.stem     # not train_watch's onnx/, which it rewrites for its own games
            try:
                if not (onnx / "ok").exists():
                    sh(tools / "opening_export.py", "export", p, onnx, cwd=tools.parent)
                    (onnx / "ok").write_text("")
                sh(TOOLS / "native_deploy.py", "--build", build, "--model", onnx, "--version", v,
                   *(() if single else ("--keep", keep)),
                   cwd=TOOLS.parent)
                print("%s deployed %s%s" % (time.strftime("%H:%M"), v, " (%s)" % p.stem if single else ""), flush=True)
                failed, newest = False, (v, onnx)
            except RuntimeError as e:
                print("%s %s not deployed: %s" % (time.strftime("%H:%M"), v, e), flush=True)
                tries[p.stem] = tries.get(p.stem, 0) + 1
                failed = tries[p.stem] < (10 ** 6 if single else 5)   # tried again next minute (single: until it goes)
            for q in (todo[:-1] if failed else todo):
                done.add(version(run, q))
            log.write_text("\n".join(sorted(done)) + "\n")
        if latest and newest and newest[0] != on_latest:
            try:        # refused while one of his games holds that DLL: tried again next minute
                sh(TOOLS / "native_deploy.py", "--build", build, "--model", newest[1], "--version", latest, cwd=TOOLS.parent)
                on_latest = newest[0]
                print("%s %s now plays %s" % (time.strftime("%H:%M"), latest, on_latest), flush=True)
            except RuntimeError:
                pass
        if once:
            return
        time.sleep(60)


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: a[a.index(name) + 1] if name in a else default  # noqa: E731
    if not a or "-h" in a or "--help" in a:
        print(__doc__)
    else:
        main(Path(a[0]).resolve(), int(opt("--keep", 12)), opt("--build", "G:/bar-ai-archive/native-build"),
             Path(opt("--tools", str(TOOLS))), "--once" in a, opt("--latest", None), opt("--single", None))
