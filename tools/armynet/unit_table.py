#!/usr/bin/env python3
"""The per-unit-type numbers serve.py derives from a D line's name (unitstats d_line and vector, movement, income,
the economy-building name match), written once as text for the native helper (todo/army-model-native-helper.md), so
it reads one table instead of defs.json and three Python modules. Values are Python's floats in repr, which the
helper parses as doubles and narrows to float32 as numpy does.

    python tools/armynet/unit_table.py <out.txt> [--names <armynet_static.txt> ...]

Rows: `U <name> <eco_match> <d_line x9> <movement x5> <income> <stats x STAT_F>`, every unit in ARMYNET_DEFS plus
any names from the given static files; one `*` row for a name not listed (unknown unit: zeros, movement's default).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from data import unit_stats  # noqa: E402
from economy import _data as _income_data, income  # noqa: E402
from movement import _data as _movement_data, movement  # noqa: E402
from replay_dataset import ECO  # noqa: E402
from unitstats import STAT_F  # noqa: E402


def row(name, st):
    vals = [float(bool(ECO.search(name)))] + [float(v) for v in st.d_line(name)] + [float(v) for v in movement(name)] \
        + [float(income(name))] + [float(v) for v in st.vector(name)]
    return "U %s %s\n" % (name, " ".join(repr(v) for v in vals))


def main(a):
    out = Path(a[0])
    st = unit_stats()
    # every name any of serve's per-name sources knows (movement.json and economy.json hold types defs.json may not)
    names = set(st.units) | set(_movement_data()["units"]) | set(_income_data())
    if "--names" in a:
        for p in a[a.index("--names") + 1:]:
            names |= {ln.split()[2] for ln in open(p, encoding="utf-8", errors="replace") if ln.startswith("D ")}
    with open(out, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("# unit_table STAT_F %d\n" % STAT_F)
        for n in sorted(names):
            fh.write(row(n, st))
        fh.write(row("*", st))
    print("%d unit types -> %s" % (len(names), out))


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
