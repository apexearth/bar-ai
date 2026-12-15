<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "Carrot cfix plant vs v0.5.23: original planner + whole-loss leave + handoff, 1v1 60 min", "games": 12, "W": 3, "L": 8, "w": 0, "l": 1, "inc20": 1.32, "verdict": ""} -->
# Carrot cfix plant vs v0.5.23: original planner + whole-loss leave + handoff, 1v1 60 min

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The same build against v0.5.23 on the baseline seeds.
- **Result:** 12 games: won 3, lost 8, timeouts ahead 0, behind 1; income at 20 min x1.32 ours/theirs
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+c6613ad884d6` (12 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 60 min
- **Runs:** tournaments\20261213-163136-cfix-p-v0523-Cortex, tournaments\20261213-171814-cfix-p-v0523-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Carrot Mountains v2.0 --minutes 60 --seed 8311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-163136-cfix-p-v0523-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-1996 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Cortex | 8311 | 0 | W | 23.52 | x10.27 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-p-v0523-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Cortex | 8311 | 1 | L | 32.48 | x0.55 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-p-v0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Cortex | 8312 | 0 | L | 30.78 | x0.34 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-p-v0523-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Cortex | 8312 | 1 | W | 28.75 | x2.33 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-p-v0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Cortex | 8313 | 0 | L | 26.79 | x0.71 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-p-v0523-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Cortex | 8313 | 1 | L | 32.12 | x0.83 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-163136-cfix-p-v0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8311 | 0 | W | 20.47 | x9.75 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-171814-cfix-p-v0523-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8311 | 1 | L | 24.2 | x0.47 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-171814-cfix-p-v0523-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 8 | Carrot Mountains v2.0 | Armada | 8312 | 0 | l | 60.0 | x1.21 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-171814-cfix-p-v0523-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 9 | Carrot Mountains v2.0 | Armada | 8312 | 1 | L | 36.36 | x1.33 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-171814-cfix-p-v0523-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 10 | Carrot Mountains v2.0 | Armada | 8313 | 0 | L | 40.35 | x1.14 | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-171814-cfix-p-v0523-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 11 | Carrot Mountains v2.0 | Armada | 8313 | 1 | L | 17.47 | - | 7f1d6f0942+c6613ad884d6, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-171814-cfix-p-v0523-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.56 | 3.23 | - | ok |
| t2->4th moho (min) | 5.20 | 5.15 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.39 | 0.39 | 0.00 | ok, short of aim |
| adv plant frame x | 9.66 | 3.07 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.27 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 2.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.17 | 0.00 | ok |
| base lost /covered min | 1115.30 | 103.85 | 0.00 | worse, within noise (71% of resamples) |
| oldest plant order min | 2.77 | 3.37 | - | ok |
| no t2 by minute 20 | 0.55 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.04 | 0.08 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.83 | 2.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.63 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.24 | 0.07 | - | FAIL (worse than release, 93% of resamples) |
| gun metal guarding less than its cost | 0.64 | 0.53 | - | worse, within noise (67% of resamples) |
| raider repeat kills /10min | 24.43 | 16.02 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -20.38 | -35.17 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.44 | 0.97 | - | ok |
| lost per killed | 2.90 | 0.88 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.15 | -0.11 | - | ok |
| bare-hands minutes | 0.83 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.47 | - | ok |
| army joins fights late | 0.27 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.05 | 14.56 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.10 | 5.89 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.79 | 0.85 | - | ok |
| buildings killed unanswered | 0.26 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.23 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.09 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2405.00 | -3072.50 | - | worse, within noise (60% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.74 | -10.39 | - | worse, within noise (62% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 29.17 | 18.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.23 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 13.17 | 7.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced plants standing before the first gantry | 3.42 | 2.33 | - | worse, within noise (87% of resamples) |
| defence under half its target while buildings die | 0.31 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.55 | 0.47 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.26 | 0.05 | 0.00 | worse, within noise (63% of resamples) |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.97 | 3.31 | 0.00 | worse, within noise (67% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.89 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.22 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 1.83 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.67 | 0.59 | - | worse, within noise (57% of resamples) |
| air kills worth less than the plane | 0.68 | 0.63 | - | ok |
| strike wing size at first contact (neg) | -4.50 | -3.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.12 | 0.21 | 0.00 | ok, short of aim |
| ground given up share | 0.44 | 0.32 | 0.00 | worse, within noise (84% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.57 | -1.71 | - | worse, within noise (61% of resamples) |
| advanced lab copies before the gantry | 1.25 | 3.00 | 0.00 | ok, short of aim |
| first gantry order minute | 29.00 | 22.77 | - | FAIL (worse than release, 92% of resamples) |
| ground cleared then not built on | 0.83 | 0.92 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.70 | - | ok |
| army share (neg) | 0.47 | 0.50 | - | ok |
| share of the game stalled on energy | 0.40 | 0.35 | - | ok |
| share of the game stalled on metal | 0.06 | 0.07 | - | ok |
| -log income at 20 | -5.70 | -5.65 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 8.34 | 6.73 | - | ok |
| heaviest units standing idle, longest min | - | 1.94 | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.08 | 2.65 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.92 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 0.33 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 6.32 | 31.15 | - | ok |
| same costly building started again unpaid /10min | 0.08 | 0.53 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.95 | -6.36 | - | ok |
| largest unit type, share of army metal | 0.28 | 0.22 | - | worse, within noise (70% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2281.04 | 4171.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (15)** over 6 games (12 of our seats, 12 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
