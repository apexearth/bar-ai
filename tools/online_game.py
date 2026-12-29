#!/usr/bin/env python3
"""Put a multiplayer game into gameview: play its replay headless and write a game folder gameview lists.

    python tools/online_game.py <demo.sdfz> [--out DIR] [--logs DIR] [--timeout S]
    python tools/online_game.py --last 2          # the newest replays in data/demos

Out (default matches/online/<demo stem>): infolog.txt (the [BARAI_*] lines the replay export widget writes,
unit positions included), script.txt (the start script from the replay), result.json. --logs copies the
seats' apex-t*.log from that folder (the AI's data dir keeps the last game's, and the one before as
*.prev.log), which gives the game its thoughts feed. Sides are the game's own ally teams: A is ally 0.
"""
import argparse
import json
import re
import shutil
import sys
import tempfile
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402
import replay_extract  # noqa: E402

REPO = Path(__file__).resolve().parent.parent


def side_label(meta, ally):
    teams = [t for t, a in meta["ally"].items() if a == ally]
    ais = Counter(a["short"] or "?" for a in meta["ais"] if a["team"] in teams)
    humans = len(teams) - sum(ais.values())
    parts = [f"{k} x{n}" for k, n in ais.most_common()] + ([f"players x{humans}"] if humans > 0 else [])
    first, _, count = (parts[0] if parts else "? x0").rpartition(" ")
    return {"shortName": first, "version": " + ".join([count] + parts[1:])}


def ai_names(events, meta):
    """A replay gives no name for an AI seat: name it from the start script."""
    names = {a["team"]: a["name"] or a["short"] for a in meta["ais"]}
    keep = [ln for ln in events.splitlines()
            if not ("[BARAI_NAME]" in ln and int(re.search(r"team=(\d+)", ln).group(1)) in names)]
    return "\n".join([f"[f=-000001] [BARAI_NAME] team={t} name={n}" for t, n in sorted(names.items())] + keep) + "\n"


def convert(demo, out, logs=None, timeout=5400):
    demo, out = Path(demo), Path(out)
    out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="online-") as tmp:
        meta = replay_extract.extract(demo, Path(tmp) / demo.stem[:40].strip(), timeout)
        events = (Path(tmp) / demo.stem[:40].strip() / "replay_events.txt").read_text(encoding="utf-8", errors="replace")
    (out / "infolog.txt").write_text(ai_names(events, meta), encoding="utf-8")
    (out / "script.txt").write_text(replay_extract.demo_script(demo), encoding="utf-8")
    frames = [int(m) for m in re.findall(r"\[BARAI_RESULT\][^\n]*?frame=(\d+)", events)]
    reason = re.findall(r"\[BARAI_RESULT\] reason=(\w+)", events)
    result = {
        "map": meta["map"], "seed": None, "sides": None, "source": str(demo), "game": meta["game"],
        "teams": [side_label(meta, a) for a in (0, 1)],
        "result": {"winners": meta["winners"] or [], "reason": reason[-1] if reason else "no result line",
                   "game_minutes": round(frames[-1] / 1800, 1) if frames else 0, "valid": bool(frames),
                   "crashed": False},
    }
    (out / "result.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    if logs:
        for p in Path(logs).glob("apex-t*.log"):
            if ".prev." not in p.name and p.resolve().parent != out.resolve():
                shutil.copy2(p, out / p.name)
    return result, meta


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("demo", nargs="*")
    ap.add_argument("--last", type=int, default=0, help="the N newest replays in data/demos")
    ap.add_argument("--out", help="game folder (one demo only)")
    ap.add_argument("--logs", help="folder holding this game's apex-t*.log")
    ap.add_argument("--timeout", type=int, default=5400)
    a = ap.parse_args()
    demos = [Path(d) for d in a.demo]
    if a.last:
        demos += sorted((bar_env.load().data / "demos").glob("*.sdfz"), key=lambda p: p.stat().st_mtime)[-a.last:]
    if not demos:
        ap.error("no replay given")
    for d in demos:
        out = Path(a.out) if a.out and len(demos) == 1 else REPO / "matches" / "online" / re.sub(r"[^\w.-]+", "_", d.stem)
        res, meta = convert(d, out, a.logs, a.timeout)
        print(f"{out}: {res['map']} {res['result']['game_minutes']} min, winners {res['result']['winners']}, "
              f"{meta['events']} lines, {meta['wall_s']} s")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
