<!-- meta {"date": "2026-11-28", "topic": "release-gate", "title": "v0.5.23 with turrets weighed against arrivals vs v0.5.18, 24 games", "games": 24, "W": 6, "L": 5, "w": 5, "l": 8, "inc20": 1.21, "verdict": ""} -->
# v0.5.23 with turrets weighed against arrivals vs v0.5.18, 24 games

- **Date:** 2026-11-28
- **Topic:** release-gate
- **Purpose:** The same 24 games as the two v0.5.23 gate pages (maps, seeds, factions, both start sides) with one change: a gun site's sighted threat is capped at the recent mean arrival (uncommitted on d3bfae73)
- **Result:** 24 games: won 6, lost 5, timeouts ahead 5, behind 8; income at 20 min x1.21 ours/theirs
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.18
- **Code:** Apex-v0.5.18 = `927ff16c17+512c8555dbd3` (24 games); Apexrel520-lane-rel520 = `d3bfae73d3+f6e02d6024c2` (24 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.18 --map Carrot Mountains v2.0 --minutes 30 --seed 1 --speed 20 --handicap 50,50 --sides Armada,Armada --ai-option armynet=0 --ai-option apex_safety_net=1 --ai-option-b armynet=0 --out matches/gate23c-CarrotMo-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | w | 30.0 | x0.48 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CarrotMo-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 2 | 0 | W | 22.79 | x6.63 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CarrotMo-s2` |
| 2 | Carrot Mountains v2.0 | Cortex | 3 | 0 | w | 30.0 | x0.96 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CarrotMo-s3` |
| 3 | Carrot Mountains v2.0 | Cortex | 4 | 0 | l | 30.0 | x0.92 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CarrotMo-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 30.0 | x2.98 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CometCat-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | l | 30.0 | x1.08 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CometCat-s2` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 30.0 | x0.79 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CometCat-s3` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | l | 30.0 | x0.88 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-CometCat-s4` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 0 | W | 21.87 | x31.44 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-RedComet-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 2 | 0 | L | 18.85 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-RedComet-s2` |
| 10 | Red Comet Remake 1.8 | Cortex | 3 | 0 | W | 28.15 | x3.09 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-RedComet-s3` |
| 11 | Red Comet Remake 1.8 | Cortex | 4 | 0 | l | 30.0 | x0.60 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23c-RedComet-s4` |
| 12 | Carrot Mountains v2.0 | Armada | 1 | 1 | L | 16.74 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CarrotMo-s1` |
| 13 | Carrot Mountains v2.0 | Armada | 2 | 1 | l | 30.0 | x0.82 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CarrotMo-s2` |
| 14 | Carrot Mountains v2.0 | Cortex | 3 | 1 | l | 30.0 | x0.56 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CarrotMo-s3` |
| 15 | Carrot Mountains v2.0 | Cortex | 4 | 1 | W | 27.93 | x2.50 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CarrotMo-s4` |
| 16 | Comet Catcher Remake 1.8 | Armada | 1 | 1 | L | 24.11 | x0.24 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CometCat-s1` |
| 17 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | l | 30.0 | x0.51 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CometCat-s2` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 3 | 1 | L | 22.96 | x0.17 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CometCat-s3` |
| 19 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | W | 24.55 | x5.44 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-CometCat-s4` |
| 20 | Red Comet Remake 1.8 | Armada | 1 | 1 | l | 30.0 | x0.75 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-RedComet-s1` |
| 21 | Red Comet Remake 1.8 | Armada | 2 | 1 | w | 30.0 | x1.07 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-RedComet-s2` |
| 22 | Red Comet Remake 1.8 | Cortex | 3 | 1 | W | 25.04 | x3.11 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-RedComet-s3` |
| 23 | Red Comet Remake 1.8 | Cortex | 4 | 1 | L | 27.28 | x0.58 | 927ff16c17+512c8555dbd3, d3bfae73d3+f6e02d6024c2 | `matches/gate23d-RedComet-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.72 | 2.44 | - | ok |
| t2->4th moho (min) | 5.20 | 5.12 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.34 | 0.43 | 0.00 | ok, short of aim |
| adv plant frame x | 2.70 | 2.43 | 1.50 | ok, short of aim |
| near-done /10k built | 0.27 | 0.49 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.13 | 1.25 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.26 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 86.37 | 555.03 | 0.00 | ok, short of aim |
| oldest plant order min | 2.41 | 2.19 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.17 | 0.00 | ok |
| com minutes on their half | 0.83 | 0.75 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.62 | 0.92 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 12.20 | 16.33 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -19.13 | -14.47 | - | ok |
| their army / ours, 8-12 min | 0.75 | 0.60 | - | ok |
| lost per killed | 1.44 | 1.96 | - | ok |
| reclaimed / killed (neg) | -0.15 | -0.15 | - | ok |
| bare-hands minutes | 0.08 | 0.50 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.36 | - | ok |
| army joins fights late | 0.29 | 0.27 | - | ok |
| buildings killed with the commander away | 0.80 | 0.84 | - | ok |
| buildings killed unanswered | 0.12 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.03 | - | ok |
| minutes without a land lab | 0.02 | 0.14 | 0.00 | ok, short of aim |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.19 | 0.21 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.61 | 0.41 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.35 | 0.46 | 0.00 | ok, short of aim |
| runs turned back | 0.04 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.08 | 0.00 | ok |
| army stuck /10min/1k army | 3.78 | 3.74 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.48 | -1.53 | - | ok |
| army share (neg) | 0.44 | 0.36 | - | ok |
| -log income at 20 | -5.59 | -5.25 | - | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **PASS** over 24 games (24 of our seats, 24 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
