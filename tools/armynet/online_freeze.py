#!/usr/bin/env python3
"""A frozen copy of the online serve, so his games never import a module we are editing (11-29: an edit to data.py
landed as his game began, serve.py's import failed and his hosted game ran without the model).

    python tools/armynet/online_freeze.py [--model <model.pt>]   copy, load-test, then make it current
    python tools/armynet/online_freeze.py --show                 the current copy

Copies tools/*.py, tools/armynet/*.py and the game tables (defs, economy, movement, def_kinds .json) to
runtime/armynet/online/<hash>/ in the repo's layout, so every path the modules derive from their own file stays inside
the copy. A separate Python then runs the copy's own check: serve imports, every repo module it loaded comes from the
copy, the unit stats load, the model loads on CPU. Only then is runtime/armynet/online/current.txt replaced
(atomically). play_online.py runs serve.py from the current copy and nothing else.
"""
import hashlib
import os
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
# the defend rule's measured tables (defend.py) ride with the copy too, so a judged rule is frozen with its numbers
TABLES = ("defs.json", "economy.json", "movement.json", "def_kinds.json", "defend-grid.json", "feint-rate.json",
          "defend-gain.json")


def repo_of(here):
    return here.parents[1]


def check_here(model):
    """Runs inside the frozen copy (its own interpreter)."""
    root = HERE.parents[1]
    sys.path.insert(0, str(HERE))
    import serve  # noqa: F401
    import netrun
    from data import unit_stats
    st = unit_stats()
    if not st:
        raise SystemExit("check: no unit stats in the copy")
    net = netrun.load(model, cpu=True, threads=1)
    outside = sorted(str(m.__file__) for m in list(sys.modules.values())
                     if getattr(m, "__file__", None) and "bar-ai" in str(m.__file__).replace("\\", "/")
                     and not Path(m.__file__).resolve().is_relative_to(root))
    if outside:
        raise SystemExit("check: modules loaded from outside the copy: %s" % outside[:5])
    print("check ok: %s, %d unit types, device %s" % (root.name, len(st.units), net.name), flush=True)


def freeze(model, make_current=True):
    repo = repo_of(HERE)
    srcs = sorted((repo / "tools").glob("*.py")) + sorted((repo / "tools" / "armynet").glob("*.py"))
    tables = [repo / "runtime" / "armynet" / t for t in TABLES if (repo / "runtime" / "armynet" / t).exists()]
    h = hashlib.md5()
    for p in srcs + tables:
        h.update(str(p.relative_to(repo)).encode())
        h.update(p.read_bytes())
    tag = h.hexdigest()[:10]
    online = repo / "runtime" / "armynet" / "online"
    dest = online / tag
    if not dest.exists():
        tmp = online / (tag + ".tmp")
        if tmp.exists():
            shutil.rmtree(tmp)
        for p in srcs + tables:
            q = tmp / p.relative_to(repo)
            q.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, q)
        os.replace(tmp, dest)
    rc = subprocess.call([sys.executable, "-u", str(dest / "tools" / "armynet" / "online_freeze.py"), "--check-here",
                          str(Path(model).resolve())], cwd=str(dest))
    if rc != 0:
        raise SystemExit("the copy %s failed its check; current.txt unchanged" % dest)
    if not make_current:
        # --no-current: a frozen copy for a judged run (its hash goes on the page); the online serve is not switched
        print("frozen copy %s (hash %s); current.txt unchanged" % (dest, tag))
        return
    cur = online / "current.txt"
    tmp = online / "current.txt.tmp"
    tmp.write_text(tag + "\n")
    os.replace(tmp, cur)
    print("current online serve: %s" % dest)


def current(repo):
    """The current frozen copy's serve.py, or None."""
    cur = repo / "runtime" / "armynet" / "online" / "current.txt"
    if not cur.exists():
        return None
    p = repo / "runtime" / "armynet" / "online" / cur.read_text().strip() / "tools" / "armynet" / "serve.py"
    return p if p.exists() else None


def main(a):
    if "--check-here" in a:
        return check_here(a[a.index("--check-here") + 1])
    repo = repo_of(HERE)
    if "--show" in a:
        print(current(repo))
        return 0
    if "--model" in a:
        model = a[a.index("--model") + 1]
    else:
        sys.path.insert(0, str(HERE))
        from play_online import CURRENT
        cands = sorted((repo / "runtime" / "armynet" / CURRENT[0]).glob("model-*.pt"))
        if not cands:
            raise SystemExit("no model to test with; pass --model")
        model = str(cands[-1])
    freeze(model, make_current="--no-current" not in a)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
