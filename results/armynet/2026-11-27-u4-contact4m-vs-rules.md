# U4 on contact4m: the in-contact model with C's own-games share, against our rules army

Plan: the Fable session 11-27. contact4m is [contact3m](2026-11-27-contact3m-offline.md) plus own-fix1 (C's own games) at
a 0.25 share. Offline it brought retreat recall back to C's (.398 vs .394, frozen set), kept force place (320 vs 322)
and its pointer within noise of contact3m (paired weakest 17 vs 7 discordant, p ~.06). It plays [U1](2026-11-27-u1-contact3m-vs-rules.md)'s 12 seeds with U1's flags:
`--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent --unit-contact --pointer`.
Set mvr-u4, `runtime/armynet/queue_u4.sh`. Red Comet 1v1, +50 both, 40 min, speed 20.
**Reader: memory fix on** (`BARAI_ABSENT=1`, as the arms play), `objectives_army.py --mvr-log ... --side model`.

## Defect check first (the result is far from contact3m's)

- Model: md5 128ba621 served (`queue_u4.sh` passes `runtime/armynet/contact4m/model.pt`), the same file the offline bar
  passed.
- Flags: each serve log's mode line is identical to U1's (`forces=1 layer=0 learned=1 dirfirst=1 rounds=0 rally=1
  fbias=-0.19 keep=13 types absent=1`).
- Serve errors, tracebacks or timeouts: none in the 12 logs.
- Bridge: 753-8,277 orders applied per game (U1: 925-23,705), so orders arrive and apply.
- Pointer: attacks sent to the enemy it picked, in 9 of 12 games (69-591 per game; U1 57-1,285). There were none in
  seeds 1, 3 and 9, which ended at 11, 20 and 13 minutes. Unit-contact orders fire (seed 1: 773 vs U1's 490).
- **No serving defect found.** The difference is the model's play.

## Results (model side, 12 games each, the same seeds)

| | W-L-T | median game min | building metal killed at a live cluster, total | killed per 1k army metal-min there | lost per killed there | their half (metal) | outgunned in contact | army lost while outgunned | there at first contact | army samples (metal-weighted size) |
|---|---|---|---|---|---|---|---|---|---|---|
| **U4 (contact4m)** | **1-11-0** | 24.2 | **20,028** | 1,001 | 0.64 | **.149** | **.190** | **.459** | .497 | 20,714 |
| U1 (contact3m) | 4-6-2 | 31.5 | 123,884 | 1,211 | 1.06 | .278 | .091 | .337 | .332 | 50,458 |
| G1 | 4-8-0 | 26.4 | 200,881 | 1,106 | 0.33 | .374 | .079 | .363 | .369 | 33,084 |
| G2 | 4-6-2 | 26.7 | 129,699 | 595 | 1.03 | .513 | .072 | .331 | .317 | 35,813 |

At a live cluster (when it gets there), the attacks on a building: most metal .646, weakest .361, nearest .951
(U1 .392 / .297 / .742). Under an enemy defence's range: .937 of its cluster time, lost per killed 0.67 there.

Bridge cost: read 724 / write 118 ms per game minute (U1 783 / 146, G2 466 / 101); worst read 79 ms.

## When the losses turned (`tools/armynet/loss_turn.py`, the 2-minute [BARAI_STATS] lines)

The minute from which the model side stayed behind to the end, on standing army metal, metal income and enemy
building metal killed so far ("-": never behind for good). "Never ahead" means it never led on that measure.
The buildings column was regenerated 11-28: it first read mKillStatic, which is metal killed by towers, not enemy
buildings killed; it now sums finished enemy buildings from the [BARAI_DEATH] lines.

| seed | U4 result, min | army | income | buildings killed | U1 result, min | army | income | buildings killed |
|---|---|---|---|---|---|---|---|---|
| 1 | L 11 | 8 | - | - | W 11 | - | - | 4 |
| 2 | W 24 | - | - | - | cap 40 | 30 | - | 22 |
| 3 | L 20 | 8 | 12 | 16 | L 23 | 6 | 8 | 6 (never ahead) |
| 4 | L 26 | 4 (never ahead) | 8 | 4 (never ahead) | L 17 | 4 (never ahead) | 8 | 6 (never ahead) |
| 5 | L 23 | 6 | 6 | 4 | cap 40 | 22 | 38 | - |
| 6 | L 28 | 18 | 24 | 6 (never ahead) | L 30 | 14 | 22 | 18 |
| 7 | L 25 | 4 | 6 | 6 | L 36 | 26 | 18 | 30 |
| 8 | L 24 | 12 | 6 | 10 | L 36 | 30 | 30 | 8 (never ahead) |
| 9 | L 13 | 4 (never ahead) | 10 | 8 | W 30 | - | - | - |
| 10 | L 26 | 8 | 8 | 10 | W 34 | - | - | - |
| 11 | L 25 | 10 | 14 | 14 | W 31 | - | - | - |
| 12 | L 29 | 20 | 10 (never ahead) | 8 | L 32 | 26 | 18 | 12 |

- **U4's losses turn early and on the army first:** the median loss fell behind for good on standing army at minute
  8, and on income at minute 9. The army fell behind first in 7 of its 11 losses, at the same time in 2, and after
  income in 2.
- U1's six losses turned later: army at minute 20 (median), income at 18.
- Seeds 4 and 9: U4 never led on army at all. In seed 4 U1 never led on army either: that seed is hard for both.

## Read

1. **contact4m stays home and loses there.** It puts half as much metal in the enemy half as contact3m (.15 vs
   .28), reaches enemy clusters rarely (20k building metal killed in 12 games against contact3m's 124k), and is
   outgunned in contact twice as often (.19 vs .09). Most of its losses in contact come outgunned (.46). The games
   end sooner (24 vs 31 min).
2. When it is at a cluster its picks are sharper still (most metal .65), and its trade there is better than
   contact3m's (0.64 vs 1.06). But that is little time and little metal.
3. **The own-games share moved the unit heads toward holding back,** which is what raised offline retreat recall.
   In games against our rules army that reads as not pressing, then being caught outgunned. A recipe that keeps
   retreat recall offline is not, by itself, a better army in games.
4. contact3m stays the in-contact model. contact5m (roadmap 9a's first layer: a defence-coverage plane plus a
   per-candidate defence feature on the pointer) builds on contact3m's recipe, not contact4m's, unless the Fable
   session says otherwise.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "U4 on contact4m: the in-contact model with C's own-games share, against our rules army", "games": 12, "W": 1, "L": 11, "w": 0, "l": 0, "verdict": "1-11 (contact3m 4-6-2 on the same seeds). No serving defect: model md5, flags, pointer and unit-contact orders, bridge applied counts all as U1. It stays home: their half .15 vs .28, 20k building metal killed at clusters vs 124k, outgunned in contact .19 vs .09, games 24 vs 31 min. The own-games share made the unit heads hold back. Reader: memory fix on."} -->
