#!/usr/bin/env python3
"""Set the lobby option "Army model (experimental)" to default ON in one installed AIOptions.lua.

    python tools/armynet/default_on.py <installed Apex version folder>/AIOptions.lua [--off]

For the host's own machine only (his 11-28 ask). The repo's AIOptions.lua and every release keep the default off;
runtime/install_v0523.sh calls this after each install so a reinstall does not undo it.
"""
import re
import sys


def main(a):
    path = a[0]
    want = "false" if "--off" in a else "true"
    text = open(path, encoding="utf-8", newline="").read()
    out, n = re.subn(r"(key\s*=\s*'armynet'.*?def\s*=\s*)(?:true|false)", r"\g<1>" + want, text, count=1, flags=re.S)
    if not n:
        print("ARMYNET DEFAULT NOT CHANGED: option not found in %s" % path)
        return 1
    open(path, "w", encoding="utf-8", newline="").write(out)
    print("army model option default = %s in %s" % (want, path))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
