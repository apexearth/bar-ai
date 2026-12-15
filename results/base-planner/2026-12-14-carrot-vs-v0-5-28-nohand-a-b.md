<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: noHand (A/B)", "games": 8, "W": 0, "L": 0, "w": 0, "l": 8, "inc20": 0.61, "verdict": "0-0, 8 undecided; our income at 20 min 225 vs 196 with it on (noise; headE 289): askHand is not the income cause; turrets at 20 min 14.6 vs 22.0 with it on, so it stays"} -->
# Carrot vs v0.5.28: noHand (A/B)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** splitClaim build with the per-constructor tower/radar/AA ask switched off, to test whether askHand caused the minute-20 income drop (289 headE -> 174-209 since)
- **Result:** 8 games: won 0, lost 0, timeouts ahead 0, behind 8; income at 20 min x0.61 ours/theirs
- **Verdict:** 0-0, 8 undecided; our income at 20 min 225 vs 196 with it on (noise; headE 289): askHand is not the income cause; turrets at 20 min 14.6 vs 22.0 with it on, so it stays
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+fe08984c3eb4` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-100505-noHand
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-100505-noHand\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-12700 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.96 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x1.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.59 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.78 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x1.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+fe08984c3eb4 | `tournaments/20261214-100505-noHand/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 6.41 | 2.36 | - | FAIL (worse than release, 98% of resamples) |
| t2->4th moho (min) | 9.09 | 5.07 | 3.00 | FAIL (worse than release, 94% of resamples) |
| lab-job leaves/job | 0.42 | 0.39 | 0.00 | ok, short of aim |
| -income at T2 start | -67.98 | -59.80 | - | ok |
| adv plant frame x | 4.56 | 2.18 | 1.50 | FAIL (worse than release, 93% of resamples) |
| near-done /10k built | 0.00 | 0.18 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.12 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 428.75 | 80.61 | 0.00 | ok, short of aim |
| oldest plant order min | 2.09 | 2.12 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.25 | 0.00 | - | worse, within noise (67% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.00 | 4.50 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.76 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.89 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.33 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.48 | 0.44 | - | ok |
| raider repeat kills /10min | 14.90 | 10.73 | 0.00 | FAIL (worse than release, 94% of resamples) |
| their mex killed /10min (neg) | -15.47 | -17.24 | - | ok |
| their army / ours, 8-12 min | 0.64 | 0.53 | - | ok |
| lost per killed | 1.90 | 0.83 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -8.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.38 | - | ok |
| army joins fights late | 0.33 | 0.25 | - | worse, within noise (82% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.40 | 14.01 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.20 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.80 | 0.94 | - | ok |
| buildings killed unanswered | 0.15 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2222.50 | -2857.50 | - | worse, within noise (57% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.97 | -9.20 | - | worse, within noise (56% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.00 | 13.88 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.19 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 4.75 | 8.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.00 | 3.38 | - | ok |
| defence under half its target while buildings die | 0.20 | 0.12 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.42 | 0.25 | 0.00 | worse, within noise (62% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.23 | 5.39 | 0.00 | worse, within noise (88% of resamples) |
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
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.72 | 0.49 | - | FAIL (worse than release, 95% of resamples) |
| air kills worth less than the plane | 0.81 | 0.45 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.54 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.53 | 0.25 | 0.00 | FAIL (worse than release, 90% of resamples) |
| ground given up share | 0.31 | 0.24 | 0.00 | worse, within noise (60% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.25 | -1.56 | - | worse, within noise (81% of resamples) |
| advanced lab copies before the gantry | 0.25 | 3.12 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.75 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.80 | 0.70 | - | ok |
| army share (neg) | 0.62 | 0.49 | - | ok |
| share of the game stalled on energy | 0.25 | 0.25 | - | ok |
| share of the first 4 minutes stalled on energy | 0.35 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.12 | 0.06 | - | worse, within noise (59% of resamples) |
| -log income at 20 | -5.39 | -5.78 | - | worse, within noise (89% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.00 | 3.33 | 0.00 | ok |
| armed aircraft held at home, longest min | 0.00 | 0.12 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.29 | 31.42 | - | ok |
| same costly building started again unpaid /10min | 0.21 | 0.73 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.02 | -2.71 | - | ok |
| largest unit type, share of army metal | 0.19 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4212.29 | 4000.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
