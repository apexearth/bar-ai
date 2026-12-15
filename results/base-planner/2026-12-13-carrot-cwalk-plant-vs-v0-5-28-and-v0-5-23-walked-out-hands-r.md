<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "Carrot cwalk plant vs v0.5.28 and v0.5.23: walked-out hands released, extractor hold by claim rate, 1v1 60 min", "games": 14, "W": 0, "L": 14, "w": 0, "l": 0, "inc20": 0.72, "verdict": ""} -->
# Carrot cwalk plant vs v0.5.28 and v0.5.23: walked-out hands released, extractor hold by claim rate, 1v1 60 min

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** His 12-13 ask that constructors stop dropping work: hands in enemy reach are released, extractor holds let go by worth per second of walk left. Lost 0-14 across both releases (stopped early, the result was decided); no improvement on the cfix build. Factory pricing (first lab, copies, advanced labs by throughput) was found broken in the same planner and is the next build.
- **Result:** 14 games: won 0, lost 14, timeouts ahead 0, behind 0; income at 20 min x0.72 ours/theirs
- **Game build tested:** test-32189-2da8472 (14 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (6 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+63b4c8f65c35` (14 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 60 min
- **Runs:** tournaments\20261213-185754-cwalk-p-v0523-Cortex, tournaments\20261213-185754-cwalk-p-v0528-Cortex, tournaments\20261213-194209-cwalk-p-v0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 60 --seed 8311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-185754-cwalk-p-v0528-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-36032 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Cortex | 8311 | 0 | L | 28.24 | x0.60 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-185754-cwalk-p-v0528-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Cortex | 8311 | 1 | L | 27.93 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-185754-cwalk-p-v0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Cortex | 8312 | 0 | L | 23.7 | x0.40 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-185754-cwalk-p-v0528-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Cortex | 8312 | 1 | L | 29.84 | x0.76 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-185754-cwalk-p-v0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Cortex | 8313 | 0 | L | 26.86 | x0.54 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-185754-cwalk-p-v0528-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Cortex | 8313 | 1 | L | 32.28 | x0.90 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-185754-cwalk-p-v0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Cortex | 8311 | 0 | L | 46.77 | x1.63 | 7f1d6f0942+63b4c8f65c35, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-185754-cwalk-p-v0523-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Cortex | 8311 | 1 | L | 28.17 | x0.39 | 7f1d6f0942+63b4c8f65c35, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-185754-cwalk-p-v0523-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 8 | Carrot Mountains v2.0 | Cortex | 8312 | 0 | L | 34.72 | x0.83 | 7f1d6f0942+63b4c8f65c35, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-185754-cwalk-p-v0523-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 9 | Carrot Mountains v2.0 | Cortex | 8312 | 1 | L | 21.74 | x0.42 | 7f1d6f0942+63b4c8f65c35, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-185754-cwalk-p-v0523-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 10 | Carrot Mountains v2.0 | Cortex | 8313 | 0 | L | 26.65 | x0.56 | 7f1d6f0942+63b4c8f65c35, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-185754-cwalk-p-v0523-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Carrot_Mountains_v2.0` |
| 11 | Carrot Mountains v2.0 | Cortex | 8313 | 1 | L | 36.07 | x1.29 | 7f1d6f0942+63b4c8f65c35, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-185754-cwalk-p-v0523-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 12 | Carrot Mountains v2.0 | Armada | 8311 | 0 | L | 35.09 | x1.35 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-194209-cwalk-p-v0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 13 | Carrot Mountains v2.0 | Armada | 8311 | 1 | L | 32.79 | x1.09 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+63b4c8f65c35 | `tournaments/20261213-194209-cwalk-p-v0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.64 | 2.97 | - | ok |
| t2->4th moho (min) | 8.34 | 4.89 | 3.00 | worse, within noise (80% of resamples) |
| lab-job leaves/job | 0.35 | 0.41 | 0.00 | ok, short of aim |
| adv plant frame x | - | 2.36 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.19 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.07 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.14 | 0.00 | ok, short of aim |
| base lost /covered min | 1062.76 | 45.04 | 0.00 | FAIL (worse than release, 94% of resamples) |
| oldest plant order min | 2.58 | 3.21 | - | ok |
| no t2 by minute 20 | 0.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.04 | 0.00 | - | ok |
| com lost on their half | 0.07 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| mex lost to ticks by 10 min | 0.43 | 1.21 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.69 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.34 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.66 | 0.50 | - | worse, within noise (80% of resamples) |
| raider repeat kills /10min | 33.34 | 11.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -16.42 | -51.26 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.51 | 0.49 | - | ok |
| lost per killed | 3.39 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.16 | - | ok |
| bare-hands minutes | 0.86 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.34 | - | worse, within noise (89% of resamples) |
| army joins fights late | 0.24 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.85 | 8.83 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.60 | 6.11 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.95 | - | ok |
| buildings killed unanswered | 0.30 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2120.00 | -1560.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.77 | -9.20 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 26.14 | 18.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.25 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 10.57 | 10.14 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.15 | 3.43 | - | ok |
| defence under half its target while buildings die | 0.33 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.56 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| wiped bomber runs | 0.67 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.07 | 0.00 | ok |
| army stuck /10min/1k army | 5.45 | 2.71 | 0.00 | worse, within noise (87% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 3.17 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.15 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 1.50 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.88 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.86 | 0.59 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -5.00 | -4.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.17 | 0.04 | 0.00 | worse, within noise (76% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.02 | 0.22 | 0.00 | ok, short of aim |
| ground given up share | 0.53 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.86 | -1.47 | - | ok |
| advanced lab copies before the gantry | 0.29 | 2.71 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 24.61 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 0.71 | 0.64 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.67 | - | ok |
| army share (neg) | 0.57 | 0.52 | - | ok |
| share of the game stalled on energy | 0.43 | 0.30 | - | FAIL (worse than release, 94% of resamples) |
| share of the game stalled on metal | 0.07 | 0.05 | - | ok |
| -log income at 20 | -5.53 | -5.89 | - | worse, within noise (80% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 12.98 | 7.95 | - | worse, within noise (89% of resamples) |
| heaviest units standing idle, longest min | - | 2.31 | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.83 | 2.15 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.14 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.29 | 0.71 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 3.41 | 32.05 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.55 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.81 | -8.51 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.22 | - | worse, within noise (64% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4312.82 | 3652.64 | 0.00 | worse, within noise (88% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 12 games (14 of our seats, 14 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
