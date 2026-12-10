#!/usr/bin/env python3
"""Map coverage of the army model's game set against his online games (Fable 12-01: Ditched_V1 had none). From files
only: his archived games (runtime/mpgames/<stamp>, the last N days by stamp) give the map from the demo's name or the
infolog; the game set is train.ROOTS with train.held_out; a map's size comes from a game-set recording ("map" in the
.npz) or else the map archive's .smf header (data/maps, the public-replays data folder). Size class = the two sides
in 512-elmo units, larger first.

    python tools/armynet/map_coverage.py [--days 30] [--queue out.jsonl]

Beside the game set: the public games the pick kept that have no training .npz yet (public_replays manifest, keep and
no recordings/<stem>/<stem>.npz), per map and per size class, and how many of his thin maps (2 or fewer set games)
they would lift to 5+. --queue writes those games as manifest lines in recording order (Fable 12-01): his zero-game
maps, then his 1-2-game maps, then thin size classes (5 or fewer set games), then the rest, longest game first within
each group.
"""
import collections
import json
import re
import struct
import subprocess
import sys
import time
import zipfile
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import bar_env  # noqa: E402
from data import find_games  # noqa: E402
from train import ROOTS, held_out  # noqa: E402

REPO = Path(__file__).resolve().parents[2]
REC = re.compile(r"^\d{4}-\d\d-\d\d_\d\d-\d\d-\d\d-\d{3}_(.*)_[^_]+$")
SEVENZIP = r"C:\Program Files\7-Zip\7z.exe"


def his_games(days):
    cut = time.strftime("%Y%m%d", time.localtime(time.time() - days * 86400))
    out = []
    for d in sorted((REPO / "runtime" / "mpgames").iterdir()):
        if not d.is_dir() or not re.match(r"^\d{8}-\d{6}", d.name) or d.name[:8] < cut:
            continue
        mp = None
        gj = d / "game.json"
        if gj.exists():
            demo = json.loads(gj.read_text()).get("demo") or ""
            m = REC.match(Path(demo).stem) if demo else None
            mp = m.group(1) if m else None
        if mp is None:
            for name in ("infolog.game.txt", "infolog.txt"):
                p = d / name
                if p.exists():
                    m = re.search(r'using map "([^"]+)"', p.read_text(encoding="utf-8", errors="replace"))
                    if m:
                        mp = m.group(1)
                        break
        out.append((d.name, mp or "?"))
    return out


def smf_size(arch):
    """(x, z) elmos from the archive's .smf header: magic[16], version, mapid, mapx, mapy (squares of 8 elmos)."""
    if arch.suffix.lower() == ".sdz":
        with zipfile.ZipFile(arch) as z:
            name = next(n for n in z.namelist() if n.lower().endswith(".smf"))
            head = z.open(name).read(32)
    else:
        lst = subprocess.run([SEVENZIP, "l", "-slt", str(arch)], capture_output=True, text=True).stdout
        name = next(ln[7:] for ln in lst.splitlines() if ln.startswith("Path = ") and ln.lower().endswith(".smf"))
        p = subprocess.Popen([SEVENZIP, "e", "-so", str(arch), name], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
        head = p.stdout.read(32)
        p.kill()
    mx, my = struct.unpack("<ii", head[24:32])
    return mx * 8, my * 8


def archive_of(mp, dirs):
    key = re.sub(r"[^a-z0-9]", "", mp.lower())
    for d in dirs:
        for p in list(d.glob("*.sd7")) + list(d.glob("*.sdz")):
            if re.sub(r"[^a-z0-9]", "", p.stem.lower()) == key:
                return p
    return None


def cls(sz):
    if not sz:
        return "?"
    a, b = sorted((round(sz[0] / 512), round(sz[1] / 512)), reverse=True)
    return "%dx%d" % (a, b)


def main(a):
    days = int(a[a.index("--days") + 1]) if "--days" in a else 30
    his = his_games(days)
    counts = collections.Counter(mp for _, mp in his)
    train = collections.defaultdict(lambda: [0, 0])
    size = {}
    for p in find_games(ROOTS):
        m = REC.match(Path(p).stem)
        mp = m.group(1) if m else "?"
        train[mp][1 if held_out(p) else 0] += 1
        if mp not in size:
            size[mp] = tuple(int(v) for v in np.load(p)["map"])
    import public_replays as pr
    rec = pr.ROOT / "recordings"
    pending = collections.defaultdict(list)
    for r in pr.load():
        if r["keep"]:
            stem = Path(r["file"]).stem
            if not (rec / stem / (stem + ".npz")).exists():
                pending[r.get("map_script") or "?"].append(r)
    env = bar_env.load()
    dirs = [env.data / "maps", Path("G:/bar-ai-archive/public-replays/data/maps")]
    for mp in set(counts) | set(pending):
        if mp not in size:
            arch = archive_of(mp, dirs)
            try:
                size[mp] = smf_size(arch) if arch else None
            except Exception:  # noqa: BLE001
                size[mp] = None
    by_cls = collections.defaultdict(lambda: [0, 0])
    for mp, (tr, ho) in train.items():
        by_cls[cls(size.get(mp))][0] += tr
        by_cls[cls(size.get(mp))][1] += ho
    pend_cls = collections.Counter()
    for mp, rs in pending.items():
        pend_cls[cls(size.get(mp))] += len(rs)
    print("his archived online games, last %d days: %d games, %d maps (runtime/mpgames, stamps from %s)" % (
        days, len(his), len(counts), his[0][0][:8] if his else "-"))
    print("game set: %d games (%d train / %d held-out); kept by the pick, not yet recorded: %d" % (
        sum(sum(v) for v in train.values()), sum(v[0] for v in train.values()), sum(v[1] for v in train.values()),
        sum(len(v) for v in pending.values())))
    print()
    print("| map | his games | size class | game set: this map (train / held-out) | game set: same size class |"
          " not yet recorded: this map | not yet recorded: same size class |")
    print("|---|---|---|---|---|---|---|")
    thin, lifted = [], []
    for mp, n in sorted(counts.items(), key=lambda kv: (-kv[1], kv[0])):
        c = cls(size.get(mp))
        tr, ho = train.get(mp, (0, 0))
        ct, ch = by_cls.get(c, (0, 0)) if c != "?" else (0, 0)
        print("| %s | %d | %s | %d / %d | %d / %d | %d | %d |" % (
            mp, n, c, tr, ho, ct, ch, len(pending.get(mp, ())), pend_cls.get(c, 0) if c != "?" else 0))
        if tr + ho <= 2:
            thin.append(mp)
            if tr + ho + len(pending.get(mp, ())) >= 5:
                lifted.append(mp)
    print()
    print("his thin maps (2 or fewer set games): %d; lifted to 5+ by the unrecorded kept games: %d (%s)" % (
        len(thin), len(lifted), ", ".join(lifted) or "-"))
    zero = [mp for mp in counts if sum(train.get(mp, (0, 0))) == 0]
    print("his zero-game maps with nothing unrecorded either: %s" % (
        ", ".join(mp for mp in zero if not pending.get(mp)) or "-"))
    thin_cls = {c for c, v in by_cls.items() if sum(v) <= 5}
    thin_cls |= {cls(size.get(mp)) for mp in counts if cls(size.get(mp)) not in by_cls}
    print("thin size classes (5 or fewer set games): %s; unrecorded kept games in them: %d" % (
        ", ".join(sorted(thin_cls - {"?"})), sum(pend_cls.get(c, 0) for c in thin_cls if c != "?")))
    if "--queue" in a:
        groups = [[], [], [], []]
        for mp, rs in pending.items():
            have = sum(train.get(mp, (0, 0)))
            g = 0 if mp in counts and have == 0 else 1 if mp in counts and have <= 2 else \
                2 if cls(size.get(mp)) in thin_cls else 3
            groups[g] += rs
        out = []
        for g in groups:
            out += sorted(g, key=lambda r: -(r.get("minutes") or 0))
        Path(a[a.index("--queue") + 1]).write_text("".join(json.dumps(r) + "\n" for r in out))
        print("queue: %d games (his zero-game maps %d, his 1-2-game maps %d, thin size classes %d, the rest %d)" % (
            len(out), *[len(g) for g in groups]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
