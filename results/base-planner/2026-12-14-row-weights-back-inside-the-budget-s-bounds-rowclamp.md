<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Row weights back inside the budget's bounds (rowclamp)", "games": 8, "W": 0, "L": 1, "w": 3, "l": 4, "inc20": 0.97, "verdict": "Kept for now. 0-1 vs v0.5.28 (7 to time); metal at min 20 315 vs 329, energy 4938 vs 5390 (best planner batch today; stallwalk x0.79/x0.72); extractors at min 5 unchanged (3.1 short); radar off 0.64 of minutes vs 0.30-0.40 unbounded; extractors without a turret unchanged (0.68 vs 0.60-0.63)"} -->
# Row weights back inside the budget's bounds (rowclamp)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Unbounded share-lag row weights read the first LLT at 6 and the economy at 0.5 at minute 2 (a 12-fold lean); test the [0.35, 2] bounds again
- **Result:** 8 games: won 0, lost 1, timeouts ahead 3, behind 4; income at 20 min x0.97 ours/theirs
- **Verdict:** Kept for now. 0-1 vs v0.5.28 (7 to time); metal at min 20 315 vs 329, energy 4938 vs 5390 (best planner batch today; stallwalk x0.79/x0.72); extractors at min 5 unchanged (3.1 short); radar off 0.64 of minutes vs 0.30-0.40 unbounded; extractors without a turret unchanged (0.68 vs 0.60-0.63)
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+c9867cc02cfd` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-195522-rowclamp
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-195522-rowclamp\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-49888 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 17.51 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | w | 25.0 | x0.80 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x1.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x1.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c9867cc02cfd | `tournaments/20261214-195522-rowclamp/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.19 | 2.83 | - | ok |
| t2->4th moho (min) | 7.48 | 5.44 | 3.00 | FAIL (worse than release, 91% of resamples) |
| lab-job leaves/job | 0.00 | 0.34 | 0.00 | ok |
| -income at T2 start | -34.58 | -79.20 | - | FAIL (worse than release, 99% of resamples) |
| adv plant frame x | - | 3.93 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.33 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.12 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 154.29 | 39.61 | 0.00 | ok, short of aim |
| oldest plant order min | 3.66 | 1.89 | - | FAIL (worse than release, 92% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.56 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.12 | 3.62 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.68 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.82 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.11 | 0.12 | - | ok |
| second advanced plant framed before the first stood | 0.88 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 2.00 | 0.50 | - | worse, within noise (75% of resamples) |
| anti-nukes short of their volley for a minute | - | 0.50 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.12 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.62 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.64 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.62 | 0.12 | - | worse, within noise (62% of resamples) |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.00 | 0.29 | 0.00 | worse, within noise (66% of resamples) |
| seconds a fusion takes to build | 116.92 | 102.21 | - | ok |
| economy metal with no gun reaching it | 0.24 | 0.15 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.57 | - | ok |
| raider repeat kills /10min | 20.16 | 7.76 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -13.44 | -28.44 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.64 | 0.42 | - | ok |
| lost per killed | 1.46 | 1.17 | - | worse, within noise (69% of resamples) |
| reclaimed / killed (neg) | -0.14 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | worse, within noise (61% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.39 | - | ok |
| army joins fights late | 0.24 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.31 | 11.69 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.88 | 0.94 | - | ok |
| buildings killed unanswered | 0.16 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1825.00 | -4835.00 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.12 | -10.96 | - | worse, within noise (90% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 12.38 | 8.88 | 0.00 | worse, within noise (83% of resamples) |
| share of started buildings dropped | 0.10 | 0.04 | 0.00 | FAIL (worse than release, 92% of resamples) |
| minutes at 200+ metal income with no gantry | 2.25 | 7.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.75 | 2.38 | - | ok |
| defence under half its target while buildings die | 0.23 | 0.13 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.21 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.51 | 5.52 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.17 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.59 | 0.52 | - | worse, within noise (54% of resamples) |
| air kills worth less than the plane | 1.00 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.13 | 0.00 | worse, within noise (81% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.32 | 0.25 | 0.00 | worse, within noise (70% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.49 | -1.64 | - | worse, within noise (73% of resamples) |
| advanced lab copies before the gantry | 0.12 | 1.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 22.76 | - | worse, within noise (64% of resamples) |
| ground cleared then not built on | 0.38 | 1.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.80 | - | worse, within noise (64% of resamples) |
| army share (neg) | 0.39 | 0.52 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on energy | 0.30 | 0.23 | - | worse, within noise (63% of resamples) |
| share of the first 4 minutes stalled on energy | 0.14 | 0.09 | - | worse, within noise (52% of resamples) |
| share of the game stalled on metal | 0.10 | 0.09 | - | ok |
| -log income at 20 | -5.67 | -5.88 | - | worse, within noise (34% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.25 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.23 | 27.47 | - | ok |
| same costly building started again unpaid /10min | 0.52 | 0.81 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.39 | -2.47 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2270.42 | 3128.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
