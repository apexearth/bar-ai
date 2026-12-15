<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: energy shared, not queued", "games": 8, "W": 0, "L": 3, "w": 2, "l": 3, "inc20": 0.75, "verdict": "Worse: 0-3, 5 undecided; lost per killed 2.18 vs 0.89. Mix moved as meant (min 20: advsol 4->10, solars 41->23, first fusions) but energy 2,363 vs 5,012 and metal spent 92 vs 263 m/s; spilled 34% vs 6%. Kept as the base for the upkeep fix: the planner still counted building upkeep as energy to build with."} -->
# Carrot vs v0.5.28: energy shared, not queued

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: energy lags, we cannot spend metal, the jump to T2 needs energy planned ahead. A build's energy wait is its lathe time stretched by total demand over income (the engine's shared stall), and energy is priced in metal at 1/spend ratio, not power over the free surplus.
- **Result:** 8 games: won 0, lost 3, timeouts ahead 2, behind 3; income at 20 min x0.75 ours/theirs
- **Verdict:** Worse: 0-3, 5 undecided; lost per killed 2.18 vs 0.89. Mix moved as meant (min 20: advsol 4->10, solars 41->23, first fusions) but energy 2,363 vs 5,012 and metal spent 92 vs 263 m/s; spilled 34% vs 6%. Kept as the base for the upkeep fix: the planner still counted building upkeep as energy to build with.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+d22673c8cd5b` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-110417-eshare
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-110417-eshare\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-11456 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x1.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.83 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x2.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 16.85 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 22.24 | x0.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x1.80 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 23.62 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d22673c8cd5b | `tournaments/20261214-110417-eshare/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.74 | 2.21 | - | worse, within noise (74% of resamples) |
| t2->4th moho (min) | 5.66 | 4.72 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.58 | 0.39 | 0.00 | worse, within noise (66% of resamples) |
| -income at T2 start | -58.20 | -49.44 | - | ok |
| adv plant frame x | - | 2.92 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.17 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 134.33 | 102.73 | 0.00 | ok, short of aim |
| oldest plant order min | 1.58 | 1.55 | - | ok |
| no t2 by minute 20 | 0.43 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 2.06 | 0.12 | - | FAIL (worse than release, 92% of resamples) |
| com lost on their half | 0.25 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| mex lost to ticks by 10 min | 1.62 | 3.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.70 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.87 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.34 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.29 | 0.14 | - | FAIL (worse than release, 92% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.52 | - | ok |
| raider repeat kills /10min | 13.48 | 9.11 | 0.00 | FAIL (worse than release, 91% of resamples) |
| their mex killed /10min (neg) | -14.69 | -17.61 | - | worse, within noise (64% of resamples) |
| their army / ours, 8-12 min | 0.54 | 0.50 | - | ok |
| lost per killed | 2.18 | 0.89 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.15 | -0.17 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (58% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.42 | - | ok |
| army joins fights late | 0.29 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.03 | 7.47 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.47 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.93 | 0.93 | - | ok |
| buildings killed unanswered | 0.18 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.24 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.07 | - | ok |
| minutes without a land lab | 0.20 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2980.00 | -2645.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.76 | -9.59 | - | worse, within noise (65% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.00 | 10.88 | 0.00 | worse, within noise (79% of resamples) |
| share of started buildings dropped | 0.23 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 4.00 | 5.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.86 | 2.38 | - | ok |
| defence under half its target while buildings die | 0.28 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.09 | 0.00 | 0.00 | worse, within noise (51% of resamples) |
| wiped bomber runs | 0.00 | 0.42 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.97 | 7.05 | 0.00 | worse, within noise (72% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.51 | 0.45 | - | worse, within noise (43% of resamples) |
| air kills worth less than the plane | 0.84 | 0.45 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -1.75 | -2.25 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.17 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.18 | 0.28 | 0.00 | ok, short of aim |
| ground given up share | 0.31 | 0.24 | 0.00 | worse, within noise (60% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.54 | -1.54 | - | ok |
| advanced lab copies before the gantry | 0.25 | 1.62 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 22.64 | - | worse, within noise (32% of resamples) |
| ground cleared then not built on | 0.38 | 1.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.74 | - | ok |
| army share (neg) | 0.53 | 0.49 | - | ok |
| share of the game stalled on energy | 0.24 | 0.26 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.20 | - | ok |
| share of the game stalled on metal | 0.10 | 0.12 | - | ok |
| -log income at 20 | -5.64 | -5.69 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 1.50 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.97 | 26.05 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 1.59 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.22 | -3.06 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.19 | - | worse, within noise (86% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2240.00 | 1922.73 | 0.00 | worse, within noise (48% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 8 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
