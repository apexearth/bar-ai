"""Order churn of army units: how often, how far and how back-and-forth each unit is ordered.

    python tools/armynet/order_churn.py <match dir> [...] [--seats 0,1,2,3] [--sets FILE]
    python tools/armynet/order_churn.py --orders <orders.txt[.gz]> --defs FILE --sets FILE [--seats 8,9]
    python tools/armynet/order_churn.py --write-sets FILE          (on a machine with the game: dump the unit sets)

Which orders count, per unit, in time order:
  - a match dir: the bridge's order trace (apex_order_trace=1, `apex: ord` lines), units the bridge holds (task type 1,
    the player task), replacing orders (q=0) of kind move / fight / attack. `at=` is the unit's position at the order.
  - a recording (--orders): `C frame team uid defid cmdid mods x z params` lines (x z = the unit's position, params
    x,y,z,... the target), cmdid 10 move / 16 fight / 20 attack with at least three params (a point, not a unit),
    without `s` in mods (replacing, not queued), units of a ground army type (armed, mobile, builds nothing, does not
    fly). --defs maps defid to name, one "defid name" a line.
Groups: all units counted, the top tier (armed mobile units only the deepest plant of a commander's tree makes), each
top-tier type. Per order: reach = |target - unit position|. Between a unit's successive orders: gap (s), heading
change (degrees between the two unit-to-target bearings), achieved speed = distance the unit moved between the two
orders / gap (gaps under 30 s only). A flip: order i lands more than 800 from order i-1, and order i+1 lands within
300 of order i-1, with order i+1 at most 180 frames (6 s) after order i-1; counted on order i+1, per unit-hour, a
unit's hours running from its first counted order to its last. Medians throughout.
"""
import gzip, math, re, statistics, sys
from collections import defaultdict
from pathlib import Path

ORD = re.compile(r"apex: ord t=(\d+) u=(\d+) (\S+) f=(\d+) src=\S* kind=(\w+) to=(-?[\d.]+),(-?[\d.]+) .*?task=(-?\d+)/"
                 r".*? q=(\d+)(?: at=(-?[\d.]+),(-?[\d.]+))?")
KINDS = {"move", "fight", "attack"}
CMD = {10: "move", 16: "fight", 20: "attack"}


def write_sets(path):
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
    import bar_env, contract
    top = contract._top_tier()
    rows = []
    for f in sorted((bar_env.load().game_sdd / "units").rglob("*.lua")):
        t = f.read_text(encoding="utf-8", errors="replace").lower()
        n = f.stem.lower()
        sp = re.search(r"\bspeed\s*=\s*([\d.]+)", t)
        fly = re.search(r"\bcanfly\s*=\s*true", t)
        if sp and float(sp[1]) > 0 and "weapondefs" in t and "buildoptions" not in t and not fly:
            rows.append("ground " + n)
    rows += ["top " + n for n in sorted(top)]
    Path(path).write_text("\n".join(rows) + "\n")
    print("wrote", path, len(rows))


def read_sets(path):
    top, ground = set(), set()
    for ln in open(path):
        a = ln.split()
        if len(a) == 2:
            (top if a[0] == "top" else ground).add(a[1])
    return top, ground


def read_trace(match, seats):
    by_unit = defaultdict(list)
    with open(Path(match) / "infolog.txt", "rb") as fh:
        for raw in fh:
            if b"apex: ord " not in raw:
                continue
            m = ORD.search(raw.decode("utf-8", "replace"))
            if not m or m.group(10) is None:
                continue
            t, u, name, f, kind, tx, tz, task, q, ax, az = m.groups()
            if seats is not None and int(t) not in seats:
                continue
            if task != "1" or q != "0" or kind not in KINDS:
                continue
            by_unit[(match, int(u))].append((int(f), name, float(tx), float(tz), float(ax), float(az)))
    return by_unit


def read_orders(path, defs, ground, seats):
    by_unit = defaultdict(list)
    op = gzip.open if str(path).endswith(".gz") else open
    with op(path, "rt", errors="replace") as fh:
        for ln in fh:
            if not ln.startswith("C "):
                continue
            a = ln.rstrip("\n").split(" ")
            if len(a) < 10:
                continue
            f, team, uid, defid, cmd, mods, ux, uz, params = a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9]
            try:
                cmd = int(cmd)
            except ValueError:
                continue
            if cmd not in CMD or "s" in mods:
                continue
            if seats is not None and int(team) not in seats:
                continue
            name = defs.get(int(defid))
            if name not in ground:
                continue
            p = params.split(",")
            if len(p) < 3:
                continue
            by_unit[(str(path), int(uid))].append((int(f), name, float(p[0]), float(p[2]), float(ux), float(uz)))
    return by_unit


def stats(units, top):
    groups = defaultdict(lambda: defaultdict(list))
    frames = defaultdict(int)
    for key, rows in units.items():
        rows.sort()
        name = rows[0][1]
        gs = ["all counted"] + (["top tier", name] if name in top else [])
        frames_u = rows[-1][0] - rows[0][0]
        for g in gs:
            frames[g] += frames_u
        for i, (f, _, tx, tz, ax, az) in enumerate(rows):
            reach = math.hypot(tx - ax, tz - az)
            for g in gs:
                groups[g]["n"].append(1)
                groups[g]["reach"].append(reach)
            if i == 0:
                continue
            pf, _, ptx, ptz, pax, paz = rows[i - 1]
            gap = (f - pf) / 30.0
            if gap <= 0:
                continue
            h0 = math.atan2(ptz - paz, ptx - pax)
            h1 = math.atan2(tz - az, tx - ax)
            dh = abs((math.degrees(h1 - h0) + 180) % 360 - 180)
            spd = math.hypot(ax - pax, az - paz) / gap
            flip = 0
            if i >= 2:
                qf, _, qtx, qtz, _, _ = rows[i - 2]
                if f - qf <= 180 and math.hypot(ptx - qtx, ptz - qtz) > 800 and math.hypot(tx - qtx, tz - qtz) < 300:
                    flip = 1
            for g in gs:
                groups[g]["gap"].append(gap)
                groups[g]["dh"].append(dh)
                if gap < 30:
                    groups[g]["spd"].append(spd)
                groups[g]["flip"].append(flip)
    out = []
    for g, d in groups.items():
        hours = frames[g] / 30.0 / 3600.0
        med = lambda k: statistics.median(d[k]) if d[k] else float("nan")
        out.append((g, len(d["n"]), med("gap"), med("reach"), med("dh"), med("spd"),
                    sum(d["flip"]) / hours if hours > 0 else float("nan")))
    order = {"all counted": 0, "top tier": 1}
    out.sort(key=lambda r: (order.get(r[0], 2), -r[1]))
    return out


def opt(argv, name, default=None):
    if name in argv:
        i = argv.index(name)
        v = argv[i + 1]
        del argv[i:i + 2]
        return v
    return default


def main(argv):
    argv = list(argv)
    ws = opt(argv, "--write-sets")
    if ws:
        write_sets(ws)
        return
    seats = opt(argv, "--seats")
    seats = {int(x) for x in seats.split(",")} if seats else None
    sets_p, orders_p, defs_p = opt(argv, "--sets"), opt(argv, "--orders"), opt(argv, "--defs")
    if sets_p:
        top, ground = read_sets(sets_p)
    else:
        sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
        import contract
        top, ground = contract._top_tier(), set()
    units = {}
    if orders_p:
        defs = {}
        for ln in open(defs_p):
            a = ln.split()
            if len(a) >= 2:
                defs[int(a[0])] = a[1]
        units.update(read_orders(orders_p, defs, ground, seats))
    for m in argv:
        units.update(read_trace(m, seats))
    print("%-16s %7s %7s %7s %8s %8s %11s" % ("group", "orders", "gap s", "reach", "turn deg", "speed", "flips/u-h"))
    for g, n, gap, reach, dh, spd, fl in stats(units, top):
        print("%-16s %7d %7.2f %7.0f %8.0f %8.1f %11.1f" % (g, n, gap, reach, dh, spd, fl))


if __name__ == "__main__":
    main(sys.argv[1:])
