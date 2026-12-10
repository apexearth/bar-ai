<!-- meta {"date": "2026-12-06", "topic": "armynet", "title": "Range rule with ownership: off, on, hybrid (Comet and Blitz seed 1)", "games": 6, "W": 2, "L": 4, "w": 0, "l": 0, "inc20": 0.71, "verdict": "Read the traces at the top; no verdict from 6 games"} -->
# Range rule with ownership: off, on, hybrid (Comet and Blitz seed 1)

- **Date:** 2026-12-06
- **Topic:** armynet
- **Purpose:** Fable 12-05 calls (1)-(5): the range rule owns the units it places, real-reach test, commander out, clean back-out points, one order a second with hysteresis; against the rule off and a third arm, hybrid v2 with the rule off; read by per-unit traces
- **Result:** 6 games: won 2, lost 4, timeouts ahead 0, behind 0; income at 20 min x0.71 ours/theirs
- **Verdict:** Read the traces at the top; no verdict from 6 games
- **Ours:** Apexrshyb-lane-rshyb, Apexrsoff-lane-rsoff, Apexrson-lane-rson
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (6 games); Apexrshyb-lane-rshyb = `ea68e61340+31b6b3804dd9` (2 games); Apexrsoff-lane-rsoff = `ea68e61340+31b6b3804dd9` (2 games); Apexrson-lane-rson = `ea68e61340+31b6b3804dd9` (2 games)
- **Maps:** Comet Catcher Remake 1.8 (the blitz1 games are Battle Blitz on it)
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrsoff:lane-rsoff --b Apex:v0.5.23 --per-side 1 --map Comet Catcher Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --ai-option armynet=4M --ai-option-b armynet=barb --replay --mem-game-gb 7 --write-dir matches/_engine-rsc-off-comet1-s1 --out matches/rsc-off-comet1-s1`

## The reading (traces first)

Code under test: serve's range rule with ownership after the review fixes (released units judged on their standing
order, stale ownership dropped, a point outside every reach that outranges the unit or none, a clear retreat releases
from anywhere, an unreached point re-sent after 5 s), native helper `runtime/armynet/native-m4` (md5 2dcd4c6d), parity
0 of 600 orders files on, off and hybrid. The three lanes differ only by their launch file (`--range-stop`, nothing,
`--hybrid`); game scripts as the earlier pair (the ground-first air fix is not in them). Order sources logged
(ARMYNET_ORDER_LOG=1). Traces: `runtime/armynet/rsc-traces/` (`tools/armynet/unit_trace.py`; `--types` for the costliest
death of five types per arm, `--placed 5` for the units the rule placed most).

1. **The rule now touches few units.** With the real reach (range + hull + 1 s of the threat's walk), the rule took 18
   units on Comet (65 moves sent) and 25 on Blitz (66 moves). Its main effect is the path cutter on the model's own
   orders: on Comet 2,030 of 5,724 orders stopped short, 992k elmos cut. 18,026 unit-readings on Comet were left to the
   model because the threat was as fast (stay-slow); 3,021 had no point outside every reach that outranges the unit.
2. **The costliest deaths are not the rule's.** Of the 15 traced deaths in the three Comet arms, two units cleared their
   killer's real reach: a Sharpshooter killed by a Fatboy (hybrid arm, rule off) and a Fido killed by a Warrior (off arm).
   None of the five traced in the on arm: Sharpshooter vs Sharpshooter, Fatboy vs Fatboy, a Fido under a Sharpshooter,
   a Warrior under a Beamer, a Maverick to a Stumpy. On Blitz the on arm lost 13 Termites (13.0k) to Warriors, whose real
   reach on a Termite (380 + 48 + 60 = 488) is past the Termite's 420: under the real-reach test those are the model's.
3. **Placed units, on Comet.** A Recluse (575) clears a Rocko's real reach (574) by 1 elmo, so the rule owned it for 70 s
   among Hammers and Rockos standing inside their reaches; health held at full while owned, and it died 37 s after its
   last placing. A margin of 1 elmo qualifies; whether a minimum margin is wanted is a question for the design.
4. **Placed units, on Blitz.** A Fido (470) against a Can (real reach 398): 15 placings in 42 s. Between them two things
   pull it back to 330-400 from the Can: (a) the model's orders, judged clear and released, followed by the next model
   order a reading later (frames 9240 place, 9260-9280 model); (b) attack commands no helper order gave: after the unit
   reaches its stand it is idle, and the engine's idle engagement attacks and chases the nearest enemy (the bridge sets no
   move state). It died 23 s after its last placing. (b) is churn the rule cannot end by itself: holding a stand needs
   the unit's move state held while owned (a bridge change) or the stand re-sent.
5. **"Outranged it, died inside its reach" stays at 4.9-6.7k metal in every arm, rule on or off.** Most are slower units
   killed by faster ones: Sharpshooters, Penetrators, Goliaths and Cluster cannons by Warriors; Rockos by Pawns. The rule
   leaves a unit that is not faster than the threat to the model by design (it cannot hold a stand against it); these are
   a cover question for the model, not for the rule.
6. **Hybrid.** 14,288 (Comet) and 17,182 (Blitz) unit-steps released to the C++ fight logic. The traced hybrid deaths were
   under that logic for their last seconds (the release lines are not in the order log); the arm is read the same way as
   the others but its last orders are not the model's.

## Counts

Metal lost by death_read verdict (our armed units, `runtime/armynet/rsc-traces/dr-*.txt`):

| arm | map | avoidable with an order | outranged, died inside | could have outrun | went in outclassed | turret outranged it |
|---|---|---|---|---|---|---|
| off | Comet | 13,470 | 5,360 | 7,585 | 9,755 | 15,856 |
| on | Comet | 11,862 | 5,385 | 6,477 | 8,552 | 1,563 |
| hybrid | Comet | 13,769 | 4,850 | 7,279 | 6,852 | 8,912 |
| off | Blitz | 9,090 | 5,965 | 3,025 | 4,925 | - |
| on | Blitz | 13,250 | 5,860 | 7,390 | 7,080 | - |
| hybrid | Blitz | 22,600 | 6,710 | 15,890 | 10,935 | - |

One game per cell; the earlier pair's off games on the same seed differed by more than on from off.

## Win/loss

Comet: off W (30 min), on L (33), hybrid W (29). Blitz: off L (12), on L (12), hybrid L (21).

When each loss turned (`tools/armynet/loss_turn.py`):

| game | result | min | army behind for good from min | income behind from | buildings killed behind from (ours/theirs then) |
|---|---|---|---|---|---|
| `rsc-on-comet1-s1` | L | 33 | 16 (5630/6240) | 10 (68/79) | 16 (3907/5860) |
| `rsc-off-blitz1-s1` | L | 12 | 10 (2450/6205) | 8 (133/269) | 6 (930/1333) |
| `rsc-on-blitz1-s1` | L | 12 | - | 10 (201/233) | 10 (3640/5100) |
| `rsc-hyb-blitz1-s1` | L | 21 | - | 14 (179/287) | 2 (0/50), never ahead |

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 30.36 | x1.46 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/rsc-off-comet1-s1` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 33.1 | x0.50 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/rsc-on-comet1-s1` |
| 2 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 29.23 | x2.21 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/rsc-hyb-comet1-s1` |
| 3 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 11.66 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/rsc-off-blitz1-s1` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 12.4 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/rsc-on-blitz1-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 20.52 | x0.16 | d3bfae73d3+48ed861f3b3c, ea68e61340+31b6b3804dd9 | `matches/rsc-hyb-blitz1-s1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.40 | 2.81 | - | ok |
| t2->4th moho (min) | 5.33 | 4.58 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.09 | 0.07 | 0.00 | ok, short of aim |
| adv plant frame x | 3.39 | 2.29 | 1.50 | worse, within noise (81% of resamples) |
| near-done /10k built | 0.23 | 0.58 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.75 | 0.75 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.00 | 0.50 | 0.00 | ok, short of aim |
| base lost /covered min | 49.82 | 3236.25 | 0.00 | ok, short of aim |
| oldest plant order min | 3.69 | 2.36 | - | worse, within noise (60% of resamples) |
| no t2 by minute 20 | 0.25 | 0.00 | - | worse, within noise (64% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.33 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.00 | 0.83 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 30.91 | 12.97 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -23.88 | -35.18 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.80 | 0.53 | - | worse, within noise (54% of resamples) |
| lost per killed | 3.58 | 0.76 | - | worse, within noise (89% of resamples) |
| reclaimed / killed (neg) | -0.09 | -0.03 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -13.00 | -16.00 | - | worse, within noise (83% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.23 | 0.38 | - | ok |
| army joins fights late | 0.27 | 0.25 | - | ok |
| buildings killed with the commander away | 0.80 | 0.81 | - | ok |
| buildings killed unanswered | 0.27 | 0.17 | 0.00 | worse, within noise (47% of resamples) |
| costly building metal lost with the army away | 0.20 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1827.50 | -2237.50 | - | worse, within noise (45% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.97 | -9.04 | - | worse, within noise (81% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.49 | 0.34 | 0.00 | worse, within noise (75% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.12 | 0.00 | ok |
| wiped bomber runs | 0.50 | 0.43 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.09 | 10.82 | 0.00 | ok, short of aim |
| ground given up share | 0.28 | 0.41 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.53 | -1.43 | - | ok |
| army share (neg) | 0.45 | 0.55 | - | worse, within noise (79% of resamples) |
| share of the game stalled on energy | 0.41 | 0.52 | - | ok |
| share of the game stalled on metal | 0.25 | 0.33 | - | ok |
| -log income at 20 | -5.18 | -5.34 | - | worse, within noise (57% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 3.41 | 2.86 | - | ok |
| heaviest units standing idle, longest min | 0.94 | 0.67 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.33 | 0.17 | 0.00 | worse, within noise (61% of resamples) |
| factories ordered with no metal for them, per seat | 1.33 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 38.92 | 32.45 | - | ok |
| same costly building started again unpaid /10min | 0.94 | 1.05 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.44 | -3.92 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.45 | - | ok |
| standout share of army (neg) | 0.42 | 0.07 | - | ok |
| metal lost to shorter-ranged killers /10min | 2391.25 | 3395.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (4)** over 6 games (6 of our seats, 6 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
