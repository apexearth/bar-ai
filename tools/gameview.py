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
LINE_F = re.compile(r"\[f=(-?\d+)\]")
KV = re.compile(r"(\w+)=(\S+)")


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


class Game:
    """Parsed events, append-only, so the page can poll /ev?from=N."""

    def __init__(self, infolog: Path, apex_glob, script: Path | None, mapname: str | None, live=False):
        # live, the gadget lines are still in barai-gadgets.log: run_match folds them into the infolog at the end
        self.logs = [Tail(infolog)] + ([Tail(infolog.parent / "barai-gadgets.log")] if live else [])
        self.live, self.apex_glob = live, apex_glob
        self.apex = {}
        self.ev, self.lock = [], threading.Lock()
        self.meta = {"teams": {}, "map": mapname or self._mapname(script), "done": False}
        self.dirs = [infolog.parent]

    @staticmethod
    def _mapname(script):
        if script and script.is_file():
            m = re.search(r"mapname\s*=\s*([^;]+);", script.read_text(errors="replace"), re.I)
            if m:
                return m.group(1).strip()
        return None

    def team(self, t, **kw):
        self.meta["teams"].setdefault(str(t), {}).update(kw)

    def poll(self):
        out = []
        for line in (ln for t in self.logs for ln in t.lines()):
            if "[BARAI_" not in line:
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
                            ("mArmy", "mEco", "mDefence", "mex", "mKillMobile", "mLostMobile", "mBuiltReal", "metalProduced", "energyProduced") if k in kv}])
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
    if not sz:
        return None
    listing = subprocess.run([sz, "l", "-slt", str(arch)], capture_output=True, text=True).stdout
    smf = next((l.split(" = ", 1)[1] for l in listing.splitlines()
                if l.startswith("Path = ") and l.lower().endswith(".smf")), None)
    if not smf:
        return None
    raw = subprocess.run([sz, "e", "-so", str(arch), smf], capture_output=True).stdout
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


def running_games():
    """(out, write_dir) of every engine running here: `spring* --write-dir WD ... <out>/script.txt`,
    whoever launched it."""
    cmd = (["powershell", "-NoProfile", "-Command",
            "Get-CimInstance Win32_Process -Filter \"Name like 'spring%'\" | ForEach-Object { $_.CommandLine }"]
           if os.name == "nt" else ["ps", "-axo", "command="])
    try:
        ps = subprocess.run(cmd, capture_output=True, text=True).stdout
    except OSError:
        return []
    games = []
    for line in ps.splitlines():
        if "spring" not in line or "--write-dir" not in line:
            continue
        args = [a.strip('"') for a in shlex.split(line, posix=False)]
        if not Path(args[0]).name.lower().startswith("spring") or not args[-1].lower().endswith(".txt"):
            continue
        wd = args[args.index("--write-dir") + 1]
        games.append((Path(args[-1]).parent, Path(wd)))
    return games


def tok(p: Path) -> str:
    return hashlib.sha1(str(p).encode()).hexdigest()[:12]


class Library:
    """Every game under the roots, finished or running, keyed by a token; Game objects made on first view."""

    def __init__(self, roots, dd, cache):
        self.roots, self.dd, self.cache = roots, dd, cache
        self.paths, self.info, self.games, self.mm = {}, {}, {}, {}
        self.scanned, self.lock = 0.0, threading.Lock()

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
             "valid": res.get("valid", True), "crashed": res.get("crashed", False)}
        if not win:
            s.update(self._soft(g, st))
        self.info[g] = s
        return s

    def _soft(self, g: Path, st: float) -> dict:
        """A game with no winner is called for the side with more metal income at the end (ledger.py's w/l); the
        infolog read is cached on disk by result.json's mtime."""
        if not hasattr(self, "_softc"):
            self._softf = self.cache / "soft.json"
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
                fh.seek(max(0, fh.tell() - (1 << 20)))
                last = {}
                for ln in fh.read().decode("utf-8", "replace").splitlines():
                    h = ledger.STATS.search(ln)
                    if h:
                        last[h.group(1)] = (int(h.group(2)), float(h.group(4)))
            side = [0.0, 0.0]
            for a, v in last.values():
                if a in (0, 1):
                    side[a] += v
            if side[0] > 0 and side[1] > 0:
                iend = math.log(side[0] / side[1])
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
        for out, wd in running_games():
            found[tok(out)] = ("live", out, wd)
        with self.lock:
            self.paths, self.scanned = found, time.time()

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
                return self.games[t]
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
    roots = [repo / "matches", repo / "tournaments", repo / "vendor" / "workhorse-outbox", repo / "results"]
    roots += sorted(p / "matches" for p in repo.parent.glob(repo.name + "-*") if (p / "matches").is_dir())
    return roots


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("game", nargs="?", help="open this game directly (otherwise the game list)")
    ap.add_argument("--root", action="append", default=[], help="extra folder to look for games in")
    ap.add_argument("--host", default="127.0.0.1", help="address to listen on; 'tailscale' for this machine's tailnet IP")
    ap.add_argument("--port", type=int, default=8765)
    ap.add_argument("--no-open", action="store_true")
    a = ap.parse_args()
    env = bar_env.load()
    sdd = env.game_sdd
    roots = default_roots() + [Path(r).resolve() for r in a.root]
    if a.game:
        roots.append(Path(a.game).resolve().parent)
    lib = Library(roots, env.data, HERE.parent / "vendor" / "gameview-cache")
    icons = icon_table(sdd)
    view_page = (HERE / "gameview.html").read_bytes()
    index_page = (HERE / "gameview_index.html").read_bytes()

    class H(BaseHTTPRequestHandler):
        def log_message(self, *args):
            pass

        def send(self, body, ctype, code=200):
            self.send_response(code)
            self.send_header("Content-Type", ctype)
            self.send_header("Cache-Control", "no-store" if ctype.startswith("application/json") else "max-age=3600")
            self.end_headers()
            self.wfile.write(body)

        def do_GET(self):
            u = urlparse(self.path)
            q = {k: v[0] for k, v in parse_qs(u.query).items()}
            p = u.path
            if p == "/":
                return self.send(index_page, "text/html")
            if p == "/view":
                return self.send(view_page, "text/html")
            if p == "/games":
                return self.send(json.dumps(lib.listing()).encode(), "application/json")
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
                            "done": game.meta["done"]}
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
