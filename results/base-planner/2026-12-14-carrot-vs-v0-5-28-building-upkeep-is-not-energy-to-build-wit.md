<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: building upkeep is not energy to build with", "games": 8, "W": 0, "L": 1, "w": 1, "l": 6, "inc20": 0.84, "verdict": "0-1, 7 undecided; lost per killed 1.95 vs 0.92. Min 20 energy 2,410 vs 4,868, metal spent 96 vs 259, spilled 37% vs 10%. One game had energy to spare and two plants against eight: plant capacity is the second limit."} -->
# Carrot vs v0.5.28: building upkeep is not energy to build with

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Energy that runs extractors (3 E/s), mohos (20) and the like was counted as income free to build with, so the planner read no locked metal while a fifth of it spilled. The upkeep is taken off the spend ratio and the locked-metal energy.
- **Result:** 8 games: won 0, lost 1, timeouts ahead 1, behind 6; income at 20 min x0.84 ours/theirs
- **Verdict:** 0-1, 7 undecided; lost per killed 1.95 vs 0.92. Min 20 energy 2,410 vs 4,868, metal spent 96 vs 259, spilled 37% vs 10%. One game had energy to spare and two plants against eight: plant capacity is the second limit.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+f396729df4ff` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-111515-upkeep
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-111515-upkeep\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-44460 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x1.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 24.8 | x0.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x2.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x2.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+f396729df4ff | `tournaments/20261214-111515-upkeep/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.28 | 2.44 | - | worse, within noise (64% of resamples) |
| t2->4th moho (min) | 7.08 | 5.06 | 3.00 | worse, within noise (71% of resamples) |
| lab-job leaves/job | 0.10 | 0.38 | 0.00 | ok, short of aim |
| -income at T2 start | -58.32 | -81.72 | - | FAIL (worse than release, 95% of resamples) |
| adv plant frame x | - | 3.52 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.19 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.38 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 186.67 | 63.57 | 0.00 | ok, short of aim |
| oldest plant order min | 1.53 | 2.20 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 2.00 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.88 | 2.62 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.76 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.90 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.37 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.33 | 0.12 | - | FAIL (worse than release, 96% of resamples) |
| gun metal guarding less than its cost | 0.39 | 0.58 | - | ok |
| raider repeat kills /10min | 12.86 | 7.81 | 0.00 | FAIL (worse than release, 92% of resamples) |
| their mex killed /10min (neg) | -12.71 | -19.32 | - | worse, within noise (88% of resamples) |
| their army / ours, 8-12 min | 0.53 | 0.50 | - | ok |
| lost per killed | 1.95 | 0.92 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.10 | -0.16 | - | worse, within noise (48% of resamples) |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | worse, within noise (86% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.40 | - | ok |
| army joins fights late | 0.22 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.57 | 15.36 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 6.73 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.89 | 0.91 | - | ok |
| buildings killed unanswered | 0.19 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3160.00 | -3220.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.35 | -10.58 | - | FAIL (worse than release, 95% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.50 | 12.75 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.21 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 3.50 | 6.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.50 | 3.00 | - | ok |
| defence under half its target while buildings die | 0.35 | 0.14 | 0.00 | worse, within noise (86% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.19 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.58 | 6.98 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.88 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.86 | 0.55 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.36 | 0.13 | 0.00 | worse, within noise (84% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.25 | 0.18 | 0.00 | worse, within noise (52% of resamples) |
| ground given up share | 0.34 | 0.20 | 0.00 | FAIL (worse than release, 92% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.69 | -1.28 | - | ok |
| advanced lab copies before the gantry | 0.12 | 2.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.25 | 1.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.76 | - | ok |
| army share (neg) | 0.54 | 0.51 | - | ok |
| share of the game stalled on energy | 0.25 | 0.18 | - | worse, within noise (60% of resamples) |
| share of the first 4 minutes stalled on energy | 0.11 | 0.12 | - | ok |
| share of the game stalled on metal | 0.10 | 0.04 | - | worse, within noise (60% of resamples) |
| -log income at 20 | -5.37 | -5.66 | - | worse, within noise (66% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 1.50 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.94 | 28.43 | - | ok |
| same costly building started again unpaid /10min | 0.36 | 0.36 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.55 | -3.70 | - | worse, within noise (68% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3123.75 | 2445.62 | 0.00 | worse, within noise (83% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
