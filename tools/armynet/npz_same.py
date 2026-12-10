#!/usr/bin/env python3
"""Two builds of one dataset: every array the older one has must be equal in the newer (NaN equal to NaN); lists the
arrays only the newer one has.

    python tools/armynet/npz_same.py <old.npz> <new.npz>
"""
import sys

import numpy as np


def main(a):
    old, new = np.load(a[0]), np.load(a[1])
    bad = []
    for k in old.files:
        x, y = old[k], new[k] if k in new.files else None
        if y is None or x.shape != y.shape:
            bad.append(k)
        elif x.dtype.kind in "fc":
            if not np.array_equal(x, y, equal_nan=True):
                bad.append(k)
        elif not np.array_equal(x, y):
            bad.append(k)
    added = {k: new[k].shape for k in new.files if k not in old.files}
    print("%s  %d arrays compared, differing: %s; added: %s" % ("SAME" if not bad else "DIFF", len(old.files), bad,
                                                                 added))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
