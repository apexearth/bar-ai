<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: consE", "games": 8, "W": 0, "L": 2, "w": 1, "l": 5, "inc20": 0.82, "verdict": "0-2; still banks 3-6k metal; unguarded 0.67 vs 0.22"} -->
# Carrot vs v0.5.28: consE

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Constructor need sized on the slower input
- **Result:** 8 games: won 0, lost 2, timeouts ahead 1, behind 5; income at 20 min x0.82 ours/theirs
- **Verdict:** 0-2; still banks 3-6k metal; unguarded 0.67 vs 0.22
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+534810d4f1ab` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-010122-consE
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-010122-consE\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-9960 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.86 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 20.82 | x1.59 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 19.34 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+534810d4f1ab | `tournaments/20261214-010122-consE/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.54 | 2.46 | - | worse, within noise (81% of resamples) |
| t2->4th moho (min) | 7.02 | 5.32 | 3.00 | worse, within noise (59% of resamples) |
| lab-job leaves/job | 0.26 | 0.38 | 0.00 | ok, short of aim |
| -income at T2 start | -82.40 | -62.55 | - | ok |
| adv plant frame x | 8.53 | 2.84 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.18 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.12 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 738.33 | 39.13 | 0.00 | worse, within noise (71% of resamples) |
| oldest plant order min | 1.27 | 1.46 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 5.31 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| mex lost to ticks by 10 min | 3.12 | 3.88 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.67 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.30 | 0.16 | - | worse, within noise (80% of resamples) |
| gun metal guarding less than its cost | 0.66 | 0.49 | - | worse, within noise (79% of resamples) |
| raider repeat kills /10min | 19.86 | 10.98 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -14.19 | -24.99 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.44 | 0.66 | - | ok |
| lost per killed | 1.97 | 0.89 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.09 | -0.17 | - | FAIL (worse than release, 94% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -7.50 | - | FAIL (worse than release, 92% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.34 | - | worse, within noise (60% of resamples) |
| army joins fights late | 0.24 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.14 | 14.36 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.33 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.86 | 0.90 | - | ok |
| buildings killed unanswered | 0.21 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.18 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3155.00 | -3357.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.43 | -10.56 | - | worse, within noise (68% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 18.50 | 8.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.17 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 6.25 | 6.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.75 | 2.88 | - | ok |
| defence under half its target while buildings die | 0.27 | 0.10 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | 0.25 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.36 | 6.55 | 0.00 | worse, within noise (66% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 1.00 | 0.46 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | - | 0.52 | - | n/a |
| strike wing size at first contact (neg) | - | -1.50 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.24 | 0.00 | ok |
| ground given up share | 0.27 | 0.23 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.47 | -1.35 | - | ok |
| advanced lab copies before the gantry | 0.62 | 3.00 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.62 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.71 | - | ok |
| army share (neg) | 0.54 | 0.46 | - | ok |
| share of the game stalled on energy | 0.26 | 0.19 | - | worse, within noise (69% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.08 | - | ok |
| share of the game stalled on metal | 0.03 | 0.04 | - | ok |
| -log income at 20 | -5.62 | -5.76 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.67 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 5.00 | 27.60 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.54 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.49 | -5.26 | - | worse, within noise (85% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.18 | - | FAIL (worse than release, 91% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2755.00 | 2700.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
