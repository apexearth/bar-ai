#!/usr/bin/env python3
"""A built package checked the way a player's machine runs it (Fable 12-02, a release blocker): the launch file read and
resolved as the bot does (ArmyNetLaunch), the helper started with a PATH holding only Windows' own folder (no Python,
no developer tools), one seat folder with a captured state, each model the package lists. Every model must answer;
an unlisted one must refuse with the plain line; no helper may be left.

    python tools/armynet/package_check.py <out_dir>
"""
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
STATES = REPO / "runtime" / "armynet" / "kd" / "states-blitz2-t1-live"


def launch_args(out):
    """armynet-launch.txt as the bot reads it: a line per argument, relative paths that exist made absolute"""
    args = []
    for ln in (out / "armynet-launch.txt").read_text().splitlines():
        ln = ln.rstrip()
        if ln and not ln.startswith("#"):
            p = out / ln
            args.append(str(p.resolve()) if not ln.startswith("-") and p.exists() else ln)
    return args


def run(out, size, seat):
    if seat.exists():
        shutil.rmtree(seat)
    seat.mkdir(parents=True)
    shutil.copy(STATES / "armynet_static.txt", seat / "armynet_static.txt")
    env = {"PATH": os.path.join(os.environ.get("SystemRoot", r"C:\Windows"), "System32"),
           "SystemRoot": os.environ.get("SystemRoot", r"C:\Windows")}
    cmd = launch_args(out) + ["--dir", str(seat), "--log", str(seat / "serve.log")] + (["--size", size] if size else [])
    p = subprocess.Popen(cmd, env=env, cwd=os.environ.get("SystemRoot", r"C:\Windows"))
    try:
        time.sleep(3)
        shutil.copy(sorted(STATES.glob("state-*.txt"))[0], seat / "armynet_state.txt")
        t0 = time.time()
        while time.time() - t0 < 30 and not (seat / "armynet_orders.txt").exists() and p.poll() is None:
            time.sleep(0.2)
    finally:
        if p.poll() is None:
            p.kill()
        p.wait()
    log = (seat / "serve.log").read_text(errors="replace") if (seat / "serve.log").exists() else ""
    first = next((ln for ln in log.splitlines() if ln.startswith("model ") or "refusing" in ln), "")
    return (seat / "armynet_orders.txt").exists(), first


def main(a):
    out = Path(a[0]).resolve()
    sizes = [ln.split()[0] for ln in (out / "armynet" / "models.txt").read_text().splitlines()
             if ln.strip() and not ln.startswith("#")]
    work = REPO / "runtime" / "armynet" / "native" / "package-check"
    res = {}
    for size in [""] + sizes:
        ok, first = run(out, size, work / ("seat-" + (size or "default")))
        res["%s answers with no Python on the path (%s)" % (size or "default", first)] = ok and "model" in first
    ok, first = run(out, "99M", work / "seat-missing")
    res["an unlisted model refuses plainly (%s)" % first] = (not ok) and "refusing to start" in first
    left = subprocess.run(["tasklist", "/FI", "IMAGENAME eq armynet.exe"], capture_output=True, text=True).stdout
    res["no helper left"] = "armynet.exe" not in left
    size = sum(p.stat().st_size for p in (out / "armynet").rglob("*") if p.is_file())
    for k, v in res.items():
        print("%s  %s" % ("PASS" if v else "FAIL", k))
    print("package %.1f MB" % (size / 1e6))
    return 0 if all(res.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
