<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "Carrot cfix plant vs v0.5.28: original planner + whole-loss leave + handoff, 1v1 60 min", "games": 12, "W": 1, "L": 11, "w": 0, "l": 0, "inc20": 0.96, "verdict": ""} -->
# Carrot cfix plant vs v0.5.28: original planner + whole-loss leave + handoff, 1v1 60 min

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** His 12-13 ask that constructors stop dropping work. Same seeds as the baseline (8311). Dropped share 0.30 -> 0.19 (release 0.04-0.06), wasted constructor time 185 -> 139 min a game (Cortex half), long trips arriving 25% -> 33%; first advanced plant still a median 19 min against 12-15. Win rate did not move.
- **Result:** 12 games: won 1, lost 11, timeouts ahead 0, behind 0; income at 20 min x0.96 ours/theirs
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+c6613ad884d6` (12 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 60 min
- **Runs:** tournaments\20261213-163136-cfix-p-v0528-Cortex, tournaments\20261213-175041-cfix-p-v0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 60 --seed 8311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-163136-cfix-p-v0528-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-18416 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Cortex | 8311 | 0 | L | 40.65 | x1.41 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-163136-cfix-p-v0528-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Cortex | 8311 | 1 | L | 50.54 | x0.51 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-163136-cfix-p-v0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Cortex | 8312 | 0 | L | 41.63 | x1.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-163136-cfix-p-v0528-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Cortex | 8312 | 1 | L | 37.83 | x1.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-163136-cfix-p-v0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Cortex | 8313 | 0 | L | 29.57 | x0.46 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-163136-cfix-p-v0528-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Cortex | 8313 | 1 | L | 29.24 | x0.83 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-163136-cfix-p-v0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8311 | 0 | L | 32.87 | x1.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-175041-cfix-p-v0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8311 | 1 | L | 58.6 | x1.24 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-175041-cfix-p-v0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 8 | Carrot Mountains v2.0 | Armada | 8312 | 0 | L | 32.33 | x0.88 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-175041-cfix-p-v0528-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 9 | Carrot Mountains v2.0 | Armada | 8312 | 1 | W | 50.15 | x1.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-175041-cfix-p-v0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 10 | Carrot Mountains v2.0 | Armada | 8313 | 0 | L | 31.86 | x0.85 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-175041-cfix-p-v0528-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 11 | Carrot Mountains v2.0 | Armada | 8313 | 1 | L | 33.85 | x1.00 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c6613ad884d6 | `tournaments/20261213-175041-cfix-p-v0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.79 | 3.04 | - | ok |
| t2->4th moho (min) | 5.83 | 5.20 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.38 | 0.47 | 0.00 | ok, short of aim |
| adv plant frame x | 4.88 | 2.94 | 1.50 | worse, within noise (62% of resamples) |
| near-done /10k built | 0.00 | 0.24 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.83 | 0.00 | ok |
| lone t2 con minutes | 0.36 | 0.17 | 0.00 | ok, short of aim |
| base lost /covered min | 2458.36 | 81.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.80 | 4.05 | - | ok |
| no t2 by minute 20 | 0.33 | 0.00 | - | FAIL (worse than release, 91% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.04 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.67 | 1.58 | 0.00 | worse, within noise (72% of resamples) |
| extractors with no turret reaching them | 0.66 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.26 | 0.08 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.70 | 0.53 | - | worse, within noise (87% of resamples) |
| raider repeat kills /10min | 34.37 | 16.63 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -21.12 | -45.28 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.43 | 0.53 | - | ok |
| lost per killed | 2.75 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.12 | - | ok |
| bare-hands minutes | 0.17 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.36 | - | worse, within noise (85% of resamples) |
| army joins fights late | 0.26 | 0.32 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.10 | 16.22 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 11.39 | 7.82 | 0.00 | worse, within noise (83% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.86 | 0.95 | - | ok |
| buildings killed unanswered | 0.27 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.24 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3475.00 | -2390.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.41 | -8.74 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 33.25 | 27.83 | 0.00 | worse, within noise (80% of resamples) |
| share of started buildings dropped | 0.15 | 0.05 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes at 200+ metal income with no gantry | 22.67 | 15.67 | 0.00 | FAIL (worse than release, 98% of resamples) |
| advanced plants standing before the first gantry | 5.58 | 5.75 | - | ok |
| defence under half its target while buildings die | 0.19 | 0.08 | 0.00 | worse, within noise (52% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.82 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.21 | 0.11 | 0.00 | ok, short of aim |
| runs turned back | 0.10 | 0.08 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.31 | 2.46 | 0.00 | worse, within noise (83% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.58 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.55 | 0.06 | - | worse, within noise (68% of resamples) |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.74 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.73 | 0.62 | - | worse, within noise (77% of resamples) |
| strike wing size at first contact (neg) | -3.00 | -5.00 | - | worse, within noise (72% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.30 | 0.17 | 0.00 | worse, within noise (88% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.24 | 0.00 | ok, short of aim |
| ground given up share | 0.38 | 0.33 | 0.00 | worse, within noise (52% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.59 | -1.60 | - | ok |
| advanced lab copies before the gantry | 2.83 | 7.83 | 0.00 | ok, short of aim |
| first gantry order minute | 34.00 | 28.05 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 2.08 | 0.92 | 0.00 | FAIL (worse than release, 100% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.68 | - | ok |
| army share (neg) | 0.53 | 0.57 | - | worse, within noise (68% of resamples) |
| share of the game stalled on energy | 0.46 | 0.46 | - | ok |
| share of the game stalled on metal | 0.03 | 0.07 | - | ok |
| -log income at 20 | -5.71 | -5.79 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.71 | 8.01 | - | ok |
| heaviest units standing idle, longest min | - | 1.75 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.90 | 3.97 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | 0.08 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -0.67 | - | n/a |
| large sites open, seconds of income | 4.00 | 35.33 | - | ok |
| same costly building started again unpaid /10min | 0.03 | 0.64 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.05 | -10.79 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.19 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 5252.60 | 6800.62 | 0.00 | ok, short of aim |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (15)** over 6 games (12 of our seats, 12 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
