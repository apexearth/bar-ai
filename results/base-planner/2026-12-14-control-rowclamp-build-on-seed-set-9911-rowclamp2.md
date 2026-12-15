<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Control: rowclamp build on seed set 9911 (rowclamp2)", "games": 8, "W": 0, "L": 1, "w": 4, "l": 3, "inc20": 0.45, "verdict": "0-1; metal at 20 x0.66; extractors by 5 6.6 vs 12.8; minutes without radar 0.70"} -->
# Control: rowclamp build on seed set 9911 (rowclamp2)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Second seed set for the rowclamp build, to pair with rowowed3
- **Result:** 8 games: won 0, lost 1, timeouts ahead 4, behind 3; income at 20 min x0.45 ours/theirs
- **Verdict:** 0-1; metal at 20 x0.66; extractors by 5 6.6 vs 12.8; minutes without radar 0.70
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+7ca385e88e7c` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-205202-rowclamp2
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 9911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-205202-rowclamp2\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-10612 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 9911 | 0 | w | 25.0 | x1.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 9911 | 1 | w | 25.0 | x1.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 9912 | 0 | w | 25.0 | x1.76 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 9912 | 1 | l | 25.0 | x0.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 9913 | 0 | l | 25.0 | x0.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 9913 | 1 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 9914 | 0 | w | 25.0 | x1.82 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 9914 | 1 | L | 20.11 | x0.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7ca385e88e7c | `tournaments/20261214-205202-rowclamp2/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.79 | 3.21 | - | ok |
| t2->4th moho (min) | 7.69 | 4.70 | 3.00 | worse, within noise (87% of resamples) |
| lab-job leaves/job | 0.00 | 0.34 | 0.00 | ok |
| -income at T2 start | -26.82 | -78.61 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 2.66 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.25 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.38 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 195.00 | 41.67 | 0.00 | ok, short of aim |
| oldest plant order min | 3.00 | 1.60 | - | worse, within noise (70% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.44 | 0.06 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.88 | 2.00 | 0.00 | worse, within noise (64% of resamples) |
| extractors with no turret reaching them | 0.60 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.76 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.15 | - | ok |
| second advanced plant framed before the first stood | 0.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.17 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.00 | 2.75 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 5.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.38 | 0.38 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.70 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.12 | 1.25 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.12 | 0.25 | 0.00 | worse, within noise (70% of resamples) |
| seconds a fusion takes to build | 111.16 | 88.10 | - | ok |
| economy metal with no gun reaching it | 0.15 | 0.12 | - | ok |
| gun metal guarding less than its cost | 0.42 | 0.60 | - | ok |
| raider repeat kills /10min | 16.59 | 7.80 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -13.07 | -26.32 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.63 | 0.43 | - | ok |
| lost per killed | 1.74 | 0.99 | - | FAIL (worse than release, 94% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.08 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.40 | - | ok |
| army joins fights late | 0.23 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.83 | 8.85 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 5.97 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.92 | - | ok |
| buildings killed unanswered | 0.25 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.22 | 0.36 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1300.00 | -4705.00 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.24 | -9.96 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.62 | 10.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.06 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.50 | 8.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.12 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.21 | 0.08 | 0.00 | worse, within noise (73% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.59 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.62 | 5.17 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.50 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 1.00 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | - | 0.66 | - | n/a |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | worse, within noise (79% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.08 | 0.08 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.25 | 0.13 | 0.00 | FAIL (worse than release, 95% of resamples) |
| ground given up share | 0.32 | 0.23 | 0.00 | worse, within noise (72% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.52 | -1.40 | - | ok |
| advanced lab copies before the gantry | 0.00 | 7.88 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.62 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.79 | - | ok |
| army share (neg) | 0.42 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.31 | 0.19 | - | worse, within noise (79% of resamples) |
| share of the first 4 minutes stalled on energy | 0.20 | 0.05 | - | worse, within noise (88% of resamples) |
| share of the game stalled on metal | 0.12 | 0.06 | - | worse, within noise (57% of resamples) |
| -log income at 20 | -5.52 | -5.77 | - | worse, within noise (63% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.90 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.46 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.00 | 25.78 | - | ok |
| same costly building started again unpaid /10min | 0.67 | 0.10 | 0.00 | worse, within noise (89% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.97 | -1.98 | - | ok |
| largest unit type, share of army metal | 0.20 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3588.75 | 1842.29 | 0.00 | FAIL (worse than release, 96% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
