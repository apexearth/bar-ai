"""The squad trial: flip-flopping. From the squad-net lines (one an answer, about 5 s apart a squad): how often a squad's target moves over 1000, and how often it
goes back within 30 s to within 600 of one it had left (A, B, A). What was carried out, beside what BARb alone would have chosen at the same moments.
Also the walk itself: legs of 300 or more where the squad turns by over 120 degrees, a minute.
    python tools/squad_flip.py <game folder> ..."""
import math, re, sys   # noqa: E401
from collections import defaultdict
from pathlib import Path
P = re.compile(r"squad-net t=\d+ f=(\d+) seen=(\d+) lead=(\S+) id=(\d+) n=(\d+) pow=\S+ at=(\S+) own=(\S+) net=(\S+) how=(\w+)")
xy = lambda s: tuple(map(float, s.split(",")))      # noqa: E731
D = lambda a, b: math.hypot(a[0] - b[0], a[1] - b[1])     # noqa: E731
T = defaultdict(float)
for d in map(Path, sys.argv[1:]):
    text = "".join(p.read_text("utf-8", errors="replace") for p in [d / "wd/infolog.txt", *sorted((d / "wd").rglob("apex-t*.log"))])
    by = defaultdict(list)
    for m in sorted({m.group(0): m for m in P.finditer(text)}.values(), key=lambda m: int(m[1])): by[m[4]].append(m)
    c = defaultdict(float)
    for S in by.values():
        for a, b in zip(S, S[1:]):
            if (dt := (int(b[1]) - int(a[1])) / 1800) <= .25: c["min"] += dt
        for w, k in (("did", 8), ("barb", 7)):
            Q = [(int(m[1]), xy(m[k])) for m in S if xy(m[k])[0] >= 0]
            for i in range(1, len(Q)):
                if Q[i][0] - Q[i - 1][0] > 450 or D(Q[i][1], Q[i - 1][1]) <= 1000: continue
                c[w + "_move"] += 1
                c[w + "_back"] += any(Q[i][0] - f < 900 and D(p, Q[i][1]) < 600 for f, p in Q[:i - 1])
        legs, last = [], xy(S[0][6])
        for m in S[1:]:
            q = xy(m[6])
            if D(q, last) >= 300: legs.append(math.atan2(q[1] - last[1], q[0] - last[0])); last = q
        c["turn"] += sum(abs((y - x + math.pi) % (2 * math.pi) - math.pi) > 2 * math.pi / 3 for x, y in zip(legs, legs[1:]))
    for k, v in c.items(): T[k] += v
n = max(T["min"], 1e-9)
print("%d games, %.0f squad-minutes | a squad a minute: target moved %.2f (BARb alone %.2f), went back to one it had left %.2f (BARb alone %.2f), turned round on the walk %.2f"
      % (len(sys.argv) - 1, n, T["did_move"] / n, T["barb_move"] / n, T["did_back"] / n, T["barb_back"] / n, T["turn"] / n))
