#!/usr/bin/env python3
"""The Linux AI folder as a release lays it out, for a Linux play smoke test elsewhere (Workhorse, 12-02):
Apex/<version>/ with AIInfo, AIOptions, script, config (from the alpha install), libSkirmishAI.so (if given),
armynet-launch.txt, armynet/{models.txt, linux/armynet, linux/libonnxruntime.so.1, <the 1.6M model>}.
Zipped, then cut into parts under 9.5 MB (join with cat).

    python tools/armynet/linux_smoke_pack.py --out <dir> [--so <stripped libSkirmishAI.so>] [--version v0.5.24]
"""
import hashlib
import os
import shutil
import sys
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
PART = 9_500_000


def main(a):
    opt = lambda k, d=None: a[a.index(k) + 1] if k in a else d
    out, ver, so = Path(opt("--out")), opt("--version", "v0.5.24"), opt("--so")
    alpha = (Path(os.environ["LOCALAPPDATA"]) / "Programs/Beyond-All-Reason/data/engine/recoil_2026.09.03"
             / "AI/Skirmish/Apex" / ver)
    pkg = REPO / "runtime/armynet/release-pkg"
    if out.exists():
        shutil.rmtree(out)
    d = out / "Apex" / ver
    d.mkdir(parents=True)
    for f in ("AIInfo.lua", "AIOptions.lua"):
        shutil.copy2(alpha / f, d / f)
    for f in ("script", "config"):
        shutil.copytree(alpha / f, d / f)
    shutil.copy2(pkg / "armynet-launch.txt", d / "armynet-launch.txt")
    (d / "armynet/linux").mkdir(parents=True)
    shutil.copy2(pkg / "armynet/models.txt", d / "armynet/models.txt")
    for f in ("armynet", "libonnxruntime.so.1"):
        shutil.copy2(pkg / "armynet/linux" / f, d / "armynet/linux" / f)
    shutil.copytree(pkg / "armynet/s2-30k", d / "armynet/s2-30k")
    if so:
        shutil.copy2(so, d / "libSkirmishAI.so")
    z = out / ("apex-%s-linux%s.zip" % (ver, "" if so else "-noso"))
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for p in sorted(d.rglob("*")):
            if p.is_file():
                info = zipfile.ZipInfo.from_file(p, p.relative_to(out).as_posix())
                if p.name in ("armynet", "libSkirmishAI.so", "libonnxruntime.so.1"):
                    info.external_attr = (0o100755 << 16)
                else:
                    info.external_attr = (0o100644 << 16) if p.is_file() else info.external_attr
                info.create_system = 3  # Unix, or unzip ignores the mode
                info.compress_type = zipfile.ZIP_DEFLATED
                zf.writestr(info, p.read_bytes(), compresslevel=9)
    data = z.read_bytes()
    md5 = hashlib.md5(data).hexdigest()
    parts = []
    for i in range(0, len(data), PART):
        pp = out / ("%s.part%02d" % (z.name, i // PART))
        pp.write_bytes(data[i:i + PART])
        parts.append(pp)
    z.unlink()
    print("%s: %d bytes, md5 %s, %d parts" % (z.name, len(data), md5, len(parts)))
    for pp in parts:
        print("  %s %d" % (pp, pp.stat().st_size))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
