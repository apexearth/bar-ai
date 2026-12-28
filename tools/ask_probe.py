#!/usr/bin/env python3
"""The model's chance of an order at the first asks of a game, on the replay it learned and on its own test game
(12-22): wrong on the replay = not learned yet; right there and wrong in its game = the game shows it something else.
The inputs of the two at the very first ask are then compared, token kind by kind.

    python tools/ask_probe.py <model.pt> <reference view.npz> [<test game view.npz>] [--seconds 6]"""
import sys
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import examples as ex  # noqa: E402
import opening_net as on  # noqa: E402


def probe(net, g, team, until):
    orders = g.orders[g.orders[:, 1] == team, 0]
    rows = []
    for f, n in [a for a in on.Stream.asks(g.decisions(team, until), until)][:24]:
        item = g.example(team, f, None, n)
        with torch.no_grad():
            p = float(torch.sigmoid(net(on.collate([item], ctx=net.ctx))["act"].float())[0])
        rows.append("%d:%d%s%.2f" % (f, n, "+" if item[3][0]["act"] else "-", p))
    print("  team %d (frame:orders before, + an order follows / - none, chance): %s" % (team, "  ".join(rows)))
    return g.example(team, 10, None, int(np.searchsorted(orders, 10)) and 0)


def main(model, views, seconds):
    torch.set_num_threads(4)
    net = on.load_net(model, "cpu")
    first = []
    for v in views:
        g = ex.Game(v)
        print(Path(v).name)
        first.append({t: probe(net, g, t, int(seconds * ex.FPS)) for t in g.players()})
    if len(first) < 2:
        return
    for t in first[0]:
        a, b = first[0][t], first[1].get(t)
        if b is None:
            continue
        print("first ask, team %d: replay against test game" % t)
        d = np.abs(a[2] - b[2])
        print("  scene: columns that differ %s" % [(int(i), round(float(a[2][i]), 3), round(float(b[2][i]), 3))
                                                  for i in np.nonzero(d > 1e-3)[0]])
        for k, name in enumerate(ex.KINDS):
            x, y = a[0][a[0][:, k] > 0], b[0][b[0][:, k] > 0]
            line = "  %-9s %d against %d tokens" % (name, len(x), len(y))
            if len(x) == len(y) and len(x):
                m = np.abs(x - y).max(0)
                line += "; columns that differ %s" % [(int(i), round(float(m[i]), 3)) for i in np.nonzero(m > 1e-3)[0]][:12]
            print(line)


if __name__ == "__main__":
    a = sys.argv[1:]
    s = float(a[a.index("--seconds") + 1]) if "--seconds" in a else 6
    main(a[0], [x for x in a[1:] if x.endswith(".npz")], s)
