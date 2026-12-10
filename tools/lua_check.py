#!/usr/bin/env python3
"""Syntax-check Lua files without the engine (lupa's LuaJIT, the engine's Lua 5.1 dialect): each file is compiled,
not run. Scenario files (game-patches/arena_scenarios/) are also run, since they only return a table.

    python tools/lua_check.py <file.lua> ...
"""
import sys
from pathlib import Path

try:
    from lupa import luajit21 as lj
except ImportError:
    import lupa as lj


def main(paths):
    bad = 0
    for p in paths:
        rt = lj.LuaRuntime(unpack_returned_tuples=True)
        src = Path(p).read_text(encoding="utf-8")
        load = rt.eval("function(s, n) local f, e = loadstring(s, n); if f then return true, f end; return false, e end")
        ok, res = load(src, "@" + Path(p).name)
        if not ok:
            print("FAIL %s: %s" % (p, res))
            bad += 1
            continue
        if "arena_scenarios" in Path(p).as_posix():
            t = res()
            keys = sorted(str(k) for k in t.keys()) if t is not None else []
            print("ok   %s (returns %s)" % (p, ", ".join(keys)))
        else:
            print("ok   %s" % p)
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
