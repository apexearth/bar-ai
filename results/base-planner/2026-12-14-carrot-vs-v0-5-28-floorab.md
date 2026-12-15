<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: floorAB", "games": 8, "W": 0, "L": 3, "w": 1, "l": 4, "inc20": 0.78, "verdict": "0-3, 5 undecided; factory frames failed 3 of 19 (efeed 46); unguarded 0.78 vs 0.26"} -->
# Carrot vs v0.5.28: floorAB

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Smoothed spare metal and pull, plus owed energy floored at an empty bank
- **Result:** 8 games: won 0, lost 3, timeouts ahead 1, behind 4; income at 20 min x0.78 ours/theirs
- **Verdict:** 0-3, 5 undecided; factory frames failed 3 of 19 (efeed 46); unguarded 0.78 vs 0.26
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+275d43eef08b` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-014837-floorAB
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-014837-floorAB\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-10588 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x1.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 18.86 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 23.5 | x0.69 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 19.46 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.40 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+275d43eef08b | `tournaments/20261214-014837-floorAB/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.35 | 2.38 | - | worse, within noise (82% of resamples) |
| t2->4th moho (min) | 8.16 | 4.66 | 3.00 | FAIL (worse than release, 93% of resamples) |
| lab-job leaves/job | 0.29 | 0.42 | 0.00 | ok, short of aim |
| -income at T2 start | -62.57 | -52.48 | - | ok |
| adv plant frame x | - | 5.63 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.36 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 890.92 | 38.64 | 0.00 | worse, within noise (79% of resamples) |
| oldest plant order min | 2.13 | 1.60 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.38 | 0.75 | - | worse, within noise (63% of resamples) |
| com lost on their half | 0.25 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| mex lost to ticks by 10 min | 2.12 | 5.88 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.78 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.41 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.58 | 0.54 | - | ok |
| raider repeat kills /10min | 13.68 | 10.24 | 0.00 | worse, within noise (72% of resamples) |
| their mex killed /10min (neg) | -14.22 | -18.57 | - | worse, within noise (71% of resamples) |
| their army / ours, 8-12 min | 0.60 | 0.48 | - | ok |
| lost per killed | 2.34 | 0.73 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.07 | -0.20 | - | FAIL (worse than release, 92% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -6.50 | - | FAIL (worse than release, 90% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.48 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.24 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.02 | 12.70 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.20 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.84 | 0.88 | - | ok |
| buildings killed unanswered | 0.22 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2935.00 | -3172.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.21 | -9.44 | - | worse, within noise (67% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.75 | 9.88 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of started buildings dropped | 0.20 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 3.75 | 6.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.86 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.31 | 0.18 | 0.00 | worse, within noise (73% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.25 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.31 | 6.82 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | - | 0.50 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | 0.37 | - | n/a |
| air kills worth less than the plane | - | 0.52 | - | n/a |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.15 | 0.00 | n/a |
| ground given up share | 0.32 | 0.21 | 0.00 | FAIL (worse than release, 94% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.57 | -1.45 | - | ok |
| advanced lab copies before the gantry | 0.25 | 2.12 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.10 | - | ok |
| ground cleared then not built on | 0.75 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.84 | 0.75 | - | ok |
| army share (neg) | 0.63 | 0.54 | - | ok |
| share of the game stalled on energy | 0.27 | 0.22 | - | ok |
| share of the first 4 minutes stalled on energy | 0.05 | 0.03 | - | ok |
| share of the game stalled on metal | 0.11 | 0.06 | - | worse, within noise (58% of resamples) |
| -log income at 20 | -5.39 | -5.55 | - | worse, within noise (52% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.99 | 29.82 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 1.47 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.13 | -3.01 | - | ok |
| largest unit type, share of army metal | 0.23 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4263.54 | 2011.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 8 games (8 of our seats, 8 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
