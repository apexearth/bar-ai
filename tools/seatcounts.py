"""Per-seat table from [BARAI_STATS] lines: teamcounts.py <infolog> [minute ...]  (default 10 20 26); every team in the log."""
import re, sys
path = sys.argv[1]
mins = [int(x) for x in sys.argv[2:]] or [10, 20, 26]
rows = {}
for line in open(path, errors="replace"):
    m = re.search(r"\[BARAI_STATS\] team=(\d+) ", line)
    if not m:
        continue
    t = int(m.group(1))
    f = lambda k: float(re.search(r"\b" + k + r"=([-\d.]+)", line).group(1)) if re.search(r"\b" + k + r"=([-\d.]+)", line) else 0.0
    mn = int(f("frame") / 1800)
    uc = re.search(r"unitCount=(\S+)", line)
    cnt = dict((kv.split(":")[0], int(kv.split(":")[1])) for kv in uc.group(1).split(",") if ":" in kv) if uc else {}
    rows[(t, mn)] = (f("mInc"), f("eInc"), cnt)
teams = sorted({t for t, _ in rows})


def cls(c):
    g = lambda *ks: sum(v for k, v in c.items() if any(k.endswith(s) or k == s for s in ks))
    sub = lambda s: sum(v for k, v in c.items() if s in k)
    lab = sum(v for k, v in c.items() if re.fullmatch(r"(arm|cor|leg)(lab|vp|ap|hp|fhp|sy|alab|avp|aap|asy|shltx|gant|shltxuw|amsub)", k))
    con = sum(v for k, v in c.items() if re.fullmatch(r"(arm|cor|leg)(ck|cv|ca|ack|acv|aca|beaver|muskrat|cs|acsub|ch|fark|consul|fast)", k))
    return dict(mex=g("mex"), moho=sub("moho"), wind=g("wind"), sol=g("solar"), adv=g("advsol"), fus=g("fus") - g("afus") - g("ckfus"), afus=g("afus"),
                conv=g("makr") - g("mmkr"), aconv=g("mmkr"), nano=sub("nanotc"), lab=lab, con=con,
                anti=sum(v for k, v in c.items() if k in ("armamd", "corfmd", "armscab", "cormabm", "legabm")),
                llt=sum(v for k, v in c.items() if re.fullmatch(r"(arm|cor|leg)(llt|beamer|hllt|hlt|pb|vipe|guard|punisher|amb|toast|anni|doom|rl|ferret|madsam|flak|mercury|screamer|circ|rad)", k)))


keys = ["mex", "moho", "wind", "sol", "adv", "fus", "afus", "conv", "aconv", "nano", "lab", "con", "anti", "llt"]
for mn in mins:
    print("minute %d" % mn)
    print("team  metal/s energy/s units | " + " ".join("%5s" % k for k in keys))
    for t in teams:
        r = rows.get((t, mn))
        if not r:
            continue
        c = cls(r[2])
        print("%4d %8.0f %8.0f %5d | " % (t, r[0], r[1], sum(r[2].values())) + " ".join("%5d" % c[k] for k in keys))
