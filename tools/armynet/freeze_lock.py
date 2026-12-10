#!/usr/bin/env python3
"""A new online serve: the proven frozen copy plus the seat lock (Fable 12-02), nothing else changed. Copies
runtime/armynet/online/<base>/ to online/<base>-lock-<hash>/, adds tools/armynet/seatlock.py, and patches the copy's
serve.py so that --find skips a seat another server holds or whose bot runs its own helper (static M line), and the
serve takes the seat's serve.lock. current.txt is not touched: making it current is his word.

    python tools/armynet/freeze_lock.py [--base a41d627bb2-live-66de59633b] [--model <G2 .pt>]
"""
import hashlib
import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
ONLINE = REPO / "runtime" / "armynet" / "online"
G2 = REPO / "runtime" / "armynet" / "enemy1-absent" / "model-010000.pt"

OLD_FIND = """                     if p.stat().st_mtime >= t0 - 5 and (p.parent / "armynet_static.txt").exists()]"""
NEW_FIND = """                     if p.stat().st_mtime >= t0 - 5 and (p.parent / "armynet_static.txt").exists()
                     and not (p.parent / "serve.lock").exists() and seat_mode(p.parent) in ("external", None)]"""
OLD_AFTER = """        print("bridge folder %s" % d, flush=True)
"""
NEW_AFTER = """        print("bridge folder %s" % d, flush=True)
    from seatlock import take_seat
    SEAT_LOCK = take_seat(d)  # noqa: F841 -- held for the life of the process
"""
OLD_DEF = "def read_static(d):"
NEW_DEF = '''def seat_mode(d):
    """The bot's army setting from its static file's M line: external, model, or None (a bot older than 12-02)."""
    try:
        with open(d / "armynet_static.txt", encoding="utf-8", errors="replace") as f:
            for ln in f:
                if ln.startswith("M "):
                    return ln.split()[1]
                if ln.startswith("D "):
                    return None
    except OSError:
        pass
    return None


def read_static(d):'''


def main(a):
    base = a[a.index("--base") + 1] if "--base" in a else "a41d627bb2-live-66de59633b"
    model = a[a.index("--model") + 1] if "--model" in a else str(G2)
    src = ONLINE / base
    tmp = ONLINE / (base + "-lock-tmp")
    if tmp.exists():
        shutil.rmtree(tmp)
    shutil.copytree(src, tmp, ignore=shutil.ignore_patterns("__pycache__"))
    sv = tmp / "tools" / "armynet" / "serve.py"
    text = sv.read_text(encoding="utf-8")
    for old, new in ((OLD_FIND, NEW_FIND), (OLD_AFTER, NEW_AFTER), (OLD_DEF, NEW_DEF)):
        if text.count(old) != 1:
            raise SystemExit("serve.py in %s does not have exactly one %r" % (base, old[:60]))
        text = text.replace(old, new)
    sv.write_text(text, encoding="utf-8", newline="\n")
    shutil.copy2(REPO / "tools" / "armynet" / "seatlock.py", tmp / "tools" / "armynet" / "seatlock.py")
    h = hashlib.sha1()
    for p in sorted(tmp.rglob("*")):
        if p.is_file():
            h.update(str(p.relative_to(tmp)).replace("\\", "/").encode())
            h.update(p.read_bytes())
    dest = ONLINE / ("%s-lock-%s" % (base, h.hexdigest()[:10]))
    if dest.exists():
        shutil.rmtree(tmp)
    else:
        tmp.rename(dest)
    rc = subprocess.call([sys.executable, "-u", str(dest / "tools" / "armynet" / "online_freeze.py"),
                          "--check-here", model])
    print("frozen copy %s: check exit %d; current.txt unchanged (%s)"
          % (dest.name, rc, (ONLINE / "current.txt").read_text().strip()))
    return rc


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
