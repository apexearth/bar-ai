#!/usr/bin/env python3
"""His multiplayer games become training games.

    python tools/mp_archive.py [--limit N] # one pass: archive new games, build what has a replay (newest first)
    python tools/mp_archive.py --watch    # archive only, every 30 s while no game of his is running

1. ARCHIVE. Our AI writes its decisions to data/AI/Skirmish/<short>/<version>/
   apex-tN.log, and the next game overwrites them (one .prev.log is kept). A
   game is kept only when its logs carry decision records (apex: nn rows --
   v0.1.5 and older have none): the logs are copied to
   runtime/mpgames/<stamp>-<version>/ with the replay written within minutes
   of them (data/demos) and data/infolog.txt when it belongs to that game.
2. BUILD. The replay is played back headless with the export widget
   (tools/replay_extract.py), which writes the [BARAI_*] outcome lines the dev
   gadgets never wrote online. Our AI's log lines plus those lines become
   matches/mp-<stamp>/infolog.txt with a result.json -- a finished game the
   trainer reads like any other, weighted HUMAN_W times (tools/nntrain.py).
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import replay_extract  # noqa: E402

REPO = Path(__file__).resolve().parent.parent
ARCH = REPO / "runtime" / "mpgames"
STATE = ARCH / "state.json"
DEMO_WINDOW_S = 900     # the replay is written when the game ends, as the logs stop
MARK = (b"apex: nn-schema", b"apex: nn t=")


QUIET_S = 120           # a lobby game's bot logs quiet this long: the game is over
GAME_SPAN_S = 900       # logs that stopped within this of the last one belong to the same game


def bot_logs(env):
    return [p for p in (env.data / "AI" / "Skirmish").glob("Apex*/*/apex-t*.log") if not p.name.endswith(".prev.log")]


def spectated(env):
    # a game he only watches (12-02: spectating is not playing or hosting): runtime/armynet/spectating.txt names its
    # demo; it holds while that demo is the newest one still being written and no bot log of ours is fresh
    flag = Path(__file__).resolve().parents[1] / "runtime" / "armynet" / "spectating.txt"
    if not flag.exists():
        return False
    name = flag.read_text().strip()
    demos = env.data / "demos"
    live = sorted((q for q in demos.glob("*.sdfz") if q.stat().st_size == 0 and time.time() - q.stat().st_mtime < 3 * 3600),
                  key=lambda q: q.stat().st_mtime)
    if not live or live[-1].name != name:
        return False
    return not any(time.time() - q.stat().st_mtime < QUIET_S for q in bot_logs(env))


def menu_last(env):
    # the lobby client keeps its memory after a game (12-02: 5.6 GB at the menu for hours after his hosted game ended
    # at 00:06); its infolog then ends on menu frames, f=-000001, where a game logs its frame number
    log = env.data / "infolog.txt"
    if not log.exists():
        return False
    with open(log, "rb") as f:
        f.seek(max(0, log.stat().st_size - 8192))
        tags = re.findall(rb"\]\[f=(-?\d{6,7})\]", f.read())
    return bool(tags) and tags[-1] == b"-000001"


def his_game_running():
    # A lobby game runs INSIDE the lobby's spring.exe, so no process tells it
    # apart: our bots' logs being written does. A separate non-lobby
    # spring.exe (a dashboard game) counts too. A watch game we launched for him (its start script under this repo's
    # matches/) does not: he asked for it on top of the running games (10-29: "a 9th game in watch mode").
    # A spring.exe holding over 2 GB is a game in progress whatever the logs say (12-01: open log files only get a new
    # modified time now and then, and a 5-minute quiet stretch fired a watcher at minute 22 of his game), unless the
    # install's infolog last logged the menu (menu_last). Our headless
    # engines are spring-headless.exe; a watch game we launched for him is excluded as below.
    try:
        if spectated(bar_env.load()):
            return False
        out = subprocess.run(["powershell", "-NoProfile", "-Command",
                              "(Get-CimInstance Win32_Process -Filter \"Name='spring.exe'\" | "
                              "Where-Object { $_.WorkingSetSize -gt 2GB -and "
                              "$_.CommandLine -notmatch 'bar-ai.matches.watch-' } | Measure-Object).Count"],
                             capture_output=True, text=True, timeout=30).stdout.strip()
        env = bar_env.load()
        if out not in ("", "0") and not menu_last(env):
            return True
        if any(time.time() - p.stat().st_mtime < QUIET_S for p in bot_logs(env)):
            return True
        # a lobby game with no AI of ours writes no bot log (11-21): the install's infolog showing game frames
        # (the lobby alone logs f=-000001)
        # the infolog can sit quiet for minutes mid-game (11-21: 288 s at frame 19040); the demo file is created at
        # game start and written at its end, so a zero-byte demo under 3 h old is a game in progress
        demos = env.data / "demos"
        if demos.exists():
            for p in demos.glob("*.sdfz"):
                st = p.stat()
                if st.st_size == 0 and time.time() - st.st_mtime < 3 * 3600:
                    return True
        log = env.data / "infolog.txt"
        if log.exists() and time.time() - log.stat().st_mtime < QUIET_S:
            with open(log, "rb") as f:
                f.seek(max(0, log.stat().st_size - 8192))
                if re.search(rb"\]\[f=\d{7}\]", f.read()) and not menu_last(env):
                    return True
        out = subprocess.run(["powershell", "-NoProfile", "-Command",
                              "(Get-CimInstance Win32_Process -Filter \"Name='spring.exe'\" | "
                              "Where-Object { $_.CommandLine -notmatch '--menu' -and "
                              "$_.CommandLine -notmatch 'bar-ai.matches.watch-' } | Measure-Object).Count"],
                             capture_output=True, text=True, timeout=30).stdout.strip()
        return out not in ("", "0")
    except (OSError, subprocess.SubprocessError):
        return True


def has_decisions(path):
    with open(path, "rb") as fh:
        while True:
            chunk = fh.read(1 << 22)
            if not chunk:
                return False
            if any(m in chunk for m in MARK):
                return True


def load_state():
    try:
        return json.loads(STATE.read_text())
    except (OSError, ValueError):
        return {"last_end": 0.0}


def archive(env, state):
    """The last finished game, once: its bots' logs (whichever version folder
    each one wrote to) after they have been quiet QUIET_S."""
    logs = [p for p in bot_logs(env) if p.stat().st_mtime > state.get("last_end", 0.0) + 1]
    if not logs:
        return None
    end = max(p.stat().st_mtime for p in logs)
    if time.time() - end < QUIET_S:
        return None
    state["last_end"] = end
    keep = [p for p in logs if p.stat().st_mtime >= end - GAME_SPAN_S and has_decisions(p)]
    if not keep:
        return None
    stamp = time.strftime("%Y%m%d-%H%M%S", time.localtime(end))
    dest = ARCH / stamp
    dest.mkdir(parents=True, exist_ok=True)
    for p in keep:
        shutil.copy2(p, dest / p.name)
    demos = sorted((env.data / "demos").glob("*.sdfz"), key=lambda q: abs(q.stat().st_mtime - end))
    demo = demos[0] if demos and abs(demos[0].stat().st_mtime - end) < DEMO_WINDOW_S else None
    info = env.data / "infolog.txt"
    if info.is_file() and abs(info.stat().st_mtime - end) < DEMO_WINDOW_S:
        shutil.copy2(info, dest / "infolog.game.txt")
    (dest / "game.json").write_text(json.dumps({
        "versions": sorted({p.parent.name for p in keep}), "short": "Apex", "ended": stamp,
        "logs": [p.name for p in keep], "demo": str(demo) if demo else None}, indent=1))
    print("archived %s (%d logs from %s, demo %s)" % (dest.name, len(keep), sorted({p.parent.name for p in keep}),
                                                   demo.name if demo else "none"), flush=True)
    return dest


def build(gdir):
    """runtime/mpgames/<g> with a replay -> matches/mp-<g> the trainer reads."""
    meta = json.loads((gdir / "game.json").read_text())
    out = REPO / "matches" / ("mp-" + gdir.name)
    if (out / "result.json").is_file() or not meta.get("demo") or not Path(meta["demo"]).is_file():
        return None
    rep = replay_extract.extract(meta["demo"], gdir / "replay")
    events = (gdir / "replay" / "replay_events.txt").read_text(encoding="utf-8", errors="replace")
    if "[BARAI_" not in events:
        print("no events from %s" % meta["demo"], flush=True)
        return None
    out.mkdir(parents=True, exist_ok=True)
    with open(out / "infolog.txt", "w", encoding="utf-8") as fo:
        for name in meta["logs"]:
            p = gdir / name.replace(".prev", "")
            with open(p, encoding="utf-8", errors="replace") as fi:
                for ln in fi:
                    if "apex:" in ln:
                        fo.write(ln)
        fo.write(events)
    frames = [int(m) for m in re.findall(r"\[BARAI_RESULT\] reason=\w+ frame=(\d+)", events)] \
        or [int(m) for m in re.findall(r"frame=(\d+)", events[-4000:])]
    result = {"winners": rep.get("winners") or [], "reason": "replay",
              "game_minutes": round((max(frames) if frames else 0) / 1800.0, 2)}
    (out / "result.json").write_text(json.dumps({
        "map": rep.get("map"), "game": rep.get("game"), "source": "multiplayer", "demo": meta["demo"],
        "ais": rep.get("ais"), "players": rep.get("players"), "result": result}, indent=1))
    print("built %s: %d event lines, winners %s, %.1f min" % (out.name, events.count("\n"), result["winners"],
                                                             result["game_minutes"]), flush=True)
    return out


def one_pass(env, limit=None):
    state = load_state()
    ARCH.mkdir(parents=True, exist_ok=True)
    archive(env, state)
    STATE.write_text(json.dumps(state))
    # Newest first, and never while he plays: each build is a headless playback (11-15: a pass rebuilding October games
    # started a new replay engine minutes after his next game began, past the guard that had stopped the last one).
    for g in sorted(ARCH.glob("*"), reverse=True):
        if g.is_dir() and (g / "game.json").is_file():
            if his_game_running():
                print("mp_archive: his game is running, builds stopped")
                return
            if build(g) is not None and limit is not None:
                limit -= 1
                if limit <= 0:
                    return


def main(argv):
    env = bar_env.load()
    if "--watch" not in argv:
        one_pass(env, int(argv[argv.index("--limit") + 1]) if "--limit" in argv else None)
        return 0
    # Watching only archives: the next game overwrites the logs, and a replay
    # build is a long headless playback that would compete with his next game.
    while True:
        if not his_game_running():
            state = load_state()
            ARCH.mkdir(parents=True, exist_ok=True)
            archive(env, state)
            STATE.write_text(json.dumps(state))
        time.sleep(30)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
