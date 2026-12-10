"""Which game build our tests run (BAR.sdd's SYNCED_FROM.txt) against the build he plays (the newest demo in data/demos).

    python tools/game_build.py          prints both and warns when BAR.sdd is behind
run_match calls check() at launch and saves both in the match folder (game_build.json); ledger.py prints them."""
import gzip
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402

BUILD = re.compile(r"test-(\d+)-[0-9a-f]+")


def tested() -> str | None:
    f = bar_env.load().game_sdd / "SYNCED_FROM.txt"
    m = BUILD.search(f.read_text(errors="replace")) if f.exists() else None
    return m.group(0) if m else None


def lobby() -> str | None:
    demos = sorted((bar_env.load().data / "demos").glob("*.sdfz"), key=lambda p: p.stat().st_mtime, reverse=True)
    for d in demos[:5]:
        try:
            with gzip.open(d) as fh:
                m = re.search(rb"gametype=Beyond All Reason (test-\d+-[0-9a-f]+);", fh.read(200000))
        except (OSError, EOFError):
            continue
        if m:
            return m.group(1).decode()
    return None


def num(b: str | None) -> int:
    m = BUILD.search(b or "")
    return int(m.group(1)) if m else -1


def check(out_dir: Path | None = None) -> dict:
    t, lb = tested(), lobby()
    info = {"tested": t, "lobby": lb}
    if t and lb and num(t) < num(lb):
        print(f"WARNING: tests run game build {t}, his newest demo is {lb}: run python tools/sync_game.py",
              flush=True)
    if out_dir is not None:
        Path(out_dir).mkdir(parents=True, exist_ok=True)
        (Path(out_dir) / "game_build.json").write_text(json.dumps(info))
    return info


if __name__ == "__main__":
    print(check())
