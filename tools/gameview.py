"""A live or after-the-fact map view of one headless game, in the browser.

    python tools/gameview.py                     # the game list: running games first, then past ones
    python tools/gameview.py <game-dir>          # open one game directly
    python tools/gameview.py --host tailscale --no-open   # serve the list to the tailnet (the PC, a phone)

Games are found under matches/, vendor/workhorse-outbox/, results/ and every sibling <repo>-*/matches
(the lane worktrees); --root adds a folder. A running game is one started by run_match.py with --out
and --write-dir, as the batch scripts do; it is read from its write dir while it plays.

Reads what the dev gadgets already write: [BARAI_ARMY] (armed mobile units every 10 game-seconds),
[BARAI_BUILD] / [BARAI_DEATH] (structures and deaths as they happen), [BARAI_STATS], and the
seats' apex-t*.log lines (decisions, orders, nuke volleys...) as the thoughts feed. The minimap
comes from the map archive, the icons from BAR.sdd/icons. Standard library only.
"""
import argparse
import hashlib
import math
import json
import os
import re
import shlex
import shutil
import struct
import subprocess
import sys
import threading
import time
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import ledger  # noqa: E402

HERE = Path(__file__).resolve().parent
NOISY = re.compile(r"^(perf |latency |calib-|record |nnval |nn t=|nnair-cand |deadspot|unit-destroyed |worth-terms |"
                   r"pricecard |sink-site |reach|threat-blind |exitpath-clear |nopath|request new|packed |dgtrace |"
                   r"earlyball-ppc |reclaim-def-kept |nnfac |plant-skip |task-die |lathe-site |cmds t=|def-refuse |"
                   r"calib|squadsize |prot-exec |atgoal |[\w-]+-stat |coverall-gate |def-funnel |shadow-defjoin |"
                   r"facexit|joinarrive|com-pos )")
XY = re.compile(r"(?:\bat[= ]|task=|\bto[= ])(\d+),(\d+)")
UID = re.compile(r"#(\d+)")
# the small pointer network (bar-learned, Apexsquad squad_net 4): its likeliest places each minute, one of them every 10 s, and each squad's choice
PT_ALL = re.compile(r"\[BARLearned\] pointer f(\d+) of f\d+: go (-?\d+),(-?\d+):([\d.]+) attack (-?\d+),(-?\d+):([\d.]+) trouble (-?\d+),(-?\d+):([\d.]+)")
PT_ONE = re.compile(r"side-pointer t=(\d+) f=(\d+) seen=\d+ (attack|trouble) squares=\d+ top=(-?\d+),(-?\d+):([\d.]+)")
PT_SQUAD = re.compile(r"squad-net t=(\d+) f=(\d+) .*?id=(\d+) n=(\d+) pow=\S+ at=(-?\d+),(-?\d+) own=(-?\d+),(-?\d+) net=(-?\d+),(-?\d+)")


# lanes (bar-learned, Apexsquad squad_lane): each bot's part of the front, its army and theirs in it, where it waits, units handed over
LN = re.compile(r"apex: lane t=(\d+) f=(\d+) part=\d+ of=\d+ pts=([-\d,;]*)")
LN_AT = re.compile(r"squad-gather t=(\d+) f=(\d+) at=(-?\d+),(-?\d+)")
LN_PUSH = re.compile(r"lane-push t=(\d+) f=(\d+) go=(\d) have=(\d+)")
LN_FREE = re.compile(r"lane-free t=(\d+) f=(\d+) from=(-?\d+),(-?\d+) to=(-?\d+),(-?\d+)")
LN_BASE = re.compile(r"lane-base t=(\d+) f=(\d+) at=(-?\d+),(-?\d+)")
LN_STATE = re.compile(r"lane-state t=(\d+) f=(\d+) have=(\d+) foe=(\d+)")
LN_LEND = re.compile(r"squad-lend t=(\d+) f=(\d+) to=(\d+) why=(\w+) n=(\d+) metal=(\d+)")


def lane_ev(line, out):
    if "lane" not in line and "squad-gather" not in line and "squad-lend" not in line:
        return
    m = LN.search(line)
    if m:
        out.append(["ln", int(m[2]), int(m[1]), [[int(v) for v in p.split(",")] for p in m[3].split(";") if p]])
        return
    for k, rx in (("lf", LN_FREE), ("lp", LN_PUSH), ("lb", LN_BASE), ("lg", LN_AT), ("ls", LN_STATE)):
        m = rx.search(line)
        if m:
            out.append([k, int(m[2]), int(m[1]), int(m[3]), int(m[4])])
            return
    m = LN_LEND.search(line)
    if m:
        out.append(["ld", int(m[2]), int(m[1]), int(m[3]), m[4], int(m[5]), int(m[6])])


def pointer_ev(line, out):
    """Where the pointer network wants the side to go ("pt") and where a squad was sent, beside BARb's own pick ("sq")."""
    if "pointer" not in line and "squad-net" not in line:
        return
    m = PT_ALL.search(line)
    if m:
        f = int(m[1])
        seat, odd = divmod(f % 300 - 1, 7)      # the line names no seat; each looks 7 frames after the one before (ai.cpp, AI::point)
        if not odd and seat >= 0:
            for i, k in enumerate(("go", "attack", "trouble")):
                if int(m[2 + 3 * i]) >= 0:
                    out.append(["pt", f, seat, k, int(m[2 + 3 * i]), int(m[3 + 3 * i]), float(m[4 + 3 * i])])
        return
    m = PT_ONE.search(line)
    if m:
        out.append(["pt", int(m[2]), int(m[1]), m[3], int(m[4]), int(m[5]), float(m[6])])
        return
    m = PT_SQUAD.search(line)
    if m:
        out.append(["sq", int(m[2]), int(m[1])] + [int(m[i]) for i in range(3, 11)])

LINE_F = re.compile(r"\[f=(-?\d+)\]")
KV = re.compile(r"(\w+)=(\S+)")
BASE_AT = re.compile(r"base frame anchor=(-?\d+),(-?\d+)")
BASE_R = re.compile(r"base-grow t=\d+ r=(\d+)")
OUTPOST = re.compile(r"outpost t=\d+ ev=")


class Tail:
    def __init__(self, path: Path):
        self.path, self.off, self.buf = path, 0, b""

    def lines(self):
        try:
            with open(self.path, "rb") as f:
                f.seek(self.off)
                chunk = f.read()
        except FileNotFoundError:
            return []
        self.off += len(chunk)
        data = self.buf + chunk
        parts = data.split(b"\n")
        self.buf = parts.pop()
        return [p.decode("utf-8", "replace") for p in parts]


def shrunk(t: "Tail") -> bool:
    """The file is shorter than what was already read from it: it was replaced by a new one."""
    try:
        return t.path.stat().st_size < t.off
    except OSError:
        return False


class Game:
    """Parsed events, append-only, so the page can poll /ev?from=N."""

    def __init__(self, infolog: Path, apex_glob, script: Path | None, mapname: str | None, live=False):
        # live, the gadget lines are still in barai-gadgets.log: run_match folds them into the infolog at the end
        self.logs = [Tail(infolog)] + ([Tail(infolog.parent / "barai-gadgets.log")] if live else [])
        self.live, self.apex_glob = live, apex_glob
        self.apex = {}
        self.ev, self.lock = [], threading.Lock()
        self.meta = {"teams": {}, "map": mapname or self._mapname(script), "done": False}
        self.script = script
        self._script_teams()
        self.dirs = [infolog.parent]
        self.frozen = False     # a live game whose write dir is no longer its own
        self.gen = 0    # goes up when the logs were replaced under us and everything was read again

    @staticmethod
    def _mapname(script):
        if script and script.is_file():
            m = re.search(r"mapname\s*=\s*([^;]+);", script.read_text(errors="replace"), re.I)
            if m:
                return m.group(1).strip()
        return None

    def _script_teams(self):
        """Each team's bonus (the start script's Handicap, as the lobby's bonus percent)."""
        try:
            text = self.script.read_text(errors="replace") if self.script and self.script.is_file() else ""
        except OSError:
            text = ""
        patch = read_patch(self.script.parent) if self.script else {}
        for block in re.findall(r"\[AI\d+\]\s*\{([^}]*)\}", text, re.I):
            sn, tm = (re.search(r"%s\s*=\s*([^;]+);" % k, block, re.I) for k in ("ShortName", "Team"))
            if sn and tm and sn.group(1).strip() in patch:
                self.team(tm.group(1).strip(), patch=patch[sn.group(1).strip()])
        for t, block in re.findall(r"\[TEAM(\d+)\]\s*\{([^}]*)\}", text, re.I):
            m = re.search(r"Handicap\s*=\s*(-?[\d.]+)", block, re.I)
            if m:
                self.team(t, bonus=float(m.group(1)))
            sx, sz = (re.search(r"StartPos%s\s*=\s*(-?[\d.]+)" % a, block, re.I) for a in "XZ")
            if sx and sz:
                self.team(t, sx=float(sx.group(1)), sz=float(sz.group(1)))

    def team(self, t, **kw):
        self.meta["teams"].setdefault(str(t), {}).update(kw)

    def poll(self):
        if self.frozen:
            return
        # A write dir keeps the previous match's logs until the new engine truncates them. Opened in that
        # gap, this game was parsed from the OLD match; when a log shrinks, forget all of it and start over.
        if self.live and any(shrunk(t) for t in self.logs + [a for a, _ in self.apex.values()]):
            with self.lock:
                self.logs = [Tail(t.path) for t in self.logs]
                self.apex, self.ev = {}, []
                self.meta["teams"], self.meta["done"] = {}, False
                self._script_teams()
                self.gen += 1
        out = []
        for line in (ln for t in self.logs for ln in t.lines()):
            if "[BARAI_" not in line:
                pointer_ev(line, out)
                lane_ev(line, out)
                # A finished game keeps no per-seat bot logs; its base and outpost lines are in the infolog.
                j = -1 if self.live else line.find("apex: ")
                if j >= 0 and ("apex: outpost t=" in line or "apex: base-grow t=" in line):
                    mf = LINE_F.search(line)
                    if mf and int(mf.group(1)) >= 0:
                        base_ev(line[j + 6:].strip(), int(mf.group(1)), None, out)
                continue
            i = line.index("[BARAI_")
            tag = line[i + 7:line.index("]", i)]
            body = line[line.index("]", i) + 1:]
            kv = dict(KV.findall(body))
            if tag in ("ARMY", "CONS"):
                units = []
                for tok in body.rsplit(" ", 1)[-1].split(","):
                    p = tok.split(":")
                    if len(p) >= 6:
                        units.append([int(p[0]), p[1], int(p[2]), int(p[3]), int(p[4]), int(p[5])])
                out.append(["u" if tag == "ARMY" else "c", int(kv["frame"]), int(kv["team"]), units])
            elif tag == "BUILD":
                self.team(kv["team"], ally=int(kv["ally"]))
                out.append(["b", int(kv["frame"]), int(kv["team"]), int(kv["uid"]), kv["unit"], int(kv["x"]), int(kv["z"])])
            elif tag == "DEATH":
                out.append(["d", int(kv["frame"]), int(kv["team"]), int(kv.get("uid", -1)), kv["unit"],
                            int(float(kv["x"])), int(float(kv["z"])), int(kv.get("built", 1)),
                            int(float(kv.get("atkx", -1))), int(float(kv.get("atkz", -1))), kv.get("atk", "")])
            elif tag == "STATS":
                self.team(kv["team"], ally=int(kv["ally"]))
                out.append(["s", int(kv["frame"]), int(kv["team"]), {k: kv[k] for k in
                            ("mArmy", "mEco", "mDefence", "mBP", "mFactories", "mex", "mKillMobile", "mLostMobile", "mBuiltReal", "metalProduced", "energyProduced") if k in kv}])
                # a game played without dev_eco_view.lua: the same eight numbers, once per STATS line (2 minutes)
                if not self.meta.get("eco5s") and "mNow" in kv and "eNow" in kv:
                    try:
                        out.append(["e", int(kv["frame"]), int(kv["team"]), [float(kv.get(k, 0)) for k in
                                    ("mNow", "mStore", "mInc", "mSpend", "eNow", "eStore", "eInc", "eSpend")]])
                    except ValueError:
                        pass
            elif tag == "ECO":
                # dev_eco_view.lua, every 5 game seconds: bank, storage, income, spending for metal then energy
                try:
                    self.meta["eco5s"] = True
                    vals = [float(kv[k]) for k in ("m", "ms", "mi", "mu", "e", "es", "ei", "eu")]
                    self.team(kv["team"], ally=int(kv["ally"]))
                    out.append(["e", int(kv["frame"]), int(kv["team"]), vals])
                except (KeyError, ValueError):
                    pass    # a malformed line costs one 5 s sample; the panel keeps the previous one
            elif tag == "UDEF":
                # dev_unit_view.lua, once per unit kind: what the units panel needs to put it in a row
                try:
                    out.append(["f", 0, kv["name"], {
                        "t": int(kv["t"]), "mv": kv["mv"], "m": float(kv["m"]), "e": float(kv["e"]),
                        "bp": float(kv["bp"]), "grp": kv["grp"], "f": kv["f"], "w": float(kv["w"]),
                        "st": int(kv["st"]), "sp": int(kv["sp"]), "ic": int(kv["ic"]), "x": kv["x"]}])
                except (KeyError, ValueError):
                    pass    # the kind then shows under Other
            elif tag == "UNITS":
                # dev_unit_view.lua, every 10 game seconds: finished units per kind ("-" = none left)
                try:
                    counts = {}
                    last = body.rsplit(" ", 1)[-1].strip()
                    for pair in ([] if last == "-" else last.split(",")):
                        name, n = pair.split(":")
                        counts[name] = int(n)
                    self.team(kv["team"], ally=int(kv["ally"]))
                    out.append(["n", int(kv["frame"]), int(kv["team"]), counts])
                except (KeyError, ValueError):
                    pass    # a malformed line costs one 10 s sample; the panel keeps the previous one
            elif tag == "WASTE" and "mMade" in kv:
                # income summed each second by dev_team_income, every minute, the same clock for every team; the
                # STATS totals read the engine's 15 s team history, each team stale by a different amount
                out.append(["w", int(kv["frame"]), int(kv["team"]), float(kv["mMade"]), float(kv.get("eMade", 0))])
            elif tag == "NAME":
                self.team(kv["team"], name=body.split("name=", 1)[1].strip())
            elif tag == "START":
                self.team(kv["team"], start=[int(kv["x"]), int(kv["z"])])
            elif tag == "RESULT":
                self.meta["done"] = True
        for p in self.apex_glob():
            if p not in self.apex:
                m = re.search(r"apex-t(\d+)\.log$", p.name)
                self.apex[p] = (Tail(p), int(m.group(1)) if m else -1)
        for tail, team in self.apex.values():
            for line in tail.lines():
                j = line.find("apex: ")
                mf = LINE_F.search(line)
                if j < 0 or not mf or int(mf.group(1)) < 0:
                    continue
                text = line[j + 6:].strip()
                pointer_ev(text, out)
                lane_ev("apex: " + text, out)
                base_ev(text, int(mf.group(1)), team, out)
                if NOISY.match(text):
                    continue
                xy = XY.search(text)
                uid = UID.search(text)
                out.append(["t", int(mf.group(1)), team, text[:400],
                            int(xy.group(1)) if xy else -1, int(xy.group(2)) if xy else -1,
                            int(uid.group(1)) if uid else -1])
        if out:
            with self.lock:
                self.ev.extend(out)


def minimap(dd: Path, mapname: str, cache: Path):
    """(width_elmos, height_elmos, dxt1_bytes) from the map's SMF, cached."""
    stem = mapname.lower().replace(" ", "_")
    hit = cache / f"{stem}.bin"
    if hit.is_file():
        w, h = struct.unpack("<ii", hit.read_bytes()[:8])
        return w, h, hit.read_bytes()[8:]
    arch = dd / "maps" / f"{stem}.sd7"
    if not arch.is_file():
        cands = sorted(p for p in (dd / "maps").glob("*.sd7") if p.stem.startswith(stem.rsplit("_", 1)[0]))
        if not cands:
            return None
        arch = cands[0]
    sz = shutil.which("7z") or shutil.which("7za") or next(
        (str(p) for p in (Path(os.environ.get("ProgramFiles", "C:/Program Files")) / "7-Zip" / "7z.exe",) if p.is_file()), None)
    # No 7-Zip installed: Windows' own tar.exe is bsdtar (libarchive) and reads .sd7 too.
    bsdtar = None if sz else next((str(p) for p in (Path(os.environ.get("SystemRoot", "C:/Windows")) / "System32" / "tar.exe",)
                                   if p.is_file()), None)
    if sz:
        listing = subprocess.run([sz, "l", "-slt", str(arch)], capture_output=True, text=True).stdout
        names = [l.split(" = ", 1)[1] for l in listing.splitlines() if l.startswith("Path = ")]
    elif bsdtar:
        names = subprocess.run([bsdtar, "-tf", str(arch)], capture_output=True, text=True).stdout.splitlines()
    else:
        return None
    smf = next((n for n in names if n.lower().endswith(".smf")), None)
    if not smf:
        return None
    raw = subprocess.run([sz, "e", "-so", str(arch), smf] if sz else [bsdtar, "-xOf", str(arch), smf],
                         capture_output=True).stdout
    if len(raw) < 80:
        return None
    mapx, mapy = struct.unpack_from("<ii", raw, 24)
    minimap_ptr = struct.unpack_from("<i", raw, 16 + 4 * 7 + 4 * 2 + 4 * 3)[0]
    dxt = raw[minimap_ptr:minimap_ptr + 1024 * 1024 // 2]
    w, h = mapx * 8, mapy * 8
    cache.mkdir(parents=True, exist_ok=True)
    hit.write_bytes(struct.pack("<ii", w, h) + dxt)
    return w, h, dxt


def icon_table(sdd: Path):
    text = (sdd / "gamedata" / "icontypes.lua").read_text(errors="replace")
    return {m.group(1): [m.group(2), float(m.group(3))] for m in re.finditer(
        r"\n\t(\w+) = \{\s*bitmap = \"([^\"]+)\",\s*size = ([\d.]+)", text)}


def engine_procs():
    """Every engine running here that was started as `spring* --write-dir WD ... <out>/script.txt`, whoever
    launched it: dicts of pid, exe (file name, lower case), out (the match folder) and wd."""
    cmd = (["powershell", "-NoProfile", "-Command",
            "Get-CimInstance Win32_Process -Filter \"Name like 'spring%'\" | "
            "ForEach-Object { \"$($_.ProcessId)`t$($_.CommandLine)\" }"]
           if os.name == "nt" else ["ps", "-axo", "pid=,command="])
    try:
        ps = subprocess.run(cmd, capture_output=True, text=True).stdout
    except OSError:
        return []
    procs = []
    for line in ps.splitlines():
        pid, _, line = line.strip().partition("\t" if os.name == "nt" else " ")
        if not pid.isdigit() or "spring" not in line or "--write-dir" not in line:
            continue
        try:
            args = [a.strip('"') for a in shlex.split(line, posix=False)]
            exe = Path(args[0]).name.lower()
            if not exe.startswith("spring") or not args[-1].lower().endswith(".txt"):
                continue
            wd = args[args.index("--write-dir") + 1]
        except (ValueError, IndexError):
            continue
        procs.append({"pid": int(pid), "exe": exe, "out": Path(args[-1]).parent, "wd": Path(wd)})
    return procs


def running_games():
    return [(e["out"], e["wd"]) for e in engine_procs()]


def same_path(a: Path, b: Path) -> bool:
    return os.path.normcase(os.path.abspath(a)) == os.path.normcase(os.path.abspath(b))


def kill_pid(pid: int):
    """End one process. Returns an error text, or None when it is gone."""
    if os.name == "nt":
        r = subprocess.run(["taskkill", "/PID", str(pid), "/F"], capture_output=True, text=True)
        return None if r.returncode == 0 else (r.stderr or r.stdout).strip() or f"taskkill exit {r.returncode}"
    try:
        os.kill(pid, 15)
    except OSError as e:
        return str(e)
    return None


# ---- new match: the AI's own lobby options, the settings form, the one child ----

LUA_VAL = r"""'(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|-?[\d.]+|true|false"""
LUA_FIELD = re.compile(r"\b(key|name|desc|type|def|min|max|step|section)\s*=\s*(" + LUA_VAL + ")")


def _lua_val(v: str):
    if v[0] in "'\"":
        return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), v[1:-1])
    if v in ("true", "false"):
        return v == "true"
    return float(v)


def _lua_blocks(text: str):
    """The top-level {...} tables inside `text` (strings may hold braces)."""
    out, depth, start, quote, i = [], 0, 0, "", 0
    while i < len(text):
        c = text[i]
        if quote:
            if c == "\\":
                i += 1
            elif c == quote:
                quote = ""
        elif c in "'\"":
            quote = c
        elif c == "{":
            if depth == 0:
                start = i + 1
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                out.append(text[start:i])
            if depth < 0:
                raise ValueError("unbalanced braces")
        i += 1
    if depth or quote:
        raise ValueError("unbalanced braces")
    return out


def ai_options(path: Path):
    """The options an AI's AIOptions.lua declares, as the lobby's add-AI dialog shows them: a list of
    {key, name, desc, type, def, min, max, step, items}. None when the file is missing or is not the flat
    table-of-tables shape; the form then offers a free key=value box instead."""
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
        text = "\n".join(ln for ln in text.splitlines() if not ln.lstrip().startswith("--"))
        m = re.search(r"\boptions\s*=\s*\{", text)
        if not m:
            return None
        body = _lua_blocks(text[m.end() - 1:])[0]
        opts = []
        for blk in _lua_blocks(body):
            items = None
            im = re.search(r"\bitems\s*=\s*\{", blk)
            if im:
                inner = _lua_blocks(blk[im.end() - 1:])[0]
                items = [{k: _lua_val(v) for k, v in LUA_FIELD.findall(b)} for b in _lua_blocks(inner)]
                blk = blk[:im.start()] + blk[im.end() - 1 + len(inner) + 2:]
            o = {k: _lua_val(v) for k, v in LUA_FIELD.findall(blk)}
            if not isinstance(o.get("key"), str) or o.get("type") not in ("section", "bool", "number", "list", "string"):
                return None
            if o["type"] == "list":
                if not items or not all(isinstance(it.get("key"), str) for it in items):
                    return None
                o["items"] = [{"key": it["key"], "name": it.get("name", it["key"]), "desc": it.get("desc", "")}
                              for it in items]
            opts.append(o)
        return opts
    except (OSError, ValueError, IndexError):
        return None


_MAPS = {"key": None, "names": []}


def map_names(maps_dir: Path):
    """Display names of the installed maps, as the start script wants them. Asked of the harness's own
    unitsync.py in a child process (the engine's library stays out of this server) and kept until the maps
    folder changes. An empty list when that fails: the form then has no map to offer and Start is refused."""
    try:
        key = maps_dir.stat().st_mtime
    except OSError:
        return []
    if _MAPS["key"] != key:
        try:
            out = subprocess.run([sys.executable, str(HERE / "unitsync.py"), "maps"], capture_output=True,
                                 text=True, errors="replace", timeout=120, cwd=str(HERE.parent),
                                 creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0)).stdout
        except (OSError, subprocess.TimeoutExpired):
            return []
        names = sorted({ln[2:].rstrip() for ln in out.splitlines() if re.match(r"  \S", ln)}, key=str.lower)
        if not names:
            return []
        _MAPS.update(key=key, names=names)
    return _MAPS["names"]


FACTIONS = ("Armada", "Cortex", "Legion", "random")
BOXES = ("", "lr", "tb", "trbl", "tlbr")
KEY_RE = re.compile(r"[A-Za-z0-9_]+\Z")
DEFAULTS = {"map": "", "per_side": 8, "minutes": 30, "limit": 90, "seed": "1", "speed": 20, "replay": False,
            "boxes": "", "modoptions": "",
            "teams": [{"ai": "", "opts": {}, "raw": "", "faction": "Armada", "bonus": 100},
                      {"ai": "", "opts": {}, "raw": "", "faction": "Armada", "bonus": 100}]}


class Refused(ValueError):
    """A setting the form sent that will not be launched; the text names the field."""


def _int(v, name, lo, hi):
    try:
        n = int(str(v).strip())
    except ValueError:
        raise Refused(f"{name}: not a whole number") from None
    if not lo <= n <= hi:
        raise Refused(f"{name}: must be {lo} to {hi}")
    return n


def _kv_lines(text, name):
    out = []
    for ln in str(text or "").replace("\r", "").split("\n"):
        ln = ln.strip()
        if not ln:
            continue
        k, eq, v = ln.partition("=")
        k, v = k.strip(), v.strip()
        if not eq or not KEY_RE.match(k) or ";" in v:
            raise Refused(f"{name}: '{ln[:40]}' is not key=value")
        out.append(f"{k}={v}")
    return out


def _opt_value(o, v, name):
    """One AI option as the start script wants it, or None to leave it out."""
    t = o["type"]
    if v is None:
        v = o.get("def", "")
    if t == "bool":
        if isinstance(v, str):
            v = v.strip().lower() in ("true", "1", "on", "yes")
        return "true" if v else "false"
    if t == "number":
        try:
            n = float(v)
        except (TypeError, ValueError):
            raise Refused(f"{name}: not a number") from None
        if n != n or ("min" in o and n < o["min"]) or ("max" in o and n > o["max"]):
            raise Refused(f"{name}: out of range")
        return f"{n:g}"
    if t == "list":
        v = str(v)
        if v not in [it["key"] for it in o["items"]]:
            raise Refused(f"{name}: '{v[:40]}' is not one of its choices")
        return v
    v = str(v)
    if "\n" in v or "\r" in v or ";" in v:
        raise Refused(f"{name}: no line breaks or ';'")
    return v or None


def build_match(s, maps, ais):
    """Check the form's settings against what is installed now. Returns (run_match arguments, the cleaned
    settings to remember). Raises Refused naming the first bad field. `ais` maps 'Short:Version' to its
    declared options (None = unknown shape)."""
    if not isinstance(s, dict) or not isinstance(s.get("teams"), list) or len(s["teams"]) != 2:
        raise Refused("settings: wrong shape")
    if s.get("map") not in maps:
        raise Refused("map: not an installed map")
    c = {"map": s["map"], "per_side": _int(s.get("per_side"), "bots per team", 1, 8),
         "minutes": _int(s.get("minutes"), "game minutes", 1, 180),
         "limit": _int(s.get("limit"), "wall-clock limit", 1, 600),
         "seed": "" if str(s.get("seed", "")).strip() == "" else str(_int(s.get("seed"), "seed", 0, 2**31 - 1)),
         "replay": bool(s.get("replay")), "boxes": s.get("boxes") or "", "teams": []}
    try:
        c["speed"] = float(s.get("speed"))
    except (TypeError, ValueError):
        raise Refused("speed: not a number") from None
    if not 1 <= c["speed"] <= 100:
        raise Refused("speed: must be 1 to 100")
    if c["boxes"] not in BOXES:
        raise Refused("start boxes: not one of the layouts")
    mods = _kv_lines(s.get("modoptions"), "game options")
    c["modoptions"] = "\n".join(mods)
    args = ["--map", c["map"], "--per-side", str(c["per_side"]), "--minutes", str(c["minutes"]),
            "--timeout", str(c["limit"] * 60), "--speed", f"{c['speed']:g}"]
    if c["seed"]:
        args += ["--seed", c["seed"]]
    if c["replay"]:
        args.append("--replay")
    if c["boxes"]:
        args += ["--boxes", c["boxes"]]
    for i, t in enumerate(s["teams"]):
        who = "team " + "AB"[i]
        if not isinstance(t, dict) or t.get("ai") not in ais:
            raise Refused(f"{who} AI: not an installed AI")
        if t.get("faction") not in FACTIONS:
            raise Refused(f"{who} faction: not a faction")
        ct = {"ai": t["ai"], "faction": t["faction"], "bonus": _int(t.get("bonus"), f"{who} bonus", 0, 1000),
              "opts": {}, "raw": ""}
        flag = "--ai-option" if i == 0 else "--ai-option-b"
        args += ["--a" if i == 0 else "--b", ct["ai"]]
        declared = ais[ct["ai"]]
        if declared is None:
            pairs = _kv_lines(t.get("raw"), f"{who} options")
            ct["raw"] = "\n".join(pairs)
        else:
            given = t.get("opts") if isinstance(t.get("opts"), dict) else {}
            pairs = []
            for o in declared:
                if o["type"] == "section":
                    continue
                v = _opt_value(o, given.get(o["key"]), f"{who} {o.get('name', o['key'])}")
                if not KEY_RE.match(o["key"]):
                    continue
                if v is not None:
                    ct["opts"][o["key"]] = v
                    pairs.append(f"{o['key']}={v}")
        for kv in pairs:
            args += [flag, kv]
        c["teams"].append(ct)
    args += ["--sides", ",".join(t["faction"] for t in c["teams"]),
             "--handicap", ",".join(str(t["bonus"]) for t in c["teams"])]
    for kv in mods:
        args += ["--modoption", kv]
    return args, c


class Launcher:
    """The matches this viewer has started: each a run_match.py child with its own engine folder and match folder."""

    KEEP = 6    # finished launches still listed

    def __init__(self, repo: Path, cap: int = 4):
        self.repo, self.cap = repo, max(1, cap)
        self.lock, self.runs = threading.Lock(), []    # runs: {"proc", "out", "wd", "tail"}, oldest first

    @staticmethod
    def _alive(r):
        return r["proc"].poll() is None

    def state(self):
        with self.lock:
            runs = list(self.runs)
        live = [e["out"] for e in engine_procs()] if any(self._alive(r) for r in runs) else []
        rows = []
        for r in runs:
            code = r["proc"].poll()
            rows.append({"id": tok(r["out"]), "name": r["out"].name, "state": "running" if code is None else "exited",
                         "code": code, "tail": r["tail"][-40:],
                         "live": code is None and any(same_path(o, r["out"]) for o in live)})
        return {"runs": rows, "cap": self.cap}

    def start(self, args):
        """Start run_match.py with `args` in a free engine folder. Returns (error text, None) or (None, match folder)."""
        with self.lock:
            alive = [r for r in self.runs if self._alive(r)]
            if len(alive) >= self.cap:
                return f"{len(alive)} matches started here are still running (the limit is {self.cap})", None
            self.runs = alive + [r for r in self.runs if not self._alive(r)][-self.KEEP:]
            self.runs.sort(key=lambda r: r["at"])
            engines = engine_procs()
            wd = None
            for n in range(1, self.cap + 8):
                cand = self.repo / "matches" / ("_engine-gui" if n == 1 else f"_engine-gui-{n}")
                # a child of ours that has no engine yet has still claimed its folder
                if any(same_path(r["wd"], cand) for r in alive) or any(same_path(e["wd"], cand) for e in engines):
                    continue
                wd = cand
                break
            if wd is None:
                return "no free engine folder", None
            a, b = args[args.index("--a") + 1], args[args.index("--b") + 1]
            slug = re.sub(r"[^A-Za-z0-9._-]+", "-", f"{a}_vs_{b}")
            base = f"{time.strftime('%Y%m%d-%H%M%S')}-{slug}"
            out, k = self.repo / "matches" / base, 1
            while out.exists() or any(same_path(r["out"], out) for r in self.runs):   # two starts in one second
                k += 1
                out = self.repo / "matches" / f"{base}-{k}"
            env = dict(os.environ)
            env.setdefault("BARAI_LANE", "shared")
            # No engine uses the folder (checked above), so its logs are a finished match's. Left in place
            # they would be shown as this match until the new engine truncates them.
            for old in [wd / "infolog.txt", wd / "barai-gadgets.log", *wd.glob("AI/Skirmish/*/*/apex-t*.log")]:
                try:
                    old.unlink()
                except OSError:
                    pass    # still shown stale for a moment; the reader starts over once it is truncated
            proc = subprocess.Popen(
                [sys.executable, "-u", str(HERE / "run_match.py"), *args, "--write-dir", str(wd), "--out", str(out)],
                cwd=str(self.repo), env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                errors="replace", creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
            run = {"proc": proc, "out": out, "wd": wd, "tail": [], "at": time.time()}
            self.runs.append(run)
            threading.Thread(target=self._pump, args=(proc, run["tail"]), daemon=True).start()
            return None, out

    @staticmethod
    def _pump(proc, tail):
        for line in proc.stdout:
            tail.append(line.rstrip()[:300])
            del tail[:-200]

    def cancel(self, rid):
        """End one child while it has no engine yet (waiting for memory, or still checking)."""
        with self.lock:
            run = next((r for r in self.runs if tok(r["out"]) == rid), None)
            if run is None or not self._alive(run):
                return "nothing is starting under that id"
            if any(same_path(e["out"], run["out"]) for e in engine_procs()):
                return "the match is already playing: stop it from the list"
            run["proc"].terminate()
            return None


def tok(p: Path) -> str:
    return hashlib.sha1(str(p).encode()).hexdigest()[:12]


def side_bonus(d):
    """[A, B]: each side's resource bonus as text ("100", or "50-100" when its seats differ), from the start script."""
    try:
        text = (Path(d) / "script.txt").read_text(errors="replace")
    except OSError:
        return ["", ""]
    by = {}
    for block in re.findall(r"\[TEAM\d+\]\s*\{([^}]*)\}", text, re.I):
        al, hc = (re.search(r"%s\s*=\s*(-?[\d.]+)" % k, block, re.I) for k in ("AllyTeam", "Handicap"))
        if al:
            by.setdefault(int(al.group(1)), []).append(round(float(hc.group(1))) if hc else 0)
    out = []
    for al in (0, 1):
        v = by.get(al) or []
        out.append("" if not v else str(v[0]) if min(v) == max(v) else f"{min(v)}-{max(v)}")
    return out


def side_ais(d):
    """[A, B]: each side's AI as "ShortName:Version", from the start script (a live game has no result.json yet)."""
    try:
        text = (Path(d) / "script.txt").read_text(errors="replace")
    except OSError:
        return ["", ""]
    ally = {}
    for t, block in re.findall(r"\[TEAM(\d+)\]\s*\{([^}]*)\}", text, re.I):
        al = re.search(r"AllyTeam\s*=\s*(\d+)", block, re.I)
        if al:
            ally[t] = int(al.group(1))
    out = {}
    for block in re.findall(r"\[AI\d+\]\s*\{([^}]*)\}", text, re.I):
        sn, ver, tm = (re.search(r"\b%s\s*=\s*([^;]+);" % k, block, re.I) for k in ("ShortName", "Version", "Team"))
        if sn and tm and tm.group(1).strip() in ally:
            name = sn.group(1).strip() + (":" + ver.group(1).strip() if ver else "")
            names = out.setdefault(ally[tm.group(1).strip()], [])
            if name not in names:
                names.append(name)
    return [", ".join(out.get(al, [])) for al in (0, 1)]


def read_patch(d):
    """{AI short name: highest local patch number} as run_match.py recorded it at launch; {} for older games."""
    try:
        v = json.loads((Path(d) / "patch.json").read_text(errors="replace"))
        return v if isinstance(v, dict) else {}
    except (OSError, ValueError):
        return {}


def base_ev(text, f, team, out):
    """Main base (anchor, grow radius) and outpost events from one 'apex: ' line, for the map overlay."""
    mb = BASE_AT.match(text) or BASE_R.match(text) or OUTPOST.match(text)
    if not mb:
        return
    kv = dict(KV.findall(text))
    try:
        if team is None:
            team = int(kv["t"])     # a finished game: the line comes from the infolog, the seat is in the line
        if mb.re is BASE_AT:
            out.append(["ba", f, team, int(mb.group(1)), int(mb.group(2))])
        elif mb.re is BASE_R:
            out.append(["br", f, team, int(mb.group(1))])
        elif kv["ev"] in ("found", "tech", "tech2", "end", "home"):
            out.append(["op", f, team, kv["ev"], int(kv["id"]), int(kv.get("x", -1)), int(kv.get("z", -1)),
                        int(kv.get("tech", 0)), int(kv.get("isle", 0))])
    except (KeyError, ValueError):
        pass


class Library:
    """Every game under the roots, finished or running, keyed by a token; Game objects made on first view."""

    def __init__(self, roots, dd, cache):
        self.roots, self.dd, self.cache = roots, dd, cache
        self.paths, self.info, self.games, self.mm = {}, {}, {}, {}
        self.scanned, self.lock, self.headless = 0.0, threading.Lock(), set()

    def _summary(self, g: Path):
        r = g / "result.json"
        st = r.stat().st_mtime
        hit = self.info.get(g)
        if hit and hit["_m"] == st:
            return hit
        d = json.loads(r.read_text(errors="replace"))
        res = d.get("result", {})
        teams = d.get("teams", [])
        spec = lambda t: f"{t.get('shortName', '?')}:{t.get('version', '?')}"  # noqa: E731
        win = res.get("winners") or []
        s = {"_m": st, "map": d.get("map", ""), "a": spec(teams[0]) if teams else "?",
             "b": spec(teams[1]) if len(teams) > 1 else "?",
             "winner": "draw" if not win else ("A" if 0 in win else "B"), "reason": res.get("reason", ""),
             "min": res.get("game_minutes", 0), "seed": d.get("seed"), "sides": d.get("sides"),
             "valid": res.get("valid", True), "crashed": res.get("crashed", False),
             "patch": " / ".join(str(v) for v in dict.fromkeys(read_patch(g).values())), "bonus": side_bonus(g)}
        if not win:
            s.update(self._soft(g, st))
        self.info[g] = s
        return s

    def _soft(self, g: Path, st: float) -> dict:
        """A game with no winner is called for the side ahead when time ran out (ledger.py's lead); the infolog read is
        cached on disk by result.json's mtime."""
        if not hasattr(self, "_softc"):
            self._softf = self.cache / "soft2.json"
            try:
                self._softc = json.loads(self._softf.read_text())
            except (OSError, ValueError):
                self._softc = {}
            self._softn = 0
        key = str(g)
        hit = self._softc.get(key)
        if hit and hit.get("m") == st:
            return {k: v for k, v in hit.items() if k != "m"}
        iend = None
        try:
            with open(g / "infolog.txt", "rb") as fh:
                fh.seek(0, 2)
                fh.seek(max(0, fh.tell() - (32 << 20)))
                iend = ledger.lead(ln.decode("utf-8", "replace") for ln in fh if b"[BARAI_STATS]" in ln)
        except OSError:
            pass
        out = {"soft": "" if iend is None else ("A" if iend > 0 else "B"),
               "softx": None if iend is None else round(math.exp(abs(iend)), 2)}
        self._softc[key] = dict(out, m=st)
        self._softn += 1
        if self._softn % 50 == 1:
            try:
                self.cache.mkdir(parents=True, exist_ok=True)
                self._softf.write_text(json.dumps(self._softc))
            except OSError:
                pass
        return out

    def scan(self):
        if time.time() - self.scanned < 20:
            return
        found = {}
        for root in dict.fromkeys(default_roots() + self.roots):
            if not root.is_dir():
                continue
            for dirpath, dirnames, filenames in os.walk(root):
                depth = len(Path(dirpath).relative_to(root).parts)
                dirnames[:] = [d for d in dirnames if not d.startswith(("_wd", "_engine", "archive", "__"))
                               and d not in ("AI", "demos", "cache", "temp")] if depth < 4 else []
                if "infolog.txt" in filenames and "result.json" in filenames:
                    p = Path(dirpath)
                    found[tok(p)] = ("past", p, None)
        headless = set()
        for e in engine_procs():
            found[tok(e["out"])] = ("live", e["out"], e["wd"])
            if e["exe"].startswith("spring-headless"):
                headless.add(tok(e["out"]))
        # a live game whose engine has just ended stays listed until its result is written (up to 3 min): it used to drop off the list
        now = time.time()
        ended = getattr(self, "ended", {})
        for t, v in self.paths.items():
            if v[0] == "live" and t not in found and v[1].is_dir() and now - ended.setdefault(t, now) < 180:
                found[t] = v
        self.ended = {t: w for t, w in ended.items() if t in found and found[t][0] == "live" and now - w < 180}
        with self.lock:
            self.paths, self.scanned, self.headless = found, time.time(), headless

    def listing(self):
        self.scan()
        rows = []
        for t, (kind, p, wd) in self.paths.items():
            up = p.parent.parent if p.parent.name in ("games", "matches") else p.parent
            row = {"id": t, "kind": kind, "name": p.name, "batch": up.name, "where": str(p.parent)}
            try:
                if kind == "past":
                    row.update({k: v for k, v in self._summary(p).items() if k != "_m"})
                    row["when"] = (p / "result.json").stat().st_mtime
                else:
                    row["when"] = (wd / "infolog.txt").stat().st_mtime
                    row["map"] = Game._mapname(p / "script.txt") or ""
                    row["stop"] = t in self.headless
                    row["patch"] = " / ".join(str(v) for v in dict.fromkeys(read_patch(p).values()))
                    row["bonus"] = side_bonus(p)
                    row["a"], row["b"] = side_ais(p)
            except (OSError, ValueError):
                continue
            rows.append(row)
        if getattr(self, "_softn", 0):
            try:
                self.cache.mkdir(parents=True, exist_ok=True)
                self._softf.write_text(json.dumps(self._softc))
            except OSError:
                pass
            self._softn = 0
        rows.sort(key=lambda r: (r["kind"] != "live", -r["when"]))
        return rows

    def game(self, t):
        self.scan()
        with self.lock:
            if t in self.games:
                g = self.games[t]
                # A live game reads its write dir. Once the engine is gone, or another match has claimed that
                # dir (engine.pid rewritten), those logs belong to someone else: read the finished game instead.
                if not g.live or not g.gone():
                    return g
                g.frozen = True     # never read that dir again for this game
                if self.paths.get(t, ("",))[0] != "past":
                    self.scanned = 0    # the result is not written yet: keep what was read, look again next time
                    return g
                del self.games[t]
                gen = g.gen + 1
            else:
                gen = 0
        self.scan()
        with self.lock:
            if t not in self.paths:
                self.scanned = 0
                return None
            kind, p, wd = self.paths[t]
        if kind == "live":
            g = Game(wd / "infolog.txt", lambda: list(wd.glob("AI/Skirmish/*/*/apex-t*.log")), p / "script.txt", None,
                     live=True)
        else:
            mapname = self._summary(p).get("map") or None
            g = Game(p / "infolog.txt", lambda: list(p.glob("*apex-t*.log")), p / "script.txt", mapname)
        g.gen = gen
        if kind == "live":
            pid = wd / "engine.pid"
            stamp = pid.stat().st_mtime if pid.is_file() else None
            g.gone = lambda: (pid.stat().st_mtime if pid.is_file() else None) != stamp or self.paths.get(t, ("",))[0] != "live"
        g.poll()
        mm = minimap(self.dd, g.meta["map"], self.cache) if g.meta["map"] else None
        if mm:
            g.meta["mapW"], g.meta["mapH"] = mm[0], mm[1]
            self.mm[g.meta["map"]] = mm[2]
        with self.lock:
            self.games[t] = g
        return g


def default_roots():
    repo = HERE.parent
    main = (repo / "vendor").resolve().parent   # a worktree's vendor/ links to the main checkout's
    roots = [repo / "matches", repo / "vendor" / "workhorse-outbox", repo / "results"]
    if main != repo:
        roots += [main / "matches", main / "results"]
    roots += sorted(p / "matches" for p in main.parent.glob(main.name + "-*") if (p / "matches").is_dir())
    return list(dict.fromkeys(roots))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("game", nargs="?", help="open this game directly (otherwise the game list)")
    ap.add_argument("--root", action="append", default=[], help="extra folder to look for games in")
    ap.add_argument("--host", default="127.0.0.1", help="address to listen on; 'tailscale' for this machine's tailnet IP")
    ap.add_argument("--port", type=int, default=8765)
    ap.add_argument("--no-open", action="store_true")
    ap.add_argument("--max-matches", type=int, default=4, help="most matches the New match screen runs at once")
    a = ap.parse_args()
    env = bar_env.load()
    sdd = env.game_sdd
    roots = default_roots() + [Path(r).resolve() for r in a.root]
    if a.game:
        roots.append(Path(a.game).resolve().parent)
    lib = Library(roots, env.data, HERE.parent / "vendor" / "gameview-cache")
    icons = icon_table(sdd)
    launcher = Launcher(HERE.parent, a.max_matches)
    last_file = HERE.parent / "vendor" / "gameview-cache" / "newmatch.json"

    def installed():
        """What can be launched right now: map file names, and each AI's declared options."""
        maps = map_names(env.data / "maps")
        ais = {}
        for spec in env.installed_ais():
            short, _, ver = spec.partition(":")
            ais[spec] = ai_options(env.skirmish_dir(short, ver) / "AIOptions.lua")
            # BARb's options file lists one profile; the lobby offers the rest itself. A profile is a
            # folder of configs, game side or engine side, so offer every such folder.
            for o in ais[spec] or []:
                if o["key"] == "profile" and o["type"] == "list":
                    have = {it["key"] for it in o["items"]}
                    for base in (env.game_config_dir(short, ver), env.skirmish_dir(short, ver)):
                        for d in sorted((base / "config").glob("*/")):
                            if d.is_dir() and d.name not in have and KEY_RE.match(d.name):
                                have.add(d.name)
                                o["items"].append({"key": d.name, "name": d.name, "desc": ""})
                    o["items"].sort(key=lambda it: it["key"] == "dev")
        return maps, ais

    def last_settings():
        try:
            d = json.loads(last_file.read_text(encoding="utf-8"))
            return d if isinstance(d, dict) else DEFAULTS
        except (OSError, ValueError):
            return DEFAULTS

    class H(BaseHTTPRequestHandler):
        def log_message(self, *args):
            pass

        def send(self, body, ctype, code=200):
            self.send_response(code)
            self.send_header("Content-Type", ctype)
            self.send_header("Cache-Control", "no-store" if ctype.startswith(("application/json", "text/html")) else "max-age=3600")
            self.end_headers()
            self.wfile.write(body)

        def json(self, obj, code=200):
            self.send(json.dumps(obj).encode(), "application/json", code)

        def local_only(self):
            """Start and stop are for a page of this viewer, opened on this computer: a loopback client, a
            loopback Host (no DNS rebinding), a JSON body (no cross-site form) and no foreign Origin."""
            names = {f"{h}:{self.server.server_port}" for h in ("127.0.0.1", "localhost", "[::1]")}
            origin = self.headers.get("Origin")
            return (self.client_address[0] in ("127.0.0.1", "::1")
                    and self.headers.get("Host", "") in names
                    and self.headers.get("Content-Type", "").split(";")[0].strip() == "application/json"
                    and (origin is None or origin in {"http://" + n for n in names}))

        def do_POST(self):
            p = urlparse(self.path).path
            if p not in ("/start", "/stop", "/cancel"):
                return self.send(b"not found", "text/plain", 404)
            if not self.local_only():
                return self.json({"error": "only this computer can start or stop a match"}, 403)
            try:
                n = int(self.headers.get("Content-Length", 0))
                body = json.loads(self.rfile.read(n) or b"{}") if 0 <= n <= 200000 else None
            except ValueError:
                body = None
            if not isinstance(body, dict):
                return self.json({"error": "bad request"}, 400)
            if p == "/start":
                try:
                    args, clean = build_match(body, *installed())
                except Refused as e:
                    return self.json({"error": str(e)}, 400)
                err, out = launcher.start(args)
                if err:
                    return self.json({"error": err}, 409)
                try:
                    last_file.parent.mkdir(parents=True, exist_ok=True)
                    last_file.write_text(json.dumps(clean, indent=1), encoding="utf-8")
                except OSError:
                    pass    # the match is started; only the pre-fill of the next visit is lost
                lib.scanned = 0
                return self.json({"ok": True, "id": tok(out)})
            if p == "/cancel":
                err = launcher.cancel(str(body.get("id", "")))
                return self.json({"error": err}, 409) if err else self.json({"ok": True})
            # /stop: the engine of one listed match, found in the process list as it is now
            with lib.lock:
                hit = lib.paths.get(str(body.get("id", "")))
            if hit is None:
                return self.json({"error": "no such match"}, 404)
            procs = [e for e in engine_procs() if same_path(e["out"], hit[1])]
            if not procs:
                lib.scanned = 0
                return self.json({"error": "not running any more"}, 409)
            if not all(e["exe"].startswith("spring-headless") for e in procs):
                return self.json({"error": "not a headless match: close that game in its own window"}, 409)
            errs = [x for x in (kill_pid(e["pid"]) for e in procs) if x]
            lib.scanned = 0
            return self.json({"error": "; ".join(errs)}, 500) if errs else self.json({"ok": True})

        def do_GET(self):
            u = urlparse(self.path)
            q = {k: v[0] for k, v in parse_qs(u.query).items()}
            p = u.path
            if p == "/":
                return self.send((HERE / "gameview_index.html").read_bytes(), "text/html")
            if p == "/view":
                return self.send((HERE / "gameview.html").read_bytes(), "text/html")
            if p == "/games":
                return self.send(json.dumps(lib.listing()).encode(), "application/json")
            if p == "/new":
                return self.send((HERE / "gameview_new.html").read_bytes(), "text/html")
            if p == "/options":
                maps, ais = installed()
                return self.json({"maps": maps, "ais": ais, "last": last_settings(), "defaults": DEFAULTS,
                                  "factions": FACTIONS, "boxes": BOXES})
            if p == "/launch":
                return self.json(launcher.state())
            if p.startswith("/icons/"):
                f = (sdd / p.lstrip("/")).resolve()
                if f.is_file() and f.parent == (sdd / "icons").resolve():
                    return self.send(f.read_bytes(), "image/png")
                return self.send(b"not found", "text/plain", 404)
            game = lib.game(q.get("g", ""))
            if game is None:
                return self.send(b"no such game", "text/plain", 404)
            if p == "/meta":
                return self.send(json.dumps({**game.meta, "icons": icons}).encode(), "application/json")
            if p == "/ev":
                game.poll()
                n = int(q.get("from", 0))
                with game.lock:
                    body = {"n": len(game.ev), "ev": game.ev[n:], "teams": game.meta["teams"],
                            "done": game.meta["done"], "gen": game.gen}
                return self.send(json.dumps(body, separators=(",", ":")).encode(), "application/json")
            if p == "/minimap" and game.meta.get("map") in lib.mm:
                return self.send(lib.mm[game.meta["map"]], "application/octet-stream")
            self.send(b"not found", "text/plain", 404)

    host = a.host
    if host == "tailscale":
        host = subprocess.run(["tailscale", "ip", "-4"], capture_output=True, text=True).stdout.split()[0]
    srv = ThreadingHTTPServer((host, a.port), H)
    url = f"http://{host}:{a.port}/" + (f"view?g={tok(Path(a.game).resolve())}" if a.game else "")
    print(f"{url}  (looking in {len(roots)} folders)")
    if not a.no_open:
        webbrowser.open(url)
    srv.serve_forever()


if __name__ == "__main__":
    main()
