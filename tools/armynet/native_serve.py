#!/usr/bin/env python3
"""Run the native army helper as one seat's external server, for lobby_games.sh (which starts `python -u <serve>`
per seat and kills it after the game). The helper watches this process (--parent), so killing it ends the helper too.

    python -u tools/armynet/native_serve.py --dir <seat dir> --model <onnx dir> --keep ... <helper flags>
    ARMYNET_EXE overrides the helper (default runtime/armynet/native/armynet.exe).
"""
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main(a):
    exe = os.environ.get("ARMYNET_EXE", str(ROOT / "runtime/armynet/native/armynet.exe"))
    cmd = [exe, *a, "--parent", str(os.getpid())]
    print("native serve: " + " ".join(cmd), flush=True)
    return subprocess.call(cmd)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
