#!/usr/bin/env python3
"""Copy the native AI build where the engine finds Skirmish AIs: <engine>/AI/Skirmish/BARLearned/<version>/.

    python tools/native_deploy.py [--engine recoil_2026.09.03] [--build G:/bar-ai-archive/native-build]
                                  [--model G:/bar-ai-archive/models/t3h/onnx] [--version 0.1] [--keep 6]

Copies SkirmishAI.dll, onnxruntime.dll, AIInfo.lua and AIOptions.lua (built by native/build_ai.cmd), and the model's
encode.onnx and heads.onnx into model/, into that one folder and nothing else: BARb, the old Apex AIs and every other
folder are left alone. Refuses while his game runs, and when a running engine holds the old DLL (Windows will not
replace a loaded DLL).

--version: a version folder of its own, e.g. v8-012345 for a snapshot (tools/snap_deploy.py saves each this way), so it
can be picked in a lobby or bar-ai's dashboard ("Other AIs") and is not replaced by the next test game, which uses
0.1. AIInfo.lua gets that version. --keep N: afterwards, only the N newest snapshot versions (names run-step) stay;
0.1 and other names are never removed. A version in use by a running game is skipped.
"""
import filecmp
import os
import re
import shutil
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import machine  # noqa: E402

SHORT, VERSION = "BARLearned", "0.1"
FILES = ("SkirmishAI.dll", "onnxruntime.dll", "AIInfo.lua", "AIOptions.lua")
MODEL = "G:/bar-ai-archive/models/t3h/onnx"
NETS = ("encode.onnx", "heads.onnx")
SNAP_VERSION = re.compile(r"^v\d+[a-z]?-\d+$")     # a saved snapshot: <run>-<step>


def deploy(engine=None, build="G:/bar-ai-archive/native-build", model=MODEL, version=VERSION, keep=0):
    if not re.fullmatch(r"[A-Za-z0-9._-]+", version):
        raise SystemExit("version %r: letters, digits, dot, dash, underscore only" % version)
    if keep and not SNAP_VERSION.match(version):
        print("note: %s is not a snapshot name (<run>-<step>, run like v8), so --keep never removes it" % version)
    env = bar_env.load(engine)
    src = Path(build)
    missing = [f for f in FILES if not (src / f).exists()] + [f for f in NETS if not (Path(model) / f).exists()]
    if missing:
        raise SystemExit("not built (%s missing in %s): run native\\build_ai.cmd" % (", ".join(missing), src))
    dest = env.skirmish_dir(SHORT, version)
    assert dest.parent.name == SHORT, dest     # never any other AI's folder
    # A game reads the whole model as it starts and never again, so a new model of the same program goes in beside any game, his too (12-23: he wants
    # lane latest current). The program itself changes only when no game of his runs and none holds it
    change = [f for f in FILES if f.endswith(".dll") and not ((dest / f).exists() and filecmp.cmp(src / f, dest / f, shallow=False))]
    if change and machine.his_game_running():
        raise SystemExit("his game is running and the program itself changed: not deploying now")
    dest.mkdir(parents=True, exist_ok=True)
    for f in [f for f in FILES if f in change or not f.endswith(".dll")]:
        try:
            shutil.copy2(src / f, dest / f)
        except PermissionError:
            raise SystemExit("%s is in use (an engine running BARLearned holds it): stop that game first" % (dest / f))
    if version != VERSION:
        info = dest / "AIInfo.lua"
        text, n = re.subn(r"(key = 'version', value = ')[^']*(')", r"\g<1>%s\g<2>" % version, info.read_text())
        if n != 1:
            raise SystemExit("AIInfo.lua: no version line to set")
        info.write_text(text)
    (dest / "model").mkdir(exist_ok=True)
    enc, half = Path(model) / "encode.onnx", Path(model) / "encode_read.onnx"
    if not half.exists() or half.stat().st_mtime < enc.stat().st_mtime:      # 12-26: a look that ends in no order stops early (tools/onnx_split.py)
        for old in Path(model).glob("encode_*.onnx"):
            old.unlink()
        import onnx_split
        onnx_split.split(model)
    nets = NETS + tuple(p.name for k in ("encode_*.onnx", "heads_*.onnx") for p in sorted(Path(model).glob(k)))
    for f in nets:      # copied beside, then put in place at once: a game starting now must not get parts of two models
        shutil.copy2(Path(model) / f, dest / "model" / (f + ".new"))
    for f in nets:
        os.replace(dest / "model" / (f + ".new"), dest / "model" / f)
    for old in [*(dest / "model").glob("heads_*.onnx"), *(dest / "model").glob("encode_*.onnx")]:      # a part only the last model had
        if old.name not in nets:
            old.unlink()
    (dest / "model" / "source.txt").write_text(str(Path(model)) + "\n")
    print("deployed %s and the model from %s -> %s" % (", ".join(FILES), model, dest))
    if keep:
        prune(dest.parent, keep)
    return dest


def prune(base, keep):
    """Only the `keep` newest snapshot versions stay (by folder time); a folder a running engine holds stays too."""
    snaps = sorted((p for p in base.iterdir() if p.is_dir() and SNAP_VERSION.match(p.name)),
                   key=lambda p: p.stat().st_mtime, reverse=True)
    for p in snaps[keep:]:
        try:
            open(p / "SkirmishAI.dll", "r+b").close()    # fails while an engine has it loaded (a rename does not)
        except OSError:
            continue
        shutil.rmtree(p, ignore_errors=True)
        if not p.exists():
            print("removed old snapshot version %s" % p.name)


if __name__ == "__main__":
    a = sys.argv[1:]
    opt = lambda name, default: a[a.index(name) + 1] if name in a else default  # noqa: E731
    if "-h" in a or "--help" in a:
        print(__doc__)
    else:
        deploy(opt("--engine", None), opt("--build", "G:/bar-ai-archive/native-build"), opt("--model", MODEL),
               opt("--version", VERSION), int(opt("--keep", 0)))
