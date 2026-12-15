<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "labcom: lab reclaim charged its line, stall rule leaves generator helpers, commander road charged depth risk", "games": 8, "W": 0, "L": 3, "w": 0, "l": 5, "inc20": 0.32, "verdict": "0-3, 5 undecided. Metal at 20 min x0.39. Depth risk read 0.18-0.20 at home (its one-death prior per depth band), so every commander extractor trip was charged a fifth of our worth: extractors short at minute 5 rose to 5.5. REVERTED the depth risk. Stall interrupts by minute 5: 56 -> 28. Lab still reclaimed 3 times by another path (lane rule now reads negative)."} -->
# labcom: lab reclaim charged its line, stall rule leaves generator helpers, commander road charged depth risk

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14 watch: only T1 lab reclaimed, commander lost deep, commander looping on the stall rule
- **Result:** 8 games: won 0, lost 3, timeouts ahead 0, behind 5; income at 20 min x0.32 ours/theirs
- **Verdict:** 0-3, 5 undecided. Metal at 20 min x0.39. Depth risk read 0.18-0.20 at home (its one-death prior per depth band), so every commander extractor trip was charged a fifth of our worth: extractors short at minute 5 rose to 5.5. REVERTED the depth risk. Stall interrupts by minute 5: 56 -> 28. Lab still reclaimed 3 times by another path (lane rule now reads negative).
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+00aa2fda5b76` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-183234-labcom
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-183234-labcom\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-15520 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 15.68 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 23.61 | x0.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | L | 23.81 | x0.29 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.44 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+00aa2fda5b76 | `tournaments/20261214-183234-labcom/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.80 | 2.26 | - | worse, within noise (76% of resamples) |
| t2->4th moho (min) | 9.56 | 3.91 | 3.00 | FAIL (worse than release, 100% of resamples) |
| lab-job leaves/job | 0.75 | 0.38 | 0.00 | FAIL (worse than release, 93% of resamples) |
| -income at T2 start | -45.01 | -62.23 | - | worse, within noise (75% of resamples) |
| adv plant frame x | 7.49 | 2.97 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.88 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 334.29 | 20.14 | 0.00 | ok, short of aim |
| oldest plant order min | 2.87 | 1.67 | - | worse, within noise (71% of resamples) |
| no t2 by minute 20 | 0.14 | 0.00 | - | worse, within noise (61% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 0.38 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.75 | 1.75 | 0.00 | worse, within noise (66% of resamples) |
| extractors with no turret reaching them | 0.67 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.93 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.06 | 0.12 | - | ok |
| second advanced plant framed before the first stood | 0.62 | 0.62 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 2.50 | 0.88 | - | worse, within noise (86% of resamples) |
| anti-nukes short of their volley for a minute | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractors short of the opponent at minute 5 | 5.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 3.00 | 0.12 | - | FAIL (worse than release, 96% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.38 | 0.62 | - | ok |
| fusions short of the opponent at minute 20 | 2.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 164.57 | 101.47 | - | worse, within noise (82% of resamples) |
| economy metal with no gun reaching it | 0.19 | 0.10 | - | ok |
| gun metal guarding less than its cost | 0.23 | 0.52 | - | ok |
| raider repeat kills /10min | 24.36 | 5.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.74 | -29.53 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.67 | 0.31 | - | FAIL (worse than release, 92% of resamples) |
| lost per killed | 2.57 | 0.67 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.09 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -6.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.31 | - | worse, within noise (78% of resamples) |
| army joins fights late | 0.26 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.34 | 6.09 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.77 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.84 | 0.94 | - | ok |
| buildings killed unanswered | 0.26 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.22 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2022.50 | -3385.00 | - | worse, within noise (76% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.62 | -9.22 | - | worse, within noise (70% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.62 | 8.88 | 0.00 | worse, within noise (89% of resamples) |
| share of started buildings dropped | 0.13 | 0.05 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 7.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.88 | 3.00 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.07 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.62 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| wiped bomber runs | - | 0.33 | 0.00 | n/a |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.31 | 5.48 | 0.00 | worse, within noise (78% of resamples) |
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
| air metal lost, share of air trade | 0.00 | 0.55 | - | ok |
| air kills worth less than the plane | - | 0.56 | - | n/a |
| strike wing size at first contact (neg) | - | -3.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.31 | 0.00 | n/a |
| ground given up share | 0.41 | 0.25 | 0.00 | FAIL (worse than release, 98% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.49 | -1.53 | - | ok |
| advanced lab copies before the gantry | 0.14 | 2.43 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 21.92 | - | worse, within noise (88% of resamples) |
| ground cleared then not built on | 0.38 | 0.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.75 | - | ok |
| army share (neg) | 0.42 | 0.51 | - | worse, within noise (71% of resamples) |
| share of the game stalled on energy | 0.34 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.22 | 0.05 | - | FAIL (worse than release, 96% of resamples) |
| share of the game stalled on metal | 0.15 | 0.02 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | -5.27 | -6.04 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.42 | 2.50 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.87 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.07 | 28.93 | - | ok |
| same costly building started again unpaid /10min | 0.87 | 0.74 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.72 | -4.76 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2556.88 | 1836.29 | 0.00 | worse, within noise (79% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (24)** over 8 games (8 of our seats, 8 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
