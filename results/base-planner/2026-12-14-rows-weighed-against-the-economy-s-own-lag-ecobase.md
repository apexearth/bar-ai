<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Rows weighed against the economy's own lag (ecobase)", "games": 8, "W": 0, "L": 2, "w": 1, "l": 5, "inc20": 0.78, "verdict": "Pending second seeds. 0-2; metal at 20 x0.85 (rowowed2 same seeds x0.63); extractors by 5 7.4 vs 11.5 (rowowed2 7.0); fusions short 0.86 (2.17); army share 0.38 vs 0.53"} -->
# Rows weighed against the economy's own lag (ecobase)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** The economy row weighed 0.5 in the opening for being most of the spend; weigh each row's lag over the economy's
- **Result:** 8 games: won 0, lost 2, timeouts ahead 1, behind 5; income at 20 min x0.78 ours/theirs
- **Verdict:** Pending second seeds. 0-2; metal at 20 x0.85 (rowowed2 same seeds x0.63); extractors by 5 7.4 vs 11.5 (rowowed2 7.0); fusions short 0.86 (2.17); army share 0.38 vs 0.53
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+19fd17ee5013` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-210738-ecobase
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-210738-ecobase\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-46228 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.88 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.71 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 22.1 | x0.18 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 16.24 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x2.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+19fd17ee5013 | `tournaments/20261214-210738-ecobase/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.89 | 2.53 | - | ok |
| t2->4th moho (min) | 6.24 | 5.08 | 3.00 | worse, within noise (56% of resamples) |
| lab-job leaves/job | 0.25 | 0.35 | 0.00 | ok, short of aim |
| -income at T2 start | -43.73 | -81.32 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 6.89 | 2.04 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.33 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.75 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 151.67 | 60.19 | 0.00 | ok, short of aim |
| oldest plant order min | 2.79 | 1.73 | - | worse, within noise (56% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.94 | 0.06 | - | worse, within noise (74% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 4.25 | 2.38 | 0.00 | worse, within noise (79% of resamples) |
| extractors with no turret reaching them | 0.62 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.16 | 0.12 | - | ok |
| second advanced plant framed before the first stood | 0.38 | 0.62 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.14 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.75 | 1.62 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.00 | 0.25 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.75 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.27 | 0.14 | 0.00 | worse, within noise (54% of resamples) |
| plants of ours sent for reclaim | 0.38 | 0.25 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.86 | 0.57 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 137.35 | 115.04 | - | ok |
| economy metal with no gun reaching it | 0.14 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.28 | 0.56 | - | ok |
| raider repeat kills /10min | 19.56 | 8.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -12.70 | -28.89 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.56 | 0.41 | - | ok |
| lost per killed | 1.70 | 1.08 | - | worse, within noise (81% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.07 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 92% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.37 | - | ok |
| army joins fights late | 0.23 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 3.80 | 7.68 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.07 | 0.83 | 0.00 | worse, within noise (66% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.93 | - | ok |
| buildings killed unanswered | 0.18 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.31 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1475.00 | -4272.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.91 | -10.63 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.25 | 8.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.11 | 0.03 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes at 200+ metal income with no gantry | 4.00 | 8.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.62 | 3.50 | - | ok |
| defence under half its target while buildings die | 0.31 | 0.08 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.74 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.12 | 0.00 | ok |
| army stuck /10min/1k army | 5.40 | 4.54 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.78 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | 0.65 | - | ok |
| air kills worth less than the plane | 0.95 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.50 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.15 | 0.00 | worse, within noise (55% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.39 | 0.00 | ok, short of aim |
| ground given up share | 0.36 | 0.32 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.38 | -1.46 | - | ok |
| advanced lab copies before the gantry | 0.38 | 3.38 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.49 | - | ok |
| ground cleared then not built on | 0.75 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.75 | - | worse, within noise (49% of resamples) |
| army share (neg) | 0.38 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.33 | 0.13 | - | FAIL (worse than release, 91% of resamples) |
| share of the first 4 minutes stalled on energy | 0.28 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.14 | 0.03 | - | worse, within noise (67% of resamples) |
| -log income at 20 | -5.67 | -5.88 | - | worse, within noise (56% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.78 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.46 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.31 | 26.11 | - | ok |
| same costly building started again unpaid /10min | 0.32 | 0.26 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.93 | -1.80 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3226.46 | 2630.21 | 0.00 | worse, within noise (56% of resamples) |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 8 games (8 of our seats, 8 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
