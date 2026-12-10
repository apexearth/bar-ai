#!/usr/bin/env python3
"""Run a serve module unchanged and record, per decision, what the native helper must reproduce (Fable 12-02,
todo/army-model-native-helper.md): Game.live's arguments (the units array after the history store, the model's past
orders and task starts, hits, absence marks), every model call's inputs and outputs, and every random draw the serve
makes (kind, size, values) in order. One file per decision, <dump>/dec-<frame>.bin, plus <dump>/static.bin from the
first decision; the format is read_bin below (and cpp/armynet/binio.h).

    python tools/armynet/serve_dump.py --serve <serve module .py> --dump <dir> <that module's arguments>
        [--every N: the arrays every Nth decision only, the draws always (a long fixture)]

serve_replay.py runs it in place of serve_rate.py with --dump <dir>.
"""
import importlib.util
import struct
import sys
from pathlib import Path

import numpy as np

CODES = {np.dtype(np.float32): b"f", np.dtype(np.float64): b"d", np.dtype(np.int64): b"q", np.dtype(bool): b"b"}
DTYPES = {v: k for k, v in CODES.items()}


def write_bin(path, items):
    """items: (name, array) pairs; arrays are cast to float32/float64/int64/bool by kind."""
    with open(path, "wb") as fh:
        fh.write(b"ARR1")
        for name, a in items:
            a = np.asarray(a)
            if a.dtype not in CODES:
                a = a.astype(np.int64 if a.dtype.kind in "iu" else np.float64)
            a = np.ascontiguousarray(a)
            nb = name.encode()
            fh.write(struct.pack("<I", len(nb)) + nb + CODES[a.dtype] + struct.pack("<I", a.ndim))
            fh.write(struct.pack("<%dq" % a.ndim, *a.shape))
            fh.write(a.tobytes())


def read_bin(path):
    """[(name, array)] in file order (names repeat: one entry per model call or draw)."""
    out = []
    b = Path(path).read_bytes()
    assert b[:4] == b"ARR1"
    i = 4
    while i < len(b):
        n = struct.unpack_from("<I", b, i)[0]
        i += 4
        name = b[i:i + n].decode()
        i += n
        dt = DTYPES[b[i:i + 1]]
        nd = struct.unpack_from("<I", b, i + 1)[0]
        i += 5
        shape = struct.unpack_from("<%dq" % nd, b, i)
        i += 8 * nd
        cnt = int(np.prod(shape)) if nd else 1
        a = np.frombuffer(b, dt, cnt, i).reshape(shape)
        i += cnt * dt.itemsize
        out.append((name, a))
    return out


class TapedRng:
    """numpy's Generator, each draw recorded: ('draw:<kind>', the values as drawn)."""

    def __init__(self, g, tape):
        self.g, self.tape = g, tape

    def _rec(self, kind, v):
        self.tape.append(("draw:" + kind, np.asarray(v, np.int64 if kind == "integers" else np.float64)))
        return v

    def random(self, *a, **kw):
        return self._rec("random", self.g.random(*a, **kw))

    def integers(self, *a, **kw):
        return self._rec("integers", self.g.integers(*a, **kw))

    def normal(self, *a, **kw):
        return self._rec("normal", self.g.normal(*a, **kw))

    def choice(self, *a, **kw):
        return self._rec("choice", self.g.choice(*a, **kw))

    def __getattr__(self, k):
        raise AttributeError("serve_dump: an untaped draw %s" % k)


def main(a):
    src = Path(a[a.index("--serve") + 1]).resolve()
    dump = Path(a[a.index("--dump") + 1])
    dump.mkdir(parents=True, exist_ok=True)
    every = int(a[a.index("--every") + 1]) if "--every" in a else 1
    drop = {i for i, x in enumerate(a) if x in ("--serve", "--dump", "--every")}
    rest = [x for i, x in enumerate(a) if i not in drop and i - 1 not in drop]
    sys.path.insert(0, str(src.parent))
    spec = importlib.util.spec_from_file_location(src.stem, src)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)

    cur = {"frame": None, "items": [], "static": False, "n": 0}

    def flush():
        if cur["frame"] is not None and cur["items"]:
            if cur["n"] % every:
                cur["items"] = [x for x in cur["items"] if x[0].startswith("draw:")]
            cur["n"] += 1
            write_bin(dump / ("dec-%07d.bin" % cur["frame"]), cur["items"])
        cur["items"] = []

    inner = mod.read_state

    def read_state(d, last):
        frame, rows = inner(d, last)
        if frame is not None:
            flush()
            cur["frame"] = frame
        return frame, rows

    mod.read_state = read_state

    live = mod.Game.live.__func__

    def live_rec(cls, units, defs, mapxz, allies, teams, spots, heights, orders=None, task_starts=None, hits=None,
                 names=None, absent=None, losses=None):
        if not cur["static"]:
            write_bin(dump / "static.bin", [("defs", defs), ("mapxz", np.array(mapxz, np.int64)),
                                            ("allies", np.array(allies, np.int64)), ("teams", teams),
                                            ("spots", spots), ("heights", heights)])
            cur["static"] = True
        ab = sorted((absent or {}).items())
        cur["items"] += [("live:units", units),
                         ("live:orders", orders if orders is not None else np.zeros((0, 11))),
                         ("live:starts", task_starts if task_starts is not None else np.zeros((0, 5))),
                         ("live:hits", hits if hits is not None else np.zeros((0, 4), np.float32)),
                         ("live:absent", np.array([list(k) + [v] for k, v in ab], np.int64).reshape(-1, 5))]
        return live(cls, units, defs, mapxz, allies, teams, spots, heights, orders=orders, task_starts=task_starts,
                    hits=hits, names=names, absent=absent, losses=losses)

    mod.Game.live = classmethod(live_rec)

    load = mod.netrun.load

    class Rec:
        def __init__(self, net):
            self.net = net

        def __getattr__(self, k):
            return getattr(self.net, k)

        def step(self, b):
            o = self.net.step(b)
            cur["items"].extend([("step:in:" + k, b[k]) for k in mod.netrun.MAIN_IN])
            cur["items"].extend([("step:out:" + k, v) for k, v in o.items()])
            return o

        def forces(self, h, u64, force):
            o = self.net.forces(h, u64, force)
            cur["items"].append(("forces:in:force", force))
            cur["items"].extend([("forces:out:" + k, v) for k, v in o.items()])
            return o

        def offset_at(self, h, u64, cell):
            o = self.net.offset_at(h, u64, cell)
            cur["items"] += [("offset:in:cell", cell), ("offset:out", o)]
            return o

    mod.netrun.load = lambda *x, **kw: Rec(load(*x, **kw))

    real_rng = np.random.default_rng

    class Tape(list):
        def append(self, x):
            cur["items"].append(x)

    mod.np.random.default_rng = lambda *x, **kw: TapedRng(real_rng(*x, **kw), Tape())
    try:
        return mod.main(rest)
    finally:
        flush()


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
