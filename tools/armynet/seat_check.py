#!/usr/bin/env python3
"""Every model seat of a game really played the model (Fable 12-02: a silent fall to BARb passed two tests). Reads a
match's infolog and its seats' helper logs; prints PASS/FAIL per check and exits 1 on any FAIL.

    python tools/armynet/seat_check.py <match dir> [--install <dir>] [--size 1.6M] [--write-dir <dir>]

Per seat with the bridge on: the live E lines were read; a helper launched (from --install when given); no
"no armynet-launch.txt" line; orders applied > 0 by the last status line, unless the bridge held no unit at any status
(Fable 12-03: a seat whose army was all rules-kept types is reported, not failed); orders naming units the bridge does not
hold are REPORTED, not failed (Fable 12-03: rc4 orders raiders the bridge keeps; the share goes in with the model work
where the model learns to raid); no held unit goes 3 minutes without an order (libraries from rc11 count it); the
seat's helper log names --size.
"""
import re
import sys
from pathlib import Path

# a unit can die or be released between the state the helper read and its answer; more than this is a disagreement
REFUSED_SHARE = 0.05


def main(a):
    def opt(k):
        return a[a.index(k) + 1] if k in a else None
    match = Path(a[0])
    install, size, wdir = opt("--install"), opt("--size"), opt("--write-dir")
    text = (match / "infolog.txt").read_text(errors="replace")
    seats = sorted({int(t) for t in re.findall(r"apex: armynet t=(\d+) bridge on dir=", text)})
    fails = []

    def check(ok, what):
        print("%s  %s" % ("PASS" if ok else "FAIL", what))
        if not ok:
            fails.append(what)

    check(len(seats) > 0, "model seats in the game: %d" % len(seats))
    norm = (lambda s: s.replace("\\", "/").lower().rstrip("/"))
    for t in seats:
        live = re.search(r"armynet t=%d unit stats for (\d+) types from the live definitions" % t, text)
        check(live is not None, "t%d live E lines read (%s types)" % (t, live.group(1) if live else "none"))
        launches = re.findall(r"armynet t=%d launch started: (\S+)" % t, text)
        check(bool(launches), "t%d helper launched (%d launches)" % (t, len(launches)))
        if install and launches:
            check(all(norm(x).startswith(norm(install)) for x in launches),
                  "t%d launched from the install folder" % t)
        check(("armynet t=%d no armynet-launch.txt" % t) not in text, "t%d found its launch file" % t)
        st = re.findall(r"armynet t=%d f=(\d+) held=(\d+) applied=(\d+) lastOrders=(-?\d+)" % t, text)
        stale = [s for s in st if int(s[0]) > 1800 and int(s[3]) < int(s[0]) - 600]
        check(bool(st) and not stale, "t%d served at every status after minute 1 (%d statuses, %d with orders "
                                      "over 20 s old)" % (t, len(st), len(stale)))
        applied = int(st[-1][2]) if st else 0
        if st and applied == 0 and max(int(s[1]) for s in st) == 0:
            print("NOTE  t%d orders applied 0: the bridge held no unit at any status (its army was all types the "
                  "rules keep), not failed" % t)
        else:
            check(applied > 0, "t%d orders applied %d (last status f=%s)" % (t, applied, st[-1][0] if st else "-"))
        # the helper and the bridge disagreeing about who the model commands: orders naming a unit not held
        ref = re.findall(r"armynet t=%d f=\d+ .* refused=(\d+)" % t, text)
        if ref:
            refused = int(ref[-1])
            share = refused / max(1, refused + applied)
            print("%s  t%d orders to units the bridge does not hold %d (%.1f%% of %d; NOTE above %.0f%%, reported, never failed)" % (
                "NOTE" if share > REFUSED_SHARE else "INFO", t, refused, 100 * share, refused + applied, 100 * REFUSED_SHARE))
        # held 3 minutes or more and never ordered: the helper keeps a type the bridge holds (Fable 12-04, armsh/corsh/
        # corpt under the scout attribute); a library from before rc11 does not count it
        never = re.findall(r"armynet t=%d f=\d+ .* neverOrdered3m=(\d+)" % t, text)
        if never:
            worst = max(int(n) for n in never)
            names = re.findall(r"armynet t=%d f=\d+ never ordered, held 3 min or more:(.*)" % t, text)
            check(worst == 0, "t%d held units never ordered for 3 min: at most %d at a status%s"
                  % (t, worst, (" (" + names[-1].strip() + ")") if names else ""))
        else:
            print("INFO  t%d held units never ordered: not counted by this library" % t)
        cap = re.findall(r"armynet t=%d f=\d+ .* capOver=(\d+) capOverKept=(\d+) capOut=(\d+) capReleased=(\d+)" % t,
                         text)
        if cap:
            print("%s  t%d past the helper's 160-token cap: at most %d held and %d not held at a status, %d handed to "
                  "the rules army this game (reported, never failed)" % (
                      "NOTE" if int(cap[-1][3]) else "INFO", t, max(int(c[0]) for c in cap),
                      max(int(c[1]) for c in cap), int(cap[-1][3])))
        if size and wdir:
            logs = sorted(Path(wdir).rglob("armynet-t%d/serve*.log" % t))
            named = any(re.search(r"^model %s \(" % re.escape(size), p.read_text(errors="replace"), re.M) for p in logs)
            check(named, "t%d helper log names model %s" % (t, size))
    print("seat check: %s" % ("FAIL (%d)" % len(fails) if fails else "PASS"))
    return 1 if fails else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
