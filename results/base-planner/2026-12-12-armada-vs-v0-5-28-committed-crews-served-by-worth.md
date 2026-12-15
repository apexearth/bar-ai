<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "Armada vs v0.5.28: committed crews served by worth", "games": 12, "W": 5, "L": 2, "w": 1, "l": 4, "inc20": 1.69, "verdict": "Both factions 10-3 decided, timeouts 3 ahead 7 behind: 13 won-or-ahead vs 10."} -->
# Armada vs v0.5.28: committed crews served by worth

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Same build as pn43 vs v0.5.23 (lane plant), against v0.5.28.
- **Result:** 12 games: won 5, lost 2, timeouts ahead 1, behind 4; income at 20 min x1.69 ours/theirs
- **Verdict:** Both factions 10-3 decided, timeouts 3 ahead 7 behind: 13 won-or-ahead vs 10.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `7f1d6f0942+02e697e7c86c` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-141252-pn43-worth-0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-141252-pn43-worth-0528-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-4076 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | L | 0.08 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 18.11 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 18.79 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 20.97 | x5.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | L | 0.05 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 25.0 | x0.83 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 21.59 | x10.43 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | w | 25.0 | x2.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | l | 25.0 | x0.46 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 14.94 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | l | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+02e697e7c86c | `tournaments/20261212-141252-pn43-worth-0528-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.02 | 4.40 | - | worse, within noise (54% of resamples) |
| t2->4th moho (min) | 5.02 | 7.61 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.08 | 0.45 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.38 | 1.50 | n/a |
| near-done /10k built | 0.09 | 0.05 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.00 | 0.00 | ok |
| base lost /covered min | 0.00 | 195.00 | 0.00 | ok |
| oldest plant order min | 1.45 | 2.25 | - | ok |
| no t2 by minute 20 | 1.00 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.60 | 0.00 | ok |
| com minutes on their half | 4.40 | 0.85 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.10 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.20 | 1.70 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.36 | 0.14 | - | FAIL (worse than release, 94% of resamples) |
| economy metal with no gun reaching it | 0.18 | 0.19 | - | ok |
| gun metal guarding less than its cost | 0.37 | 0.45 | - | ok |
| raider repeat kills /10min | 10.82 | 10.53 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -11.01 | -14.70 | - | worse, within noise (74% of resamples) |
| their army / ours, 8-12 min | 0.70 | 7.19 | - | ok |
| lost per killed | 0.89 | 2.00 | - | ok |
| reclaimed / killed (neg) | -0.20 | -0.24 | - | ok |
| bare-hands minutes | 0.00 | 1.40 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (86% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.12 | 0.57 | - | ok |
| army joins fights late | 0.25 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.89 | 9.75 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.47 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.89 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.16 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.18 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.20 | 0.16 | - | ok |
| minutes without a land lab | 0.11 | 0.96 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1625.00 | -1400.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.51 | -12.14 | - | worse, within noise (80% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.25 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.60 | 0.00 | ok |
| minutes without a converter | 0.01 | 1.93 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.00 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 19.11 | 10.40 | 0.00 | FAIL (worse than release, 94% of resamples) |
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
| air metal lost, share of air trade | 0.57 | 0.42 | - | worse, within noise (84% of resamples) |
| air kills worth less than the plane | 0.66 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.25 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.08 | 0.08 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.13 | 0.00 | ok, short of aim |
| ground given up share | 0.30 | 0.20 | 0.00 | worse, within noise (80% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.12 | -1.11 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.30 | 0.10 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.67 | - | ok |
| army share (neg) | 0.60 | 0.49 | - | ok |
| share of the game stalled on energy | 0.22 | 0.51 | - | ok |
| share of the game stalled on metal | 0.10 | 0.35 | - | ok |
| -log income at 20 | -4.24 | -3.80 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.20 | 1.30 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.94 | 22.28 | - | ok |
| same costly building started again unpaid /10min | 0.32 | 0.82 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -8.40 | -3.08 | - | ok |
| largest unit type, share of army metal | 0.27 | 0.21 | - | worse, within noise (81% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 748.54 | 887.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (5)** over 10 games (10 of our seats, 10 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
