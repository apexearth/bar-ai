<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "Carrot vs v0.5.28: baseline planner (original, no idle fix), 1v1, 60 min", "games": 12, "W": 1, "L": 11, "w": 0, "l": 0, "inc20": 0.97, "verdict": ""} -->
# Carrot vs v0.5.28: baseline planner (original, no idle fix), 1v1, 60 min

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** His 12-13 ask: 12 games on a big map to remove luck and see whether we scale. The planner build loses: ahead at minute 10, then no advanced lab (94 starts for 10 labs over both opponents, 80 of 101 failed labs dropped by the planner's own leave at under 5%), a third of started metal dropped (releases 6-7%), 26% of planner constructor time on jobs that failed. The v0.5.23 half is its own page.
- **Result:** 12 games: won 1, lost 11, timeouts ahead 0, behind 0; income at 20 min x0.97 ours/theirs
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+8ed79528f3fe` (12 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 60 min
- **Runs:** tournaments\20261213-151658-carrot-v0528-Cortex, tournaments\20261213-160447-carrot-v0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 60 --seed 8311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-151658-carrot-v0528-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-44244 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Cortex | 8311 | 0 | L | 26.56 | x0.69 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-151658-carrot-v0528-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Cortex | 8311 | 1 | L | 31.89 | x1.64 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-151658-carrot-v0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Cortex | 8312 | 0 | L | 39.2 | x1.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-151658-carrot-v0528-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Cortex | 8312 | 1 | L | 23.81 | x0.52 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-151658-carrot-v0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Cortex | 8313 | 0 | L | 58.23 | x1.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-151658-carrot-v0528-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Cortex | 8313 | 1 | W | 10.4 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-151658-carrot-v0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8311 | 0 | L | 29.23 | x0.73 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-160447-carrot-v0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8311 | 1 | L | 31.76 | x0.91 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-160447-carrot-v0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 8 | Carrot Mountains v2.0 | Armada | 8312 | 0 | L | 35.27 | x1.23 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-160447-carrot-v0528-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 9 | Carrot Mountains v2.0 | Armada | 8312 | 1 | L | 31.44 | x0.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-160447-carrot-v0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 10 | Carrot Mountains v2.0 | Armada | 8313 | 0 | L | 30.45 | x0.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-160447-carrot-v0528-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 11 | Carrot Mountains v2.0 | Armada | 8313 | 1 | L | 30.33 | x0.86 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-160447-carrot-v0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.44 | 3.45 | - | ok |
| t2->4th moho (min) | 3.74 | 5.74 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.43 | 0.31 | 0.00 | worse, within noise (56% of resamples) |
| adv plant frame x | 8.97 | 4.83 | 1.50 | worse, within noise (86% of resamples) |
| near-done /10k built | 0.01 | 0.28 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.14 | 1.55 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.57 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 1745.56 | 74.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.80 | 2.71 | - | ok |
| no t2 by minute 20 | 0.73 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.17 | 0.12 | - | ok |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| mex lost to ticks by 10 min | 2.58 | 3.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.68 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.25 | 0.08 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.61 | 0.57 | - | ok |
| raider repeat kills /10min | 30.16 | 15.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -19.65 | -41.01 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.40 | 0.50 | - | ok |
| lost per killed | 3.81 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.11 | - | ok |
| bare-hands minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.44 | 0.36 | - | worse, within noise (70% of resamples) |
| army joins fights late | 0.24 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.16 | 14.82 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 4.57 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.94 | - | ok |
| buildings killed unanswered | 0.26 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.24 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2442.50 | -3150.00 | - | worse, within noise (74% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.32 | -10.52 | - | FAIL (worse than release, 92% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 38.67 | 20.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.31 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.25 | 0.11 | 0.00 | worse, within noise (76% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.26 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.04 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.17 | 0.00 | ok |
| army stuck /10min/1k army | 6.16 | 3.23 | 0.00 | FAIL (worse than release, 92% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.67 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.04 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.72 | 0.49 | - | FAIL (worse than release, 97% of resamples) |
| air kills worth less than the plane | 0.63 | 0.63 | - | ok |
| strike wing size at first contact (neg) | -5.00 | -4.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.10 | 0.00 | worse, within noise (43% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.26 | 0.00 | ok, short of aim |
| ground given up share | 0.34 | 0.28 | 0.00 | worse, within noise (64% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.54 | -1.30 | - | ok |
| advanced lab copies before the gantry | 0.91 | 5.00 | 0.00 | ok, short of aim |
| first gantry order minute | 30.00 | 25.87 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 1.17 | 0.58 | 0.00 | worse, within noise (74% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.66 | - | ok |
| army share (neg) | 0.53 | 0.50 | - | ok |
| share of the game stalled on energy | 0.40 | 0.32 | - | worse, within noise (78% of resamples) |
| share of the game stalled on metal | 0.05 | 0.06 | - | ok |
| -log income at 20 | -5.59 | -5.69 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 9.54 | 6.26 | - | worse, within noise (89% of resamples) |
| heaviest units standing idle, longest min | - | 1.61 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.56 | 1.83 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.33 | 0.08 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -1.00 | - | n/a |
| large sites open, seconds of income | 3.39 | 42.63 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 0.96 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.25 | -10.55 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.21 | - | worse, within noise (76% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4424.58 | 4587.40 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (15)** over 6 games (12 of our seats, 12 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
