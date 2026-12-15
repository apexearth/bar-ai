<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Guards and plants priced by contact; second unlock priced by its delay (fadein3)", "games": 8, "W": 1, "L": 0, "w": 3, "l": 4, "inc20": 1.08, "verdict": "1-0, 7 to time. Radars and guns by minute 2: 0.12 vs release 0.62 (was 1.50). Home gun metal by 5 still 264 vs 69 (FAIL). Second advanced plant 0.50 vs 0.38 (was 0.75). Air at 20: 74 vs 2,035 metal"} -->
# Guards and plants priced by contact; second unlock priced by its delay (fadein3)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: radar and towers before any enemy could arrive; two advanced labs at minute 8
- **Result:** 8 games: won 1, lost 0, timeouts ahead 3, behind 4; income at 20 min x1.08 ours/theirs
- **Verdict:** 1-0, 7 to time. Radars and guns by minute 2: 0.12 vs release 0.62 (was 1.50). Home gun metal by 5 still 264 vs 69 (FAIL). Second advanced plant 0.50 vs 0.38 (was 0.75). Air at 20: 74 vs 2,035 metal
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+abf30a86c985` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-225746-fadein3
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-225746-fadein3\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-20660 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x2.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.24 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | W | 22.67 | x1.54 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.96 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.83 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.72 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+abf30a86c985 | `tournaments/20261214-225746-fadein3/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.06 | 2.38 | - | worse, within noise (82% of resamples) |
| t2->4th moho (min) | 5.72 | 4.90 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.33 | 0.00 | worse, within noise (80% of resamples) |
| -income at T2 start | -48.55 | -72.83 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | 7.42 | 2.59 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.04 | 0.45 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 116.67 | 68.75 | 0.00 | ok, short of aim |
| oldest plant order min | 4.45 | 1.87 | - | FAIL (worse than release, 100% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 2.31 | 0.12 | - | FAIL (worse than release, 97% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.62 | 4.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.61 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.71 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.12 | 0.09 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.38 | 0.00 | worse, within noise (62% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 1.88 | 0.50 | - | worse, within noise (71% of resamples) |
| metal in ground guns at home by minute 5 | 264.38 | 68.75 | - | FAIL (worse than release, 94% of resamples) |
| radars and ground guns standing by minute 2 | 0.12 | 0.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -602.50 | -448.75 | - | ok |
| anti-nukes short of their volley for a minute | 0.00 | 0.50 | 0.00 | ok |
| extractors short of the opponent at minute 5 | 2.38 | 0.25 | 0.00 | worse, within noise (87% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.12 | - | worse, within noise (88% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.11 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| plants of ours sent for reclaim | 0.38 | 0.62 | - | ok |
| constructors owed an escort that hold one (neg) | -0.38 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.50 | 0.75 | 0.00 | worse, within noise (57% of resamples) |
| seconds a fusion takes to build | 113.68 | 97.66 | - | ok |
| economy metal with no gun reaching it | 0.24 | 0.15 | - | ok |
| gun metal guarding less than its cost | 0.38 | 0.51 | - | ok |
| raider repeat kills /10min | 16.18 | 12.78 | 0.00 | worse, within noise (75% of resamples) |
| their mex killed /10min (neg) | -16.44 | -26.62 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 0.45 | 0.55 | - | ok |
| lost per killed | 1.49 | 1.36 | - | ok |
| reclaimed / killed (neg) | -0.12 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 93% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.37 | - | ok |
| army joins fights late | 0.27 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.94 | 12.95 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 3.17 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.89 | 0.94 | - | ok |
| buildings killed unanswered | 0.23 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1182.50 | -2867.50 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.94 | -10.86 | - | FAIL (worse than release, 98% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.50 | 13.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.25 | 6.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.88 | 3.00 | - | ok |
| defence under half its target while buildings die | 0.23 | 0.13 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | 0.17 | 0.00 | n/a |
| runs turned back | 0.00 | 0.14 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 2.18 | 5.81 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.50 | 1.00 | - | ok |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.66 | 0.52 | - | worse, within noise (66% of resamples) |
| air kills worth less than the plane | 1.00 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.75 | -3.00 | - | worse, within noise (61% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.39 | 0.10 | 0.00 | worse, within noise (86% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.20 | 0.30 | 0.00 | ok, short of aim |
| ground given up share | 0.26 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.46 | -1.43 | - | ok |
| advanced lab copies before the gantry | 0.62 | 2.62 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.12 | - | ok |
| ground cleared then not built on | 0.50 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.71 | - | ok |
| army share (neg) | 0.42 | 0.51 | - | worse, within noise (85% of resamples) |
| share of the game stalled on energy | 0.33 | 0.23 | - | worse, within noise (79% of resamples) |
| share of the first 4 minutes stalled on energy | 0.16 | 0.07 | - | worse, within noise (67% of resamples) |
| share of the game stalled on metal | 0.10 | 0.06 | - | ok |
| -log income at 20 | -5.95 | -5.83 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.74 | 2.17 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.44 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.70 | 27.83 | - | ok |
| same costly building started again unpaid /10min | 0.97 | 0.89 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.33 | -3.02 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.17 | - | worse, within noise (82% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3573.12 | 3005.83 | 0.00 | worse, within noise (66% of resamples) |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (12)** over 8 games (8 of our seats, 8 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
