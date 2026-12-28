"""Where each seat's metal went: spendsplit.py <infolog> [minute ...]"""
import re, sys
path = sys.argv[1]
mins = [int(x) for x in sys.argv[2:]] or [10, 16, 20, 26]
rows = {}
for line in open(path, errors="replace"):
    m = re.search(r"\[BARAI_STATS\] team=(\d+) ", line)
    if not m:
        continue
    f = lambda k: float(re.search(r"\b" + k + r"=([-\d.]+)", line).group(1)) if re.search(r"\b" + k + r"=([-\d.]+)", line) else 0.0
    rows[(int(m.group(1)), int(f("frame") / 1800))] = {k: f(k) for k in ("mBuiltReal", "mFactories", "mDefence", "mEco", "mArmy", "mBP", "mLostReal", "mKillReal", "mInc")}
teams = sorted({t for t, _ in rows})
for mn in mins:
    print("minute %d   built  | plants  def   eco  army    bp  (%% of built) | lost  killed" % mn)
    for t in teams:
        r = rows.get((t, mn))
        if not r or r["mBuiltReal"] <= 0:
            continue
        b = r["mBuiltReal"]
        print("  t%-2d %9.0f | %5.0f %5.0f %5.0f %5.0f %5.0f | %6.0f %6.0f" % (t, b, 100 * r["mFactories"] / b, 100 * r["mDefence"] / b, 100 * r["mEco"] / b,
                                                                         100 * r["mArmy"] / b, 100 * r["mBP"] / b, r["mLostReal"], r["mKillReal"]))
