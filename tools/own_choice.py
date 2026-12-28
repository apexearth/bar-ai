#!/usr/bin/env python3
"""In one of our own games: the chance the network gave each kind of building at its builders' building orders, against how often it was drawn; by five minutes.
For what it never builds: is the chance low there, or is it lost between the choice and the building?

    python tools/own_choice.py <run folder> <checkpoint> <view.npz> <seat,seat> [orders a seat, 150]"""
import os
import sys

import numpy as np

os.environ["CUDA_VISIBLE_DEVICES"] = ""
D, ck, view, seats = sys.argv[1:5]
sys.path.insert(0, D + "/frozen/tools")
import torch  # noqa: E402
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402

torch.set_num_threads(3)
NAMES = ("extractor", "adv extractor", "converter", "energy", "lab", "nano", "turret", "other", "adv lab")
c = ex.STAT_NAMES.index
net, g = on.load_net("%s/%s.pt" % (D, ck), "cpu").eval(), ex.Game(view)
mx, fac = g.raw[:, c("metal_extract")], g.raw[:, c("factory")] > 0
top = mx[mx > 0].min() * 1.5
cons = {d for d, op in g.opts.items() if g.raw[int(d), c("speed")] > 0 and any(mx[int(x)] > top for x in op)}
adv = {d for d in range(len(mx)) if fac[d] and cons & {int(x) for x in g.opts.get(d, [])}}
sort = lambda d: 8 if d in adv else 1 if mx[d] > top else 0 if mx[d] > 0 else {1: 2, 2: 3, 0: 4, 4: 5, 6: 6}.get(int(g.sort_of(d)), 7)      # noqa: E731
rows = []
for t in map(int, seats.split(",")):
    o = [d for d in g.decisions(t, 1 << 30) if d[1] is not None and d[1][0, 4] < 0 and d[1][0, 16] >= 3 and not fac[int(d[1][0, 3])]]
    print("seat %d: %d building orders, by a builder able to make an advanced lab %d, advanced labs ordered %d" % (
        t, len(o), sum(bool(adv & {int(x) for x in g.opts.get(int(d[1][0, 3]), [])}) for d in o), sum(int(-d[1][0, 4]) in adv for d in o)))
    o = [o[i] for i in np.sort(np.random.default_rng(1).permutation(len(o))[:int(sys.argv[5]) if len(sys.argv) > 5 else 150])]
    for z in range(0, len(o), 8):
        b = on.collate([g.example(t, *q) for q in o[z:z + 8]], ctx=False)
        b = {k: v.float() if torch.is_tensor(v) and v.dtype == torch.float16 else v for k, v in b.items()}
        with torch.no_grad():
            w = net(b)["what"].float()
        for y, q in enumerate(o[z:z + 8]):
            op, s = g.opts.get(int(q[1][0, 3]), [])[:ex.MAX_OPT], np.zeros(len(NAMES) * 2)
            for d, x in zip(op, torch.softmax(w[y, :len(op)], 0).numpy()):
                s[sort(int(d))] += x
            s[len(NAMES) + sort(int(-q[1][0, 4]))] = 1
            rows.append((q[0] / 1800, *s))
R, n = np.array(rows), len(NAMES)
for a, z in ((0, 5), (5, 10), (10, 15), (15, 60)):
    q = R[(R[:, 0] >= a) & (R[:, 0] < z)]
    if len(q):
        print("minute %d-%d, %d orders: " % (a, z, len(q)) + ", ".join("%s %.1f%% (did %.1f%%)" % (NAMES[j], 100 * q[:, 1 + j].mean(), 100 * q[:, 1 + n + j].mean()) for j in range(n)))
