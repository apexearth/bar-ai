#!/usr/bin/env python3
"""The last gate before a release (Fable 12-02): install the actual release zip the way README tells a player, into
a clean engine, and play a 1v1 and an 8-seat game from a plain start script with default options. Every model seat
must launch its helper from the install folder, name the default model, read the live E lines and apply orders; no
helper may outlive its game. Exits 1 on any FAIL.

    python tools/armynet/install_gate.py <release zip> [--engine recoil_2026.09.03] [--size <weights>] [--keep]
        [--default barb|<size>]   barb: side a keeps the default and must start no bridge, side b
                           picks --size and must launch and be served

The clean engine is a copy of the installed one without any AI but the stock ones (data/engine/<engine>-apexgate),
reached by the installer through a fake BAR data folder whose engine/<engine> is a junction to it, so install.ps1
runs unchanged and nothing lands in his engine. Each game gets a new empty writable folder, and the engine runs with
PATH = the Windows folders only (no Python).
"""
import hashlib
import os
import re
import shutil
import subprocess
import sys
import time
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "tools"))
import bar_env  # noqa: E402
import mp_archive  # noqa: E402
sys.path.insert(0, str(REPO / "tools" / "armynet"))
from package_native import PROTOCOL  # noqa: E402

WORK = REPO / "runtime" / "armynet" / "install-gate"
STOCK_AI = ("BARb", "CircuitAI", "NullAI")
SKIP_TOP = ("log", "cache")
WINPATH = r"C:\Windows\System32;C:\Windows;C:\Windows\System32\WindowsPowerShell\v1.0"


def helpers_running():
    """Helpers started from the gate's engine only: his own games may run helpers of their own meanwhile."""
    ps = ("@(Get-CimInstance Win32_Process -Filter \"Name='armynet.exe'\" | "
          "Where-Object { $_.CommandLine -match 'apexgate' }).Count")
    out = subprocess.run(["powershell", "-NoProfile", "-Command", ps], capture_output=True, text=True).stdout
    return int(out.strip() or 0)


def clean_engine(live, gate):
    if gate.exists():
        shutil.rmtree(gate)
    gate.mkdir()
    for p in live.iterdir():
        if p.name in SKIP_TOP:
            continue
        if p.is_file():
            shutil.copy2(p, gate / p.name)
        elif p.name != "AI":
            shutil.copytree(p, gate / p.name)
    (gate / "AI" / "Skirmish").mkdir(parents=True)
    shutil.copytree(live / "AI" / "Interfaces", gate / "AI" / "Interfaces")
    for n in STOCK_AI:
        if (live / "AI" / "Skirmish" / n).is_dir():
            shutil.copytree(live / "AI" / "Skirmish" / n, gate / "AI" / "Skirmish" / n)


def stand_heads(inst):
    """Every model the package lists plays its own stand head, or the launch line says --force-idle on purpose. The
    model folder's files are hashed (model_manifest.folder_md5, the helper's own check) and must match models.txt and
    the head's trunk.txt; the head must read the trunk's force width (main's output h). A head read on another trunk
    is wrong inputs. Returns (ok, what) per model."""
    sys.path.insert(0, str(REPO / "tools" / "armynet"))
    from model_manifest import folder_md5
    import onnx
    tok = (inst / "armynet-launch.txt").read_text().split()
    v = tok[tok.index("--stand") + 1] if "--stand" in tok else None
    idle = "--force-idle" in tok
    width = lambda vi: vi.type.tensor_type.shape.dim[-1].dim_value
    out = []
    for ln in (inst / "armynet" / "models.txt").read_text().splitlines():
        f = ln.split()
        if len(f) < 4 or f[0].startswith("#"):
            continue
        size, folder, listed = f[0], inst / "armynet" / f[2], f[3]
        md5 = folder_md5(folder)
        if md5 != listed:
            out.append((False, "model %s: files hash to %s, models.txt says %s" % (size, md5, listed)))
            continue
        if v is None:
            out.append((idle, "model %s: no stand head; %s" % (size, "the launch line plays the release read-out "
                        "(--force-idle) on purpose" if idle else "the launch line has neither --stand nor --force-idle")))
            continue
        head = folder / "stand" if v == "per-size" else inst / v
        if not (head / "stand4.onnx").exists():
            out.append((False, "stand head for %s: none at %s" % (size, head)))
            continue
        tag = (head / "trunk.txt").read_text().strip() if (head / "trunk.txt").exists() else "(no trunk.txt)"
        # the head's own files: byte for byte the trained head recorded for this trunk (stand-heads/*/trunk.txt)
        src = [d for d in (REPO / "runtime" / "armynet" / "stand-heads").glob("onnx-*")
               if (d / "trunk.txt").exists() and (d / "trunk.txt").read_text().strip() == md5]
        dig = lambda d: [hashlib.md5((d / n).read_bytes()).digest() for n in ("stand3.onnx", "stand4.onnx")]
        hit = [d for d in src if dig(d) == dig(head)]
        out.append((bool(hit), "stand head for %s: stand3/stand4 are %s" % (
            size, ("the trained head %s" % hit[0].name) if hit else
            ("none of the trained heads %s" % [d.name for d in src]) if src
            else "not any trained head recorded for this trunk")))
        h = width(onnx.load(str(folder / "main.onnx"), load_external_data=False).graph.output[0])
        s = width(onnx.load(str(head / "stand4.onnx"), load_external_data=False).graph.input[0])
        out.append((tag == md5 and h == s, "stand head for %s: trained on trunk %s, model files %s; width %d, trunk %d"
                    % (size, tag, md5, s, h)))
    return out


def main(a):
    def opt(k, v):
        return a[a.index(k) + 1] if k in a else v
    zpath = Path(a[0]).resolve()
    env0 = bar_env.load()
    engine = opt("--engine", env0.engine_version)
    size = opt("--size", None)   # None: the package's default model, the first row of its models.txt
    dflt = opt("--default", "model")
    barb = dflt == "barb"
    sized = dflt not in ("barb", "model")   # a package whose default is a model size: side b picks barb
    if sized:
        size = dflt
    live = env0.data / "engine" / engine
    gate_name = engine + "-apexgate"
    gate = env0.data / "engine" / gate_name
    fails = []

    def check(ok, what):
        print("%s  %s" % ("PASS" if ok else "FAIL", what), flush=True)
        if not ok:
            fails.append(what)

    if WORK.exists():
        shutil.rmtree(WORK)
    (WORK / "zip").mkdir(parents=True)
    print("clean engine %s" % gate, flush=True)
    clean_engine(live, gate)
    fake = WORK / "bar" / "data" / "engine"
    fake.mkdir(parents=True)
    subprocess.run(["cmd", "/c", "mklink", "/J", str(fake / engine), str(gate)], check=True, capture_output=True)
    try:
        with zipfile.ZipFile(zpath) as z:
            z.extractall(WORK / "zip")
        ps1 = WORK / "zip" / "payload" / "install.ps1"
        r = subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(ps1),
                            "-BarData", str(WORK / "bar"), "-Yes"], capture_output=True, text=True)
        print(r.stdout.strip())
        check(r.returncode == 0, "installer exit %d" % r.returncode)
        apex = gate / "AI" / "Skirmish" / "Apex"
        variants = [p for p in apex.iterdir() if p.is_dir()] if apex.is_dir() else []
        check(len(variants) == 1, "one Apex version installed: %s" % [p.name for p in variants])
        if fails:
            return 1
        inst = variants[0]
        check((inst / "armynet-launch.txt").exists() and (inst / "armynet" / "models.txt").exists(),
              "launch file and armynet/ beside SkirmishAI.dll")
        if size is None:
            size = next(ln.split()[0] for ln in (inst / "armynet" / "models.txt").read_text().splitlines()
                        if ln.strip() and not ln.startswith("#"))
        print("model size checked: %s" % size, flush=True)
        for line in stand_heads(inst):
            check(line[0], line[1])
        stand = "--stand" in (inst / "armynet-launch.txt").read_text().split()
        check(all((inst / "armynet" / "linux" / n).is_file() for n in ("armynet", "libonnxruntime.so.1")),
              "the Linux helper and its ONNX Runtime in armynet/linux/")
        for b in (inst / "armynet" / "armynet.exe", inst / "armynet" / "linux" / "armynet"):
            check(b.is_file() and PROTOCOL.encode() in b.read_bytes(),
                  "%s speaks the library's protocol (%s)" % (b.relative_to(inst), PROTOCOL))
        wai = env0.data / "AI" / "Skirmish"
        others =list(wai.rglob("armynet-launch.txt")) if wai.is_dir() else []
        check(not others, "no launch file in his writable AI folders (%d)" % len(others))
        envr = dict(os.environ, PATH=WINPATH, BARAI_ABSENT="1")
        nopy = subprocess.run(["where", "python"], capture_output=True, text=True, env=envr).returncode != 0
        check(nopy, "no Python on the engine's PATH")
        ai = "Apex:%s" % inst.name
        # each side's own choice: model mode both sides keep the default; barb mode side b picks the size; sized mode
        # side b picks barb. The 8-seat game mixes each team: one seat a side takes the other choice (Fable 12-04)
        side_model = [not barb, barb or not sized]
        # the third game writes under a non-Latin folder name: the bridge's files, the helper's --dir and --log (12-04)
        for name, per_side, minutes in (("1v1", 1, 8), ("8seat", 4, 8), ("1v1-Тест", 1, 4)):
            if (REPO / "runtime" / "armynet" / "guard.stop").exists() or mp_archive.his_game_running():
                check(False, "%s: not started, his game is running" % name)
                break
            wd = REPO / "matches" / ("install-gate-wd-" + name)   # under matches/: his game guard stops it
            if wd.exists():
                shutil.rmtree(wd)
            wd.mkdir()
            out = WORK / ("match-" + name)
            check(not list(wd.rglob("armynet-launch.txt")), "%s: writable folder empty of launch files" % name)
            cmd = [sys.executable, str(REPO / "tools" / "run_match.py"), "--engine", gate_name, "--a", ai, "--b", ai,
                   "--per-side", str(per_side), "--map", "Comet Catcher Remake 1.8", "--minutes", str(minutes),
                   "--seed", "1", "--speed", "1", "--write-dir", str(wd), "--out", str(out), "--any-net"]
            if barb:
                cmd += ["--ai-option-b", "armynet=" + size]
            elif sized:
                cmd += ["--ai-option-b", "armynet=barb"]
            flip = {(0, 1), (1, 2)} if per_side > 2 else set()
            for ally, slot in sorted(flip):
                cmd += ["--seat-option", "%s:%d:armynet=%s" % ("ab"[ally], slot, "barb" if side_model[ally] else size)]
            model_at = [(ally, slot) for ally in (0, 1) for slot in range(per_side)
                        if side_model[ally] != ((ally, slot) in flip)]
            want = len(model_at)
            print("%s: %s" % (name, " ".join(cmd[2:])), flush=True)
            with open(WORK / (name + ".log"), "w") as lf:
                rc = subprocess.run(cmd, cwd=REPO, env=envr, stdout=lf, stderr=subprocess.STDOUT).returncode
            check(rc == 0 and (out / "infolog.txt").exists(), "%s: game ran (run_match exit %d)" % (name, rc))
            if not (out / "infolog.txt").exists():
                continue
            text = (out / "infolog.txt").read_text(errors="replace")
            # team ids: side a's seats first, then side b's (run_match)
            want_t = sorted(ally * per_side + slot for ally, slot in model_at)
            seats = sorted({int(t) for t in re.findall(r"apex: armynet t=(\d+) bridge on dir=", text)})
            launched = sorted({int(t) for t in re.findall(r"apex: armynet t=(\d+) launch started", text)})
            check(seats == want_t, "%s: the model runs on seats %s, expected %s (%d of %d; the rest play BARb%s)"
                  % (name, seats, want_t, want, 2 * per_side, ", mixed teams" if per_side > 2 else ""))
            check(set(launched) <= set(want_t), "%s: helpers launched for seats %s, only model seats" % (name, launched))
            r = subprocess.run([sys.executable, str(REPO / "tools" / "armynet" / "seat_check.py"), str(out),
                                "--install", str(inst), "--size", size, "--write-dir", str(wd)],
                               capture_output=True, text=True)
            print(r.stdout.strip())
            check(r.returncode == 0, "%s: seat check" % name)
            logs = list(wd.rglob("serve*.log"))
            old = [str(p) for p in logs if PROTOCOL not in p.read_text(errors="replace")]
            check(logs and not old, "%s: every helper log (%d) names %s%s"
                  % (name, len(logs), PROTOCOL, (": not " + ", ".join(old)) if old else ""))
            if stand:
                logs = list(wd.rglob("serve.log"))
                bad = [str(p) for p in logs if "stand head " not in p.read_text(errors="replace")
                       or "release read-out" in p.read_text(errors="replace")]
                check(logs and not bad, "%s: every helper (%d) loaded the stand head of its own model%s"
                      % (name, len(logs), (": not " + ", ".join(bad)) if bad else ""))
            time.sleep(3)
            check(helpers_running() == 0, "%s: no helper left after the game" % name)
    finally:
        os.rmdir(fake / engine)   # the junction only, never what it points to
        if "--keep" not in a and gate.name.endswith("-apexgate"):
            shutil.rmtree(gate)
    print("install gate: %s" % ("FAIL (%d)" % len(fails) if fails else "PASS"))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # the Cyrillic game name in a redirected log
    raise SystemExit(main(sys.argv[1:]))
