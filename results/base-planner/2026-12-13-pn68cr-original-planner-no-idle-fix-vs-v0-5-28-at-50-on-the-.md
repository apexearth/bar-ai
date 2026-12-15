<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn68cr original planner (no idle fix) vs v0.5.28 at +50 on the pn68 seeds", "games": 24, "W": 5, "L": 11, "w": 3, "l": 5, "inc20": 0.83, "verdict": ""} -->
# pn68cr original planner (no idle fix) vs v0.5.28 at +50 on the pn68 seeds

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The original (one-moment) planner on the DLL without the idle fix, on the seeds where the spread-out planner went 6-10 (pn68r): same seeds, same opponent, for a direct comparison.
- **Result:** 24 games: won 5, lost 11, timeouts ahead 3, behind 5; income at 20 min x0.83 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+8ed79528f3fe` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-142110-pn68cr-Cortex, tournaments\20261213-144718-pn68cr-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 5311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-142110-pn68cr-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-26916 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 5311 | 0 | W | 22.96 | x3.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 5311 | 1 | W | 26.99 | x4.79 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 5312 | 0 | W | 22.08 | x35.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 5312 | 1 | w | 30.0 | x4.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 6311 | 0 | L | 23.78 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 6311 | 1 | l | 30.0 | x0.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 6312 | 0 | l | 30.0 | x0.81 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 6312 | 1 | L | 11.71 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 7311 | 0 | l | 30.0 | x0.92 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 7311 | 1 | w | 30.0 | x1.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 7312 | 0 | w | 30.0 | x2.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 7312 | 1 | L | 28.77 | x0.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-142110-pn68cr-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 5311 | 0 | W | 26.01 | x2.38 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 5311 | 1 | L | 15.3 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 5312 | 0 | L | 19.43 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 5312 | 1 | L | 19.18 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 6311 | 0 | L | 15.7 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 6311 | 1 | L | 22.96 | x0.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 6312 | 0 | W | 28.73 | x1.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 6312 | 1 | l | 30.0 | x0.70 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 7311 | 0 | L | 21.72 | x0.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 7311 | 1 | L | 23.18 | x0.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 7312 | 0 | l | 30.0 | x0.71 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 7312 | 1 | L | 28.4 | x0.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-144718-pn68cr-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.09 | 3.40 | - | ok |
| t2->4th moho (min) | 5.86 | 6.67 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.10 | 0.32 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.63 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.24 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.64 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.55 | 0.00 | ok, short of aim |
| base lost /covered min | 42.50 | 102.50 | 0.00 | ok, short of aim |
| oldest plant order min | 2.11 | 2.25 | - | ok |
| no t2 by minute 20 | 0.37 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| frozen minutes | 0.00 | 0.17 | 0.00 | ok |
| com minutes on their half | 1.00 | 1.02 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.33 | 1.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.35 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.14 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.41 | - | ok |
| raider repeat kills /10min | 18.77 | 10.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.00 | -18.14 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.60 | 0.96 | - | ok |
| lost per killed | 2.30 | 0.95 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.22 | - | ok |
| bare-hands minutes | 0.08 | 0.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (83% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.42 | - | ok |
| army joins fights late | 0.27 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.80 | 16.51 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.55 | 4.10 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.75 | - | ok |
| buildings killed unanswered | 0.16 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.14 | - | ok |
| minutes without a land lab | 0.06 | 0.18 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1300.00 | -1355.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.99 | -9.23 | - | worse, within noise (85% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.75 | 10.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.35 | 0.23 | 0.00 | worse, within noise (63% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.56 | 0.39 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.51 | 0.35 | 0.00 | worse, within noise (53% of resamples) |
| runs turned back | 0.08 | 0.15 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.22 | 6.93 | 0.00 | worse, within noise (60% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.56 | 0.61 | - | ok |
| air kills worth less than the plane | 0.58 | 0.61 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.17 | 0.00 | worse, within noise (73% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.31 | 0.26 | 0.00 | worse, within noise (51% of resamples) |
| ground given up share | 0.26 | 0.21 | 0.00 | worse, within noise (61% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.34 | -1.32 | - | ok |
| advanced lab copies before the gantry | 0.29 | 1.48 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 26.00 | - | worse, within noise (59% of resamples) |
| ground cleared then not built on | 0.58 | 0.25 | 0.00 | worse, within noise (63% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.66 | - | ok |
| army share (neg) | 0.49 | 0.41 | - | ok |
| share of the game stalled on energy | 0.39 | 0.51 | - | ok |
| share of the game stalled on metal | 0.19 | 0.30 | - | ok |
| -log income at 20 | -4.55 | -4.89 | - | worse, within noise (83% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 7.14 | 7.26 | - | ok |
| heaviest units standing idle, longest min | - | 0.67 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.33 | 0.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.62 | 1.08 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.07 | 44.73 | - | ok |
| same costly building started again unpaid /10min | 0.83 | 1.51 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.42 | -5.42 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.21 | - | worse, within noise (60% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1477.60 | 1179.18 | 0.00 | worse, within noise (40% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (7)** over 12 games (24 of our seats, 24 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
