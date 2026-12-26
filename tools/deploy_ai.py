"""Deploy a BARb AI variant from this repo into the live BAR installation.

A variant has two halves. Both are keyed on the shortName declared in the
variant's own AIInfo.lua -- 'Apex', not 'BARb' -- because a variant must be a
distinct AI, not a distinct version of BARb. The lobby's ADDBOT carries no
version field, so in multiplayer a version-only variant resolves to stock BARb.

  engine-side   engine/<ver>/AI/Skirmish/<ShortName>/<variant>/
                AIInfo.lua (version = '<variant>'), AIOptions.lua, SkirmishAI.dll,
                plus a baseline config/ and script/ tree.
  game-side     BAR.sdd/luarules/configs/<ShortName>/<variant>/{config,script}
                Loaded through the engine VFS because BARb's `game_config`
                option defaults to true. Convenient for local iteration; a hosted
                game has no such folder and falls back to the engine-side copy.

The engine-side half is derived from the engine's own BARb/stable folder every
time you deploy, so the SkirmishAI.dll always matches the engine you are
running. That is what makes this survive engine upgrades -- the old approach of
hand-copying a folder broke on every BAR update.

Usage
  python tools/deploy_ai.py status
  python tools/deploy_ai.py deploy Unstable
  python tools/deploy_ai.py deploy Unstable --engine recoil_2026.06.11
  python tools/deploy_ai.py pull apex          # live game-side -> this repo
  python tools/deploy_ai.py patches            # apply game-patches/*.patch
"""

from __future__ import annotations

import argparse
import filecmp
import hashlib
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

import bar_env
from bar_env import REPO, BarEnvError

LIB = bar_env.AI_LIB

AI_DIR = REPO / "ai"
PATCH_DIR = REPO / "game-patches"

# The engine's own BARb folder. Only ever a SOURCE: every deploy derives the
# variant from BARb/stable so the bundled SkirmishAI.dll matches the installed
# engine. A variant is never written under this name -- see short_name().
BASE_SHORT_NAME = "BARb"

# A LANE ships this same AI under its own shortName so two sessions can hold a
# deploy and a match at once (tools/lane.py). Without one, nothing below
# changes.
import os.path as _osp
sys.path.insert(0, _osp.dirname(_osp.abspath(__file__)))
import lane as _lane
# The baseline's own version. A variant may not use this name: see the guard in
# deploy() for what deleting BARb/stable costs.
BASE_VERSION = "stable"


def variants() -> list[str]:
    if not AI_DIR.is_dir():
        return []
    return sorted(p.name for p in AI_DIR.iterdir() if (p / "game-side").is_dir())


def short_name(variant: str) -> str:
    """The variant's own shortName, read from its AIInfo.lua.

    A variant must own a distinct shortName rather than be a version of 'BARb'.
    The lobby protocol's ADDBOT carries only `aiLib` and has no version field, so
    a multiplayer start script arrives with Version empty; the engine then keeps
    every key matching the shortName and picks the highest by VersionCompare,
    which is "stable". Shipping as a version loads stock BARb in every hosted
    game, silently. Keying the deploy paths off shortName is what keeps the
    engine-side folder, the game-side folder and CircuitAI's own
    GetAIDataGameDir() ("LuaRules/Configs/<shortName>/<version>/") in agreement.
    """
    info = AI_DIR / variant / "engine-side" / "AIInfo.lua"
    if info.is_file():
        m = re.search(r"key\s*=\s*'shortName'\s*,\s*\n\s*value\s*=\s*'([^']*)'",
                      info.read_text("utf-8", errors="replace"))
        if m:
            return m.group(1)
    return BASE_SHORT_NAME


def _tree_digest(root: Path) -> str:
    """Order-independent content hash of a directory tree."""
    if not root.is_dir():
        return "(absent)"
    h = hashlib.sha256()
    for path in sorted(root.rglob("*")):
        # the deployed net is the trainer's to write (nntrain.py) and the stamp the deploy's: not drift
        if path.is_file() and path.name not in ("nnweights.as", "stamp.as", "provenance.json"):
            h.update(path.relative_to(root).as_posix().encode())
            h.update(path.read_bytes())
    return h.hexdigest()[:12]


def _copy_tree(src: Path, dst: Path, skip_dll: bool = False) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    ignore = (lambda d, names: [n for n in names if n == LIB]) if skip_dll else None
    shutil.copytree(src, dst, dirs_exist_ok=True, ignore=ignore)


# A deployed nnweights.as is the trainer's (tools/nntrain.py, nn_release.py), not
# the repo's empty stub: the wipe-and-copy put the stub over the trained nets on
# every deploy until the next export (2026-10-07). Kept across a deploy.
def _keep_weights(*roots: Path) -> dict:
    kept = {}
    for r in roots:
        if r.is_dir():
            for f in r.rglob("nnweights.as"):
                kept[f] = f.read_bytes()
    return kept


_CONST = re.compile(r"^const\s+\S+(?:\s+\S+)?\s+(NN\w+)\s*=", re.M)


def _restore_weights(kept: dict, stub: Path, quiet: bool = False) -> None:
    # A head new to the scripts has no constants in weights exported before it:
    # its empty stub lines go in, or the script does not compile (S3).
    stub_text = stub.read_text(encoding="utf-8") if stub.is_file() else ""
    for f, data in kept.items():
        text = data.decode("utf-8")
        have = set(_CONST.findall(text))
        missing = [ln for ln in stub_text.splitlines()
                   if (m := _CONST.match(ln)) and m.group(1) not in have]
        if missing:
            cut = text.rfind("}  // namespace Market")
            if cut >= 0:
                text = text[:cut] + "\n".join(missing) + "\n\n" + text[cut:]
                data = text.encode("utf-8")
                print(f"  weights      {f.name}: added {len(missing)} stub constant(s) the export lacked")
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(data)
    if kept and not quiet:
        print(f"  weights      kept the deployed nnweights.as ({len(kept)} file(s))")
        _warn_net_vs_release(kept)


NET_REL = Path("script/standard/manager/brain/market/nnweights.as")


def trainer_targets() -> set:
    """The deployed copies the trainer writes its nets into (nntrain.py export_targets): they keep their own net."""
    p = REPO / "runtime" / "nn" / "targets.json"
    try:
        return set(json.loads(p.read_text())) if p.is_file() else {"Apexnnlog:lane-nnlog"}
    except (OSError, ValueError):
        return {"Apexnnlog:lane-nnlog"}


def reference_net(variant: str) -> Path | None:
    """The net a variant must play: a release its own, anything else the newest release's."""
    own = REPO / "ai" / variant / "game-side" / NET_REL
    if re.match(r"^v\d", variant) and own.is_file():
        return own
    rels = sorted((p for p in (REPO / "ai").glob("v*") if (p / "game-side" / NET_REL).is_file()),
                  key=lambda p: [int(x) if x.isdigit() else x for x in re.split(r"[.v]", p.name) if x])
    return (rels[-1] / "game-side" / NET_REL) if rels else None


def net_problem(env: bar_env.BarEnv, short: str, variant: str) -> str | None:
    """None when every deployed copy of short:variant plays its reference net (or it is a trainer target)."""
    if f"{short}:{variant}" in trainer_targets():
        return None
    ref = reference_net(variant)
    if ref is None:
        return None
    want = [ln for ln in ref.read_text(encoding="utf-8").splitlines() if _CONST.match(ln)]
    for root in (env.skirmish_dir(short, variant), env.game_config_dir(short, variant)):
        f = root / NET_REL
        if not f.is_file():
            if root.is_dir():
                return f"{f} is missing"
            continue
        have = set(f.read_text(encoding="utf-8").splitlines())
        bad = sum(1 for ln in want if ln not in have)
        if bad:
            return (f"{short}:{variant} plays a net that is not {ref.parents[6].name}'s "
                    f"({bad} of {len(want)} weight lines differ in {f})")
    return None


def _install_reference_net(variant: str, short: str, paths: list, stub: Path) -> None:
    if f"{short}:{variant}" in trainer_targets():
        return
    ref = reference_net(variant)
    if ref is None:
        return
    data = ref.read_bytes()
    _restore_weights({p: data for p in paths}, stub, quiet=True)
    print(f"  net          {ref.relative_to(REPO)} installed (a deploy always plays a release's net; "
          f"only runtime/nn/targets.json lanes keep the trainer's)")


def _warn_net_vs_release(kept: dict) -> None:
    # 11-02: a lane kept a training run's net for days while every test compared it against a release playing the
    # trained one -- "our economy is half of theirs" was the net, not the code. Say so on every deploy.
    repo = Path(__file__).resolve().parent.parent
    rels = sorted((p for p in (repo / "ai").glob("v*") if (p / "game-side").is_dir()),
                  key=lambda p: [int(x) if x.isdigit() else x for x in re.split(r"[.v]", p.name) if x])
    if not rels:
        return
    ref = rels[-1] / "game-side/script/standard/manager/brain/market/nnweights.as"
    if not ref.is_file():
        return
    want = ref.read_bytes()
    for f, data in kept.items():
        if f.name == "nnweights.as" and "standard" in f.parts and data != want:
            print(f"  WARNING      the deployed net differs from {rels[-1].name}'s: this lane does NOT play the "
                  f"release net (copy {ref.relative_to(repo)} over {f} to compare fairly)")


# Anything that holds an open handle on engine/<ver>/AI/Skirmish/**/SkirmishAI.dll.
LOCKERS = ("spring.exe", "spring-headless.exe", "spring-dedicated.exe",
           "Beyond-All-Reason.exe")


def _running_lockers() -> list[str]:
    """BAR processes that will make the engine-side deploy fail halfway.

    Windows refuses to replace a loaded DLL. deploy() removes the target folder
    first and then rewrites it, so a lock does not merely abort the deploy -- it
    leaves the variant with its AIInfo.lua deleted and only the stale DLL
    behind, and every subsequent match reports
    'FetchSkirmishAILibrary: unknown skirmish AI'. That reads as the variant
    scoring zero on everything, which looks exactly like a catastrophic
    regression and is not one. Refuse up front instead.
    """
    if sys.platform != "win32":
        return []
    try:
        out = subprocess.run(["tasklist", "/fo", "csv", "/nh"],
                             capture_output=True, text=True, timeout=30).stdout
    except (OSError, subprocess.SubprocessError):
        return []   # cannot tell; do not block on a broken probe
    wanted = {n.lower() for n in LOCKERS}
    found = {line.split('","')[0].lstrip('"')
             for line in out.splitlines()
             if line.split('","')[0].lstrip('"').lower() in wanted}
    return sorted(found)


def deploy(env: bar_env.BarEnv, variant: str, allow_running: bool = False,
           repo_dll: bool = False, own_dll: bool = False, armynet: str = None) -> None:
    src = AI_DIR / variant
    if not (src / "game-side").is_dir():
        raise SystemExit(
            f"no variant '{variant}' in {AI_DIR} (have: {', '.join(variants()) or 'none'})"
        )

    # A LANE DEPLOYS INTO ITS OWN FOLDER, so an engine another lane is running
    # cannot have this DLL loaded and Windows has nothing to refuse. The blanket
    # check exists only because a shared deploy replaces the file the running
    # match is using; it serialises sessions that would never have collided.
    busy = _running_lockers()
    if busy and _lane.name() and variant == _lane.variant():
        print(f"  lane '{_lane.name()}'  {', '.join(busy)} is running in another "
              f"lane -- deploying anyway, this folder is ours")
        busy = []
    # THE LOCK TEST BELOW IS THE REAL GUARD. A running engine only matters if
    # it has THIS slot's DLL loaded, and that is exactly what opening the live
    # DLL for writing tells us (kept when identical, refused when different).
    # Refusing on any engine anywhere held his slot's deploy behind a lane's
    # headless test game (apexearth 2026-09-14: "Fix the deploy tool? My game
    # is done.").
    if busy and not allow_running:
        print(f"  note         {', '.join(busy)} is running -- the live DLL's lock decides")

    stable = env.skirmish_dir(BASE_SHORT_NAME, "stable")
    if not (stable / LIB).exists():
        raise SystemExit(
            f"engine {env.engine_version} has no BARb/stable to derive from:\n  {stable}"
        )

    short = short_name(variant)
    target = env.skirmish_dir(short, variant)
    kept_weights = _keep_weights(target, env.game_config_dir(short, variant))

    # A variant that used to ship as a version of BARb leaves BARb/<variant>
    # behind. Left in place it is a second lobby entry for the same AI that still
    # loses the empty-version resolution to stable, i.e. the exact bug this
    # rename fixes, still selectable.
    # Never fatal. Windows can hold a directory handle open well after the
    # process that owned it exits, and rmtree deletes as it walks -- so a lock
    # here once emptied the old folder and then aborted the deploy, leaving no
    # working AI at all. An emptied folder is harmless: the engine's scan does
    # FindFiles(dir, "AIInfo.lua") and skips a directory that has none, so it
    # never reaches the lobby. Getting the new folder written is what matters.
    # `variant` is also the VERSION, so BARb/<variant> is BARb/stable when a
    # variant is named "stable" -- and that is the pristine engine baseline this
    # very function copies from, not a stale deploy of ours. Deleting it broke
    # every future deploy AND the BARb:stable control we benchmark against; the
    # stock SkirmishAI.dll is not in this repo, so it cost an engine repair to
    # get back. Never touch the baseline version.
    if short != BASE_SHORT_NAME and variant != BASE_VERSION:
        for stale in (env.skirmish_dir(BASE_SHORT_NAME, variant),
                      env.game_config_dir(BASE_SHORT_NAME, variant)):
            if not stale.exists():
                continue
            try:
                shutil.rmtree(stale)
                print(f"  removed      stale {stale}")
            except OSError as e:
                print(f"  WARNING      could not remove stale {stale}: {e}")
                print(f"               harmless if it has no AIInfo.lua; delete it later")

    # 1. Engine side: fresh copy of stable (DLL + baseline config/script), then
    #    overlay this repo's AIInfo/AIOptions so the version string says <variant>.
    # A LOADED DLL IS KEPT, NEVER THE REASON THE TREE IS LOST. rmtree used to
    # delete AIInfo.lua and the script tree and then die on the locked DLL,
    # leaving the slot unloadable (his slot, mid-game, 2026-09-11). The DLL is
    # compared first: identical -> kept in place and everything else refreshed;
    # different and locked -> refuse before touching a file.
    built_dll = (_lane.artifact(variant[len('lane-'):]) if variant.startswith('lane-')
                 else _lane.artifact())
    want_dll = built_dll if (built_dll.exists() and not own_dll) else (src / "engine-side" / LIB)
    live_dll = target / LIB
    keep_dll = False
    if live_dll.exists():
        try:
            with open(live_dll, "ab"):   # a loaded DLL cannot be opened for writing
                pass
            locked = False
        except OSError:
            locked = True
        if locked:
            if want_dll.exists() and filecmp.cmp(live_dll, want_dll, shallow=False):
                keep_dll = True
            else:
                raise SystemExit(
                    f"{live_dll} is loaded by a running engine and differs from the DLL to "
                    f"deploy -- refusing before deleting anything. Close the game and retry.")
    if target.exists():
        print(f"  engine-side  refreshing {target}" + ("  (loaded DLL kept, identical)" if keep_dll else ""))
        for child in target.iterdir():
            if child.name == "learned":  # the BAR Learned library and model, copied in by hand; kept across deploys
                print(f"  learned      kept {child}")
                continue
            if keep_dll and child == live_dll:
                continue
            if child.is_dir():
                shutil.rmtree(child)
            else:
                child.unlink()
    _copy_tree(stable, target, skip_dll=keep_dll)

    engine_side = src / "engine-side"
    overlaid = []
    # A variant may ship its own SkirmishAI.dll (a custom C++ build). It must be
    # built against the SAME engine tag that is installed -- the AI boundary is a
    # raw struct of ~596 function pointers with no version negotiation, so a
    # mismatch fails at runtime with no diagnostic.
    # A locally built DLL wins over the repo copy. The repo carries a stripped
    # build for convenience, but it goes stale the moment the C++ is touched --
    # and a deploy silently reinstating it looked exactly like the C++ fix never
    # working.
    # This used to compare mtimes, which inverts in a fresh clone or worktree:
    # git stamps checked-out files with the checkout time, so the repo copy
    # always looks newer than any earlier build and always won -- the stale-DLL
    # trap, back again and hardest to spot on a machine set up from scratch. The
    # build output is generated from vendor/ as it stands, so prefer it whenever
    # it exists and say which one went out.
    # The DLL of the lane being DEPLOYED, never the checkout's active lane: a
    # named-lane deploy took the active lane's artifact mid-link (2026-09-07)
    # and shipped a truncated DLL the engine reported as 'not found'.
    for name in ("AIInfo.lua", "AIOptions.lua", LIB):
        f = engine_side / name
        if name == LIB and keep_dll:
            overlaid.append("SkirmishAI.dll (loaded, identical, kept)")
            continue
        if name == LIB and own_dll and f.exists():
            name += " (the tree's own engine-side build)"
        elif name == LIB and built_dll.exists():
            f = built_dll
            name += " (local build)"
        elif name == LIB:
            # The checked-in DLL is a stripped snapshot that goes stale the
            # moment a binding is added: 2026-09-08 it lacked
            # GetEnemyStructCostAt, raid.as failed to compile, and the variant
            # played near-stock with nothing but smoke.py to say so (S3).
            if not repo_dll:
                raise SystemExit(
                    f"no local DLL build for this lane ({built_dll}). The repo copy "
                    "is a stale stripped snapshot and the script tree may reference "
                    "bindings it lacks (compile error, near-stock play). Build first: "
                    "python tools/build_dll.py -- or pass --repo-dll to ship the "
                    "snapshot knowingly.")
            name += " (repo copy -- no local build in vendor/)"
        if f.exists():
            before = f.stat().st_size
            shutil.copy2(f, target / name.split(" ")[0])
            after = f.stat().st_size
            if (before != after) or ((target / name.split(" ")[0]).stat().st_size != after):
                raise SystemExit(f"{f} changed while being copied -- a build is writing it; retry")
            overlaid.append(name)

    for required in ("AIInfo.lua", LIB):
        if not (target / required).exists():
            raise SystemExit(
                f"engine-side deploy incomplete: {target / required} is missing.\n"
                f"The variant will not load. Close BAR and redeploy."
            )
    _assert_version_matches(target / "AIInfo.lua", variant)

    # The variant must also run with NO game-archive support at all. In a real
    # multiplayer game every client is on the released BAR, which has no
    # LuaRules/Configs/<shortName>/<variant>/ -- CircuitAI logs "Game-side config:
    # missing!" and falls back to LocatePath("config/") over the AI data dirs,
    # which resolves here. Verified against a packaged .sdp archive: config and
    # script both load from this directory and the AngelScript runs.
    for sub in ("config", "script"):
        s_dir = src / "game-side" / sub
        if s_dir.is_dir():
            for f in s_dir.rglob("*"):
                if f.is_file():
                    q = target / sub / f.relative_to(s_dir)
                    q.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(f, q)
    print(f"  engine-side  {target}")
    print(f"               + config/ and script/ overlaid for archive-free play")
    print(f"               derived from BARb/stable, overlaid {', '.join(overlaid)}")

    # 2. Game side: the actual tuning. Replace wholesale so deletions propagate.
    game_target = env.game_config_dir(short, variant)
    if game_target.exists():
        shutil.rmtree(game_target)
    for sub in ("config", "script"):
        s = src / "game-side" / sub
        if s.is_dir():
            _copy_tree(s, game_target / sub)
    stub = src / "game-side" / "script" / "standard" / "manager" / "brain" / "market" / "nnweights.as"
    if f"{short}:{variant}" in trainer_targets():
        _restore_weights(kept_weights, stub)
    else:
        _install_reference_net(variant, short, [target / NET_REL, game_target / NET_REL], stub)
    stamp = _stamp_scripts(variant, (target / "script", game_target / "script"))
    print(f"  scripts      {stamp}")
    print(f"  game-side    {game_target}")
    digest = _tree_digest(game_target)
    print(f"               digest {digest}")
    if armynet:
        # the army-model package beside the library, as a release zip lays it out (package_native.py output)
        pkg = Path(armynet)
        if not (pkg / "armynet-launch.txt").is_file() or not (pkg / "armynet").is_dir():
            raise SystemExit(f"--armynet {pkg}: no armynet/ and armynet-launch.txt there")
        shutil.copytree(pkg / "armynet", target / "armynet", dirs_exist_ok=True)
        shutil.copy2(pkg / "armynet-launch.txt", target / "armynet-launch.txt")
        print(f"  armynet      {pkg} (helper, models, launch file)")
    import provenance
    import contract as _contract
    prov = provenance.write([target, game_target], ai=f"{short}:{variant}", game_digest=digest,
                            dll_sha=hashlib.sha256((target / LIB).read_bytes()).hexdigest()[:12]
                            if (target / LIB).is_file() else "",
                            tree=_contract.tree_hash(src))
    print(f"  provenance   {provenance.label(prov)}" + (f"  ({prov['patch']})" if prov.get("patch") else ""))
    # the deployed copy must play tunables.as as committed (tools/settings_check.py)
    chk = subprocess.run([sys.executable, str(Path(__file__).resolve().parent / "settings_check.py"),
                          f"{short}:{variant}"], capture_output=True, text=True)
    for line in chk.stdout.splitlines():
        if line.startswith("DIFFERS") or line.startswith("settings:"):
            print(f"  {line}")

    print(
        f"\nDeployed '{variant}' to engine {env.engine_version} as shortName '{short}'.\n"
        f"It should appear in the lobby AI list as the name in AIInfo.lua.\n"
        f"Harness spec: {short}:{variant}"
    )
    # An AngelScript compile error disables the whole variant and the match
    # still finishes and reports a normal result, so a broken deploy and a
    # working one look identical from here. Nothing offline compiles the
    # script; smoke.py is the only proof, and it costs two minutes.
    bar = "=" * 72
    print(f"\n{bar}\n"
          f"  NOT VALIDATED YET. Run this before any batch, watch game or claim:\n\n"
          f"      python tools/smoke.py --ai {short}:{variant}:{_a_profile(src)}\n\n"
          f"  It is the only thing that proves the AngelScript compiled. A\n"
          f"  compile error disables the variant, plays near-stock, and still\n"
          f"  reports a normal-looking result.\n{bar}")


def _stamp_scripts(variant: str, script_dirs) -> str:
    """Write which scripts these are into every deployed profile's stamp.as, so the
    bot's start-of-game chat line names the scripts that actually loaded."""
    import datetime
    import subprocess

    def git(*args):
        r = subprocess.run(["git", *args], cwd=REPO, capture_output=True, text=True)
        return r.stdout.strip() if r.returncode == 0 else ""

    # Unstable and the lanes (synced copies of it) are the working tree; a release is its name
    commit = ""
    if variant == "Unstable" or variant.startswith("lane-"):
        commit = " " + (git("rev-parse", "--short", "HEAD") or "nogit")
        if git("status", "--porcelain", "--", "ai/Unstable"):
            commit += "+edits"
    stamp = f"{variant}{commit} {datetime.datetime.now():%Y-%m-%d %H:%M}"
    for d in script_dirs:
        for f in Path(d).glob("*/stamp.as"):
            f.write_text(f'const string APEX_SCRIPT = "{stamp}";\n', encoding="utf-8", newline="\n")
    return stamp


def _a_profile(src: Path) -> str:
    """Any profile this variant ships, so the smoke line is runnable as printed."""
    cfg = src / "game-side" / "config"
    profs = sorted(d.name for d in cfg.iterdir() if d.is_dir()) if cfg.is_dir() else []
    return profs[0] if profs else "standard"


def _assert_version_matches(ai_info: Path, variant: str) -> None:
    """AIInfo.lua's `version` value is what the engine uses to key the folder.

    A mismatch between the folder name and this value makes the AI either not
    load or silently load the wrong config, so fail loudly instead.
    """
    text = ai_info.read_text("utf-8", errors="replace")
    import re

    m = re.search(r"key\s*=\s*'version'\s*,\s*\n\s*value\s*=\s*'([^']*)'", text)
    if not m:
        print(f"  WARNING      could not parse version out of {ai_info}")
        return
    if m.group(1) != variant:
        raise SystemExit(
            f"AIInfo.lua declares version '{m.group(1)}' but the variant folder is "
            f"'{variant}'. Fix ai/{variant}/engine-side/AIInfo.lua so they match."
        )


def pull(env: bar_env.BarEnv, variant: str) -> None:
    """Copy live game-side config back into this repo.

    Use after editing configs directly inside BAR.sdd (e.g. while iterating
    in-game) so the repo stays the source of truth.
    """
    live = env.game_config_dir(short_name(variant), variant)
    if not live.is_dir():
        raise SystemExit(f"nothing deployed at {live}")
    dst = AI_DIR / variant / "game-side"
    before = _tree_digest(dst)
    for sub in ("config", "script"):
        s = live / sub
        if s.is_dir():
            if (dst / sub).exists():
                shutil.rmtree(dst / sub)
            _copy_tree(s, dst / sub)
    after = _tree_digest(dst)
    print(f"pulled {live}\n    -> {dst}")
    print("unchanged" if before == after else f"changed: {before} -> {after}")


def status(env: bar_env.BarEnv) -> None:
    print(env.describe())
    print()
    print(f"repo variants: {', '.join(variants()) or '(none)'}")
    print()
    for v in variants():
        repo_game = AI_DIR / v / "game-side"
        live_game = env.game_config_dir(short_name(v), v)
        engine_ok = (env.skirmish_dir(short_name(v), v) / LIB).exists()

        repo_d, live_d = _tree_digest(repo_game), _tree_digest(live_game)
        if not engine_ok and live_d == "(absent)":
            state = "NOT DEPLOYED"
        elif not engine_ok:
            state = "game-side only (engine-side missing -- AI will not appear)"
        elif live_d == "(absent)":
            state = "engine-side only (no game config -- falls back to engine defaults)"
        elif repo_d == live_d:
            state = "in sync"
        else:
            state = "DRIFTED (repo != live; use deploy or pull)"

        print(f"  {v:<12} {state}")
        print(f"               repo {repo_d}   live {live_d}")
        print(f"               shortName {short_name(v)}   spec {short_name(v)}:{v}")


def apply_patches(env: bar_env.BarEnv, revert: bool = False) -> None:
    """Apply the game-side patches that live outside the AI config folder.

    These touch shared BAR files (e.g. luarules/gadgets/ai_namer.lua), so they
    are kept as patches rather than whole-file copies -- that way an upstream
    change to the same file shows up as a conflict instead of being silently
    reverted.
    """
    patches = sorted(PATCH_DIR.glob("*.patch"))
    if not patches:
        print(f"no patches in {PATCH_DIR}")
        return
    if not (env.game_sdd / ".git").is_dir():
        raise SystemExit(f"{env.game_sdd} is not a git checkout; cannot apply patches")

    for p in patches:
        args = ["git", "apply", "--3way"]
        if revert:
            args.append("--reverse")
        args.append(str(p))
        check = subprocess.run(
            ["git", "apply", "--reverse", "--check", str(p)],
            cwd=env.game_sdd,
            capture_output=True,
        )
        if check.returncode == 0 and not revert:
            print(f"  {p.name}: already applied, skipping")
            continue
        r = subprocess.run(args, cwd=env.game_sdd, capture_output=True, text=True)
        verb = "reverted" if revert else "applied"
        if r.returncode == 0:
            print(f"  {p.name}: {verb}")
        else:
            print(f"  {p.name}: FAILED\n{r.stderr.strip()}")


def deploy_gadgets(env: bar_env.BarEnv, remove: bool = False) -> None:
    """Install the dev gadgets used by the match harness into BAR.sdd.

    These are additive files (not patches) and each one self-disables unless the
    start script asks for it, so leaving them installed is harmless.
    """
    src_dir = PATCH_DIR / "gadgets"
    dst_dir = env.game_sdd / "luarules" / "gadgets"
    if not dst_dir.is_dir():
        raise SystemExit(f"not a BAR checkout: {dst_dir} missing")
    for src in sorted(src_dir.glob("*.lua")):
        dst = dst_dir / src.name
        if remove:
            if dst.exists():
                dst.unlink()
                print(f"  removed {dst}")
            continue
        if dst.exists() and filecmp.cmp(src, dst, shallow=False):
            print(f"  {src.name}: up to date")
            continue
        shutil.copy2(src, dst)
        print(f"  installed {dst}")
    # the arena's scenario files (dev_arena_scenario=<name> loads luarules/configs/arena_scenarios/<name>.lua)
    scen_src = PATCH_DIR / "arena_scenarios"
    scen_dst = env.game_sdd / "luarules" / "configs" / "arena_scenarios"
    for src in sorted(scen_src.glob("*.lua")) if scen_src.is_dir() else []:
        dst = scen_dst / src.name
        if remove:
            if dst.exists():
                dst.unlink()
                print(f"  removed {dst}")
            continue
        if dst.exists() and filecmp.cmp(src, dst, shallow=False):
            print(f"  {src.name}: up to date")
            continue
        scen_dst.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        print(f"  installed {dst}")


def deploy_widgets(env: bar_env.BarEnv, remove: bool = False) -> None:
    """Install the local debug widgets into the engine write dir's LuaUI.

    Widgets are UNSYNCED and local: they draw and read, they issue no commands
    and touch no game state, so unlike the gadgets they are safe to leave
    installed for hosted multiplayer. They live in the write dir rather than in
    BAR.sdd for exactly that reason -- nothing here changes the archive.
    """
    src_dir = PATCH_DIR / "widgets"
    # INTO THE GAME TREE, NOT THE WRITE DIR. BAR's widget handler scans
    # "LuaUI/Widgets/" with VFS.RAW, and because BAR.sdd is a directory archive
    # that path resolves inside the archive rather than into the engine's write
    # dir -- so a widget dropped in <writedir>/LuaUI/Widgets never loaded, with
    # "LuaUI: Allowing User Widgets" in the log the whole time. BAR.sdd is the
    # harness-only tree (see CLAUDE.md), which is where the dev gadgets live for
    # the same reason. Debug widgets are unsynced and cannot desync a game.
    # BOTH write dirs. A launcher-started game writes to data/, but a harness
    # --watch game runs with --write-dir matches/_engine, so a widget installed
    # only into data/ silently never loads in the very games it is for.
    # ONE LOCATION ONLY. BAR's handler registers a write-dir (RAW) widget as
    # DISABLED and then rejects the archive copy of the same name as a
    # duplicate, so installing to both means neither loads. The user dir is the
    # supported place for a local widget; enable it once with F11 and the choice
    # persists in LuaUI/Config.
    targets = [env.data / "LuaUI" / "Widgets"]
    stale = env.game_sdd / "luaui" / "Widgets"
    for src in sorted(src_dir.glob("*.lua")):
        dead = stale / src.name
        if dead.exists():
            dead.unlink()
            print(f"  removed archive copy {dead}")
    # Every harness write dir, not just the default one: --watch and smoke runs
    # use their own (_engine_watch, _engine_smoke) and a busy _engine is
    # auto-suffixed with a pid, so installing into one silently misses the rest.

    for dst_dir in targets:
        dst_dir.mkdir(parents=True, exist_ok=True)
        for src in sorted(src_dir.glob("*.lua")):
            dst = dst_dir / src.name
            if remove:
                if dst.exists():
                    dst.unlink()
                    print(f"  removed {dst}")
                continue
            if dst.exists() and filecmp.cmp(src, dst, shallow=False):
                print(f"  {src.name}: up to date ({dst_dir})")
                continue
            shutil.copy2(src, dst)
            print(f"  installed {dst}")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--engine", help="engine version dir name (default: launcher's active engine)")
    sub = ap.add_subparsers(dest="cmd", required=True)

    sub.add_parser("status", help="show what is deployed and whether it matches the repo")
    sub.add_parser("list", help="list variants in this repo")

    d = sub.add_parser("deploy", help="repo -> live install")
    # Optional: a lane deploys its own variant, so the name need not be typed
    # (and typing the wrong one is how a lane ships into the shared slot).
    d.add_argument("variant", nargs="?", default=None)
    d.add_argument("--repo-dll", dest="repo_dll", action="store_true",
                   help="ship the checked-in stripped DLL when there is no local "
                        "build (it may lack bindings the script uses)")
    d.add_argument("--from", dest="from_tree", default=None,
                   help="a lane only: materialise it from ai/<tree> (a release, for its gate batch) instead of "
                        "ai/Unstable, with that tree's own engine-side DLL")
    d.add_argument("--armynet", default=None,
                   help="an army-model package (package_native.py output: armynet/ and armynet-launch.txt) to "
                        "install beside the library, as the release zip does")
    d.add_argument("--allow-red", dest="allow_red", action="store_true",
                   help="ship to the shared slot without a green gate record (his call)")
    d.add_argument("--allow-running", dest="allow_running", action="store_true",
                   help="deploy even though BAR appears to be running (it will "
                        "probably fail on the locked SkirmishAI.dll)")

    p = sub.add_parser("pull", help="live install -> repo")
    p.add_argument("variant")

    pt = sub.add_parser("patches", help="apply game-patches/*.patch to BAR.sdd")
    pt.add_argument("--revert", action="store_true")

    w = sub.add_parser("widgets", help="install local debug widgets into LuaUI")
    w.add_argument("--remove", action="store_true", help="uninstall instead")

    g = sub.add_parser("gadgets", help="install dev gadgets (autoquit) into BAR.sdd")
    g.add_argument("--remove", action="store_true")

    args = ap.parse_args()

    try:
        env = bar_env.load(args.engine)
    except BarEnvError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1

    if args.cmd == "status":
        status(env)
    elif args.cmd == "list":
        print("\n".join(variants()) or "(none)")
    elif args.cmd == "deploy":
        # No variant named: a lane ships its own (materialised fresh from
        # ai/Unstable each time, so a lane never drifts from the work).
        v = args.variant
        if v is None or v == "Unstable":
            # The shared slot is his: a session with no claim is refused here
            # rather than shipping over what he is playing.
            lane = _lane.require("deploy")
            v = _lane.sync_variant(lane, base=args.from_tree) if lane else "Unstable"
            # HIS SLOT SHIPS ONLY WHAT THE GATE HAS CLEARED (tools/gate.py):
            # a green expect.py run on this exact commit. Four regressions
            # reached him in one day without it. --allow-red is for him.
            if not lane and not getattr(args, "allow_red", False):
                import gate as _gate
                if not _gate.check():
                    print("deploy: refused -- run `python tools/gate.py run` on a lane, "
                          "or `--allow-red` if he says so", file=sys.stderr)
                    return 1
        elif re.match(r"v\d", v) and not getattr(args, "allow_red", False):
            # A RELEASE SHIPS ONLY WHAT THE BEHAVIOUR CONTRACT CLEARED (his 11-14: "find a way to validate our games
            # so that we don't allow ourselves to create this sort of problem ... I keep seeing regressions").
            # tools/contract.py --record on a >= 12-game batch of this exact script tree, PASS against the release.
            import contract as _contract
            rec = _contract.release_cleared(v)
            # A release already committed shipped before; re-installing it (the bar a gate batch plays against) is
            # not a new release. The gate is on what is not yet in git.
            shipped = subprocess.run(["git", "ls-files", "--error-unmatch", "ai/%s/game-side" % v], cwd=str(REPO),
                                     capture_output=True).returncode == 0 and not subprocess.run(
                ["git", "status", "--porcelain", "ai/%s" % v], cwd=str(REPO), capture_output=True,
                text=True).stdout.strip()
            if rec is None and shipped:
                rec = {"key": "committed release", "games": 0}
            if rec is None:
                print("deploy: refused -- no behaviour-contract PASS for ai/%s's scripts. Run the release batch on a "
                      "lane, then `python tools/contract.py <games> --record`; or `--allow-red` if he says so" % v,
                      file=sys.stderr)
                return 1
            print("deploy: contract PASS %s (%d games)" % (rec["key"], rec["games"]))
        elif v.startswith("lane-"):
            # A lane NAMED on the command line is materialised too. Without
            # this it shipped the snapshot from the last unnamed deploy and
            # still printed "Deployed": four batteries and two watched games
            # ran one stale tree on 2026-09-08 (docs/traps.md, S22).
            v = _lane.sync_variant(v[len("lane-"):], base=args.from_tree)
        if args.from_tree and not v.startswith("lane-"):
            print("deploy: --from is for a lane (deploy lane-X --from v0.5.24)", file=sys.stderr)
            return 1
        deploy(env, v, args.allow_running, args.repo_dll, own_dll=bool(args.from_tree), armynet=args.armynet)
    elif args.cmd == "pull":
        pull(env, args.variant)
    elif args.cmd == "patches":
        apply_patches(env, args.revert)
    elif args.cmd == "widgets":
        deploy_widgets(env, args.remove)
    elif args.cmd == "gadgets":
        deploy_gadgets(env, args.remove)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
