<!-- meta {"date": "2026-11-28", "topic": "release-gate", "title": "v0.5.23 candidate vs v0.5.18, 12 games, break-in response on", "games": 12, "W": 4, "L": 3, "w": 3, "l": 2, "inc20": 0.91, "verdict": ""} -->
# v0.5.23 candidate vs v0.5.18, 12 games, break-in response on

- **Date:** 2026-11-28
- **Topic:** release-gate
- **Purpose:** Release gate for v0.5.23: d3bfae73 script with the rel520 DLL, apex_safety_net=1, army model off both sides, against v0.5.18 at +50 on three maps and both factions
- **Result:** 12 games: won 4, lost 3, timeouts ahead 3, behind 2; income at 20 min x0.91 ours/theirs
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.18
- **Code:** Apex-v0.5.18 = `927ff16c17+512c8555dbd3` (12 games); Apexrel520-lane-rel520 = `d3bfae73d3+e0d9f8536d70` (12 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.18 --map Carrot Mountains v2.0 --minutes 30 --seed 1 --speed 20 --handicap 50,50 --sides Armada,Armada --ai-option armynet=0 --ai-option apex_safety_net=1 --ai-option-b armynet=0 --out matches/gate23-CarrotMo-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | W | 18.87 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CarrotMo-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 2 | 0 | W | 19.17 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CarrotMo-s2` |
| 2 | Carrot Mountains v2.0 | Cortex | 3 | 0 | l | 30.0 | x0.62 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CarrotMo-s3` |
| 3 | Carrot Mountains v2.0 | Cortex | 4 | 0 | W | 23.99 | x5.91 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CarrotMo-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | W | 26.66 | x1.72 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CometCat-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2 | 0 | w | 30.0 | x1.66 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CometCat-s2` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 30.0 | x2.06 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CometCat-s3` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | w | 30.0 | x1.20 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-CometCat-s4` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 0 | L | 25.6 | x0.27 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-RedComet-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 2 | 0 | l | 30.0 | x0.39 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-RedComet-s2` |
| 10 | Red Comet Remake 1.8 | Cortex | 3 | 0 | L | 28.16 | x0.47 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-RedComet-s3` |
| 11 | Red Comet Remake 1.8 | Cortex | 4 | 0 | L | 23.33 | x0.30 | 927ff16c17+512c8555dbd3, d3bfae73d3+e0d9f8536d70 | `matches/gate23-RedComet-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.41 | 2.65 | - | ok |
| t2->4th moho (min) | 5.06 | 5.65 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.41 | 0.40 | 0.00 | ok, short of aim |
| adv plant frame x | 2.35 | 2.24 | 1.50 | ok, short of aim |
| near-done /10k built | 0.29 | 0.38 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.83 | 1.55 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.33 | 0.36 | 0.00 | ok, short of aim |
| base lost /covered min | 27.78 | 435.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.57 | 3.28 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.08 | 0.62 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.92 | 1.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 13.43 | 17.65 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -19.20 | -13.12 | - | ok |
| their army / ours, 8-12 min | 0.67 | 0.82 | - | ok |
| lost per killed | 0.98 | 2.14 | - | ok |
| reclaimed / killed (neg) | -0.14 | -0.18 | - | ok |
| bare-hands minutes | 0.17 | 0.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.38 | - | ok |
| army joins fights late | 0.30 | 0.23 | - | worse, within noise (78% of resamples) |
| buildings killed with the commander away | 0.81 | 0.81 | - | ok |
| buildings killed unanswered | 0.17 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.02 | 0.00 | 0.00 | ok, short of aim |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.64 | 0.00 | ok |
| wiped bomber runs | 0.47 | 0.55 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.72 | 3.30 | 0.00 | worse, within noise (37% of resamples) |
| ground given up share | 0.20 | 0.32 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.39 | -1.47 | - | ok |
| army share (neg) | 0.45 | 0.34 | - | ok |
| -log income at 20 | -5.50 | -5.06 | - | ok |
| games won or ahead | 0.58 | 0.50 | - | ok |

Contract: **PASS** over 12 games (12 of our seats, 12 release seats); 16 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
