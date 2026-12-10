#!/usr/bin/env python3
"""The army model as a folder for BAR with the native helper (cpp/armynet): the helper, ONNX Runtime, every model the
lobby offers with models.txt listing them (weights, model, folder, md5; the first is the default), each model's own
stand head in <model>/stand, and the launch file the AI reads (ArmyNetLaunch). Unit stats come from the live game (the
bot's E lines), so nothing per unit ships. No Python, no install step. The Linux helper and its ONNX Runtime go in
armynet/linux/ when built (build_linux.sh).

    python tools/armynet/package_native.py <out_dir> --model 4M=s1-30k:<onnx dir> --stand 4M=<stand head dir>
        [--model 1.6M=s2-30k:<dir> --stand 1.6M=<head dir> ...] [--threads 1] [--native <dir>] [--linux <dir>]
        [--force-idle] [--no-linux]

A stand head dir holds stand3.onnx, stand4.onnx and trunk.txt, the md5 of the model folder it was trained on
(model_manifest.folder_md5); a head is packed only beside that exact model, and the launch line says --stand per-size.
A model without a head is refused unless --force-idle is given: then the launch line plays the release read-out
(--force-idle, no --stand) for every model, on purpose.

<out_dir>/armynet/ and <out_dir>/armynet-launch.txt go in the version folder beside the library (package_ai.py --armynet).
The bridge looks in the version folder under the write dir, then the install folder (the engine's AI data dir, where
the library is; this is the one a release uses when the write folder differs, as on Linux), then the write dir's Apex/.
"""
import json
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[1]
sys.path.insert(0, str(HERE))
from model_manifest import folder_md5  # noqa: E402

NATIVE = REPO / "runtime" / "armynet" / "native"
LINUX = REPO / "runtime" / "armynet" / "native-linux"
MODEL_FILES = ["forces.onnx", "main.onnx", "main.onnx.data", "meta.json", "offset.onnx"]
STAND_FILES = ["stand3.onnx", "stand4.onnx", "trunk.txt"]
# the helper's first serve.log line (cpp/armynet/armynet.h PROTOCOL_LINE): the protocol this package's library speaks
PROTOCOL = "armynet helper protocol 2 (C line: units past the token cap)"
FLAGS = ["--forces", "--learned", "--rally", "--arc", "--fbias", "-0.19", "--cluster-fight", "--absent"]


def main(a):
    def opt(k, d=None):
        return a[a.index(k) + 1] if k in a else d
    out = Path(a[0])
    models = [a[i + 1] for i, x in enumerate(a) if x == "--model"]
    force_idle = "--force-idle" in a
    native, linux = Path(opt("--native", NATIVE)), Path(opt("--linux", LINUX))
    if not models:
        raise SystemExit("--model <weights>=<name>:<onnx dir>[:<stand head dir>], the first is the default")
    heads = dict(a[i + 1].split("=", 1) for i, x in enumerate(a) if x == "--stand")
    specs = []
    for m in models:
        weights, rest = m.split("=", 1)
        name, src = rest.split(":", 1)
        head = heads.get(weights)
        if not head and not force_idle:
            raise SystemExit("%s has no stand head: give --stand %s=<head dir>, or --force-idle on purpose"
                             % (weights, weights))
        specs.append((weights, name, Path(src), Path(head) if head else None))
    exe = (native / "armynet.exe").read_bytes()
    if b"activeCodePage" not in exe:
        raise SystemExit("%s has no UTF-8 manifest (a helper from before rc11 fails on a non-Latin user name): "
                         "build it with cpp/armynet/build.cmd and pass --native" % (native / "armynet.exe"))
    # both helpers must speak the library's protocol (a helper from before rc12 writes no C line)
    for p in [native / "armynet.exe"] + ([] if "--no-linux" in a else [linux / "armynet"]):
        if not p.is_file():
            raise SystemExit("%s missing: build it (cpp/armynet/build_linux.sh), or --no-linux on purpose" % p)
        if PROTOCOL.encode() not in p.read_bytes():
            raise SystemExit("%s does not print '%s': a helper older than this library" % (p, PROTOCOL))
    pkg = out / "armynet"
    if pkg.exists():
        raise SystemExit("%s exists: pick a fresh out_dir" % pkg)
    pkg.mkdir(parents=True)
    for f in ("armynet.exe", "onnxruntime.dll", "onnxruntime_providers_shared.dll"):
        shutil.copy2(native / f, pkg / f)
    if "--no-linux" not in a:
        (pkg / "linux").mkdir()
        for f in ("armynet", "libonnxruntime.so.1"):
            shutil.copy2(linux / f, pkg / "linux" / f)
    pairs = []
    for weights, name, src, head in specs:
        dst = pkg / name
        dst.mkdir()
        for f in MODEL_FILES:
            shutil.copy2(src / f, dst / f)
        meta = json.loads((dst / "meta.json").read_text())
        meta["source"] = Path(meta.get("source", "")).name
        (dst / "meta.json").write_text(json.dumps(meta))
        if head is not None and not force_idle:
            md5 = folder_md5(dst)
            tag = (head / "trunk.txt").read_text().strip() if (head / "trunk.txt").exists() else "(no trunk.txt)"
            if tag != md5:
                shutil.rmtree(pkg)
                raise SystemExit("%s: stand head %s was trained on trunk %s, this model folder is %s"
                                 % (weights, head, tag, md5))
            (dst / "stand").mkdir()
            for f in STAND_FILES:
                shutil.copy2(head / f, dst / "stand" / f)
        pairs.append("%s=%s" % (weights, name))
    subprocess.check_call([sys.executable, str(HERE / "model_manifest.py"), str(pkg)] + pairs)
    tail = ["--force-idle"] if force_idle else ["--stand", "per-size"]
    lines = ["armynet/armynet.exe", "--models", "armynet/models.txt", "--threads", opt("--threads", "1"),
             *FLAGS, *tail]   # no --keep: the bridge's K line (always written from rc11) is the one rule
    (out / "armynet-launch.txt").write_text("\n".join(lines) + "\n", newline="\n")
    size = sum(p.stat().st_size for p in pkg.rglob("*") if p.is_file())
    print("package %s: %.1f MB; launch file %s" % (pkg, size / 1e6, out / "armynet-launch.txt"))


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
