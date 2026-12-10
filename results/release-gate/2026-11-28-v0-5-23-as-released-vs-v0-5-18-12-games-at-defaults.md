<!-- meta {"date": "2026-11-28", "topic": "release-gate", "title": "v0.5.23 as released vs v0.5.18, 12 games at defaults", "games": 12, "W": 4, "L": 1, "w": 1, "l": 6, "inc20": 1.51, "verdict": ""} -->
# v0.5.23 as released vs v0.5.18, 12 games at defaults

- **Date:** 2026-11-28
- **Topic:** release-gate
- **Purpose:** The released v0.5.23 tree (ea68e613 script, rel520 DLL, defaults, army model off) on the same 12 games as the record batch, which had also counted enemy aircraft only while fresh
- **Result:** 12 games: won 4, lost 1, timeouts ahead 1, behind 6; income at 20 min x1.51 ours/theirs
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.18
- **Code:** Apex-v0.5.18 = `927ff16c17+512c8555dbd3` (12 games); Apexrel520-lane-rel520 = `d3bfae73d3+9dece5d820de` (12 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.18 --map Carrot Mountains v2.0 --minutes 30 --seed 1 --speed 20 --handicap 50,50 --sides Armada,Armada --ai-option armynet=0 --ai-option-b armynet=0 --out matches/gate23f-CarrotMo-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | l | 30.0 | x0.66 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CarrotMo-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 2 | 1 | l | 30.0 | x0.67 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CarrotMo-s2` |
| 2 | Carrot Mountains v2.0 | Cortex | 3 | 0 | W | 28.15 | x4.24 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CarrotMo-s3` |
| 3 | Carrot Mountains v2.0 | Cortex | 4 | 1 | l | 30.0 | x1.32 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CarrotMo-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 15.35 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CometCat-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | W | 22.99 | x5.99 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CometCat-s2` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | L | 9.58 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CometCat-s3` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | l | 30.0 | x1.14 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-CometCat-s4` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 0 | w | 30.0 | x1.02 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-RedComet-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 2 | 1 | l | 30.0 | x0.46 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-RedComet-s2` |
| 10 | Red Comet Remake 1.8 | Cortex | 3 | 0 | W | 21.27 | x10.41 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-RedComet-s3` |
| 11 | Red Comet Remake 1.8 | Cortex | 4 | 1 | l | 30.0 | x0.73 | 927ff16c17+512c8555dbd3, d3bfae73d3+9dece5d820de | `matches/gate23f-RedComet-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.29 | 2.13 | - | ok |
| t2->4th moho (min) | 5.11 | 5.63 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.26 | 0.40 | 0.00 | ok, short of aim |
| adv plant frame x | 2.06 | 2.51 | 1.50 | ok, short of aim |
| near-done /10k built | 0.31 | 0.38 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.64 | 1.70 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.36 | 0.40 | 0.00 | ok, short of aim |
| base lost /covered min | 186.22 | 219.44 | 0.00 | ok, short of aim |
| oldest plant order min | 2.86 | 2.52 | - | ok |
| no t2 by minute 20 | 0.00 | 0.10 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.71 | 0.08 | - | worse, within noise (58% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.42 | 0.58 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 13.46 | 12.97 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -16.07 | -14.82 | - | ok |
| their army / ours, 8-12 min | 0.78 | 0.66 | - | ok |
| lost per killed | 1.28 | 1.66 | - | ok |
| reclaimed / killed (neg) | -0.16 | -0.17 | - | ok |
| bare-hands minutes | 0.00 | 0.17 | 0.00 | ok |
| mex done by 3 min (neg) | -6.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.33 | - | ok |
| army joins fights late | 0.29 | 0.21 | - | worse, within noise (77% of resamples) |
| buildings killed with the commander away | 0.80 | 0.80 | - | ok |
| buildings killed unanswered | 0.13 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.19 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.31 | 0.87 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.36 | 0.40 | 0.00 | ok, short of aim |
| runs turned back | 0.09 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.57 | 2.95 | 0.00 | ok, short of aim |
| ground given up share | 0.29 | 0.28 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.69 | -1.72 | - | ok |
| army share (neg) | 0.43 | 0.41 | - | ok |
| -log income at 20 | -5.50 | -5.09 | - | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **PASS** over 12 games (12 of our seats, 12 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
