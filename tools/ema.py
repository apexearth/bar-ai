"""Running record of single games for the self-guided planner work, and its EMA.

    python tools/ema.py add <match_dir> [--note "..."]   record one finished game
    python tools/ema.py                                  the table and the EMA, overall and per opponent

A game scores 1 for a win and 0 for a loss. A game that runs to the time limit
scores our side's share of the metal standing at the last snapshot (built minus
lost), so a draw where we hold twice their value reads 0.67, not 0.5.
"""
import argparse
import json
import subprocess
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOG = ROOT / "results" / "selfguided" / "games.jsonl"
ALPHA = 0.3


def ours(spec: str) -> bool:
    return any(k in spec for k in (":lane-", "-lane-", ":Unstable", "-Unstable"))


def score_game(r: dict):
    teams = r.get("teams") or []
    our_teams = {int(t["team"]) for t in teams if ours(t.get("spec", ""))}
    if not our_teams:
        raise SystemExit("no lane AI in this game: nothing of ours to score")
    opp = sorted({t.get("spec", "") for t in teams if not ours(t.get("spec", ""))})
    res = r.get("result") or {}
    last = {}
    for s in r.get("stats") or []:
        t = int(s.get("team", -1))
        if t < 0:
            continue
        if (t not in last) or (s.get("frame", 0) >= last[t].get("frame", 0)):
            last[t] = s
    ally_of = {t: int(s.get("ally", -1)) for t, s in last.items()}
    our_ally = {ally_of.get(t) for t in our_teams}
    standing = {"us": 0.0, "them": 0.0}
    for t, s in last.items():
        v = float(s.get("mBuiltReal", 0.0)) - float(s.get("mLostReal", 0.0))
        standing["us" if ally_of[t] in our_ally else "them"] += max(v, 0.0)
    winners = res.get("winner_specs") or []
    if res.get("crashed") or not res.get("valid", True):
        outcome, score = "invalid", None
    elif winners:
        won = any(ours(w) for w in winners)
        outcome, score = ("win" if won else "loss"), (1.0 if won else 0.0)
    else:
        tot = standing["us"] + standing["them"]
        outcome, score = "time", (standing["us"] / tot if tot > 0 else 0.5)
    return outcome, score, opp, standing


def git_head() -> str:
    try:
        h = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
        dirty = subprocess.run(["git", "status", "--porcelain", "--untracked-files=no", "--", "ai/Unstable", "cpp"],
                               cwd=ROOT, capture_output=True, text=True).stdout.strip()
        return h + ("+wip" if dirty else "")
    except OSError:
        return "?"


def add(match_dir: str, note: str):
    d = Path(match_dir)
    r = json.loads((d / "result.json").read_text(encoding="utf-8"))
    outcome, score, opp, standing = score_game(r)
    per_side = max(1, len({int(s.get("team", -1)) for s in (r.get("stats") or []) if s.get("team", -1) >= 0}) // 2)
    rec = {
        "at": datetime.now().strftime("%Y-%m-%d %H:%M"),
        "match": d.name,
        "map": r.get("map"),
        "size": f"{per_side}v{per_side}",
        "handicap": r.get("handicap"),
        "opponent": ",".join(opp),
        "code": git_head(),
        "minutes": (r.get("result") or {}).get("game_minutes"),
        "outcome": outcome,
        "score": None if score is None else round(score, 3),
        "standing_us": round(standing["us"]),
        "standing_them": round(standing["them"]),
        "note": note,
    }
    LOG.parent.mkdir(parents=True, exist_ok=True)
    with LOG.open("a", encoding="utf-8") as f:
        f.write(json.dumps(rec) + "\n")
    print(json.dumps(rec))


def show():
    if not LOG.exists():
        print("no games recorded")
        return
    rows = [json.loads(l) for l in LOG.read_text(encoding="utf-8").splitlines() if l.strip()]
    ema, ema_by = None, {}
    print(f"{'at':16} {'map':26} {'size':4} {'hc':>4} {'opponent':24} {'out':5} {'score':>5} {'ema':>5}  note")
    for x in rows:
        s = None if x.get("excluded") else x.get("score")
        if x.get("excluded"):
            x["note"] = "NOT SCORED (" + x["excluded"] + ") " + x.get("note", "")
        if s is not None:
            ema = s if ema is None else ALPHA * s + (1 - ALPHA) * ema
            o = x.get("opponent", "")
            ema_by[o] = s if o not in ema_by else ALPHA * s + (1 - ALPHA) * ema_by[o]
        hc = x.get("handicap")
        hc = ",".join(str(h) for h in hc) if isinstance(hc, list) else str(hc)
        print(f"{x['at']:16} {str(x.get('map'))[:26]:26} {x.get('size',''):4} {hc[:4]:>4} {x.get('opponent','')[:24]:24} "
              f"{x['outcome'][:5]:5} {('-' if s is None else f'{s:.2f}'):>5} {('-' if ema is None else f'{ema:.2f}'):>5}  "
              f"{x.get('note','')[:60]}")
    print(f"\nEMA (alpha {ALPHA}) over {len(rows)} games: {('-' if ema is None else f'{ema:.2f}')}")
    for o, v in sorted(ema_by.items()):
        print(f"  vs {o}: {v:.2f}")


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd")
    a = sub.add_parser("add")
    a.add_argument("match_dir")
    a.add_argument("--note", default="")
    args = ap.parse_args()
    if args.cmd == "add":
        add(args.match_dir, args.note)
    else:
        show()


if __name__ == "__main__":
    sys.exit(main())
