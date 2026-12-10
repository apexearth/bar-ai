#!/usr/bin/env python3
"""The group reader's movement class from the game's files (movement.group_class, training) against the live bot's
static file (livedefs.group_class, serve), for every mobile unit type in that file.

    python tools/armynet/group_class_check.py <armynet_static.txt>
"""
import sys
from collections import Counter

from livedefs import LiveDefs
from movement import GROUP_CLASSES, _data, group_class


def main(a):
    live = LiveDefs.read(a[0])
    if live is None:
        raise SystemExit("%s has no E lines" % a[0])
    names = sorted(n for n in live.by_name if live.row(n) is not None and live.row(n)["speed"] > 0)
    known = set(_data()["units"])
    unknown = [n for n in names if n.lower() not in known]
    names = [n for n in names if n.lower() in known]
    print("mobile types the game's unit files do not name (made in Lua at load; the live line decides for them): %d,"
          " e.g. %s" % (len(unknown), ", ".join(unknown[:6])))
    diff = [(n, group_class(n), live.group_class(n)) for n in names if group_class(n) != live.group_class(n)]
    count = Counter(GROUP_CLASSES[live.group_class(n)] if live.group_class(n) >= 0 else "building" for n in names)
    print("mobile types %d, by class: %s" % (len(names), dict(count)))
    for n, g, l in diff[:25]:
        print("  DIFF %-16s files %-8s live %s" % (n, GROUP_CLASSES[g] if g >= 0 else g, GROUP_CLASSES[l] if l >= 0 else l))
    print("%s  group class agrees on %d of %d mobile types" % ("PASS" if not diff else "FAIL", len(names) - len(diff),
                                                             len(names)))
    return 1 if diff else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
