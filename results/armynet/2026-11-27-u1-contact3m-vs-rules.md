# U1 on contact3m: in-contact learning in games, against our rules army

Plan: roadmap item 3 step 5 (the Fable session 11-27): the in-contact model plays with `--unit-contact --pointer` in
place of G1's `--hybrid-cluster`, against our rules army on the 12 seeds. It must match G1 without G1's release.
- **U1 = contact3m** ([offline](2026-11-27-contact3m-offline.md): C fine-tuned on the rules army's in-contact orders,
  unit heads, pointer and enemy embedding learning) on G2's flags: `--forces --learned --rally --arc --fbias -0.19
  --cluster-fight --force-idle --absent --unit-contact --pointer`. Set mvr-u3, `runtime/armynet/queue_u3.sh`.
- Against: G1 (mvr-g1) and G2 (mvr-g2) on the same 12 seeds, sides and factions. Red Comet 1v1, +50 both, 40 min,
  speed 20.
- contact1 had started U1 first (set mvr-u1); it was stopped at 4 games when contact3m met the rule, and is kept only
  for reference.
- Read: `objectives_army.py --mvr-log ... --side model` over each set's built games, all three arms by the same
  code, once each way of the reader's memory (below); the bridge cost from the infologs' `apex: perf jobs` lines.

## Why these numbers differ from the G page

[The G page](2026-11-27-model-vs-rules-G.md) gave G1 651 killed per 1,000 metal-min at 0.79 lost per killed, and
G2 440 at 1.34. The seeds and games are the same 12 built games of each set. **The difference is the reader's
memory:** the G page was read with `BARAI_ABSENT=0`, so a remembered enemy building stays known after our sight has
covered its spot empty. The first version of this page used `BARAI_ABSENT=1`, the memory fix all three arms play
with (`--absent`). With the fix, fewer remembered clusters clear the cluster floor, so less of the army's time counts
as "at a live cluster", and the rate per metal-minute rises. Re-read with `BARAI_ABSENT=0`, today's code gives the G
page's numbers exactly (G1 651 / 0.79, G2 440 / 1.34). Both readings are below. Kills and losses are ground truth
either way; only the time counted at a cluster changes.

## Results (model side, 12 games each)

| | W-L-T | median game min | killed per 1k army metal-min at a live cluster: fix off / on | army lost per building metal killed there: off / on | building metal killed there, total (off) | at a live cluster, of metal-time: off / on |
|---|---|---|---|---|---|---|
| **U1 (contact3m)** | **4-6-2** | 31.5 | **569 / 1,211** | **1.46 / 1.06** | 153,496 | .119 / .045 |
| G1 (`--hybrid-cluster`) | 4-8-0 | 26.4 | 651 / 1,106 | 0.79 / 0.33 | 228,942 | .249 / .128 |
| G2 (what he plays) | 4-6-2 | 26.7 | 440 / 595 | 1.34 / 1.03 | 163,280 | .243 / .143 |

The other columns do not depend on the memory:

| | army lost while outgunned (of losses in contact) | outgunned in contact | there at first contact | their half (metal) | out-ranged deaths: share of army lost |
|---|---|---|---|---|---|
| U1 (contact3m) | .337 | .091 | .332 | .278 | .125 |
| G1 | .363 | .079 | .369 | .374 | .097 |
| G2 | .331 | .072 | .317 | .513 | .108 |

At a live cluster, of the attacks on a building, the pick (fix off / on):

| | most metal of those in reach | weakest | nearest |
|---|---|---|---|
| **U1 (contact3m, pointer)** | **.433 / .392** | **.381 / .297** | .781 / .742 |
| G1 | .218 / .085 | .272 / .179 | .697 / .689 |
| G2 | .159 / .130 | .144 / .177 | .655 / .856 |

(The page's first version had G1's and G2's fix-on picks swapped; corrected 11-27 late.)

## Where contact3m's extra losses happen: under enemy defences

Each of our units at a live cluster is "under a defence" when a live enemy building with a ground weapon has it
inside that weapon's range.

| | of cluster metal-time under a defence: off / on | lost per killed under a defence: off / on | lost per killed not under one: off / on | killed per 1k metal-min under / not (off) | army lost at clusters under a defence, of all lost there (off) |
|---|---|---|---|---|---|
| **U1 (contact3m)** | **.854 / .927** | **1.49 / 1.05** | 1.28 / 1.26 | 588 / 462 | .90 |
| G1 | .628 / .466 | 0.95 / 0.40 | 0.25 / 0.12 | 802 / 395 | .93 |
| G2 | .892 / .932 | 1.49 / 1.19 | 0.51 / 0.20 | 420 / 608 | .94 |

## Read

1. **The target choice carried into games:** U1 attacks the most valuable building in reach about twice as often as
   G1 and two to five times as often as G2 (.43 vs .22 / .16, fix off), and the weakest more often (.38 vs .27 /
   .14). This holds under either reader.
2. **The kill-rate claim of the first version depended on the reader.** With the fix on, U1's rate is G1's (1,211
   vs 1,106). With it off, U1 kills less than G1 (569 vs 651), above G2 (440). In total building metal killed at
   clusters, U1 is at G2's level (153k vs 163k) and below G1 (229k). **U1 does not match G1 without the release.**
3. **The trade is worse than G1's under both readers** (1.46 vs 0.79 off, 1.06 vs 0.33 on), at or above G2's.
4. **The extra losses are under enemy defences.** U1 spends .85-.93 of its cluster time inside a defence's range,
   like G2 (.89-.93). G1 spends about half its cluster time outside one (.37-.53), killing there at almost no loss
   (0.12-0.25). Under defences, U1 trades like G2 (1.49 both, fix off). The in-contact model picks better targets
   inside a defended cluster but does not choose an undefended one, which is what G1's release does.
5. Results are level with G2 (4-6-2 both), with G1 at 4-8. Games run longer (31.5 vs 26.5 min median).
6. **Bridge cost:** reads up about two thirds (783 vs 466 ms per game minute; writes 146 vs 101), worst read 15-24
   ms in 10 of 12 games, 33 ms once, 112 ms once (seed 12, one minute, with 4 engines and the GPU busy); G2's
   worst 16 ms, G1's 19 ms.
7. Next: U4 (contact4m: contact3m plus C's own-games share) is playing the same 12 seeds
   (`runtime/armynet/queue_u4.sh`), read the same two ways with the defence split.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "U1 on contact3m: in-contact learning in games, against our rules army", "games": 12, "W": 4, "L": 6, "w": 0, "l": 0, "verdict": "4-6-2 (G1 4-8, G2 4-6-2). Picks the most valuable building at a cluster .43 (G1 .22, G2 .16). Does not match G1 without the release: kill rate 569 vs 651 with the reader as on the G page (1,211 vs 1,106 with the memory fix), lost per killed 1.46 vs 0.79 (1.06 vs 0.33). Its losses come inside enemy defences' range (.85-.93 of its cluster time, G2 alike, G1 about half)."} -->
