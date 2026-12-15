<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Escort duty elected before the raid send and the stock army (escort)", "games": 8, "W": 1, "L": 0, "w": 2, "l": 5, "inc20": 0.73, "verdict": "Pending. 1-0, 7 to time; 71 pairings in 8 games (0 before; 0 in his 30-minute watch game); army share 0.47 vs 0.48 (gunneed 0.40 vs 0.52); metal income at 20 x0.72 (gunneed same seeds x1.14); enemy extractors and constructors killed by 10: 531 vs 694 metal"} -->
# Escort duty elected before the raid send and the stock army (escort)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: one or two cheap raiders keep a constructor alive; no constructor was ever escorted
- **Result:** 8 games: won 1, lost 0, timeouts ahead 2, behind 5; income at 20 min x0.73 ours/theirs
- **Verdict:** Pending. 1-0, 7 to time; 71 pairings in 8 games (0 before; 0 in his 30-minute watch game); army share 0.47 vs 0.48 (gunneed 0.40 vs 0.52); metal income at 20 x0.72 (gunneed same seeds x1.14); enemy extractors and constructors killed by 10: 531 vs 694 metal
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+53ff6456e682` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-215553-escort
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-215553-escort\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-48960 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | w | 25.0 | x1.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.59 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | W | 10.35 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+53ff6456e682 | `tournaments/20261214-215553-escort/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.92 | 2.80 | - | ok |
| t2->4th moho (min) | 7.62 | 5.44 | 3.00 | worse, within noise (73% of resamples) |
| lab-job leaves/job | 0.39 | 0.30 | 0.00 | ok, short of aim |
| -income at T2 start | -30.24 | -53.58 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 4.00 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.40 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.43 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 1270.39 | 98.00 | 0.00 | worse, within noise (60% of resamples) |
| oldest plant order min | 2.09 | 1.50 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.50 | 0.00 | - | worse, within noise (81% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.75 | 2.62 | 0.00 | worse, within noise (62% of resamples) |
| extractors with no turret reaching them | 0.64 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.80 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.13 | 0.10 | - | ok |
| second advanced plant framed before the first stood | 0.62 | 0.43 | 0.00 | worse, within noise (66% of resamples) |
| no anti-air standing when enemy air came | 0.29 | 0.00 | 0.00 | worse, within noise (44% of resamples) |
| ground guns at home by minute 5 | 1.75 | 1.38 | - | ok |
| metal in ground guns at home by minute 5 | 227.50 | 169.38 | - | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -531.25 | -693.75 | - | worse, within noise (78% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 3.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.50 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.50 | 0.03 | 0.00 | FAIL (worse than release, 96% of resamples) |
| plants of ours sent for reclaim | 0.50 | 0.50 | - | ok |
| constructors owed an escort that hold one (neg) | -0.05 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.86 | 0.14 | 0.00 | FAIL (worse than release, 98% of resamples) |
| seconds a fusion takes to build | 135.11 | 106.64 | - | ok |
| economy metal with no gun reaching it | 0.24 | 0.23 | - | ok |
| gun metal guarding less than its cost | 0.29 | 0.60 | - | ok |
| raider repeat kills /10min | 15.67 | 13.58 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -17.39 | -24.83 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.70 | 0.43 | - | worse, within noise (56% of resamples) |
| lost per killed | 1.84 | 1.43 | - | worse, within noise (53% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -5.50 | - | FAIL (worse than release, 92% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.02 | 0.00 | worse, within noise (74% of resamples) |
| army lost outgunned | 0.44 | 0.45 | - | ok |
| army joins fights late | 0.29 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.16 | 8.62 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.78 | 0.94 | - | ok |
| buildings killed unanswered | 0.21 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.34 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1430.00 | -2590.00 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.84 | -9.15 | - | FAIL (worse than release, 94% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.75 | 11.00 | 0.00 | worse, within noise (77% of resamples) |
| share of started buildings dropped | 0.13 | 0.08 | 0.00 | worse, within noise (72% of resamples) |
| minutes at 200+ metal income with no gantry | 3.25 | 7.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.62 | 2.57 | - | ok |
| defence under half its target while buildings die | 0.37 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.56 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.00 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.26 | 6.21 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.50 | 0.00 | - | worse, within noise (70% of resamples) |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.60 | 0.61 | - | ok |
| air kills worth less than the plane | 0.80 | 0.64 | - | FAIL (worse than release, 92% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.13 | 0.05 | 0.00 | worse, within noise (49% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.22 | 0.00 | ok |
| ground given up share | 0.31 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.35 | -1.38 | - | ok |
| advanced lab copies before the gantry | 0.29 | 2.00 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.66 | - | ok |
| army share (neg) | 0.47 | 0.48 | - | ok |
| share of the game stalled on energy | 0.29 | 0.12 | - | FAIL (worse than release, 98% of resamples) |
| share of the first 4 minutes stalled on energy | 0.25 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.09 | 0.06 | - | ok |
| -log income at 20 | -5.38 | -5.82 | - | worse, within noise (67% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.61 | 0.83 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.31 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.18 | 24.88 | - | ok |
| same costly building started again unpaid /10min | 0.57 | 0.57 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.11 | -2.40 | - | FAIL (worse than release, 90% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3051.04 | 3604.17 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 8 games (8 of our seats, 8 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
