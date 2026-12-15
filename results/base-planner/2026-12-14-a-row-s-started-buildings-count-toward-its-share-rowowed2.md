<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "A row's started buildings count toward its share (rowowed2)", "games": 8, "W": 0, "L": 3, "w": 1, "l": 4, "inc20": 0.55, "verdict": "Pending a second seed set. 0-3; extractors placed by 5 min 7.0 vs 10.5 (rowclamp 7.1, unmoved); metal at 20 x0.63 (rowclamp x0.96, within batch noise); minutes without radar 0.03 (rowclamp 0.64)"} -->
# A row's started buildings count toward its share (rowowed2)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Spend reached a row only when a building stood, so while turrets went up every hand read the defence row as lagging; count started projects
- **Result:** 8 games: won 0, lost 3, timeouts ahead 1, behind 4; income at 20 min x0.55 ours/theirs
- **Verdict:** Pending a second seed set. 0-3; extractors placed by 5 min 7.0 vs 10.5 (rowclamp 7.1, unmoved); metal at 20 x0.63 (rowclamp x0.96, within batch noise); minutes without radar 0.03 (rowclamp 0.64)
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+f379cce93398` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-201637-rowowed2
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-201637-rowowed2\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-9264 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | L | 16.36 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | L | 11.08 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.85 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x0.89 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.64 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 18.64 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f379cce93398 | `tournaments/20261214-201637-rowowed2/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.65 | 2.75 | - | worse, within noise (85% of resamples) |
| t2->4th moho (min) | 4.79 | 4.28 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.21 | 0.00 | ok |
| -income at T2 start | -30.99 | -56.38 | - | worse, within noise (83% of resamples) |
| adv plant frame x | - | 1.92 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.41 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 752.11 | 33.33 | 0.00 | worse, within noise (68% of resamples) |
| oldest plant order min | 2.68 | 1.37 | - | worse, within noise (71% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.00 | 0.00 | - | worse, within noise (86% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 3.88 | 0.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.65 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.85 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.10 | 0.10 | - | ok |
| second advanced plant framed before the first stood | 0.62 | 0.38 | 0.00 | worse, within noise (82% of resamples) |
| no anti-air standing when enemy air came | 0.17 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 2.62 | 2.12 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | 1.00 | 0.00 | ok, short of aim |
| extractors short of the opponent at minute 5 | 4.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.12 | 0.38 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.03 | 0.00 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.38 | 0.12 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 138.76 | 121.35 | - | ok |
| economy metal with no gun reaching it | 0.22 | 0.10 | - | worse, within noise (66% of resamples) |
| gun metal guarding less than its cost | 0.23 | 0.53 | - | ok |
| raider repeat kills /10min | 16.86 | 7.70 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.39 | -24.19 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.68 | 0.34 | - | worse, within noise (78% of resamples) |
| lost per killed | 2.01 | 1.28 | - | FAIL (worse than release, 93% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 96% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.40 | - | ok |
| army joins fights late | 0.24 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.79 | 7.97 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.00 | 4.27 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.83 | 0.95 | - | ok |
| buildings killed unanswered | 0.17 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.35 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1330.00 | -1750.00 | - | worse, within noise (48% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.45 | -7.49 | - | worse, within noise (54% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 12.00 | 7.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.17 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.75 | 8.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.25 | 3.38 | - | ok |
| defence under half its target while buildings die | 0.22 | 0.09 | 0.00 | worse, within noise (76% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.68 | 0.00 | 0.00 | worse, within noise (80% of resamples) |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.86 | 4.68 | 0.00 | FAIL (worse than release, 93% of resamples) |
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
| nuke volleys that killed nothing | 0.50 | 0.00 | - | worse, within noise (58% of resamples) |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.79 | 0.61 | - | FAIL (worse than release, 92% of resamples) |
| air kills worth less than the plane | 0.94 | 0.41 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -4.00 | - | FAIL (worse than release, 97% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.34 | 0.20 | 0.00 | worse, within noise (75% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.20 | 0.00 | ok, short of aim |
| ground given up share | 0.26 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.44 | -1.34 | - | ok |
| advanced lab copies before the gantry | 0.00 | 3.29 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.81 | 0.68 | - | ok |
| army share (neg) | 0.43 | 0.46 | - | worse, within noise (72% of resamples) |
| share of the game stalled on energy | 0.29 | 0.14 | - | FAIL (worse than release, 99% of resamples) |
| share of the first 4 minutes stalled on energy | 0.44 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.14 | 0.04 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | -5.45 | -6.02 | - | FAIL (worse than release, 96% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.08 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.75 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.96 | 31.10 | - | ok |
| same costly building started again unpaid /10min | 1.06 | 0.33 | 0.00 | FAIL (worse than release, 95% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.96 | -2.53 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2185.42 | 1608.33 | 0.00 | worse, within noise (59% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 8 games (8 of our seats, 8 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
