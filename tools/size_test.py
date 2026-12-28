#!/usr/bin/env python3
"""The size test (12-26, agreed with apexearth): does a bigger network learn more from the same games?

    python tools/size_test.py lists                          the games: all of ones1's, and a quarter of its training games; the exam (its held-out games) is the same
    python tools/size_test.py run <name> --width 256 --games quarter|all --hours H [--seed-note x]      from scratch, code frozen into the run
    python tools/size_test.py show                           every run: its best on the exam and when

Width 256 is today's network (14.6 M); 576 about five times that. Runs lie in G:/bar-ai-archive/models/size/<name>."""
import json, os, random, shutil, subprocess, sys      # noqa: E401
from pathlib import Path
T = Path(__file__).resolve().parent; S = Path("G:/bar-ai-archive/models/size"); ONES = Path("G:/bar-ai-archive/models/ones1/games.txt")


def lists():
    sys.path.insert(0, str(T)); import opening_net as on      # noqa: E401
    names = [x.strip() for x in ONES.read_text(encoding="utf-8").splitlines() if x.strip()]
    held = [n for n in names if on.held_out(Path(n), "game")]; tr = sorted(set(names) - set(held)); random.Random(7).shuffle(tr)
    for k, v in (("all", tr), ("quarter", tr[:len(tr) // 4])): (S / (k + ".txt")).write_text("\n".join(sorted(v) + held) + "\n", encoding="utf-8"); print(k, len(v), "to learn from,", len(held), "for the exam")


def run(name, width, games, hours, workers):
    out = S / name; assert not (out / "snaps.jsonl").exists(), "this run exists"
    out.mkdir(parents=True, exist_ok=True); shutil.copytree(T, out / "frozen/tools", dirs_exist_ok=True, ignore=shutil.ignore_patterns("__pycache__"))
    (out / "about.txt").write_text("size test: width %d, %s of the games, from nothing, %g hours" % (width, games, hours))
    with open(out / "train.log", "w") as fh:
        return subprocess.run([sys.executable, "-u", str(out / "frozen/tools/opening_net.py"), "train", "--hours", str(hours), "--minutes", "0", "--out", str(out), "--games", str(S / (games + ".txt")),
                               "--workers", str(workers), "--every", str(max(1.0, min(30.0, hours * 60 / 8))), "--save", "0"], stdout=fh, stderr=subprocess.STDOUT, env={**os.environ, "BL_WIDTH": str(width)}).returncode


def show():
    for f in sorted(S.glob("*/snaps.jsonl")):
        L = [json.loads(x) for x in f.read_text().splitlines()]; b = min(L, key=lambda x: x["val"])
        print("%-22s best %.4f at %4d min, step %6d | last %.4f at %4d min | %s" % (f.parent.name, b["val"], b["minutes"], b["step"], L[-1]["val"], L[-1]["minutes"], (f.parent / "about.txt").read_text()))


if __name__ == "__main__":
    a = sys.argv[1:]; o = lambda n, d: type(d)(a[a.index(n) + 1]) if n in a else d      # noqa: E731
    if a[:1] == ["lists"]: lists()
    elif a[:1] == ["run"]: sys.exit(run(a[1], o("--width", 256), o("--games", "quarter"), o("--hours", 4.0), o("--workers", 6 if o("--width", 256) <= 256 else 4)))
    elif a[:1] == ["show"]: show()
    else: print(__doc__)
