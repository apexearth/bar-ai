"""The squad trial: does a squad go where the network sent it? From the squad-net lines (one an answer, about every 5 s a squad).
    python tools/squad_obey.py <game folder> ...
first choice taken: the network's likeliest place passed BARb's strength and safety checks. toward: at the squad's next line (3-15 s later, same leader) it is
nearer the place by at least 100, of those over 600 away; toward BARb's: the same for BARb's own pick where the two are over 1000 apart.
changed: the next answer's place is over 1000 from this one."""
import re, sys   # noqa: E401
from collections import defaultdict
from pathlib import Path
P = re.compile(r"squad-net t=\d+ f=(\d+) seen=(\d+) lead=(\S+) id=(\d+) n=(\d+) pow=\S+ at=(\S+) own=(\S+) net=(\S+) how=(\w+) rank=(-?\d+)")
xy = lambda s: tuple(map(float, s.split(",")))      # noqa: E731
D = lambda a, b: ((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2) ** .5     # noqa: E731
pc = lambda a, b: "%d%% of %d" % (100 * a / max(b, 1), b)            # noqa: E731
for d in map(Path, sys.argv[1:]):
    text = "".join(p.read_text("utf-8", errors="replace") for p in [d / "wd/infolog.txt", *sorted((d / "wd").rglob("apex-t*.log"))])
    L = sorted({m.group(0): m for m in P.finditer(text)}.values(), key=lambda m: int(m[1]))
    by = defaultdict(list)
    for m in L: by[m[4]].append(m)
    c = defaultdict(int)
    for S in by.values():
        for a, b in zip(S, S[1:]):
            dt = (int(b[1]) - int(a[1])) / 30
            if not 3 <= dt <= 15 or a[9] == "none": continue
            p, q, net, own = xy(a[6]), xy(b[6]), xy(a[8]), xy(a[7])
            c["pairs"] += 1; c["changed"] += D(net, xy(b[8])) > 1000
            if D(p, net) > 600:
                for k in ("all", a[9]):
                    c[k] += 1; c[k + "+"] += D(q, net) < D(p, net) - 100; c[k + "0"] += D(p, q) < 100
                if own[0] >= 0 and D(own, net) > 1000:
                    c["dif"] += 1; c["dif_net"] += D(q, net) < D(p, net) - 100; c["dif_own"] += D(q, own) < D(p, own) - 100 and D(q, net) >= D(p, net) - 100
    n = len(L); print("   sent to within 600 of where it already is:", pc(sum(m[9] != "none" and D(xy(m[6]), xy(m[8])) <= 600 for m in L), n), "| BARb's own pick that near:", pc(sum(xy(m[7])[0] >= 0 and D(xy(m[6]), xy(m[7])) <= 600 for m in L), sum(xy(m[7])[0] >= 0 for m in L)))
    print(d.name, "answers", n, "| first choice taken", pc(sum(m[10] == "0" and m[9] != "none" for m in L), n), "| within the first three", pc(sum(int(m[10]) < 3 and m[9] != "none" for m in L), n))
    for k, w in (("all", "sent over 600 away"), ("fight", "  to a fight"), ("go", "  to a place")):
        print("   %s: %d; nearer %s, stood still %s" % (w, c[k], pc(c[k + "+"], c[k]), pc(c[k + "0"], c[k])))
    print("   where BARb wanted another place: went ours %s, BARb's instead %s | the network changed its mind by the next answer %s" % (pc(c["dif_net"], c["dif"]), pc(c["dif_own"], c["dif"]), pc(c["changed"], c["pairs"])))
    press = re.findall(r"atk-press t=0 .*?why=(\w+)", text)
    print("   press lines (one a squad per 30 s):", {k: press.count(k) for k in set(press)}, "| squads led in all (AttackTask) by the network:", len(by))
