# H3: G1 head-to-head against G2 (what he plays), with the forced answers split by force

Plan: the Fable session 11-27, the waiting-work list's item 2. G1 (G2 + `--hybrid-cluster`) as the candidate
against G2 as played, `tools/armynet/model_vs_model.sh`: Red Comet 1v1, both +50, 40 min, speed 4, same faction
both sides, the candidate's team by seed parity, every replay built (`runtime/armynet/own-games/mvm-h3`, `mvm-h3b`).
Both run C (enemy1-absent, md5 2c0819b4) with `BARAI_ABSENT=1` and `--absent`; both have `--force-idle`, so both serve
logs carry the forced answers by force ("objectives-E2 by force"). Seed 3 was cut off when his game began, and
replayed as mvm-h3b. **Reader: memory fix on** (`BARAI_ABSENT=1`).

## Results (G1 side)

| seed | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | W / L / cap |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| G1 vs G2 | **W** 17.0 | cap | L 30.6 | L 11.9 | L 25.4 | **W** 15.5 | L 28.6 | **W** 27.9 | **W** 26.6 | **W** 22.1 | cap | **W** 28.2 | **6 / 4 / 2** |

For scale: G1 against enemy1 (H1) was 7-1, G2 against enemy1 (H2) 5-3.

## The tables (G1 / G2, same games)

| | G1 | G2 |
|---|---|---|
| building metal killed per 1,000 army metal-min at a live cluster | 989 | 1,218 |
| lost per killed there | 0.95 | 0.91 |
| of cluster time under an enemy defence's range | .877 | .986 |
| killed per 1k metal-min / lost per killed, not under a defence | 642 / 1.05 | 334 / 4.37 (1% of its time) |
| at a cluster, attacked building: most metal / weakest / nearest | .396 / .262 / .729 | .217 / .286 / .792 |
| their half (metal) | .340 | .286 |
| outgunned in contact | **.081** | **.144** |
| army lost while outgunned (of losses in contact) | .330 | .401 |
| there at first contact | .501 | .449 |
| out-ranged deaths: share of army lost | .123 | .142 |
| middle extractors held at 6 / 9 / 12 min, own side | 0.8 / 2.1 / 4.1 | 1.2 / 1.8 / 2.5 |

## (f) The forced answers by force (`--force-idle`, all 12 games, `tools/armynet/e2_by_force.py`)

| | G1 answers | G1 same / deeper / sideways / back | G2 answers | G2 same / deeper / sideways / back |
|---|---|---|---|---|
| size 1-2 | 9,753 | .35 / .52 / .02 / .11 | 8,554 | .35 / .51 / .02 / .12 |
| size 3-5 | 454 | .28 / .54 / .04 / .14 | 414 | .26 / .43 / .02 / **.29** |
| size 6-10 | 65 | .37 / .55 / .03 / .05 | 105 | .32 / .48 / .01 / .19 |
| size 11+ | 22 | .27 / .55 / .00 / .18 | 48 | .12 / .83 / .02 / .02 |
| home | 6,790 | .31 / .59 / .01 / .08 | 6,669 | .31 / .57 / .02 / .10 |
| middle | 2,755 | .40 / .40 / .02 / .17 | 1,704 | .45 / .35 / .02 / .18 |
| forward | 749 | .50 / .32 / .04 / .13 | 748 | .39 / .30 / .03 / **.29** |
| new force | 628 | .20 / .74 / .01 / .06 | 560 | .23 / .70 / .01 / .06 |
| old force | 9,666 | .36 / .51 / .02 / .11 | 8,561 | .35 / .49 / .02 / .13 |

## Read

1. **G1 beats G2 head-to-head 6-4 with 2 at the cap.** That is a direction, not a measurement, and it fits G1's 7-1
   against enemy1.
2. **The difference is in contact, not at clusters:** G1 is outgunned in contact about half as often (.08 vs .14),
   and fewer of its losses come outgunned (.33 vs .40). At clusters the two trade alike (0.95 vs 0.91); G2 kills
   faster per metal-minute there, almost all of it under defences.
3. **The forced answers are the same model making the same calls** (both run C with `--force-idle`). Most answers
   are 1-2 unit forces at home pushed deeper (.52-.59). Where they differ, G2's mid-sized and forward forces are
   sent back more often (back .29 vs .14 at size 3-5, .29 vs .13 forward). That is the side being pushed in these
   games, not a different rule.
4. **Answers to new forces are mostly deeper** (.70-.74 for both). A force made mostly of new members is the
   late-arrival case; the proposed arm would skip E2 for it. This split now shows how often that comes up: 6% of
   answers.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "H3: G1 head-to-head against G2 (what he plays), with the forced answers split by force", "games": 12, "W": 6, "L": 4, "w": 0, "l": 0, "verdict": "G1 6-4 with 2 at the cap against G2. G1 is outgunned in contact .08 vs .14 and loses less while outgunned (.33 vs .40); at clusters both trade alike (0.95 vs 0.91). Forced answers by force: mostly 1-2 unit home forces sent deeper; G2's mid-sized and forward forces sent back more (.29 vs .14 / .13). Answers to new forces 6%, .70-.74 deeper. Reader: memory fix on."} -->
