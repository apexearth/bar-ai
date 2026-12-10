"""Preflight a BARb variant without running a match.

    python tools/check.py                 # every variant in ai/
    python tools/check.py apex            # one variant
    python tools/check.py --baseline      # also check reference/barb-stable

Every check here exists because the failure it catches is SILENT: the match
still runs, reports a plausible result, and says nothing. See the "Failure modes
that are SILENT" section of CLAUDE.md -- each of those cost hours before it was
understood, and each is mechanically detectable in under a second.

  json          a config jsoncpp cannot parse is dropped and the AI runs on
                defaults. Nothing is logged.
  units         asking for a unit that is not a unit def is a no-op. `armfmd`
                (Armada's anti-nuke is armamd) has been in build_chain forever.
  condition     SBuildInfo::condition is ONE enum. The parser takes
                getMemberNames().front() and jsoncpp sorts keys, so
                {"m_inc>": 10, "chance": 0.5} silently becomes chance-only.
  version       AIInfo.lua's version value must equal the variant folder name or
                the engine loads the wrong config, or nothing.
  profiles      a profile with files on disk but no entry in AIOptions.lua is
                unreachable from the lobby.
  parity        work done for Armada/Cortex gets forgotten for Legion. A missing
                _leg twin means the change does not exist on Legion.
  dashboard     a tunable added to the AI does not appear on the dashboard by
                itself, and one renamed away leaves the guide pointing at
                nothing. See tools/dashboard_audit.py.
  scope         a local read outside its block, or a global initializer reading
                a symbol the shim includes later. Both are `No matching symbol`,
                which disables the WHOLE variant while the match still reports a
                normal result. See tools/as_scope.py.

This is not a compiler, and nothing here can be. `python tools/smoke.py` after
every deploy is the only thing that proves the variant compiled.

Exit status is 1 if anything at ERROR level failed, so this is usable as a
pre-deploy gate.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import bar_env
from bar_env import REPO, BarEnvError

AI_DIR = REPO / "ai"

# Anything shaped like a BAR unit def name. Faction prefixes only, so role and
# category words ("defence", "front", "static") are never mistaken for units.
UNITISH = re.compile(r"^(arm|cor|leg)[a-z0-9_]{2,}$")

# Match the pattern but are not unit defs and are not meant to be: these are the
# faction names, used as keys in build_chain/commander/economy.
NOT_UNITS = {"armada", "cortex", "legion"}


def strip_jsonc(text: str) -> str:
    """Reduce jsoncpp-flavoured JSON to strict JSON.

    jsoncpp accepts // and /* */ comments and (in the mode BARb uses) trailing
    commas. Stripping has to respect string literals or a URL or a Windows path
    inside a value eats the rest of the line.
    """
    out: list[str] = []
    i, n, in_str = 0, len(text), False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(text[i + 1])
                i += 2
                continue
            if c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if text.startswith("//", i):
            while i < n and text[i] != "\n":
                i += 1
            continue
        if text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j < 0 else j + 2
            continue
        out.append(c)
        i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(out))


def line_of(text: str, needle: str) -> int:
    """1-based line number of the first occurrence of `needle`, or 0."""
    idx = text.find(needle)
    return text.count("\n", 0, idx) + 1 if idx >= 0 else 0


class Report:
    """Three levels: things we broke, things worth a look, and things upstream
    shipped broken that we merely inherited."""

    def __init__(self) -> None:
        self.errors: list[str] = []
        self.warnings: list[str] = []
        self.notes: list[str] = []

    def error(self, msg: str) -> None:
        self.errors.append(msg)

    def warn(self, msg: str) -> None:
        self.warnings.append(msg)

    def note(self, msg: str) -> None:
        self.notes.append(msg)

    def dump(self, title: str, show_notes: bool = False) -> None:
        print(f"\n{title}")
        for m in self.errors:
            print(f"  ERROR   {m}")
        for m in self.warnings:
            print(f"  warn    {m}")
        if show_notes:
            for m in self.notes:
                print(f"  (stock) {m}")
        if not self.errors and not self.warnings:
            print("  ok" + (f"  ({len(self.notes)} inherited from stock BARb, "
                            f"--all to list)" if self.notes and not show_notes else ""))
        elif self.notes and not show_notes:
            print(f"  ({len(self.notes)} more inherited from stock BARb, --all to list)")


def walk_strings(node, path: str = ""):
    """Yield (json-path, string) for every key and string value in the tree."""
    if isinstance(node, dict):
        for k, v in node.items():
            yield f"{path}.{k}" if path else k, k
            yield from walk_strings(v, f"{path}.{k}" if path else k)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            yield from walk_strings(v, f"{path}[{i}]")
    elif isinstance(node, str):
        yield path, node


def check_conditions(node, rel: str, rep: Report, path: str = "") -> None:
    """A `condition` object with more than one key silently keeps only one.

    SBuildInfo::Condition is a single enum; BuildChain.cpp reads
    getMemberNames().front() and jsoncpp sorts keys alphabetically. So
    {"m_inc>": 10, "chance": 0.5} is chance-only, and the income gate you wrote
    has no effect at all.
    """
    if isinstance(node, dict):
        for k, v in node.items():
            here = f"{path}.{k}" if path else k
            if k == "condition" and isinstance(v, dict) and len(v) > 1:
                keys = sorted(v)
                rep.error(
                    f"{rel}: {here} has {len(v)} keys {keys} -- conditions cannot be "
                    f"combined; only {keys[0]!r} takes effect"
                )
            check_conditions(v, rel, rep, here)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            check_conditions(v, rel, rep, f"{path}[{i}]")


def is_unit(name: str, units: set[str]) -> bool:
    """Scavenger units are generated at runtime from a base def, so armdrag_scav
    has no file of its own but is perfectly real if armdrag exists."""
    return (name in units
            or name in NOT_UNITS
            or (name.endswith("_scav") and name[:-5] in units))


def check_hubs(node, rel: str, rep: Report, path: str = "") -> None:
    """A `hub` list must hold either all objects or all lists, never both.

    Both spellings are legal and both appear upstream: `"hub": [ {..}, {..} ]`
    and `"hub": [[ {..}, {..} ]]`, the latter grouping alternatives. Mixing them
    is still valid JSON, so the syntax check passes -- but BuildChain calls
    Json::Value::find on each element, that throws on an array, and the AI logs
    "requires objectValue or nullValue" and loads NO build chain at all.
    Symptom is commanders standing idle from frame 0.
    """
    if isinstance(node, dict):
        for k, v in node.items():
            here = f"{path}.{k}" if path else k
            if k == "hub" and isinstance(v, list) and v:
                kinds = {type(e).__name__ for e in v}
                if len(kinds) > 1:
                    rep.error(
                        f"{rel}: {here} mixes {sorted(kinds)} -- BuildChain calls "
                        f"Json::Value::find on each element and throws on a list. "
                        f"The whole build chain fails to load.")
            check_hubs(v, rel, rep, here)
    elif isinstance(node, list):
        for i, v in enumerate(node):
            check_hubs(v, rel, rep, f"{path}[{i}]")


def check_configs(cfg_root: Path, units: set[str], rep: Report,
                  baseline: Path | None = None,
                  ref_units: set[str] | None = None) -> None:
    """Findings in a file byte-identical to the baseline belong to upstream.

    Stock BARb ships a dozen dead unit names (armuwmex, legplat, legamsub...).
    Reporting them every run trains you to ignore the output, which defeats the
    tool. They are demoted to notes; anything in a file this repo has actually
    touched stays an error.
    """
    if not cfg_root.is_dir():
        rep.error(f"no config/ directory at {cfg_root}")
        return
    for p in sorted(cfg_root.rglob("*.json")):
        rel = p.relative_to(cfg_root).as_posix()
        raw = p.read_text("utf-8", errors="replace")
        ours = baseline is None or not matches_any_baseline(p, rel, baseline)
        say = rep.error if ours else rep.note

        try:
            data = json.loads(strip_jsonc(raw))
        except json.JSONDecodeError as e:
            say(f"{rel}:{e.lineno}: invalid JSON -- {e.msg}. "
                f"jsoncpp drops the whole file and the AI runs on defaults.")
            continue

        check_conditions(data, rel, rep if ours else _NoteOnly(rep))
        check_hubs(data, rel, rep if ours else _NoteOnly(rep))

        if units:
            seen: set[str] = set()
            for _, s in walk_strings(data):
                if s not in seen and UNITISH.match(s) and not is_unit(s, units):
                    seen.add(s)
            for name in sorted(seen):
                # A name the reference tree DOES know is not a typo: extra or
                # upstream units are defined-but-unavailable in the pinned
                # game, and an entry for one is inert until a game enables it
                # -- exactly the forward-compat apexearth wants kept.
                if ref_units and is_unit(name, ref_units):
                    (rep.warn if ours else rep.note)(
                        f"{rel}:{line_of(raw, name)}: '{name}' is upstream/"
                        f"extra only -- inert in the pinned game, active "
                        f"when a game ships it")
                    continue
                say(f"{rel}:{line_of(raw, name)}: '{name}' is not a unit def "
                    f"in ANY tree -- requests for it are silently dropped")


def _norm(p: Path) -> bytes:
    """Content ignoring line endings: the baseline tree is CRLF, ours is LF."""
    return p.read_bytes().replace(b"\r\n", b"\n")


def matches_any_baseline(p: Path, rel: str, baseline: Path) -> bool:
    """True if this file is stock, at its own path or at any other profile's.

    A new profile is normally started by copying an existing one, so rush/ is
    full of files that are byte-identical to stock standard/ but have no
    counterpart at rush/. Without the second lookup every inherited quirk gets
    attributed to us the moment we add a profile.
    """
    here = baseline / rel
    if here.exists():
        return _norm(p) == _norm(here)
    mine = _norm(p)
    name = Path(rel).name
    return any(_norm(c) == mine for c in baseline.glob(f"*/{name}"))


class _NoteOnly:
    """Adapter so check_conditions() can downgrade into an upstream note."""

    def __init__(self, rep: "Report") -> None:
        self._rep = rep

    def error(self, msg: str) -> None:
        self._rep.note(msg)


def check_parity(cfg_root: Path, rep: Report) -> None:
    """Legion is a third faction, not a variant of the other two.

    Cortex/Armada tuning lives in x.json; Legion's lives in x_leg.json. A change
    made only to x.json simply does not exist when the AI plays Legion.
    """
    for prof_dir in sorted(d for d in cfg_root.iterdir() if d.is_dir()):
        names = {p.stem for p in prof_dir.glob("*.json")}
        for base in sorted(n for n in names if not n.endswith("_leg")):
            twin = f"{base}_leg"
            # Only these four have a Legion twin upstream; the rest are shared.
            if base in ("behaviour", "build_chain", "commander", "economy", "factory") \
                    and twin not in names:
                rep.warn(f"{prof_dir.name}/: {base}.json has no {twin}.json "
                         f"-- Legion falls back to the shared default")


def check_engine_side(variant_dir: Path, variant: str, rep: Report) -> list[str]:
    """Returns the profiles declared in AIOptions.lua (uncommented ones only)."""
    info = variant_dir / "engine-side" / "AIInfo.lua"
    if not info.exists():
        rep.error(f"engine-side/AIInfo.lua missing -- the variant cannot load")
        return []
    text = info.read_text("utf-8", errors="replace")
    m = re.search(r"key\s*=\s*'version'\s*,\s*\n\s*value\s*=\s*'([^']*)'", text)
    if not m:
        rep.warn("engine-side/AIInfo.lua: could not parse the version value")
    elif m.group(1) != variant:
        rep.error(f"engine-side/AIInfo.lua declares version '{m.group(1)}' but the "
                  f"folder is '{variant}' -- the engine keys the config folder off "
                  f"this value")

    opts = variant_dir / "engine-side" / "AIOptions.lua"
    if not opts.exists():
        rep.warn("engine-side/AIOptions.lua missing -- profiles are not selectable")
        return []
    otext = opts.read_text("utf-8", errors="replace")
    # Only lines that are not Lua-commented declare a real, selectable profile.
    body = otext[otext.find("key     = 'profile'"):] if "key     = 'profile'" in otext else ""
    # ...and only until the profile entry ends. Read to end of file, any option
    # declared BELOW the profile list reads as a profile: the "Play style"
    # section added 2026-09-23 invented two ('play', 'apex_eco_force') and
    # warned that neither had a config tree, which is true and meaningless.
    nxt = body.find("\n\t{ --")
    if nxt > 0:
        body = body[:nxt]
    return [
        mm.group(1)
        for line in body.splitlines()
        if not line.lstrip().startswith("--")
        for mm in [re.search(r"key\s*=\s*'([a-z_]+)'", line)]
        if mm and mm.group(1) != "profile"
    ]


BASELINE = REPO / "reference" / "barb-stable" / "game-side"


# AngelScript reserved words. A local named `out` cost a whole run on
# 2026-08-13: the compiler emitted 60 errors, the variant was disabled, and the
# match still finished and reported a normal-looking loss. Nothing else in this
# repo compiles the script, so this is the only pre-deploy chance to catch it.
# Contextual words (abstract, explicit, external, final, from, function, get, override, property,
# set, shared, super) are legal names -- nnair.as names a local `from` and compiles -- so listing
# them kept the check permanently red and unread.
AS_RESERVED = {
    "and", "auto", "bool", "break", "case", "cast", "catch", "class",
    "const", "continue", "default", "do", "double", "else", "enum",
    "false", "float", "for", "funcdef",
    "if", "import", "in", "inout", "int", "int8", "int16", "int32",
    "int64", "interface", "is", "mixin", "namespace", "not", "null", "or",
    "out", "private", "protected", "return",
    "switch", "this", "true", "try", "typedef", "uint",
    "uint8", "uint16", "uint32", "uint64", "void", "while", "xor",
}

# The only reserved words that may legally stand in the TYPE position. Without
# this, `return null;` parses as type `return` / name `null` and the check
# reports 1089 lines of nothing.
AS_TYPE_WORDS = {
    "bool", "int", "int8", "int16", "int32", "int64", "uint", "uint8",
    "uint16", "uint32", "uint64", "float", "double", "void", "array",
}

# `array<T> name`, `array<T>@ name`, `Type@ name`, `int name`, `const float name`
_AS_DECL = re.compile(
    r"^\s*(?:const\s+)?"
    r"(?P<type>array\s*<[^>]*>|[A-Za-z_][A-Za-z0-9_:]*)\s*@?\s*"
    r"(?P<name>[A-Za-z_][A-Za-z0-9_]*)\s*(?:=[^=]|;|\))"
)
# A parameter, `(array<int>& out)` or `, float& out h`: the line-start pattern above never saw one,
# and an agent's `array<int>& out` reached a game on 10-14. The in/out/inout modifier is skipped
# only when a name follows it.
_AS_PARAM = re.compile(
    r"[(,]\s*(?:const\s+)?"
    r"(?P<type>array\s*<[^>]*>|[A-Za-z_][A-Za-z0-9_:]*)\s*[@&]?\s*"
    r"(?:(?:in|out|inout)\s+(?=[A-Za-z_]))?"
    r"(?P<name>[A-Za-z_][A-Za-z0-9_]*)\s*(?=[,)=])"
)


def _as_type_ok(tok: str) -> bool:
    tok = tok.split("<", 1)[0].strip()
    return tok not in AS_RESERVED or tok in AS_TYPE_WORDS


def check_angelscript(script_root: Path, rep: Report) -> None:
    """Declarations whose NAME is a reserved word -- a hard compile error."""
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        rel = path.relative_to(script_root.parent).as_posix()
        for n, raw in enumerate(path.read_text(encoding="utf8",
                                               errors="replace").splitlines(), 1):
            line = raw.split("//", 1)[0]
            hits = [m for m in [_AS_DECL.match(line)] if m]
            hits += list(_AS_PARAM.finditer(line))
            for m in hits:
                if m.group("name") in AS_RESERVED and _as_type_ok(m.group("type")):
                    rep.error(f"{rel}:{n}: '{m.group('name')}' is an AngelScript "
                              f"reserved word -- this is a compile error, and a "
                              f"compile error disables the whole variant silently")
                    break


# -- lazy caches that can latch a non-positive value -------------------------
#
# `Catalog::gAvailable` is FRAME-DEPENDENT (the DLL's IsAvailable(frame)), so a
# lazy cache filled on first call can be filled before the defs it scans exist.
# A cache that accepts its own zero then serves that zero for the whole game and
# silently disables everything downstream -- measured 2026-08-25: BestConvRatio
# latched 0, EcoPowerM collapsed to metal income, and a map with no metal spots
# went back to one builder and no factory with nothing logging a problem.
#
# The safe shape is `if (g > 0.f) return g;` -- recompute until the answer is
# real. `>= 0.f` accepts the sentinel and is the bug.
_LAZY_CACHE_INIT = re.compile(
    r"^\s*(?:float|int)\s+(?P<name>g[A-Za-z0-9_]*)\s*=\s*-1(?:\.f)?\s*;")
_LAZY_CACHE_GUARD = re.compile(
    r"^\s*if\s*\(\s*(?P<name>g[A-Za-z0-9_]*)\s*>=\s*0(?:\.f)?\s*\)")


def check_lazy_caches(script_root: Path, rep: Report) -> None:
    """A -1-sentinel cache whose guard accepts 0 will serve 0 forever."""
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        rel = path.relative_to(script_root.parent).as_posix()
        text = path.read_text(encoding="utf8", errors="replace")
        sentinels = {m.group("name")
                     for m in map(_LAZY_CACHE_INIT.match, text.splitlines())
                     if m}
        if not sentinels:
            continue
        lines = text.splitlines()
        for n, raw in enumerate(lines, 1):
            line = raw.split("//", 1)[0]
            m = _LAZY_CACHE_GUARD.match(line)
            if not (m and m.group("name") in sentinels):
                continue
            # Only a cache that actually scans the frame-dependent availability
            # table can latch a false zero. A previous-sample tracker or a frame
            # stamp uses -1 for "never" and 0 is legitimate for it, so look at
            # the body this guard opens rather than the whole file.
            body = "\n".join(lines[n - 1:n + 24])
            if "gAvailable[" in body:
                rep.error(f"{rel}:{n}: lazy cache '{m.group('name')}' guards on "
                          f">= 0, so a zero computed before defs are available "
                          f"is cached forever and silently disables everything "
                          f"downstream -- use '> 0.f'")


# -- the overhaul-kill census (docs/how-it-works.md, The kill census) -------------
#
# No leaf rule may spend on its own: every path that turns constructor time or
# a factory line into work must go through the arbiter's executors. The
# allowlist names the only files that may hold such a call site; anything else
# is leaf logic growing back, which is exactly the failure the kill removed.
_SPEND_PATTERNS = (
    "Enqueue(TaskB::",              # builder-task creation
    "Requests::Take(",              # the request chokepoint (callers, not impl)
    "aiBuilderMgr.DefaultMakeTask", # the DLL's native economy
    "aiFactoryMgr.DefaultMakeTask", # the DLL's native recruiting
    "DefaultMakeDefence",           # the DLL's native porc ladder
    "DefaultMakeSensors",           # sensors are structures too
)
# path suffix (POSIX, relative to script/) -> patterns it may contain
_SPEND_ALLOWED = {
    # the request plumbing's own enqueue
    "manager/builder/requests.as": {"Enqueue(TaskB::"},
    # kept rez-bot unit thoughts (docs/how-it-works.md): repair/reclaim of what exists
    "manager/builder/rules_rezzer.as": {"Enqueue(TaskB::"},
    "manager/builder/reclaim.as": {"Enqueue(TaskB::"},
    # the arbiter itself (empty market during the kill; the rebuild's executor)
    "manager/brain.as": {"Enqueue(TaskB::", "Requests::Take("},
    # the market's two executor files -- pricing and the proposers may not spend
    "manager/brain/market/decide.as": {"Enqueue(TaskB::", "Requests::Take("},
    "manager/brain/market/execute.as": {"Enqueue(TaskB::", "Requests::Take("},
    # the never-idle floor, reachable only from Decide's two idle exits: it
    # commits no metal, it lends an idle lathe to work already commissioned
    "manager/brain/market/floor.as": {"Enqueue(TaskB::"},
    # a constructor given to an ally walks home: a move, no metal committed
    "manager/brain/market/teamtech.as": {"Enqueue(TaskB::"},
    # Retreat's healthy-unit path: a patrol to home ground commits no metal,
    # it moves a unit the heal-up CRetreatTask would tear down where it stands
    "manager/builder/sitesafety.as": {"Enqueue(TaskB::"},
    # an assist turret commits no metal: it applies build power to work the
    # arbiter already commissioned, and CreateAssistTask (its only route to a
    # target) is reachable from script through DefaultMakeTask alone.
    "manager/factory/maketask.as": {"aiFactoryMgr.DefaultMakeTask"},
}


def check_spend_census(script_root: Path, rep: Report) -> None:
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        rel = path.relative_to(script_root.parent).as_posix()
        key = next((k for k in _SPEND_ALLOWED
                    if rel.replace("script/", "", 1).endswith(k)), None)
        allowed = _SPEND_ALLOWED.get(key, set())
        for n, raw in enumerate(path.read_text(encoding="utf8",
                                               errors="replace").splitlines(), 1):
            line = raw.split("//", 1)[0]
            for pat in _SPEND_PATTERNS:
                if pat in line and pat not in allowed:
                    rep.error(f"{rel}:{n}: leaf spend call '{pat}' outside the "
                              f"arbiter's executors -- the overhaul kill census "
                              f"(docs/how-it-works.md, The kill census) forbids this")


# A fight-or-flee strength test that weighs one seat against a side. Fixed for the
# withdraw odds 09-26 (e68df70f), back 10-10 in the intercept and the commander's
# ship test, both written later without it (his: "we found this in the past and
# fixed it"). Every function that calls StrRatio must count the side, or say why not.
_SIDE_TOKENS = ("TeamArmyCost", "OurArmyNow", "GetAllyArmyMAt", "GetAllyPowerAt",
                "HuntAllyM", "gHtAllyM", "AllyCount", "seat-local:")


def check_side_strength(script_root: Path, rep: Report) -> None:
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        lines = path.read_text(encoding="utf8", errors="replace").splitlines()
        rel = path.relative_to(script_root.parent).as_posix()
        for n, raw in enumerate(lines):
            code = raw.split("//", 1)[0]
            if "StrRatio(" not in code or "insertLast(" in code or re.match(r"\s*float\s+StrRatio\s*\(", code):
                continue
            start = n
            while start > 0 and lines[start] != "{":
                start -= 1
            head = max(start - 3, 0)   # the signature and a comment above it
            end = n
            while end < len(lines) - 1 and lines[end] != "}":
                end += 1
            body = "\n".join(lines[head:end + 1])
            if not any(t in body for t in _SIDE_TOKENS):
                rep.error(f"{rel}:{n + 1}: strength test counts one seat only -- add the "
                          f"side (GetAllyArmyMAt / TeamArmyCost / ...) or mark the function "
                          f"'// seat-local: <why>' (09-26 fix lost twice, 10-10)")


# A unit sent into work already under way: a guard or join onto a live build, a
# rescue of a corpse, units handed to an ally's fight, a turret flown to a frame.
# Nothing is fed in where it arrives too late to help, and every path goes
# through one rule (TUNE_JOIN_ARRIVE, requests/joinarrive.as). The function must
# ask that rule before the call, or say why not with '// join-arrive: <why>'.
_JOIN_CALLS = ("TaskB::Guard(", "TaskB::GuardAlly(", "LiveTaskOf(", "TaskB::Resurrect(",
               "CmdLoadUnit(", "GiveUnits(")
_JOIN_TOKENS = ("JoinWorth", "JoinOk", "JoinSlackSec", "WorthJoiningSite", "join-arrive:")
_JOIN_DEF = re.compile(r"\s*IUnitTask@\s+LiveTaskOf\s*\(")


def check_join_arrive(script_root: Path, rep: Report) -> None:
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        lines = path.read_text(encoding="utf8", errors="replace").splitlines()
        rel = path.relative_to(script_root.parent).as_posix()
        for n, raw in enumerate(lines):
            code = raw.split("//", 1)[0]
            if not any(c in code for c in _JOIN_CALLS) or _JOIN_DEF.match(code):
                continue
            start = n
            while start > 0 and lines[start] != "{":
                start -= 1
            body = "\n".join(lines[max(start - 3, 0):n + 1])
            if not any(t in body for t in _JOIN_TOKENS):
                rep.error(f"{rel}:{n + 1}: a unit sent into work under way without the arrival "
                          f"test -- ask Requests::JoinWorth/JoinOk/JoinSlackSec first, or mark "
                          f"'// join-arrive: <why>' (his 2026-10-16, TUNE_JOIN_ARRIVE)")


def check_threat_ban(script_root: Path, rep: Report) -> None:
    """His ruling, lost once in a sibling path: a site refused for THREAT is read live next
    election, never banned for three minutes (BLOCK_TTL). The hot-road abort must not mark the
    ground blocked, and a constructor's death must not drop a spot from the open-spot counts."""
    cpp = REPO / "cpp" / "src" / "circuit" / "task" / "builder" / "BuilderTask.cpp"
    if cpp.is_file():
        lines = cpp.read_text(encoding="utf8", errors="replace").splitlines()
        for n, raw in enumerate(lines):
            if '"apex: hot-road %s' in raw:
                window = "\n".join(l.split("//", 1)[0] for l in lines[n:n + 10])
                if "NoteBuildBlocked" in window:
                    rep.error(f"cpp/src/circuit/task/builder/BuilderTask.cpp:{n + 1}: the hot-road "
                              f"abort marks the site blocked -- threat is read live, never a 3-min ban")
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        # wreck jobs keep it: rez bots walked into killers the AI could not see (rules_rezzer.as, reclaim.as)
        if path.name in ("sites.as", "want_reclaim.as", "rules_rezzer.as", "reclaim.as"):
            continue
        rel = path.relative_to(script_root.parent).as_posix()
        for n, raw in enumerate(path.read_text(encoding="utf8", errors="replace").splitlines()):
            if "NearConDeath(" in raw.split("//", 1)[0]:
                rep.error(f"{rel}:{n + 1}: NearConDeath bans a spot for BLOCK_TTL after a con death "
                          f"-- read the live threat instead (his ruling)")


_TB_WRECK = ("rules_rezzer.as", "reclaim.as", "want_reclaim.as")
_TB_MARK_HOME = ("sites.as", "liveban.as")
_TB_FUNC = re.compile(r"^bool\s+(\w+)\s*\(")
_TB_CLOCK = re.compile(r"ai\.frame\s*[<>-]")
_TB_CLOCK_UNIT = re.compile(r"\b(SECOND|MINUTE|\w*TTL\w*|\w*Until\w*)\b")
_TB_REFUSER = re.compile(r"(Refused|Backoff|Banned|Blocked|Lockout|Locked|Grave|Barred|Vetoed)")
_TB_DEFIDX = re.compile(r"\[\s*(d|def|did|defId)\s*\]")


def check_timed_bans(script_root: Path, rep: Report) -> None:
    """His 2026-10-16 ruling after the 3-minute mex ban: a judgement about a site is read live
    or priced, never held on a clock. Flags: a reader of every def's placement mark
    (NearBlocked(p), def -1) outside the wreck jobs; a BLOCK_TTL read outside the mark's own
    home; a tower-grave read with no apex_live_not_ban branch beside it; a bool lockout whose
    answer is a clock (ai.frame against SECOND/MINUTE/TTL/Until) with no live re-check
    (LiveNotBan) in it. '// timed-ok: <why>' on the line passes it."""
    if not script_root.is_dir():
        return
    for path in sorted(script_root.rglob("*.as")):
        lines = path.read_text(encoding="utf8", errors="replace").splitlines()
        rel = path.relative_to(script_root.parent).as_posix()
        fn, fn_start = "", 0
        for n, raw in enumerate(lines):
            m = _TB_FUNC.match(raw)
            if m:
                fn, fn_start = m.group(1), n
            elif raw and not raw[0].isspace() and raw[0] not in "{}/":
                fn = ""
            if "timed-ok:" in raw:
                continue
            code = raw.split("//", 1)[0]
            if (re.search(r"\bNearBlocked\(", code) and path.name not in _TB_WRECK + _TB_MARK_HOME):
                rep.error(f"{rel}:{n + 1}: NearBlocked(p) reads every def's placement mark -- another "
                          f"footprint's refusal says nothing here; ask NearBlockedDef(p, def)")
            if "BLOCK_TTL" in code and path.name not in _TB_WRECK + _TB_MARK_HOME \
                    and "MarkBlocks(" not in code:
                rep.error(f"{rel}:{n + 1}: a BLOCK_TTL read in a candidate filter with no live "
                          f"re-check -- read the cause live or price it (his 2026-10-16)")
            if "TowerGraveNear(" in code and not code.lstrip().startswith("bool TowerGraveNear"):
                window = "\n".join(lines[max(n - 25, 0):n + 1])
                if "LiveNotBan()" not in window:
                    rep.error(f"{rel}:{n + 1}: a tower grave read as a 3-minute ban with no "
                              f"apex_live_not_ban branch -- price the live danger (GraveDangerM)")
            if fn and "return" in code and _TB_CLOCK.search(code) and _TB_CLOCK_UNIT.search(code):
                body = "\n".join(lines[fn_start:n + 1])
                if "LiveNotBan()" in body or fn in ("TowerGraveNear", "NearConDeath"):
                    continue
                if _TB_REFUSER.search(fn):
                    rep.error(f"{rel}:{n + 1}: {fn} refuses on a clock with no live re-check -- read "
                              f"the cause live or price it (his 2026-10-16), or '// timed-ok: <why>'")
                elif _TB_DEFIDX.search(code):
                    rep.warn(f"{rel}:{n + 1}: {fn} answers from a clock per def -- a def-wide lockout "
                             f"is never the answer; key it to the site and re-check the cause live")


_CPP_SIDE = re.compile(r"[Pp]ower\w*\)?\s*<=?\s*[\w.>()-]*influence")
_CPP_SIDE_TOKENS = ("sideAt(", "GetAllySquadPowerAt", "GetAllyPowerAt", "seat-local:")


def check_cpp_side_strength(rep: Report) -> None:
    """The same S42 rule in the C++ squads: a squad's power against an enemy
    group's influence must see the side (10-10: a dozen small squads at home each
    refused the attacker as too strong and stepped out of its way)."""
    root = REPO / "cpp" / "src" / "circuit"
    if not root.is_dir():
        return
    for path in sorted(root.rglob("*.cpp")):
        lines = path.read_text(encoding="utf8", errors="replace").splitlines()
        for n, raw in enumerate(lines):
            code = raw.split("//", 1)[0]
            if not _CPP_SIDE.search(code):
                continue
            near = "\n".join(lines[max(n - 80, 0):n + 1])
            if not any(t in near for t in _CPP_SIDE_TOKENS):
                rep.error(f"{path.relative_to(REPO).as_posix()}:{n + 1}: squad power vs group "
                          f"influence counts one squad only -- add the side (sideAt / "
                          f"GetAllySquadPowerAt) or mark '// seat-local: <why>' (S42)")


def check_join_window(rep: Report) -> None:
    """Every way into a fighter squad asks the join window (tools/joinwin_check.py)."""
    try:
        import joinwin_check
    except Exception as e:                       # pragma: no cover
        rep.note(f"joinwin_check unavailable: {e}")
        return
    for e in joinwin_check.check(REPO):
        rep.error(f"{e} (join window, docs/doctrine.md)")


def check_squad_owner(rep: Report) -> None:
    """A squad-owned unit is ordered by its Squad alone (tools/squad_check.py)."""
    try:
        import squad_check
    except Exception as e:                       # pragma: no cover
        rep.note(f"squad_check unavailable: {e}")
        return
    for e in squad_check.check(REPO):
        rep.error(f"{e} (one owner, docs/army.md)")


def check_as_scope(script_root: Path, rep: Report) -> None:
    """Scope and include-order errors, from every root the DLL compiles.

    CircuitAI builds one module per root script (`init.as`, `main.as`), so each
    root gets its own include walk and its own symbol table."""
    if not script_root.is_dir():
        return
    try:
        import as_scope
    except Exception as e:                       # pragma: no cover
        rep.note(f"as_scope unavailable: {e}")
        return
    for root in sorted(script_root.rglob("main.as")) + \
            sorted(script_root.rglob("init.as")):
        try:
            _, findings = as_scope.analyse(root)
        except Exception as e:
            rep.warn(f"as_scope failed on {root.name}: {e}")
            continue
        for _kind, path, line, msg in findings:
            rep.error(f"{path.relative_to(script_root.parent).as_posix()}:{line}: {msg}")


def check_dashboard(rep: Report) -> None:
    """Is the dashboard still describing this AI? See tools/dashboard_audit.py --
    the guide is hand-written, so nothing keeps it in step on its own."""
    try:
        import dashboard_audit
    except Exception as e:                       # pragma: no cover
        rep.note(f"dashboard audit unavailable: {e}")
        return
    try:
        dashboard_audit.report(dashboard_audit.audit(), rep)
    except Exception as e:
        rep.warn(f"dashboard audit failed to run: {e}")


def check_variant(variant: str, units: set[str]) -> Report:
    rep = Report()
    vdir = AI_DIR / variant
    cfg_root = vdir / "game-side" / "config"
    script_root = vdir / "game-side" / "script"

    declared = check_engine_side(vdir, variant, rep)
    base = BASELINE / "config" if (BASELINE / "config").is_dir() else None
    check_configs(cfg_root, units, rep, base, ref_units=load_ref_units())
    if cfg_root.is_dir():
        check_parity(cfg_root, rep)
    check_angelscript(script_root, rep)
    check_as_scope(script_root, rep)
    check_lazy_caches(script_root, rep)
    check_spend_census(script_root, rep)
    check_side_strength(script_root, rep)
    check_join_arrive(script_root, rep)
    check_threat_ban(script_root, rep)
    check_timed_bans(script_root, rep)
    check_cpp_side_strength(rep)
    if variant == "Unstable":
        check_join_window(rep)
        check_squad_owner(rep)

    on_disk = sorted(d.name for d in cfg_root.iterdir() if d.is_dir()) if cfg_root.is_dir() else []
    if declared:
        hidden = [p for p in on_disk if p not in declared]
        if hidden:
            # Still reachable from a start script (run_match.py passes `profile`
            # straight through as an AI option); only the lobby list is gated.
            rep.warn(f"profiles with config on disk but no AIOptions.lua entry: "
                     f"{', '.join(hidden)} -- testable via the harness, "
                     f"not selectable in the lobby")
    for p in declared:
        if p not in on_disk:
            rep.warn(f"profile '{p}' is offered in AIOptions.lua but has no "
                     f"config/{p}/ -- it silently falls back to config/*.json")
        if script_root.is_dir() and not (script_root / p / "init.as").exists():
            rep.warn(f"profile '{p}' has no script/{p}/init.as")

    return rep


def load_ref_units() -> set[str]:
    """Unit names the reference tree (vendor/bar, upstream master) knows.

    Superset context for extra/experimental units that are defined upstream
    but absent or disabled in the pinned game."""
    udir = bar_env.REPO / "vendor" / "bar" / "units"
    if not udir.is_dir():
        return set()
    return {p.stem for p in udir.rglob("*.lua")}


def load_units() -> set[str]:
    """Every unit def name BAR ships, from the filenames under units/.

    Empty set (checks skipped, with a warning) if the game checkout is missing,
    so this tool still works on a machine without BAR installed.
    """
    try:
        game = bar_env.load().game_sdd
    except BarEnvError:
        return set()
    udir = game / "units"
    if not udir.is_dir():
        return set()
    return {p.stem for p in udir.rglob("*.lua")}


def main() -> int:
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    ap.add_argument("variants", nargs="*", help="variant names (default: all in ai/)")
    ap.add_argument("--all", action="store_true",
                    help="also list findings inherited unchanged from stock BARb")
    ap.add_argument("--fast", action="store_true",
                    help="skip the docs audit (75 s, warnings only): the pre-commit gate's mode")
    args = ap.parse_args()

    units = load_units()
    if not units:
        print("note: BAR.sdd not found -- skipping unit-name checks\n")

    # A release (ai/v*) is a frozen copy of Unstable: by default its findings are Unstable's twice.
    names = args.variants or sorted(
        p.name for p in AI_DIR.iterdir()
        if (p / "game-side").is_dir() and not re.match(r"v\d", p.name)
    )
    failed = 0
    # DOC ROT IS A CHECK, NOT A JUDGEMENT CALL. A doc naming a file or symbol
    # that no longer exists was written for a tree that has changed, and it
    # still reads as authoritative. A warning, never an error: a stale
    # reference is a prompt to re-read, not a broken build.
    try:
        import subprocess
        _da = Path(__file__).parent / 'docs_audit.py'
        _r = None if args.fast else subprocess.run([sys.executable, str(_da), '--quiet'],
                                                   capture_output=True, text=True)
        if (_r is not None) and (_r.returncode == 1):
            print('')
            print('docs')
            print('  warn    stale references -- run '
                  '`python tools/docs_audit.py` for the list')
    except Exception:
        pass
    dash = Report()
    check_dashboard(dash)
    if dash.errors or dash.warnings or args.all:
        dash.dump("dashboard", show_notes=args.all)
        failed += bool(dash.errors)

    for v in names:
        if not (AI_DIR / v / "game-side").is_dir():
            print(f"\n{v}\n  ERROR   no such variant in {AI_DIR}")
            failed += 1
            continue
        rep = check_variant(v, units)
        rep.dump(v, show_notes=args.all)
        failed += bool(rep.errors)

    print()
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
