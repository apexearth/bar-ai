#!/usr/bin/env python3
"""Replays on this PC of people against BARb or Apex 0.5.28, for training on how players beat an AI (12-23).

    python tools/ai_games.py      -> G:/bar-ai-archive/tools-scratch/ai-games.jsonl, and a summary
    python tools/ai_games.py record [--after <vs-barb.log>:<games>] [--won-from-end]   records them (replay_orders' format) to G:/bar-ai-archive/ai-game-recordings

Kept: 8 minutes or more, at least one person playing, a side with no people that has BARb or Apex 0.5.28. Per game: map, game and
engine version, people and AIs per side, the bonus of each AI, who won, whether the game version is installed. Reads only."""
import glob
import gzip
import json
import re
import struct
import sys
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import public_replays as pr  # noqa: E402

DIRS = ("C:/Users/apexe/AppData/Local/Programs/Beyond-All-Reason/data/demos", "G:/bar-ai-archive/his-games", "G:/bar-ai-archive/mpgames")
MINUTES = 25.0      # a 44-minute 8v8 took an hour (12-23): raids and what stops them come early
OUT = Path("G:/bar-ai-archive/tools-scratch/ai-games.jsonl")


def one(p):
    try:
        with gzip.open(p) as fh:
            b = fh.read()
        head = struct.unpack_from("<i", b, 20)[0]
        n, stream = struct.unpack_from("<2i", b, 304)
        secs, nw = struct.unpack_from("<i", b, 312)[0], struct.unpack_from("<i", b, 348)[0]
        at = head + n + stream
        won = list(b[at:at + nw]) if 0 < nw < 32 else []
        s = b[head:head + n].decode("utf-8", "replace")
    except Exception as e:      # a cut-off or empty file
        return {"file": p, "bad": str(e)[:80]}
    sec = {}
    for m in re.finditer(r"\[(player|ai|team)(\d+)\]\s*\{", s, re.I):
        d, i = 1, m.end()
        while d and i < len(s):
            d += {"{": 1, "}": -1}.get(s[i], 0)
            i += 1
        sec[m[1].lower(), int(m[2])] = {k.lower(): v.strip() for k, v in re.findall(r"([\w]+)\s*=\s*([^;]*);", s[m.end():i])}
    g = {k: (re.search(k + r"\s*=\s*([^;]*);", s, re.I) or [None, ""])[1].strip() for k in ("mapname", "gametype")}
    side = lambda t: int(sec.get(("team", int(t)), {}).get("allyteam", -1))      # noqa: E731
    people, ais = Counter(), {}
    for (k, _), v in sec.items():
        if k == "player" and v.get("spectator", "0") != "1" and "team" in v:
            people[side(v["team"])] += 1
        elif k == "ai" and "team" in v:
            ais.setdefault(side(v["team"]), []).append(":".join((v.get("shortname", "?"), v.get("version") or v.get("name", ""), v.get("profile", ""), "+" + sec.get(("team", int(v["team"])), {}).get("handicap", "0"))))
    return {"file": p.replace("\\", "/"), "minutes": round(secs / 60, 1), "map": g["mapname"], "game": g["gametype"], "engine": b[24:280].split(b"\0")[0].decode("latin1"), "people": dict(people), "ais": ais, "won": won}


def record(after=None, won_from_end=False):
    """One at a time, the Apex 0.5.28 games first; ends if the very first one gives no recording."""
    import time
    import replay_orders as ro
    if after:       # let the test games finish first (two hours at most)
        path, n = after.rsplit(":", 1)
        t0 = time.time()
        while time.time() - t0 < 7200 and open(path, errors="replace").read().count("GAME {") < int(n):
            time.sleep(30)
    todo = [json.loads(x) for x in open(OUT, encoding="utf-8") if x.strip()]
    todo = sorted((r for r in todo if r["installed"]), key=lambda r: "apex" not in r["foe"])
    if won_from_end:        # a second lane beside the first: the games people won, from the other end (12-26)
        todo = [r for r in todo[::-1] if r.get("people_won")]
    root = Path("G:/bar-ai-archive/ai-game-recordings")
    print(len(todo), "to record", flush=True)
    for i, r in enumerate(todo):
        out = root / Path(r["file"]).stem
        if ro.version(out / "orders.txt.gz") >= ro.VERSION:
            continue
        if out.exists() and time.time() - out.stat().st_mtime < 5400:       # the other lane is at it, or it just failed
            continue
        ro.gate()
        wall, size = ro.run(r["file"], out, max_min=MINUTES)
        print("%s %s, %.0f min of game, wall %ss gz %s" % (r["foe"], out.name, r["minutes"], wall, size), flush=True)
        if i == 0 and not size and not ro.machine.his_game_running():
            raise SystemExit("the first one gave nothing: stopped")


if __name__ == "__main__" and sys.argv[1:2] == ["record"]:
    record(sys.argv[3] if "--after" in sys.argv else None, "--won-from-end" in sys.argv)
elif __name__ == "__main__":
    F = {Path(p).name: p for d in DIRS for p in glob.glob(d + "/**/*.sdfz", recursive=True)}
    with ProcessPoolExecutor(4) as ex:
        R = list(ex.map(one, F.values(), chunksize=8))
    have, keep = pr.installed_versions(), []
    is_foe = lambda a: a.lower().startswith("barb:") or (a.lower().startswith("apex") and re.search(r"0\.?5\.?28", a))    # noqa: E731
    for r in R:
        if r.get("bad") or r["minutes"] < 8 or not r["people"]:
            continue
        foes = [k for k, v in r["ais"].items() if not r["people"].get(k) and any(is_foe(a) for a in v)]
        if foes:
            r["installed"], r["people_won"] = r["game"] in have, None if not r["won"] else any(r["people"].get(w) for w in r["won"])
            r["foe"] = "+".join(sorted({"barb" if a.lower().startswith("barb") else "apex 0.5.28" for k in foes for a in r["ais"][k] if is_foe(a)}))
            keep.append(r)
    OUT.write_text("\n".join(json.dumps(r) for r in keep) + "\n", encoding="utf-8")
    print("%d replays, %d unreadable, %d kept -> %s" % (len(R), sum("bad" in r for r in R), len(keep), OUT))
    for name, f in (("against", lambda r: r["foe"]), ("people won", lambda r: (r["foe"], r["people_won"])), ("game version installed", lambda r: (r["foe"], r["installed"])),
                    ("engine", lambda r: r["engine"]), ("people a game", lambda r: sum(r["people"].values())), ("map", lambda r: r["map"])):
        print(name + ":", Counter(map(f, keep)).most_common(10))
    print("Apex versions met by people:", Counter(re.sub(r"\(\d+\)$", "", a.split(":")[1]) for r in R if not r.get("bad") and r["people"] and r["minutes"] >= 8 for k, v in r["ais"].items() if not r["people"].get(k) for a in v if a.lower().startswith("apex")).most_common(12))
