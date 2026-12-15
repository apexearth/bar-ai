<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Army row weighed by its lag (armyrow)", "games": 8, "W": 0, "L": 3, "w": 0, "l": 5, "inc20": 0.35, "verdict": "Reverted. 0-3 vs v0.5.28 (5 undecided); metal income at min 20 184 vs 395; more plants (4-5) but nanos 0-14 against 16-55; army share 0.44 vs 0.55, not moved"} -->
# Army row weighed by its lag (armyrow)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Plants and nanos scored by the share of the army need one buy fills, so a larger shortfall priced them lower; weigh the army row by (share + unspent metal) over delivered lathe, as the other rows
- **Result:** 8 games: won 0, lost 3, timeouts ahead 0, behind 5; income at 20 min x0.35 ours/theirs
- **Verdict:** Reverted. 0-3 vs v0.5.28 (5 undecided); metal income at min 20 184 vs 395; more plants (4-5) but nanos 0-14 against 16-55; army share 0.44 vs 0.55, not moved
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+0a1960a279a1` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-191731-armyrow
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-191731-armyrow\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-10428 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.57 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 20.71 | x0.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.84 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 23.99 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 14.97 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+0a1960a279a1 | `tournaments/20261214-191731-armyrow/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.73 | 2.39 | - | worse, within noise (87% of resamples) |
| t2->4th moho (min) | 6.11 | 6.18 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.65 | 0.31 | 0.00 | FAIL (worse than release, 96% of resamples) |
| -income at T2 start | -24.55 | -68.55 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 3.13 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.21 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.12 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 187.14 | 18.43 | 0.00 | ok, short of aim |
| oldest plant order min | 2.13 | 1.50 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.12 | 0.19 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| mex lost to ticks by 10 min | 1.75 | 0.88 | 0.00 | worse, within noise (77% of resamples) |
| extractors with no turret reaching them | 0.67 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.91 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.22 | 0.15 | - | worse, within noise (67% of resamples) |
| second advanced plant framed before the first stood | 0.25 | 0.38 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 1.75 | 0.38 | - | worse, within noise (73% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 5.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.62 | 0.75 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.37 | 0.03 | 0.00 | FAIL (worse than release, 98% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.25 | - | ok |
| constructors owed an escort that hold one (neg) | 0.00 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 182.12 | 101.39 | - | worse, within noise (84% of resamples) |
| economy metal with no gun reaching it | 0.26 | 0.18 | - | ok |
| gun metal guarding less than its cost | 0.32 | 0.64 | - | ok |
| raider repeat kills /10min | 14.47 | 4.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.12 | -22.80 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.67 | 0.31 | - | worse, within noise (88% of resamples) |
| lost per killed | 2.56 | 0.90 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.09 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (66% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.21 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 4.75 | 4.24 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.33 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.82 | 0.94 | - | ok |
| buildings killed unanswered | 0.21 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.47 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1110.00 | -3577.50 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.26 | -9.68 | - | FAIL (worse than release, 96% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.25 | 10.75 | 0.00 | worse, within noise (89% of resamples) |
| share of started buildings dropped | 0.21 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 7.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.50 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.28 | 0.09 | 0.00 | worse, within noise (86% of resamples) |
| minutes 2-10 without a constructor | 1.00 | 0.00 | 0.00 | worse, within noise (84% of resamples) |
| minutes without a converter | 3.77 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.66 | 5.74 | 0.00 | worse, within noise (86% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.17 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 1.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | 0.51 | - | n/a |
| air kills worth less than the plane | - | 0.53 | - | n/a |
| strike wing size at first contact (neg) | - | -4.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.26 | 0.00 | n/a |
| ground given up share | 0.33 | 0.19 | 0.00 | FAIL (worse than release, 95% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.27 | -1.40 | - | worse, within noise (60% of resamples) |
| advanced lab copies before the gantry | 0.29 | 3.14 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.38 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.82 | - | ok |
| army share (neg) | 0.44 | 0.55 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on energy | 0.31 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.10 | 0.04 | - | worse, within noise (54% of resamples) |
| share of the game stalled on metal | 0.14 | 0.04 | - | FAIL (worse than release, 91% of resamples) |
| -log income at 20 | -4.96 | -5.89 | - | FAIL (worse than release, 97% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.25 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.38 | 24.11 | - | ok |
| same costly building started again unpaid /10min | 0.52 | 0.52 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.26 | -2.88 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2777.71 | 1592.71 | 0.00 | worse, within noise (82% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (22)** over 8 games (8 of our seats, 8 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
