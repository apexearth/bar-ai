<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "A row's started buildings count toward its share, second seeds (rowowed3)", "games": 8, "W": 0, "L": 2, "w": 3, "l": 3, "inc20": 0.68, "verdict": "Kept. Over 16 games each: losses 5 vs 2 (rest to time), metal at 20 x0.63/x0.78 vs x0.96/x0.66, extractors by 5 unchanged (7.0/6.0 vs 7.1/6.6), minutes without radar 0.03/0.26 vs 0.64/0.70"} -->
# A row's started buildings count toward its share, second seeds (rowowed3)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Second seed set for rowowed2
- **Result:** 8 games: won 0, lost 2, timeouts ahead 3, behind 3; income at 20 min x0.68 ours/theirs
- **Verdict:** Kept. Over 16 games each: losses 5 vs 2 (rest to time), metal at 20 x0.63/x0.78 vs x0.96/x0.66, extractors by 5 unchanged (7.0/6.0 vs 7.1/6.6), minutes without radar 0.03/0.26 vs 0.64/0.70
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+f379cce93398` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-203456-rowowed3
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 9911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-203456-rowowed3\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-14260 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 9911 | 0 | l | 25.0 | x0.77 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 9911 | 1 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 9912 | 0 | L | 16.05 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 9912 | 1 | w | 25.0 | x1.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 9913 | 0 | w | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 9913 | 1 | l | 25.0 | x0.41 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 9914 | 0 | w | 25.0 | x4.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 9914 | 1 | L | 22.1 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-203456-rowowed3/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.26 | 2.68 | - | worse, within noise (58% of resamples) |
| t2->4th moho (min) | 6.24 | 5.53 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.49 | 0.00 | ok |
| -income at T2 start | -43.02 | -91.61 | - | worse, within noise (89% of resamples) |
| adv plant frame x | - | 2.39 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 135.83 | 50.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.58 | 2.04 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.44 | 0.25 | - | worse, within noise (67% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.88 | 3.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.61 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.81 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.12 | 0.15 | - | ok |
| second advanced plant framed before the first stood | 1.00 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.29 | 0.00 | 0.00 | worse, within noise (47% of resamples) |
| ground guns at home by minute 5 | 2.00 | 1.12 | - | ok |
| anti-nukes short of their volley for a minute | - | 1.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 5.50 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.38 | 0.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.26 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.62 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.71 | 0.29 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 144.80 | 139.70 | - | ok |
| economy metal with no gun reaching it | 0.24 | 0.14 | - | ok |
| gun metal guarding less than its cost | 0.33 | 0.61 | - | ok |
| raider repeat kills /10min | 15.39 | 10.41 | 0.00 | worse, within noise (86% of resamples) |
| their mex killed /10min (neg) | -12.19 | -25.44 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.63 | 0.48 | - | ok |
| lost per killed | 1.83 | 1.01 | - | worse, within noise (87% of resamples) |
| reclaimed / killed (neg) | -0.11 | -0.07 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.35 | - | worse, within noise (53% of resamples) |
| army joins fights late | 0.25 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.02 | 8.30 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.10 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.88 | 0.94 | - | ok |
| buildings killed unanswered | 0.15 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1665.00 | -3340.00 | - | worse, within noise (80% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.47 | -9.75 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.88 | 10.12 | 0.00 | worse, within noise (81% of resamples) |
| share of started buildings dropped | 0.13 | 0.04 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 2.25 | 7.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.25 | 3.38 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.13 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.19 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 6.88 | 5.10 | 0.00 | FAIL (worse than release, 90% of resamples) |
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
| nuke volleys that killed nothing | 0.25 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.72 | 0.45 | - | FAIL (worse than release, 99% of resamples) |
| air kills worth less than the plane | 1.00 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.08 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.19 | 0.00 | ok |
| ground given up share | 0.34 | 0.22 | 0.00 | worse, within noise (85% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.40 | -1.60 | - | worse, within noise (74% of resamples) |
| advanced lab copies before the gantry | 0.00 | 9.38 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.38 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.80 | 0.78 | - | ok |
| army share (neg) | 0.44 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.38 | 0.16 | - | FAIL (worse than release, 96% of resamples) |
| share of the first 4 minutes stalled on energy | 0.41 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.19 | 0.04 | - | FAIL (worse than release, 96% of resamples) |
| -log income at 20 | -5.57 | -5.84 | - | worse, within noise (75% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.04 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.47 | 23.27 | - | ok |
| same costly building started again unpaid /10min | 0.97 | 0.52 | 0.00 | worse, within noise (67% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.55 | -3.29 | - | worse, within noise (65% of resamples) |
| largest unit type, share of army metal | 0.16 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2472.84 | 1769.17 | 0.00 | worse, within noise (79% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 8 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
