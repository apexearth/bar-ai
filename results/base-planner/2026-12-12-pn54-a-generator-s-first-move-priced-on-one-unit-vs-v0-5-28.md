<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "pn54 a generator's first move priced on one unit, vs v0.5.28", "games": 24, "W": 11, "L": 2, "w": 6, "l": 4, "inc20": 0.62, "verdict": "Decided 11-2 (Armada 6-0, Cortex 5-2), the best decided record against v0.5.28 in this series; timeouts mostly behind. Energy empty 9-25% from minute 6 (release 6-20%), metal bank full 24-55% from minute 12 (release 4-29%)."} -->
# pn54 a generator's first move priced on one unit, vs v0.5.28

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Same build as pn54 vs v0.5.23 (spendable power, generator first move on one unit), against the current release, same three maps and seeds.
- **Result:** 24 games: won 11, lost 2, timeouts ahead 6, behind 4; income at 20 min x0.62 ours/theirs
- **Verdict:** Decided 11-2 (Armada 6-0, Cortex 5-2), the best decided record against v0.5.28 in this series; timeouts mostly behind. Energy empty 9-25% from minute 6 (release 6-20%), metal bank full 24-55% from minute 12 (release 4-29%).
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+cd6ac70b0ef2` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** tournaments\20261212-210244-pn54-onegen-0528-Cortex, tournaments\20261212-212644-pn54-onegen-0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 25 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-210244-pn54-onegen-0528-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-27968 --per-side 1 --replay --boxes lr --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 5.94 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 0.08 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | L | 0.08 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 25.0 | x0.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | W | 22.46 | x0.86 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 25.0 | x1.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 19.05 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | w | 25.0 | x0.23 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 19.02 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 15.05 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | - | 25.0 | x0.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | w | 25.0 | x0.34 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-210244-pn54-onegen-0528-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 18.09 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 16.56 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | w | 25.0 | x9.00 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | w | 25.0 | x1.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 15.14 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | w | 25.0 | x1.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | w | 25.0 | x3.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | l | 25.0 | x0.25 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 13.06 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | l | 25.0 | x0.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 14.0 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | W | 16.46 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+cd6ac70b0ef2 | `tournaments/20261212-212644-pn54-onegen-0528-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.82 | 3.60 | - | ok |
| t2->4th moho (min) | 4.75 | 7.17 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.24 | 0.00 | ok |
| adv plant frame x | - | 1.47 | 1.50 | n/a |
| near-done /10k built | 0.04 | 0.14 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.09 | 0.00 | ok |
| lone t2 con minutes | 1.50 | 0.91 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 50.00 | 0.00 | ok |
| oldest plant order min | 2.09 | 2.07 | - | ok |
| no t2 by minute 20 | 0.83 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.18 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 2.77 | 1.75 | - | worse, within noise (80% of resamples) |
| com lost on their half | 0.00 | 0.09 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.91 | 0.73 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.39 | 0.21 | - | FAIL (worse than release, 99% of resamples) |
| economy metal with no gun reaching it | 0.17 | 0.23 | - | ok |
| gun metal guarding less than its cost | 0.39 | 0.47 | - | ok |
| raider repeat kills /10min | 12.44 | 9.15 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -9.45 | -13.80 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.97 | 2.53 | - | ok |
| lost per killed | 1.50 | 1.41 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.27 | - | ok |
| bare-hands minutes | 0.45 | 1.27 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | FAIL (worse than release, 92% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.23 | 0.48 | - | ok |
| army joins fights late | 0.27 | 0.21 | - | worse, within noise (68% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.08 | 8.37 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.50 | 1.80 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.71 | - | ok |
| buildings killed unanswered | 0.10 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.22 | 0.19 | - | ok |
| minutes without a land lab | 0.31 | 1.34 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2360.00 | -700.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.76 | -10.90 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.26 | 0.28 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.09 | 0.00 | ok |
| minutes without a converter | 0.95 | 0.66 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.39 | 0.25 | 0.00 | ok, short of aim |
| runs turned back | 0.12 | 0.11 | 0.00 | ok, short of aim |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 17.94 | 11.34 | 0.00 | FAIL (worse than release, 92% of resamples) |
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
| air metal lost, share of air trade | 0.53 | 0.68 | - | ok |
| air kills worth less than the plane | 0.56 | 0.66 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.09 | 0.00 | worse, within noise (55% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.15 | 0.09 | 0.00 | worse, within noise (57% of resamples) |
| ground given up share | 0.18 | 0.17 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.30 | - | worse, within noise (78% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.09 | 0.05 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.70 | - | ok |
| army share (neg) | 0.55 | 0.42 | - | ok |
| share of the game stalled on energy | 0.26 | 0.43 | - | ok |
| share of the game stalled on metal | 0.17 | 0.30 | - | ok |
| -log income at 20 | -3.47 | -3.91 | - | worse, within noise (76% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.67 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 2.67 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.05 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.45 | 0.55 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.77 | 34.96 | - | ok |
| same costly building started again unpaid /10min | 0.58 | 0.61 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.55 | -2.38 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 431.25 | 383.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (7)** over 12 games (22 of our seats, 22 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
