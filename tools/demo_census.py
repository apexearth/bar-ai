"""Census of his replays of people against AIs, from the .sdfz headers alone (no engine).

python tools/demo_census.py [--min 10] [--out <tsv>] [--all]

One row per team game with at least one human seat and one AI seat, at least --min minutes of game time:
file, game version, engine, minutes, human seats, AI seats (by short name), size, and the modoptions that differ from
the lobby defaults (odd_options; a game with none is "standard"), and the extra-units option apart. --all keeps 1v1 and AI-only games too.
"""
import gzip
import re
import struct
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bar_env  # noqa: E402

HDR = struct.Struct("<16sii256s16sQiiiiiiiiiiii")
# what makes a game non-standard: a lobby option off its default (the values his lobby writes when untouched)
DEFAULTS = {
    "deathmode": "com", "startmetal": "1000", "startenergy": "1000", "map_waterlevel": "0",
    "assistdronesenabled": "disabled", "commanderbuildersenabled": "disabled", "ruins": "scav_only",
    "lootboxes": "scav_only",
}


def odd_options(mo):
    odd = [k for k, d in DEFAULTS.items() if k in mo and mo[k] != d]
    odd += [k for k, v in mo.items() if k.startswith("multiplier_") and v not in ("1", "1.0")]
    odd += [k for k, v in mo.items() if k.startswith("unit_restrictions_") and v == "1"]
    odd += [k for k in ("tweakdefs", "tweakunits") if mo.get(k, "")]
    odd += [k for k in mo if k.startswith("tweakdefs") or k.startswith("tweakunits")
            if k not in ("tweakdefs", "tweakunits") and mo[k]]
    return sorted(set(odd))


def sections(script):
    out = {}
    for m in re.finditer(r"\[([^\]]+)\]\s*\{", script):
        name = m.group(1).lower()
        depth, i = 1, m.end()
        while depth and i < len(script):
            if script[i] == "{":
                depth += 1
            elif script[i] == "}":
                depth -= 1
            i += 1
        body = script[m.end():i - 1]
        flat = re.sub(r"\[[^\]]+\]\s*\{[^{}]*\}", "", body)
        out[name] = dict((k.strip().lower(), v.strip()) for k, v in re.findall(r"([\w]+)\s*=\s*([^;]*);", flat))
    return out


def read(p):
    with gzip.open(p, "rb") as f:
        raw = f.read(HDR.size)
        h = HDR.unpack(raw)
        header_size, version = h[2], h[3].split(b"\0")[0].decode(errors="replace")
        script_size, game_time = h[6], h[8]
        f.read(header_size - HDR.size)
        script = f.read(script_size).decode(errors="replace")
    return version, game_time, script


def main(a):
    mins = float(a[a.index("--min") + 1]) if "--min" in a else 10.0
    env = bar_env.load()
    rows, versions = [], Counter()
    for p in sorted((env.data / "demos").glob("*.sdfz")):
        try:
            engine, secs, script = read(p)
        except (OSError, EOFError, struct.error):
            continue
        s = sections(script)
        game = s.get("game", {})
        humans = sum(1 for k, v in s.items() if k.startswith("player") and v.get("spectator", "0") == "0")
        ais = Counter(v.get("shortname", "?") for k, v in s.items() if k.startswith("ai"))
        nai = sum(ais.values())
        if secs < mins * 60:
            continue
        if "--all" not in a and (humans < 1 or nai < 1 or humans + nai <= 2):
            continue
        mo = s.get("modoptions", {})
        odd = odd_options(mo)
        gv = game.get("gametype", "?")
        versions[gv] += 1
        rows.append((p.name, gv, engine, secs / 60.0, humans, nai, " ".join("%s:%d" % kv for kv in sorted(ais.items())),
                     p.stat().st_size, ",".join(odd) or "standard", mo.get("experimentalextraunits", "?")))
    lines = ["file\tgame\tengine\tminutes\thumans\tais\tai_kinds\tbytes\tsettings\textra_units"]
    lines += ["%s\t%s\t%s\t%.1f\t%d\t%d\t%s\t%d\t%s\t%s" % r for r in rows]
    text = "\n".join(lines) + "\n"
    if "--out" in a:
        Path(a[a.index("--out") + 1]).write_text(text, encoding="utf-8")
    else:
        sys.stdout.write(text)
    std = [r for r in rows if r[8] == "standard"]
    apex = [r for r in std if "Apex" in r[6]]
    print("games %d, standard %d, standard with Apex %d; game versions %d" % (len(rows), len(std), len(apex), len(versions)),
          file=sys.stderr)


if __name__ == "__main__":
    main(sys.argv[1:])
