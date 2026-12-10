<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "Three-opponent judge, part 2: plain G2 against WRDistilled, with the rules army as control", "games": 32, "W": 9, "L": 6, "w": 12, "l": 3, "verdict": "LATE ORDERS over 5% in 9 of 16 G2 games (machine load, not the model). Against WRDistilled, G2 scores 9.5 of 16 and the rules army 12.5. Comet Catcher: G2 5-3, rules 7-1. Red Comet: G2 4-3-1, rules 5-2-1. Both arms make far less army than WRDistilled by minute 10 (share of metal used 0.36-0.38 against 0.49-0.55) and win anyway on trades. G2's lost-per-killed is 0.80 against the rules army's 0.63."} -->
# Judge: plain G2 against WRDistilled (rules army as control)

- **Date:** 2026-11-30. Part 2 of the three-opponent judge; code, settings, seating and the mid-run file swaps are as
  in `2026-11-30-judge-g2-barb-hard.md`, with WRDistilled:0.4 as the opponent. Folders
  `matches/mvr-<arm>-vs-wrd-<map>-sN`.
- **Reader memory:** fix ON (`BARAI_ABSENT=1`).

## Score (W 1, cap 0.5, L 0)

| map | G2 | rules army |
|---|---|---|
| Comet Catcher | W5 L3: 5.0 | W7 L1: 7.0 |
| Red Comet | W4 L3, 1 cap: 4.5 | W5 L2, 1 cap: 5.5 |
| both | **9.5 of 16** | **12.5 of 16** |

contract.py head-to-head (won, or ahead on metal built at the cap): G2 0.56, the rules army 0.75
(`runtime/armynet/judge-contract.txt`).

## Loss turns (minute behind for good on army / income / buildings killed)

| seed | G2 Comet Catcher | rules Comet Catcher | G2 Red Comet | rules Red Comet |
|---|---|---|---|---|
| 1 | L 12; 10 / 8 / - | W 29 | L 21; 10 / 16 / 16 | W 33 |
| 2 | W 24 | W 31 | W 19 | W 26 |
| 3 | L 25; 10 / 20 / 16 | W 27 | W 21 | W 24 |
| 4 | W 32 | W 29 | W 40 | L 19; 10 / 12 / 14 |
| 5 | L 18; 10 / 8 / 14 | W 27 | W 39 | W 26 |
| 6 | W 30 | W 26 | L 17; 10 / 8 / 12 | L 21; 10 / 18 / 10 |
| 7 | W 30 | L 24; 10 / - / 18 | cap; 30 / 38 / 16 | cap |
| 8 | W 22 | W 19 | L 16; 12 / - / - | W 22 |

Every G2 loss turned on army at minute 10-12, with income following or falling at the same time.

## Army spend by minute 8 and 10 (medians; ours / WRDistilled's; `runtime/armynet/judge-army-spend.txt`)

| arm, map, minute | army made | share of metal used on army | metal used | army lost |
|---|---|---|---|---|
| G2, Comet Catcher, 10 | 6,840 / 9,665 | 0.38 / 0.55 | 20,240 / 17,732 | 988 / 1,086 |
| rules, Comet Catcher, 10 | 7,194 / 10,412 | 0.36 / 0.54 | 20,128 / 19,316 | 1,661 / 1,482 |
| G2, Red Comet, 10 | 6,243 / 8,505 | 0.38 / 0.53 | 16,207 / 15,655 | 1,294 / 1,438 |
| rules, Red Comet, 10 | 5,874 / 10,048 | 0.37 / 0.49 | 15,644 / 18,422 | 1,529 / 2,134 |

Both arms spend more in total than WRDistilled on Comet Catcher, but a much smaller share on army: about 30% less
army made by minute 10. They win on trades and economy, not on army size.

## Contract rows (each arm's 16 games; 'WRD' is WRDistilled's seats in the G2 games)

| row | G2 | rules army | WRD |
|---|---|---|---|
| lost per killed | 0.80 | 0.63 | 1.94 |
| army lost outgunned | 0.50 | 0.48 | 0.21 |
| costly building metal lost with the army away | 0.10 | 0.08 | 0.14 |
| army off the line | 0.06 | 0.03 | 0.09 |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.04 |
| ground given up share | 0.29 | 0.30 | - |

## Late orders (G2 arm; the rules arm has no model serve, so nothing to be late)

**Over 5% of decisions late in 9 of these 16 G2 games (Comet Catcher s2-s4, s6-s8 at 8-17%; Red Comet s4, s5, s7
at 18-32%), so part of G2's deficit here may be lateness.**

The cause is the machine's load, not the model (`tools/armynet/late_read.py`, per game minute):
- In WRD Red Comet s7, serve was on time to game-minute 12 (2% late), then 20-79% late from minute 15 with only
  7-33 units per decision.
- In BARb Red Comet s2, 16-21 units per decision ran 1-2% late throughout.
- The worst stretches coincide with work of mine beside the judge:
  - two Docker DLL builds, local 14:06-14:19 (s5, s7);
  - a fifth engine (a K-line smoke game, 14:20);
  - analysis scripts, and throughout the risk-ceiling extraction on 2 workers;
  - playbacks;
  - the history-cache build from 14:24 (beside s8, which ran 2.9% late).
- The GPU trainer did not run beside these games.
- The WRD games may also carry a heavier opponent process than BARb's; that is not measured.

For the history judge, both arms play in the same games (head-to-head), so each serve runs under the same load, and
nothing else heavy runs beside it.

- Comet Catcher: 1.4% to 17% of decisions (782 of 4,681 in s4; 749 of 4,542 in s6); mean lag 4.7-9.0 frames.
- Red Comet: up to 32% in the long games (1,705 of 5,340 in s7, the cap; 1,381 of 5,145 in s5; 1,047 of 5,793 in
  s4); 2-4% in the short ones; mean lag 5.6-11.3 frames; max 150-250.

Per game in `runtime/armynet/judge-late.txt`.
