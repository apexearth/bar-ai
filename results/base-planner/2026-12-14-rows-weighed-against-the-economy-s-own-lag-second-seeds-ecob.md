<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Rows weighed against the economy's own lag, second seeds (ecobase2)", "games": 8, "W": 1, "L": 2, "w": 2, "l": 3, "inc20": 0.82, "verdict": "Kept. Over 16 games: 1 win 4 losses (rowowed 0-5); metal at 20 x0.85/x0.82 (rowowed x0.63/x0.78); extractors by 5 still 7.4/6.6 vs 11.5/11.0; extractors with no turret 0.62/0.70 vs release 0.28/0.24"} -->
# Rows weighed against the economy's own lag, second seeds (ecobase2)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Second seed set for ecobase
- **Result:** 8 games: won 1, lost 2, timeouts ahead 2, behind 3; income at 20 min x0.82 ours/theirs
- **Verdict:** Kept. Over 16 games: 1 win 4 losses (rowowed 0-5); metal at 20 x0.85/x0.82 (rowowed x0.63/x0.78); extractors by 5 still 7.4/6.6 vs 11.5/11.0; extractors with no turret 0.62/0.70 vs release 0.28/0.24
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+19fd17ee5013` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-212206-ecobase2
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 9911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-212206-ecobase2\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-46404 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 9911 | 0 | W | 24.05 | x9.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 9911 | 1 | L | 22.66 | x0.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 9912 | 0 | w | 25.0 | x1.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 9912 | 1 | L | 17.74 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 9913 | 0 | l | 25.0 | x0.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 9913 | 1 | l | 25.0 | x0.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 9914 | 0 | w | 25.0 | x0.82 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 9914 | 1 | l | 25.0 | x0.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-212206-ecobase2/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.98 | 2.48 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 7.54 | 5.69 | 3.00 | worse, within noise (68% of resamples) |
| lab-job leaves/job | 1.00 | 0.50 | 0.00 | worse, within noise (73% of resamples) |
| -income at T2 start | -44.12 | -63.67 | - | FAIL (worse than release, 94% of resamples) |
| adv plant frame x | 10.29 | 3.14 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.01 | 0.21 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.38 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 158.96 | 33.33 | 0.00 | ok, short of aim |
| oldest plant order min | 2.52 | 1.59 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 0.81 | 0.38 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| mex lost to ticks by 10 min | 2.62 | 2.00 | 0.00 | worse, within noise (54% of resamples) |
| extractors with no turret reaching them | 0.70 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.84 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.18 | 0.11 | - | worse, within noise (83% of resamples) |
| second advanced plant framed before the first stood | 0.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.29 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.88 | 2.25 | - | ok |
| metal in ground guns at home by minute 5 | 316.88 | 204.38 | - | worse, within noise (78% of resamples) |
| anti-nukes short of their volley for a minute | 0.67 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| extractors short of the opponent at minute 5 | 3.50 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.23 | 0.02 | 0.00 | worse, within noise (86% of resamples) |
| plants of ours sent for reclaim | 0.25 | 1.25 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.29 | 0.57 | 0.00 | worse, within noise (56% of resamples) |
| seconds a fusion takes to build | 125.54 | 112.92 | - | ok |
| economy metal with no gun reaching it | 0.21 | 0.07 | - | worse, within noise (83% of resamples) |
| gun metal guarding less than its cost | 0.32 | 0.43 | - | ok |
| raider repeat kills /10min | 15.16 | 9.60 | 0.00 | worse, within noise (87% of resamples) |
| their mex killed /10min (neg) | -13.97 | -27.64 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 0.59 | 0.55 | - | ok |
| lost per killed | 1.82 | 1.37 | - | worse, within noise (60% of resamples) |
| reclaimed / killed (neg) | -0.11 | -0.08 | - | ok |
| bare-hands minutes | 0.25 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -5.00 | - | worse, within noise (90% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.39 | 0.39 | - | ok |
| army joins fights late | 0.26 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.55 | 8.26 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 0.00 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.83 | 0.93 | - | ok |
| buildings killed unanswered | 0.19 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2037.50 | -2667.50 | - | worse, within noise (69% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.84 | -9.01 | - | worse, within noise (77% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.50 | 9.50 | 0.00 | worse, within noise (89% of resamples) |
| share of started buildings dropped | 0.17 | 0.06 | 0.00 | worse, within noise (90% of resamples) |
| minutes at 200+ metal income with no gantry | 2.75 | 6.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.50 | 2.50 | - | worse, within noise (70% of resamples) |
| defence under half its target while buildings die | 0.34 | 0.10 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | 0.38 | 0.00 | n/a |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 6.12 | 6.05 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.67 | 0.00 | - | worse, within noise (90% of resamples) |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.26 | 0.55 | - | ok |
| air kills worth less than the plane | 0.75 | 0.60 | - | worse, within noise (89% of resamples) |
| strike wing size at first contact (neg) | -3.00 | -3.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.22 | 0.00 | ok |
| ground given up share | 0.32 | 0.27 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.66 | -1.37 | - | ok |
| advanced lab copies before the gantry | 0.38 | 2.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.11 | - | ok |
| ground cleared then not built on | 0.25 | 0.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.83 | 0.73 | - | ok |
| army share (neg) | 0.44 | 0.49 | - | worse, within noise (76% of resamples) |
| share of the game stalled on energy | 0.25 | 0.21 | - | ok |
| share of the first 4 minutes stalled on energy | 0.41 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.10 | 0.10 | - | ok |
| -log income at 20 | -5.54 | -5.85 | - | worse, within noise (69% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.17 | 0.67 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.34 | 29.91 | - | ok |
| same costly building started again unpaid /10min | 0.94 | 0.81 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.28 | -2.94 | - | worse, within noise (57% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.18 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2597.29 | 2682.08 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 8 games (8 of our seats, 8 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
