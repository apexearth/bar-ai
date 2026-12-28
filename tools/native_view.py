#!/usr/bin/env python3
"""Named-array files shared with the native AI (native/src/arrays.h): a game view, network inputs, test cases.

    python tools/native_view.py <view.npz> <out.bla>     a game_view file as the native View
    python tools/native_view.py show <file.bla>          names, types and shapes

File: b"BLA1", then per array: u8 name length, name, u8 type (0 float32, 1 int64, 2 int32), u8 ndim, int64 dims, data.
"""
import json
import struct
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples  # noqa: E402

TYPES = {0: np.float32, 1: np.int64, 2: np.int32}
CODES = {np.dtype(np.float32): 0, np.dtype(np.int64): 1, np.dtype(np.int32): 2}


def save(path, arrays):
    path = Path(path)
    tmp = path.with_name(path.name + ".part")
    with open(tmp, "wb") as f:
        f.write(b"BLA1")
        for name, a in arrays.items():
            a = np.asarray(a)
            if a.dtype not in CODES:
                a = a.astype(np.int64 if np.issubdtype(a.dtype, np.integer) or a.dtype == bool else np.float32)
            nb = name.encode()
            f.write(struct.pack("<B", len(nb)) + nb + struct.pack("<BB", CODES[a.dtype], a.ndim))
            f.write(struct.pack("<%dq" % a.ndim, *a.shape))
            f.write(np.ascontiguousarray(a).astype(a.dtype.newbyteorder("<")).tobytes())
    tmp.replace(path)


def load(path):
    out = {}
    with open(path, "rb") as f:
        assert f.read(4) == b"BLA1", path
        while True:
            b = f.read(1)
            if not b:
                return out
            name = f.read(b[0]).decode()
            t, nd = struct.unpack("<BB", f.read(2))
            dims = struct.unpack("<%dq" % nd, f.read(8 * nd))
            dt = np.dtype(TYPES[t]).newbyteorder("<")
            n = int(np.prod(dims)) if nd else 1
            out[name] = np.frombuffer(f.read(n * dt.itemsize), dt).reshape(dims)


def view_arrays(npz_path):
    """A game_view file as the arrays native/src/arrays.cpp reads into a View."""
    z = np.load(npz_path)
    sf = examples.SENDERS / Path(npz_path).name
    chosen = examples.chosen_orders(z, snd=dict(np.load(sf)) if sf.exists() else None)     # fly/land as the player chose it (12-21 night)
    meta = json.loads(str(z["meta"]))
    teams = [[int(t), v["ally"], v.get("skill") or 0] for t, v in meta["teams"].items()]
    st = examples.full_stats(z["stats"], meta["stat_names"], meta)[0]
    lim = examples.move_limits(meta, st)
    gr = examples.ground.of(meta.get("map") or Path(npz_path).stem.split("_")[2])
    return {"size": np.array(meta["size"], np.float32),
            "wind": np.array(list(meta.get("wind", [0, 0])) + [meta.get("tidal", 0)], np.float32),
            "max_units": np.array([meta.get("max_units", 32000)], np.int64),
            "allies": np.array(meta["allies"], np.int64),
            "teams": np.array(teams, np.float32).reshape(-1, 3),
            "stats": examples.true_climb(st, lim).astype(np.float32), "limits": lim, "boxes": examples.boxes_of(npz_path, meta["size"]),
            **({} if gr is None else {"slope": gr.slope, "ground": gr.height}),
            "opts": z["opts"].astype(np.int64),
            "looks": examples.looks_like(meta, len(z["stats"])).astype(np.int64),
            "hstep": np.array([int(z["hstep"])], np.int64), "heights": z["heights"].astype(np.float32),
            "spots": z["spots"], "feats": z["feats"], "units": examples.unit_rows(z, chosen), "econ": z["econ"],
            "orders": chosen, "queues": z["queues"].astype(np.int64),
            "qitems": z["qitems"], "dead": z["dead"], "hits": examples.load_hits(z, npz_path).astype(np.float32),
            "ais": np.array([int(t) for t, v in meta["teams"].items() if v.get("ai")], np.int64),
            "repeats": z["orders"][(z["orders"][:, 4] == 115) & (z["orders"][:, 16] >= 1)][:, [0, 2, 8]].astype(np.float32),
            "fin": z["fin"][:, :2] if "fin" in z else np.zeros((0, 2), np.float32)}


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["show"]:
        for k, v in load(a[1]).items():
            print("%-10s %-8s %s" % (k, v.dtype, v.shape))
    elif len(a) == 2:
        save(a[1], view_arrays(a[0]))
    else:
        print(__doc__)
        raise SystemExit(1)
