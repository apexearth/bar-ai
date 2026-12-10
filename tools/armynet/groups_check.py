#!/usr/bin/env python3
"""tasks.groups_at's rules, checked on made-up armies (runtime/armynet/group-model-design.md); prints PASS/FAIL and the
time at 2,000 units.

    python tools/armynet/groups_check.py
"""
import sys
import time

import numpy as np

from tasks import blocks_at, groups_at

fails = []


def check(ok, what):
    print("%s  %s" % ("PASS" if ok else "FAIL", what))
    if not ok:
        fails.append(what)


def canon(g, uid):
    """The partition as sets of unit ids, so two runs can be compared whatever the input order."""
    return sorted(sorted(uid[g == k].tolist()) for k in range(g.max() + 1))


# a batch of bots and tanks, and a free ball of bots and tanks 3,000 away
task = np.array([7, 7, 7, 7, -1, -1, -1])
x = np.array([100, 120, 140, 160, 3100, 3120, 3140.0])
z = np.zeros(7)
mc = np.array([0, 0, 1, 1, 0, 1, 1])
uid = np.array([10, 11, 12, 13, 20, 21, 22])
g, joint, cls = groups_at(task, x, z, mc, uid)
check(len(joint) == 4, "a mixed batch and a mixed ball make 4 class groups (%d)" % len(joint))
check(joint[g[0]] == joint[g[2]] and g[0] != g[2], "the batch's bots and tanks: two groups, one joint id")
check(joint[g[4]] == joint[g[5]] and g[4] != g[5], "the free ball's bots and tanks: two groups, one joint id")
check(joint[g[0]] != joint[g[4]], "the batch and the ball are different joint groups")

# the cap: 300 lone bots far apart and 10 hovers
rng = np.random.default_rng(1)
n = 310
x = rng.uniform(0, 12000, n)
z = rng.uniform(0, 12000, n)
mc = np.r_[np.zeros(300, int), np.full(10, 2)]
uid = rng.permutation(10000)[:n]
task = np.full(n, -1)
g, joint, cls = groups_at(task, x, z, mc, uid, cap=96)
check(len(joint) <= 96 and (g >= 0).all(), "310 lone units capped to %d groups, every unit in one" % len(joint))
check(all(len(set(mc[g == k].tolist())) == 1 for k in range(len(joint))), "no group mixes classes after merging")
check(sum(1 for c in cls if c == 2) >= 1, "the hovers keep their own group(s)")

# the same army given in another order makes the same groups
p = rng.permutation(n)
g2, joint2, cls2 = groups_at(task[p], x[p], z[p], mc[p], uid[p], cap=96)
check(canon(g, uid) == canon(g2, uid[p]), "input order does not change the groups")



def slow_merge(task, x, z, mc, uid, cap):
    """The merge rule written plainly (every pair, every step), to check the fast one against."""
    g0, joint0, cls0 = groups_at(task, x, z, mc, uid, cap=10 ** 9)
    groups = [[int(joint0[k]), int(cls0[k]), sorted(np.nonzero(g0 == k)[0].tolist(), key=lambda j: uid[j])]
              for k in range(len(joint0))]
    while len(groups) > cap:
        cent = [(x[g[2]].mean(), z[g[2]].mean()) for g in groups]
        best = None
        for a in range(len(groups)):
            for b in range(a + 1, len(groups)):
                if groups[a][1] != groups[b][1]:
                    continue
                d = (cent[a][0] - cent[b][0]) ** 2 + (cent[a][1] - cent[b][1]) ** 2
                key = (d, len(groups[a][2]) + len(groups[b][2]), a, b)
                if best is None or key < best:
                    best = key
        if best is None:
            break
        a, b = best[2], best[3]
        big = a if len(groups[a][2]) >= len(groups[b][2]) else b
        groups[a] = [groups[big][0], groups[a][1], sorted(groups[a][2] + groups[b][2], key=lambda j: uid[j])]
        del groups[b]
    return [(g[0], g[1], g[2]) for g in groups]


same = True
for seed in range(12):
    r = np.random.default_rng(100 + seed)
    n = 160
    x = r.uniform(0, 8000, n).round(-1)   # rounded, so equal distances and the tie rules are exercised
    z = r.uniform(0, 8000, n).round(-1)
    mc = r.integers(0, 3, n)
    uid = r.permutation(5000)[:n]
    task = np.where(r.random(n) < 0.3, r.integers(0, 12, n), -1)
    g, joint, cls = groups_at(task, x, z, mc, uid, cap=20)
    fast = [(int(joint[k]), int(cls[k]), sorted(np.nonzero(g == k)[0].tolist(), key=lambda j: uid[j]))
            for k in range(len(joint))]
    same &= fast == slow_merge(task, x, z, mc, uid, 20)
check(same, "the fast merge makes exactly the plain rule's groups, joint ids and order (12 armies)")

# 2,000 units: 40 live batches and the rest free
n = 2000
x = rng.uniform(0, 16000, n)
z = rng.uniform(0, 16000, n)
mc = rng.integers(0, 4, n)
uid = rng.permutation(100000)[:n]
task = np.where(rng.random(n) < 0.5, rng.integers(0, 40, n), -1)
t0 = time.perf_counter()
g, joint, cls = groups_at(task, x, z, mc, uid)
ms = (time.perf_counter() - t0) * 1000
check(len(joint) <= 96 and (g >= 0).all(), "2,000 units: %d groups, every unit in one, %.0f ms" % (len(joint), ms))

# attention blocks (tasks.blocks_at)
b = blocks_at(joint[g], x, z, uid)
sizes = np.bincount(b)
check((b >= 0).all() and sizes.max() <= 160, "2,000 units: %d blocks, largest %d, smallest %d" % (
    len(sizes), sizes.max(), sizes.min()))
whole = True
for jid in np.unique(joint[g]):
    m = joint[g] == jid
    if m.sum() <= 160:
        whole &= len(np.unique(b[m])) == 1
check(whole, "a joint group of 160 or fewer is never split across blocks")
small = [rng.integers(1, 161) for _ in range(30)]
one = all((blocks_at(rng.integers(0, 9, k), rng.uniform(0, 9000, k), rng.uniform(0, 9000, k),
                     rng.permutation(9000)[:k]) == 0).all() for k in small)
check(one, "160 units or fewer: one block, the whole army (30 armies)")
p = rng.permutation(n)
check(np.array_equal(blocks_at(joint[g][p], x[p], z[p], uid[p]), b[p]), "blocks do not depend on input order")
for lim in (48, 96):
    bb = blocks_at(joint[g][:160], x[:160], z[:160], uid[:160], limit=lim)
    check(np.bincount(bb).max() <= lim, "160 units at limit %d: %d blocks, largest %d" % (
        lim, bb.max() + 1, np.bincount(bb).max()))
jj = np.where(np.arange(n) < 500, 0, joint[g] + 1)   # one joint group of 500
bb = blocks_at(jj, x, z, uid)
cut = np.unique(bb[jj == 0])
check(np.bincount(bb).max() <= 160 and len(cut) >= 4, "a joint group of 500 is cut over %d blocks, largest %d" % (
    len(cut), np.bincount(bb).max()))
t0 = time.perf_counter()
blocks_at(joint[g], x, z, uid)
check(True, "blocks of 2,000 units in %.0f ms" % ((time.perf_counter() - t0) * 1000))
print("groups check: %s" % ("FAIL (%d)" % len(fails) if fails else "PASS"))
sys.exit(1 if fails else 0)
