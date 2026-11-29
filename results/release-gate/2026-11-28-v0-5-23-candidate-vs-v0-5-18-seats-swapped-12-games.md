<!-- meta {"date": "2026-11-28", "topic": "release-gate", "title": "v0.5.23 candidate vs v0.5.18, seats swapped, 12 games", "games": 12, "W": 2, "L": 4, "w": 2, "l": 3, "inc20": 0.53, "verdict": ""} -->
# v0.5.23 candidate vs v0.5.18, seats swapped, 12 games

- **Date:** 2026-11-28
- **Topic:** release-gate
- **Purpose:** Second half of the v0.5.23 release gate: the same maps, seeds and factions as the first 12 with our AI on the other start side (d3bfae73 script, rel520 DLL, apex_safety_net=1, army model off)
- **Result:** 12 games: won 2, lost 4, timeouts ahead 2, behind 3; income at 20 min x0.53 ours/theirs
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.18
- **Code:** Apex-v0.5.18 = `927ff16c17+512c8555dbd3` (12 games); Apexrel520-lane-rel520 = `d3bfae73d3+e0d9f8536d70` (12 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apex:v0.5.18 --b Apexrel520:lane-rel520 --map Carrot Mountains v2.0 --minutes 30 --seed 1 --speed 20 --handicap 50,50 --sides Armada,Armada --ai-option armynet=0 --ai-option-b apex_safety_net=1 --ai-option-b armynet=0 --out matches/gate23b-CarrotMo-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 1 | L | 25.95 | x0.29 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CarrotMo-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 2 | 1 | L | 20.14 | x0.04 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CarrotMo-s2` |
| 2 | Carrot Mountains v2.0 | Cortex | 3 | 1 | l | 30.0 | x0.79 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CarrotMo-s3` |
| 3 | Carrot Mountains v2.0 | Cortex | 4 | 1 | l | 30.0 | x0.42 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CarrotMo-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | w | 30.0 | x1.34 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CometCat-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | - | 30.0 | x0.41 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CometCat-s2` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 3 | 1 | W | 26.27 | x3.23 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CometCat-s3` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | L | 21.23 | x0.63 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-CometCat-s4` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 1 | L | 21.77 | x0.04 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-RedComet-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 2 | 1 | W | 27.95 | x0.97 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-RedComet-s2` |
| 10 | Red Comet Remake 1.8 | Cortex | 3 | 1 | l | 30.0 | x1.70 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-RedComet-s3` |
| 11 | Red Comet Remake 1.8 | Cortex | 4 | 1 | w | 30.0 | x1.48 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23b-RedComet-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.03 | 2.56 | - | ok |
| t2->4th moho (min) | 5.51 | 5.31 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.38 | 0.00 | ok, short of aim |
| adv plant frame x | 2.17 | 3.52 | 1.50 | ok, short of aim |
| near-done /10k built | 0.33 | 0.62 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.92 | 1.42 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.33 | 0.67 | 0.00 | ok, short of aim |
| base lost /covered min | 1891.28 | 16.86 | 0.00 | worse, within noise (82% of resamples) |
| oldest plant order min | 2.34 | 2.33 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.17 | 0.00 | ok |
| com minutes on their half | 1.38 | 1.08 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.42 | 0.58 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 15.29 | 11.41 | 0.00 | worse, within noise (83% of resamples) |
| their mex killed /10min (neg) | -16.08 | -17.80 | - | ok |
| their army / ours, 8-12 min | 1.01 | 0.49 | - | FAIL (worse than release, 97% of resamples) |
| lost per killed | 1.74 | 1.17 | - | worse, within noise (72% of resamples) |
| reclaimed / killed (neg) | -0.17 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.17 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.31 | - | worse, within noise (67% of resamples) |
| army joins fights late | 0.28 | 0.25 | - | ok |
| buildings killed with the commander away | 0.82 | 0.83 | - | ok |
| buildings killed unanswered | 0.18 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.03 | 0.00 | 0.00 | ok, short of aim |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.20 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.66 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.49 | 0.28 | 0.00 | worse, within noise (84% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.08 | 0.00 | 0.00 | ok, short of aim |
| army stuck /10min/1k army | 4.79 | 3.18 | 0.00 | worse, within noise (65% of resamples) |
| ground given up share | 0.30 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.59 | -1.61 | - | ok |
| army share (neg) | 0.43 | 0.37 | - | ok |
| -log income at 20 | -5.03 | -5.15 | - | ok |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (2)** over 12 games (12 of our seats, 12 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
