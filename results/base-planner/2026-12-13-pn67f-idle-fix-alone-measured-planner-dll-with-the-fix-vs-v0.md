<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn67f idle fix alone (measured planner, DLL with the fix) vs v0.5.28 at +50", "games": 24, "W": 9, "L": 8, "w": 2, "l": 5, "inc20": 0.82, "verdict": ""} -->
# pn67f idle fix alone (measured planner, DLL with the fix) vs v0.5.28 at +50

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Splits pn66b: the measured planner script on lane plant's DLL with the C++ fix that drops a hand from a framed task it keeps failing, same seeds as pn66ctl/pn66b. Result 9-8 against the control's 8-7: the fix alone does no visible harm. With pn67s, the 2-11 of pn66b is either a clash of the two or a bad run (pn66a, the same pair, was 9-11).
- **Result:** 24 games: won 9, lost 8, timeouts ahead 2, behind 5; income at 20 min x0.82 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+8ed79528f3fe` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-122114-pn67f-Cortex, tournaments\20261213-123617-pn67f-Armada, tournaments\20261213-125115-pn67f-Cortex2
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 1911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-122114-pn67f-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-25340 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 1911 | 0 | l | 30.0 | x1.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-122114-pn67f-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 1911 | 1 | L | 25.66 | x0.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-122114-pn67f-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 1912 | 0 | W | 9.75 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-122114-pn67f-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 1912 | 1 | W | 25.47 | x0.62 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-122114-pn67f-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 2911 | 0 | w | 30.0 | x1.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 2911 | 1 | L | 28.36 | x1.24 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 2912 | 0 | L | 24.11 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 2912 | 1 | W | 25.88 | x2.40 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3911 | 0 | l | 30.0 | x0.84 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 3911 | 1 | W | 19.49 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 3912 | 0 | L | 25.61 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 3912 | 1 | w | 30.0 | x2.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-125115-pn67f-Cortex2/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 1911 | 0 | L | 26.23 | x0.25 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 1911 | 1 | W | 15.63 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 1912 | 0 | W | 20.76 | x2.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 1912 | 1 | l | 30.0 | x0.88 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 2911 | 0 | W | 22.51 | x5.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 2911 | 1 | W | 12.9 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 2912 | 0 | W | 9.17 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 2912 | 1 | L | 28.03 | x0.92 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 3911 | 0 | l | 30.0 | x1.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 3911 | 1 | L | 28.32 | x0.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 3912 | 0 | l | 30.0 | x0.57 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 3912 | 1 | L | 22.62 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-123617-pn67f-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.36 | 2.58 | - | ok |
| t2->4th moho (min) | 3.62 | 5.99 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.17 | 0.33 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.56 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.18 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.90 | 0.00 | ok |
| base lost /covered min | 31.00 | 86.25 | 0.00 | ok, short of aim |
| oldest plant order min | 2.37 | 2.32 | - | ok |
| no t2 by minute 20 | 0.47 | 0.05 | - | FAIL (worse than release, 98% of resamples) |
| frozen minutes | 0.25 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 1.71 | 1.25 | - | ok |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.12 | 0.62 | 0.00 | FAIL (worse than release, 92% of resamples) |
| extractors with no turret reaching them | 0.37 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.13 | 0.05 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.44 | - | ok |
| raider repeat kills /10min | 15.87 | 11.71 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -10.71 | -16.75 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.50 | 1.23 | - | ok |
| lost per killed | 2.58 | 1.11 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.23 | - | ok |
| bare-hands minutes | 0.42 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.43 | - | ok |
| army joins fights late | 0.27 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.31 | 15.49 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.97 | 2.24 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.66 | - | ok |
| buildings killed unanswered | 0.13 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.09 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1280.00 | -1295.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.78 | -9.18 | - | FAIL (worse than release, 96% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.08 | 9.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.32 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.58 | 1.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.24 | 0.44 | 0.00 | ok, short of aim |
| runs turned back | 0.20 | 0.20 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.43 | 7.76 | 0.00 | FAIL (worse than release, 94% of resamples) |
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
| air metal lost, share of air trade | 0.57 | 0.63 | - | ok |
| air kills worth less than the plane | 0.64 | 0.62 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.10 | 0.00 | worse, within noise (79% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.20 | 0.18 | 0.00 | ok, short of aim |
| ground given up share | 0.26 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.25 | -1.51 | - | worse, within noise (88% of resamples) |
| advanced lab copies before the gantry | 0.05 | 1.45 | 0.00 | ok, short of aim |
| first gantry order minute | 27.00 | 24.00 | - | worse, within noise (76% of resamples) |
| ground cleared then not built on | 0.54 | 0.25 | 0.00 | worse, within noise (56% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.67 | - | ok |
| army share (neg) | 0.49 | 0.43 | - | ok |
| share of the game stalled on energy | 0.32 | 0.41 | - | ok |
| share of the game stalled on metal | 0.11 | 0.19 | - | ok |
| -log income at 20 | -4.41 | -4.60 | - | worse, within noise (54% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.64 | 6.66 | - | ok |
| heaviest units standing idle, longest min | - | 1.25 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.42 | 0.73 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.33 | 1.62 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.10 | 40.24 | - | ok |
| same costly building started again unpaid /10min | 0.62 | 1.23 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.96 | -6.20 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1508.30 | 1480.80 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (9)** over 20 games (24 of our seats, 24 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
