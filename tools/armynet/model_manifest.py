#!/usr/bin/env python3
"""Write or check models.txt, the list of models a package ships (Fable 12-02): one line a model,
"<weights> <model> <folder> <md5>", the first the default; the lobby names a model by its weight count. The md5 runs
over the folder's files in a fixed order, the same the native helper checks at start (cpp/armynet/helper.cpp
folder_md5). A model is added or dropped by editing the list.

    python tools/armynet/model_manifest.py <package dir> 1.6M=s2-30k 4M=s1-30k 8M=g2 [--check]
"""
import hashlib
import sys
from pathlib import Path

FILES = ["forces.onnx", "main.onnx", "main.onnx.data", "meta.json", "offset.onnx"]


def folder_md5(d):
    h = hashlib.md5()
    for n in FILES:
        with open(d / n, "rb") as f:
            for block in iter(lambda: f.read(1 << 20), b""):
                h.update(block)
    return h.hexdigest()


def main(a):
    root = Path(a[0])
    out = root / "models.txt"
    if "--check" in a:
        bad = 0
        for ln in out.read_text().splitlines():
            p = ln.split()
            if len(p) < 4 or p[0].startswith("#"):
                continue
            got = folder_md5(root / p[2])
            print("%-6s %-8s %s" % (p[0], p[1], "ok" if got == p[3] else "MISMATCH " + got))
            bad += got != p[3]
        return 1 if bad else 0
    lines = ["# weights model folder md5 (first = default); the helper refuses a model whose files differ"]
    for kv in a[1:]:
        size, folder = kv.split("=")
        size_b = sum((root / folder / n).stat().st_size for n in FILES)
        lines.append("%s %s %s %s %.1f MB" % (size, folder, folder, folder_md5(root / folder), size_b / 1e6))
    out.write_text("\n".join(lines) + "\n", newline="\n")
    print(out.read_text(), end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
