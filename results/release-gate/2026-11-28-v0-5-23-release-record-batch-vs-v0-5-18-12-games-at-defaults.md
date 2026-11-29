<!-- meta {"date": "2026-11-28", "topic": "release-gate", "title": "v0.5.23 release record batch vs v0.5.18, 12 games at defaults", "games": 12, "W": 0, "L": 5, "w": 3, "l": 4, "inc20": 0.66, "verdict": ""} -->
# v0.5.23 release record batch vs v0.5.18, 12 games at defaults

- **Date:** 2026-11-28
- **Topic:** release-gate
- **Purpose:** The final v0.5.23 tree at its defaults (break-in response on by default, turrets weighed against arrivals, enemy aircraft counted only while fresh; rel520 DLL; army model off) against v0.5.18, seats alternating by seed
- **Result:** 12 games: won 0, lost 5, timeouts ahead 3, behind 4; income at 20 min x0.66 ours/theirs
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.18
- **Code:** Apex-v0.5.18 = `927ff16c17+512c8555dbd3` (12 games); Apexrel520-lane-rel520 = `d3bfae73d3+c6582401bbce` (12 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** [50, 50]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.18 --map Carrot Mountains v2.0 --minutes 30 --seed 1 --speed 20 --handicap 50,50 --sides Armada,Armada --ai-option armynet=0 --ai-option-b armynet=0 --out matches/gate23e-CarrotMo-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 1 | 0 | l | 30.0 | x0.93 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CarrotMo-s1` |
| 1 | Carrot Mountains v2.0 | Armada | 2 | 1 | L | 24.32 | x0.34 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CarrotMo-s2` |
| 2 | Carrot Mountains v2.0 | Cortex | 3 | 0 | w | 30.0 | x1.13 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CarrotMo-s3` |
| 3 | Carrot Mountains v2.0 | Cortex | 4 | 1 | l | 30.0 | x1.22 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CarrotMo-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 30.0 | x0.68 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CometCat-s1` |
| 5 | Comet Catcher Remake 1.8 | Armada | 2 | 1 | L | 28.44 | x0.67 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CometCat-s2` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 30.0 | x0.95 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CometCat-s3` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 4 | 1 | w | 30.0 | x0.54 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-CometCat-s4` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 0 | L | 16.91 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-RedComet-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 2 | 1 | L | 18.01 | - | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-RedComet-s2` |
| 10 | Red Comet Remake 1.8 | Cortex | 3 | 0 | l | 30.0 | x1.53 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-RedComet-s3` |
| 11 | Red Comet Remake 1.8 | Cortex | 4 | 1 | L | 22.34 | x0.11 | 927ff16c17+512c8555dbd3, d3bfae73d3+c6582401bbce | `matches/gate23e-RedComet-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.40 | 2.92 | - | ok |
| t2->4th moho (min) | 5.79 | 5.07 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.40 | 0.22 | 0.00 | worse, within noise (90% of resamples) |
| adv plant frame x | 3.34 | 4.08 | 1.50 | ok, short of aim |
| near-done /10k built | 0.31 | 0.71 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.40 | 1.17 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.40 | 0.17 | 0.00 | ok, short of aim |
| base lost /covered min | 137.50 | 138.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.10 | 2.28 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.12 | 0.71 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.58 | 0.83 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 15.85 | 15.46 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -18.45 | -16.89 | - | ok |
| their army / ours, 8-12 min | 1.07 | 0.52 | - | FAIL (worse than release, 96% of resamples) |
| lost per killed | 2.07 | 1.46 | - | worse, within noise (56% of resamples) |
| reclaimed / killed (neg) | -0.15 | -0.17 | - | ok |
| bare-hands minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -6.00 | - | worse, within noise (84% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.34 | - | worse, within noise (61% of resamples) |
| army joins fights late | 0.27 | 0.26 | - | ok |
| buildings killed with the commander away | 0.78 | 0.89 | - | ok |
| buildings killed unanswered | 0.12 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.23 | 0.21 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.14 | 0.34 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.33 | 0.31 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.72 | 3.32 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.63 | -1.46 | - | ok |
| army share (neg) | 0.47 | 0.34 | - | ok |
| -log income at 20 | -5.21 | -5.63 | - | worse, within noise (82% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (2)** over 12 games (12 of our seats, 12 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
