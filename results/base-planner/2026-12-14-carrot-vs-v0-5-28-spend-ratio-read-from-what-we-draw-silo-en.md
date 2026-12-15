<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: spend ratio read from what we draw; silo energy at its real price", "games": 8, "W": 0, "L": 0, "w": 2, "l": 6, "inc20": 0.66, "verdict": "0-0, 8 undecided; lost per killed 2.59 vs 0.82. Energy unchanged: min 20 2,066 vs 4,777 E/s; advanced solars 11 vs 20, plain solars 27 vs 11, fusions 0 vs 1.5 (ours all after minute 20; T2 constructors did 21 mohos first). v0.5.28 holds 52 T1 constructors to our 24; the planner asks for 46-73 and has 19-32."} -->
# Carrot vs v0.5.28: spend ratio read from what we draw; silo energy at its real price

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: fix the energy problem. The energy-per-metal ratio mixed in the backlog of extractor and solar frames (10 E/m) and read 10-15 while we drew ~21 counting upkeep, so little metal read as locked and energy lost to extractors. The ratio is now the smoothed pull, upkeep aside; a silo's 90,000 E is billed at what that energy would have built with.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 2, behind 6; income at 20 min x0.66 ours/theirs
- **Verdict:** 0-0, 8 undecided; lost per killed 2.59 vs 0.82. Energy unchanged: min 20 2,066 vs 4,777 E/s; advanced solars 11 vs 20, plain solars 27 vs 11, fusions 0 vs 1.5 (ours all after minute 20; T2 constructors did 21 mohos first). v0.5.28 holds 52 T1 constructors to our 24; the planner asks for 46-73 and has 19-32.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+ec68d65fa410` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-120253-eratio
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-120253-eratio\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-26888 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x0.89 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.46 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x0.83 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.38 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.88 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.76 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.72 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ec68d65fa410 | `tournaments/20261214-120253-eratio/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.54 | 2.09 | - | FAIL (worse than release, 95% of resamples) |
| t2->4th moho (min) | 5.19 | 5.85 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.40 | 0.00 | worse, within noise (84% of resamples) |
| -income at T2 start | -47.20 | -74.38 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | 7.04 | 3.45 | 1.50 | FAIL (worse than release, 99% of resamples) |
| near-done /10k built | 0.00 | 0.20 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.38 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 148.75 | 34.48 | 0.00 | ok, short of aim |
| oldest plant order min | 1.68 | 1.62 | - | ok |
| no t2 by minute 20 | 0.25 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.25 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.88 | 5.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.76 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.92 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.32 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.34 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.35 | 0.53 | - | ok |
| raider repeat kills /10min | 15.31 | 10.57 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -13.91 | -19.79 | - | FAIL (worse than release, 92% of resamples) |
| their army / ours, 8-12 min | 0.49 | 0.52 | - | ok |
| lost per killed | 2.59 | 0.82 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.15 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.40 | - | worse, within noise (56% of resamples) |
| army joins fights late | 0.28 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.89 | 12.55 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.91 | 0.91 | - | ok |
| buildings killed unanswered | 0.23 | 0.22 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.32 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3872.50 | -3220.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.99 | -10.26 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.62 | 10.88 | 0.00 | worse, within noise (88% of resamples) |
| share of started buildings dropped | 0.22 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 5.75 | 7.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.12 | 3.12 | - | ok |
| defence under half its target while buildings die | 0.28 | 0.15 | 0.00 | worse, within noise (66% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.84 | 0.39 | 0.00 | worse, within noise (66% of resamples) |
| wiped bomber runs | - | 0.25 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.99 | 6.23 | 0.00 | FAIL (worse than release, 96% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | 0.47 | - | n/a |
| air kills worth less than the plane | - | 0.55 | - | n/a |
| strike wing size at first contact (neg) | - | -2.75 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.39 | 0.00 | n/a |
| ground given up share | 0.30 | 0.21 | 0.00 | worse, within noise (75% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.47 | -1.38 | - | ok |
| advanced lab copies before the gantry | 0.12 | 2.25 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.88 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.73 | - | ok |
| army share (neg) | 0.51 | 0.52 | - | ok |
| share of the game stalled on energy | 0.24 | 0.15 | - | worse, within noise (90% of resamples) |
| share of the first 4 minutes stalled on energy | 0.14 | 0.06 | - | worse, within noise (85% of resamples) |
| share of the game stalled on metal | 0.09 | 0.05 | - | ok |
| -log income at 20 | -5.31 | -5.69 | - | FAIL (worse than release, 96% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.08 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.89 | 25.74 | - | ok |
| same costly building started again unpaid /10min | 0.21 | 0.36 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.72 | -3.39 | - | worse, within noise (84% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.20 | - | worse, within noise (76% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2442.29 | 2610.42 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
