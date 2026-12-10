<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "Three-opponent judge, part 1: plain G2 against BARb hard, with the rules army as control", "games": 32, "W": 2, "L": 8, "w": 6, "l": 7, "verdict": "Against BARb hard, G2 scores 5.0 of 16 and the rules army 7.5. Comet Catcher is level (4.0 each, G2 capped 6 of 8). On Red Comet G2 goes 1-7 against the rules army's 3-4-1. On Red Comet both arms' armies trail from minute 8 because they spend a smaller share on army (made 6,150 vs BARb's 7,576 by minute 10, losses only 752 vs 617). G2 then trades worse and loses 1.7x the rules army's building metal by minute 10, and its income falls behind."} -->
# Judge: plain G2 against BARb hard (rules army as control)

- **Date:** 2026-11-30. Part 1 of the three-opponent judge (Fable 11-30); WRDistilled is
  `2026-11-30-judge-g2-wrdistilled.md`.
- **Code:** lane blitz2's deployed AI on both arms. G2 arm: army model on (`armynet=1`), served by
  `tools/armynet/serve_guards.py` from the working tree, model `runtime/armynet/enemy1-absent/model-010000.pt`,
  G2's flags (`--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent`), no defend
  rule. Rules arm: the same AI with the army model off (`armynet=0`). Runner `runtime/armynet/three_opp2.sh`,
  `three_opp_all2.sh`.
  - During the run, `data.py` / `model.py` (BARAI_HIST added, off here) and `serve_guards.py` (K-line reading, off
    here) were replaced atomically. G2's outputs are byte-identical with these off (checked on 24 outputs), so later
    games played the same model.
- **Games:** BARb:stable:hard. Comet Catcher Remake 1.8 and Red Comet Remake 1.8, 1v1, both +50, Armada both, 40-min
  cap, speed 4 for both arms. Seeds 1-8 per set: game seed (s+1)/2, our seat t(s mod 2), so game seeds 1-4 are played
  from both seats. Folders `matches/mvr-<arm>-vs-barb-<map>-sN`; run logs `runtime/armynet/mvr-<set>.log`.
- **Reader memory:** fix ON (`BARAI_ABSENT=1`).

## Score (W 1, cap 0.5, L 0)

| map | G2 | rules army |
|---|---|---|
| Comet Catcher | W1 L1, 6 cap: 4.0 | W3 L3, 2 cap: 4.0 |
| Red Comet | W1 L7: 1.0 | W3 L4, 1 cap: 3.5 |
| both | **5.0 of 16** | **7.5 of 16** |

`tools/contract.py`'s head-to-head (won, or ahead on metal built at the cap): G2 0.44 against BARb (FAIL: does not
beat it), the rules army 0.56.

## Loss turns (`tools/armynet/loss_turn.py`; minute behind for good on army / income / buildings killed)

| seed | G2 Comet Catcher | rules Comet Catcher | G2 Red Comet | rules Red Comet |
|---|---|---|---|---|
| 1 | cap; 18 / 38 / 20 | W 34 | L 27; 6 / 10 / 8 (never ahead) | L 22; 6 / 16 / 14 |
| 2 | cap | cap; 22 / 12 / 4 (never ahead) | L 36; 10 / 12 / 12 | W 30 |
| 3 | L 11; 8 / - / 6 (never ahead) | L 28; 10 / 12 / 22 | L 14; 8 / - / 4 (never ahead) | L 33; 14 / 28 / 8 (never ahead) |
| 4 | W 35 | cap; 28 / 32 / 22 | L 24; 6 / 22 / 2 (never ahead) | W 25 |
| 5 | cap | W 31 | L 32; 8 / 24 / 18 | L 14; 8 / 4 (never ahead) / 4 (never ahead) |
| 6 | cap; - / 32 / - | W 32 | W 21 | cap |
| 7 | cap; - / - / 12 | L 26; 8 / 18 / 18 | L 27; 14 / 14 / 18 | L 37; 12 / 16 / 28 |
| 8 | cap; 16 / - / 20 | L 24; 6 (never ahead) / 6 / 4 (never ahead) | L 11; - / 6 / 4 (never ahead) | W 33; 18 / 24 / 20 |

## Red Comet: what turned the losses

G2's losses on Red Comet turn on army at minutes 6-14. In every one the army was ahead at some point, but the
spend numbers show it was never really ahead. Medians over 8 games, ours / BARb's
(`runtime/armynet/judge-army-spend.txt`). 'Made' is armed mobile metal finished (mArmy); 'lost' is armed mobile
metal lost (death lines; armyReal leaves out units under 120 metal, so made minus standing is not losses).

| arm, minute | army made | share of metal used on army | metal used | army lost |
|---|---|---|---|---|
| G2, 8 | 4,511 / 5,756 | 0.47 / 0.51 | 10,069 / 10,886 | 334 / 270 |
| G2, 10 | 6,150 / 7,576 | 0.39 / 0.45 | 15,252 / 16,690 | 752 / 617 |
| rules, 8 | 4,512 / 6,187 | 0.47 / 0.56 | 10,001 / 10,727 | 204 / 106 |
| rules, 10 | 5,761 / 7,847 | 0.40 / 0.44 | 14,577 / 16,955 | 712 / 524 |

- **To minute 10, the gap is spend, not losses.** Both arms make about 1,400-2,100 less army than BARb, while army
  losses differ by about 130-190. Both put a smaller share into army and spend a little less in total. This is the
  economy's army share, which G2 and the rules army share.
- **After minute 10, G2 differs from the rules army** (death lines, mean per game to minute 14):
  - mobile metal lost 5,376 and killed 2,760 for G2, against 4,014 and 2,512 for the rules army;
  - building metal lost 951 by minute 10 and 3,890 by minute 14, against 562 and 2,203;
  - so G2's income falls away: us over BARb 0.81 at 10 and 0.73 at 14, against 0.91 and 1.09 for the rules army.
- **Comet Catcher** shows the same bad trade (G2 lost 7,023 mobile and killed 3,273 to minute 14). There G2's income
  leads (1.31 of BARb's at minute 10), which covers it: 6 caps.
- **No off-axis parking.** From recordings of G2's losses on seeds 1, 3, 4 and 8 and the rules arm's same seeds
  (played back; `tools/armynet/army_axis.py`, `runtime/armynet/rc-army-axis.txt`), our army's metal-weighted centre
  across the start axis stays within ±0.1 of it (one sample +0.19), with spread 0.04-0.14. 0-28% of G2's army metal
  is more than 0.25 off the axis, against 0-19% for the rules army. The difference is along the axis:

  | minute | 6 | 8 | 10 | 12 | 14 | 16 |
  |---|---|---|---|---|---|---|
  | G2 (mean of 4 losses; games end) | 0.20 | 0.24 | 0.35 | 0.28 | 0.19 | 0.10 |
  | rules, same seeds (2 L, 2 W) | 0.33 | 0.33 | 0.35 | 0.42 | 0.32 | 0.46 |

  G2 stands further back early and is pushed home after minute 10, which fits a smaller army trading badly. It is not
  map-specific placement. The rules arm's same seeds include two of its wins, so its line is not a like-for-like loss
  comparison.

## Contract rows (contract.py over each arm's 16 games; 'BARb' is BARb's seats in the G2 games)

| row | G2 | rules army | BARb |
|---|---|---|---|
| lost per killed | 1.76 | 2.91 | 0.60 |
| army lost outgunned | 0.45 | 0.38 | 0.18 |
| costly building metal lost with the army away | 0.14 | 0.14 | 0.17 |
| army off the line | 0.04 | 0.03 | 0.03 |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.03 |
| ground given up share | 0.30 | 0.34 | - |

Full tables: `runtime/armynet/judge-contract.txt`.

## Late orders (G2 arm; serve's count of orders written more than 10 frames after the state they answer)

The rules arm has no model serve, so it has no late-order count. Over 5% late in 4 of the 14 logged G2 games (Comet Catcher s4-s7,
7-16%); Red Comet ran 0.3-3% late, so lateness does not explain the 1-7 there. The cause is the machine's
load beside the judge, not the model's cost (see `2026-11-30-judge-g2-wrdistilled.md`, late orders).

Comet Catcher seeds 1-2 ran before the late-order logging. Otherwise:
- Comet Catcher s3-s8: 0.8% to 15% of decisions (775 of 5,383 in s4; 964 of 6,022 in s5); mean lag 0.8-8.3 frames;
  max 130-150.
- Red Comet: 0.4% to 3% (107 of 3,387 in s6 at most); mean lag 2-6 frames.

Per game in `runtime/armynet/judge-late.txt`.
