#!/usr/bin/env python3
"""A live page of the training, read only, for his browser and phone: http://<this machine>:8771

    python tools/train_site.py [--port 8771]

Reads the runs' own logs (G:/bar-ai-archive/models/*/train.log, snaps.jsonl) and the replay site's list of games; touches
nothing. The charts show the whole training of the model now in training: its run and every run it came from (12-23, his ask: each restart
emptied them), each up to the checkpoint the next one took over. A run made from a converted start.pt names that checkpoint in its from.txt
(<run>/<checkpoint>.pt).
"""
import json
import re
import subprocess
import sys
import threading
import time
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import machine  # noqa: E402

HERE, MODELS = Path(__file__).resolve().parent, Path("G:/bar-ai-archive/models")
SIDE = {"won", "dies", "gets", "later", "plan", "aim"}        # opening_net.SIDE: learned, not counted
PARTS = {"act": "Whether to act now", "sel": "Which unit", "with": "Which units go together", "kind": "Which order",
         "mode": "Add to the queue or replace it", "what": "What to build", "cell": "Where on the map", "fine": "Where, closer",
         "finer": "Where, exactly", "face": "Which way a building faces", "tgt": "Which target", "gap": "Spacing of a row or grid",
         "dir": "Direction of a row", "sn": "How many in a row", "rows": "How many rows in a grid", "across": "Spacing between a grid's rows", "rad": "Size of an area order", "state": "Fire and move settings"}
NUM = r"(-?[\d.]+)"
live = {}
# examples behind each part in the held-out set (isidis20's, 12-23). Runs before that logged the plain sum of the parts, where 8 examples of a grid's
# spacing weighed as much as 1,130 of which unit; their total on unseen games is made again here from the parts, without who comes along ("with": a few big orders swing it)
COUNT = {"act": 1728, "sel": 1130, "kind": 1152, "mode": 1152, "state": 48, "what": 210, "cell": 958, "fine": 958, "finer": 958, "face": 154,
         "tgt": 82, "gap": 901, "dir": 291, "sn": 19, "rad": 24, "rows": 19, "across": 8}


def run(d):
    text = (d / "train.log").read_text(encoding="utf-8", errors="replace")
    out = {"name": d.name, "checks": [], "steps": [], "step": 0, "minutes": 0, "rate": None, "next": None, "parts": []}
    out["set"] = re.findall(r"held-out check.*?: (\d+) examples", text)       # the same counts: the same examples
    new = re.search(r"new parts: \[(.*?)\]", text)      # parts of an order the run had to learn from nothing
    out["new"] = [k for k in re.findall(r"'(\w+)'", new[1]) if k in PARTS and k not in SIDE] if new else []
    if m := re.search(r"held-out loss at start %s, commander under fire %s" % (NUM, NUM), text):
        out["checks"].append([0, float(m[1]), float(m[2]), None])
    for m in re.finditer(r"^check (\d+) min: held-out loss %s .*?under fire %s .*?first 10 minutes %s" % (NUM, NUM, NUM), text, re.M):
        out["checks"].append([int(m[1]), float(m[2]), float(m[3]), float(m[4].rstrip("."))])
    for m in re.finditer(r"^step (\d+)\s+(\d+) min\s+(.*)$", text, re.M):
        p = re.findall(r"(\w+) (-?\d+\.\d+)", m[3])
        out["steps"].append([int(m[2]), round(sum(float(v) for k, v in p if k not in SIDE), 3)])
        out["step"], out["minutes"] = int(m[1]), int(m[2])
    if out["minutes"]:
        out["rate"] = out["step"] / out["minutes"]
    if (d / "about.txt").exists():         # what the run is, in plain words, for the page
        out["about"] = (d / "about.txt").read_text(encoding="utf-8").strip()
    old = time.time() - (d / "train.log").stat().st_mtime
    out["live"] = old < 900           # a line comes about every 5 minutes, and a check takes some
    at = [c[0] for c in out["checks"]]
    if len(at) > 1:
        out["next"] = at[-1] + (at[-1] - at[-2]) - out["minutes"] - old / 60
    if (d / "snaps.jsonl").exists():
        s = [json.loads(x) for x in (d / "snaps.jsonl").read_text().splitlines() if x.strip()]
        if s and "parts" in s[0] and not s[0].get("by_count"):
            fair = {x["minutes"]: round(sum(x["parts"][k] * n for k, n in COUNT.items() if k in x["parts"]) / COUNT["kind"], 4) for x in s}
            out["checks"] = [[c[0], fair.get(c[0]), c[2], c[3]] for c in out["checks"]]
        if s and "parts" in s[0]:
            a, b = s[0]["parts"], s[-1]["parts"]
            out["parts"] = [[PARTS.get(k, k), a[k], b[k]] for k in sorted(b, key=lambda k: -b[k]) if k in a and k not in SIDE]
    return out


def parent(d):
    """(folder, step) of the checkpoint this run went on from, None when it is not known."""
    t = (d / "from.txt").read_text() if (d / "from.txt").exists() else (d / "train.log").read_text(encoding="utf-8", errors="replace")[:20000]
    m = re.search(r"(isidis\w+)/(?:snap|save)-(\d+)\.pt", t)
    return (MODELS / m[1], int(m[2])) if m and (MODELS / m[1] / "train.log").exists() else None


done = {}      # finished runs: their logs do not change


def history(d):
    """The runs that led to this one, oldest first: {name, about, from: minutes trained before it, to: its own minutes used, checks, steps}. `checks`
    [minute, unseen, under fire, first 10 min], each counted on from where the run before stopped: the test is changed between runs (more games, new
    inputs), so every run is moved to start at the last value before it (`moved`: by how much)."""
    chain, at = [(d, None)], d
    while (p := parent(at)) and p[0] not in [c[0] for c in chain]:
        chain.append(p)
        at = p[0]
    out, minutes, last = [], 0, [None] * 3
    for f, upto in reversed(chain):
        if upto is not None and f.name in done:
            r = done[f.name]
        else:
            r = run(f)
            r["at"] = {int(s): int(m) for s, m in re.findall(r"^step (\d+)\s+(\d+) min", (f / "train.log").read_text(encoding="utf-8", errors="replace"), re.M)}
            if upto is not None:
                done[f.name] = r
        end = r["minutes"]
        if upto is not None:       # the minute of the checkpoint taken over: between the step lines beside it
            a = max((x for x in r["at"].items() if x[0] <= upto), default=(0, 0))
            b = min((x for x in r["at"].items() if x[0] >= upto), default=a)
            end = a[1] + (b[1] - a[1]) * (upto - a[0]) / max(b[0] - a[0], 1)
        checks = [c for c in r["checks"] if upto is None or c[0] <= end + 2]
        if out and r["new"] and len(checks) > 1 and checks[0][0] == 0:
            checks = checks[1:]      # it had a new kind of choice to learn from nothing: that fall is not better play
        moved = [0.0] * 3
        for k in range(3):
            first = next((c[k + 1] for c in checks if c[k + 1] is not None), None)
            moved[k] = last[k] - first if last[k] is not None and first is not None else 0.0
        own = [[c[0] + minutes, *(None if c[k + 1] is None else round(c[k + 1] + moved[k], 4) for k in range(3))] for c in checks]
        for k in range(3):
            last[k] = next((c[k + 1] for c in reversed(own) if c[k + 1] is not None), last[k])
        out.append({"name": f.name, "about": r.get("about"), "from": round(minutes, 1), "to": round(minutes + end, 1), "checks": own,
                    "steps": [[s[0] + minutes, s[1]] for s in r["steps"] if s[0] <= end]})
        minutes += end
    return out


def data():
    logs = sorted(MODELS.glob("*/train.log"), key=lambda p: -p.stat().st_mtime)[:8]
    runs = [run(p.parent) for p in logs]
    if runs:
        runs = [runs[0]] + [r for r in runs[1:] if r["set"] and r["set"] == runs[0]["set"] and len(r["checks"]) > 1][:2]
    return {"runs": runs, "history": history(logs[0].parent) if logs else [], "machine": live.get("machine"), "games": live.get("games", [])}


def watch():
    """The slow looks, away from the page's requests."""
    while True:
        m = {}
        try:
            q = subprocess.run(["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total",
                                "--format=csv,noheader,nounits"], capture_output=True, text=True, timeout=10,
                               creationflags=subprocess.CREATE_NO_WINDOW).stdout.split(",")
            m["gpu"], m["temp"], m["vram"], m["vram_all"] = (int(x) for x in q)
        except Exception as e:
            print("graphics card:", e, flush=True)
        try:
            m["free"] = machine.memory_gb()[0]
            n = machine.engines_running()
            m["engines"] = n if isinstance(n, int) else len(n)
        except Exception as e:
            print("machine:", e, flush=True)
        live["machine"] = m
        try:
            with urllib.request.urlopen("http://127.0.0.1:8770/games", timeout=10) as r:
                g = [x for x in json.load(r) if x.get("batch") == "native-smoke"][:8]
            live["games"] = [{"id": x["id"], "name": x["name"], "map": x.get("map"), "a": x.get("a"), "b": x.get("b"), "min": x.get("min"),
                              "live": x["kind"] == "live", "winner": x.get("winner") if x.get("winner") != "draw" or not x.get("soft")
                              else "none, %s ahead" % x["soft"]} for x in g]
        except Exception as e:
            print("games:", e, flush=True)
        time.sleep(20)


class Page(BaseHTTPRequestHandler):
    def do_GET(self):
        try:
            if self.path == "/":
                body, kind = (HERE / "train_site.html").read_bytes(), "text/html; charset=utf-8"
            elif self.path == "/data":
                body, kind = json.dumps(data()).encode(), "application/json"
            else:
                return self.send_error(404)
        except Exception as e:
            print("page:", repr(e), flush=True)
            return self.send_error(500)
        self.send_response(200)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    a = sys.argv[1:]
    port = int(a[a.index("--port") + 1]) if "--port" in a else 8771
    threading.Thread(target=watch, daemon=True).start()
    ThreadingHTTPServer(("0.0.0.0", port), Page).serve_forever()
