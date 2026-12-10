#!/usr/bin/env python3
"""A served model answering every Nth state (Fable 12-02: does G2 lose strength at 1.5 answers a second instead of
3?). Runs a serve module unchanged, with its read_state wrapped: a state less than N decision steps after the last
answered one is left unanswered, so the module reads it as a longer gap and scales each unit's order chance by it
(the same orders per second, half the decisions and half the CPU at N=2).

    python tools/armynet/serve_rate.py --serve <serve module .py> --every 2 <that module's arguments>

--every 1 answers every state as the module does; either way the model's own time per decision is logged.
"""
import importlib.util
import time
import sys
from pathlib import Path


def main(a):
    src = Path(a[a.index("--serve") + 1]).resolve()
    every = int(a[a.index("--every") + 1])
    drop = {i for i, x in enumerate(a) if x in ("--every", "--serve")}
    rest = [x for i, x in enumerate(a) if i not in drop and i - 1 not in drop]
    sys.path.insert(0, str(src.parent))
    spec = importlib.util.spec_from_file_location(src.stem, src)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    inner = mod.read_state
    step = mod.STEP

    def read_state(d, last):
        frame, rows = inner(d, last)
        if frame is not None and last >= 0 and frame < last + every * step:
            return None, None
        return frame, rows

    # the model's own time per decision (Fable 12-02: how much of serve's compute is Python, which a smaller model
    # does not shrink); serve's 'compute mean' less this is the rest
    spent = {"step": 0.0, "forces": 0.0, "offset_at": 0.0, "n": 0}
    load = mod.netrun.load

    class Timed:
        def __init__(self, net):
            self.net = net

        def __getattr__(self, k):
            f = getattr(self.net, k)
            if k not in ("step", "forces", "offset_at"):
                return f

            def timed(*x, **kw):
                t0 = time.perf_counter()
                try:
                    return f(*x, **kw)
                finally:
                    spent[k] += time.perf_counter() - t0
            return timed

    mod.netrun.load = lambda *x, **kw: Timed(load(*x, **kw))

    def read_state(d, last):
        frame, rows = inner(d, last)
        if frame is not None and last >= 0 and frame < last + every * step:
            return None, None
        if frame is not None:
            spent["n"] += 1
            if spent["n"] % 180 == 0:
                print("serve_rate model time over %d decisions: %.1f ms a decision (step %.1f, forces %.1f, offset %.1f)"
                      % (spent["n"], 1000 * (spent["step"] + spent["forces"] + spent["offset_at"]) / spent["n"],
                         1000 * spent["step"] / spent["n"], 1000 * spent["forces"] / spent["n"],
                         1000 * spent["offset_at"] / spent["n"]), flush=True)
        return frame, rows

    mod.read_state = read_state
    print("serve_rate: %s answering every %d states" % (src.name, every), flush=True)
    return mod.main(rest)


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
