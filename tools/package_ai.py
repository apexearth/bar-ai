"""Package a variant for other players.

    python tools/package_ai.py            # packages 'Unstable'
    python tools/package_ai.py Unstable --out dist

Produces dist/<ShortName>-<variant>-<engine>-<date>-<git>.zip containing the
same self-contained engine-side folder deploy_ai.py installs locally:
BARb/stable's data files + our SkirmishAI.dll + AIInfo/AIOptions + config and
script overlaid for archive-free play (no game-archive support needed -- see
deploy_ai.py for why that works), under payload/, beside Install.bat
(tools/installer/), which finds the BAR install and copies it into the engine.

Who needs it: ONLY the game host. Other players in a hosted lobby need
nothing. The DLL is built against one exact engine tag (the AI boundary is a
raw struct of function pointers, no version negotiation), so the zip name
carries the engine version and the install notes say to match it.
"""
import argparse
import datetime as _dt
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import bar_env
from deploy_ai import (BASE_SHORT_NAME, REPO, _assert_version_matches,
                       _copy_tree, _stamp_scripts, short_name)

INSTALLER = Path(__file__).parent / "installer"

INSTALL = """\
{name} -- a custom AI for Beyond All Reason
Engine build: {engine}   (packaged {date}, source {git})

Made by apexearth (in-game name: apexearth)
GitHub: https://github.com/apexearth

WHO NEEDS THIS
  Only the player HOSTING the game. Everyone else just joins the lobby.

INSTALL
  Extract this zip (right-click, "Extract All..."), then double-click
  Install.bat. It finds BAR, copies the AI into the engine folder, and
  switches the lobby to the full AI list (the simple list hides this AI).
  Close BAR first. Run it again after a BAR engine update.

INSTALL BY HAND
  1. Find your BAR install's engine folder:
       <BAR install>\\data\\engine\\{engine}\\
     ("<BAR install>" is usually
      C:\\Users\\<you>\\AppData\\Local\\Programs\\Beyond-All-Reason)
  2. Copy the "payload\\{short}" folder from this zip into:
       <BAR install>\\data\\engine\\{engine}\\AI\\Skirmish\\
     so that this file exists:
       ...\\AI\\Skirmish\\{short}\\{variant}\\AIInfo.lua
  3. The lobby's simple AI list hides this AI. With BAR closed, make an
     empty file named devmode.txt in <BAR install>\\data\\ . Start BAR,
     open Settings > Developer and untick "Simple AI list".

LINUX
  Use the -linux.tar.gz download:  tar xzf <file>.tar.gz && bash install.sh
  It looks for BAR's data folder (~/.local/state/Beyond All Reason and the
  usual Flatpak/Steam places); if yours is elsewhere, pass it:
  bash install.sh "/path/to/Beyond All Reason"
  By hand: copy payload/{short} into <data>/engine/{engine}/AI/Skirmish/
  and do step 3 below.

IMPORTANT
  - The engine version MUST be exactly {engine}. On any other engine the AI
    fails to load with no useful error. Check yours in
    <BAR install>\\data\\engine\\ -- if it differs, ask for a matching build.
  - BAR engine updates wipe this folder. Reinstall after every update.
  - Close BAR before copying; Windows will not replace a loaded AI.
"""


_OPTION_BLOCK = re.compile(rb"\t\{ -- \w+\r?\n(?:\t\t[^\n]*\n|\t\t\t[^\n]*\n)*?\t\},\r?\n")


def _drop_learned_options(path: Path) -> None:
    """A package without the model does not offer its lobby options: the learned_* blocks leave AIOptions.lua."""
    if not path.exists():
        return
    raw = path.read_bytes()
    out = _OPTION_BLOCK.sub(lambda m: b"" if b"key     = 'learned_" in m.group(0) else m.group(0), raw)
    if b"learned_" in out:
        raise SystemExit("package: a learned_* option survived in AIOptions.lua")
    path.write_bytes(out)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("variant", nargs="?", default="Unstable")
    ap.add_argument("--out", default="dist", help="output directory (default dist/)")
    # CI has no BAR install: these three replace what bar_env reads from it.
    ap.add_argument("--base-dir", help="stock BARb data folder (default: the installed BARb/stable)")
    ap.add_argument("--dll", help="SkirmishAI.dll to ship (default: local build, else the repo copy)")
    ap.add_argument("--so", help="libSkirmishAI.so to ship beside the DLL, for Linux hosts")
    ap.add_argument("--engine", help="engine name the zip is for, e.g. recoil_2026.07.04")
    ap.add_argument("--label", help="replaces <date>-<git> in the zip name, e.g. a release tag")
    ap.add_argument("--armynet", help="army model package (tools/armynet/package_native.py output): its "
                                      "armynet-launch.txt and armynet/ go beside the DLL, where the bot looks")
    args = ap.parse_args()

    variant = args.variant
    short = short_name(variant)
    src = REPO / "ai" / variant
    if not (src / "engine-side" / "AIInfo.lua").exists():
        raise SystemExit(f"no such variant: {src}")

    if args.base_dir:
        if not args.engine:
            raise SystemExit("--base-dir needs --engine: there is no install to read it from")
        stable = Path(args.base_dir)
        engine = args.engine
        if not (stable / "AIInfo.lua").exists():
            raise SystemExit(f"--base-dir is not a BARb data folder: {stable}")
    else:
        env = bar_env.load()
        engine = args.engine or env.engine_version
        stable = env.skirmish_dir(BASE_SHORT_NAME, "stable")
        if not (stable / "SkirmishAI.dll").exists():
            raise SystemExit(
                f"engine {env.engine_version} has no BARb/stable to derive from:\n"
                f"  {stable}\nPackaging needs a working local install."
            )

    git = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=REPO,
                         capture_output=True, text=True).stdout.strip() or "nogit"
    dirty = subprocess.run(["git", "status", "--porcelain"], cwd=REPO,
                           capture_output=True, text=True).stdout.strip()
    if dirty:
        print("WARNING: working tree has uncommitted changes; "
              "the zip is stamped with the last commit anyway.")

    date = _dt.date.today().isoformat()
    out_dir = REPO / args.out
    out_dir.mkdir(exist_ok=True)
    zip_path = out_dir / f"{short}-{variant}-{engine}-{args.label or date + '-' + git}.zip"

    with tempfile.TemporaryDirectory() as tmp:
        payload = Path(tmp) / "payload"
        target = payload / short / variant
        # Same assembly deploy_ai.deploy() performs, into a staging dir:
        # stable's data files, then our AIInfo/AIOptions/DLL, then config+script
        # overlaid so the AI runs with no game-archive support at all.
        _copy_tree(stable, target)
        engine_side = src / "engine-side"
        built_dll = REPO / "vendor/engine/build-amd64-windows/AI/Skirmish/BARb/data/SkirmishAI.dll"
        for name in ("AIInfo.lua", "AIOptions.lua", "SkirmishAI.dll"):
            f = engine_side / name
            if name == "SkirmishAI.dll" and args.dll:
                f = Path(args.dll)
                if not f.exists():
                    raise SystemExit(f"--dll does not exist: {f}")
            elif name == "SkirmishAI.dll" and built_dll.exists():
                f = built_dll
            if f.exists():
                shutil.copy2(f, target / name)
        if not args.armynet:
            _drop_learned_options(target / "AIOptions.lua")
        if args.so:
            so = Path(args.so)
            if not so.exists():
                raise SystemExit(f"--so does not exist: {so}")
            shutil.copy2(so, target / "libSkirmishAI.so")
        if args.armynet:
            pkg = Path(args.armynet)
            if not (pkg / "armynet-launch.txt").exists() or not (pkg / "armynet" / "models.txt").exists():
                raise SystemExit(f"--armynet is not a model package: {pkg}")
            shutil.copy2(pkg / "armynet-launch.txt", target / "armynet-launch.txt")
            shutil.copytree(pkg / "armynet", target / "armynet")
        for required in ("AIInfo.lua", "SkirmishAI.dll"):
            if not (target / required).exists():
                raise SystemExit(f"package incomplete: {required} missing")
        _assert_version_matches(target / "AIInfo.lua", variant)
        for sub in ("config", "script"):
            s_dir = src / "game-side" / sub
            if s_dir.is_dir():
                for f in s_dir.rglob("*"):
                    if f.is_file():
                        q = target / sub / f.relative_to(s_dir)
                        q.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copy2(f, q)
        _stamp_scripts(variant, (target / "script",))

        (Path(tmp) / "INSTALL.txt").write_bytes(INSTALL.format(
            name=short, short=short, variant=variant,
            engine=engine, date=date, git=git).replace("\n", "\r\n").encode("utf-8"))
        # cmd.exe misreads a .bat with LF endings; both scripts go out CRLF.
        for name, dst in (("Install.bat", Path(tmp) / "Install.bat"),
                          ("install.ps1", payload / "install.ps1")):
            text = (INSTALLER / name).read_text(encoding="utf-8")
            for key, val in (("@SHORT@", short), ("@VARIANT@", variant),
                             ("@ENGINE@", engine), ("@NAME@", f"{short} {variant}")):
                text = text.replace(key, val)
            dst.write_bytes(text.replace("\r\n", "\n").replace("\n", "\r\n").encode("ascii"))
        if args.so:
            text = (INSTALLER / "install.sh").read_text(encoding="utf-8")
            for key, val in (("@SHORT@", short), ("@VARIANT@", variant), ("@ENGINE@", engine)):
                text = text.replace(key, val)
            (Path(tmp) / "install.sh").write_bytes(text.replace("\r\n", "\n").encode("utf-8"))

        lib_so = "payload/%s/%s/libSkirmishAI.so" % (short, variant)
        lib_dll = "payload/%s/%s/SkirmishAI.dll" % (short, variant)
        win_only = {"Install.bat", "payload/install.ps1", lib_dll}
        linux_only = {"install.sh", lib_so}
        files = [(f, f.relative_to(tmp).as_posix()) for f in sorted(Path(tmp).rglob("*")) if f.is_file()]
        with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
            for f, rel in files:
                if rel not in linux_only:
                    z.write(f, rel)
        if args.so:
            import tarfile
            tar_path = zip_path.with_name(zip_path.stem + "-linux.tar.gz")
            with tarfile.open(tar_path, "w:gz") as t:
                for f, rel in files:
                    if rel in win_only:
                        continue
                    info = t.gettarinfo(str(f), arcname=rel)
                    info.mode = 0o755 if (rel in linux_only or "/armynet/linux/" in rel) else 0o644
                    info.uid = info.gid = 0
                    info.uname = info.gname = ""
                    with open(f, "rb") as fh:
                        t.addfile(info, fh)

    n_files = sum(1 for _ in zipfile.ZipFile(zip_path).namelist())
    mb = zip_path.stat().st_size / 1e6
    print(f"packaged {short}:{variant} for engine {engine}")
    print(f"  {zip_path}  ({mb:.1f} MB, {n_files} files)")
    if args.so:
        print(f"  {tar_path}  ({tar_path.stat().st_size / 1e6:.1f} MB, Linux)")
    print(f"  host-only install; engine version must match exactly.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
