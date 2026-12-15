<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn64a: every project priced at the crew the base could give it, crews served in that order", "games": 24, "W": 14, "L": 5, "w": 2, "l": 3, "inc20": 1.33, "verdict": ""} -->
# pn64a: every project priced at the crew the base could give it, crews served in that order

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** On top of pn59 (open ground weighted): a project's ETA is priced at the crew the bank and build income could feed were it first (crewP); the real crews are then handed out in the order that price ranks. The T2 lab had been priced at the one hand left over by cheaper work. vs v0.5.28 at +50 (pn59a 10-6 with 8 timeouts). T2 labs built 25 from 144 starts (pn59a 14 from 113).
- **Result:** 24 games: won 14, lost 5, timeouts ahead 2, behind 3; income at 20 min x1.33 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+725f362c1b8e` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-061510-pn64a-Cortex, tournaments\20261213-063049-pn64a-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-063049-pn64a-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-48124 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 21.29 | x3.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 29.39 | x1.51 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 19.29 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 26.62 | x7.71 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | w | 30.0 | x0.72 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 30.0 | x0.35 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 20.02 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | W | 26.44 | x2.94 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 27.3 | x1.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 14.43 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | w | 30.0 | x2.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 28.23 | x0.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-063049-pn64a-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 19.77 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 25.97 | x8.91 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 19.46 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 30.0 | x1.54 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 21.87 | x0.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | W | 22.17 | x5.29 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | l | 30.0 | x0.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | W | 17.29 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 14.33 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | W | 25.32 | x2.99 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 26.59 | x2.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 22.22 | x0.68 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+725f362c1b8e | `tournaments/20261213-061510-pn64a-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.89 | 3.02 | - | ok |
| t2->4th moho (min) | 3.51 | 5.83 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.39 | 0.00 | ok |
| adv plant frame x | - | 2.00 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.22 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.36 | 0.00 | ok |
| lone t2 con minutes | 0.74 | 1.09 | 0.00 | ok, short of aim |
| base lost /covered min | 7.78 | 329.22 | 0.00 | ok, short of aim |
| oldest plant order min | 2.49 | 3.04 | - | ok |
| no t2 by minute 20 | 0.39 | 0.11 | - | FAIL (worse than release, 98% of resamples) |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 1.48 | 1.83 | - | ok |
| com lost on their half | 0.04 | 0.08 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.62 | 0.83 | 0.00 | worse, within noise (66% of resamples) |
| extractors with no turret reaching them | 0.33 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.11 | 0.05 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.42 | - | ok |
| raider repeat kills /10min | 13.60 | 12.32 | 0.00 | worse, within noise (60% of resamples) |
| their mex killed /10min (neg) | -11.06 | -15.88 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.49 | 1.50 | - | ok |
| lost per killed | 1.89 | 1.76 | - | ok |
| reclaimed / killed (neg) | -0.21 | -0.26 | - | ok |
| bare-hands minutes | 0.08 | 0.42 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.42 | - | ok |
| army joins fights late | 0.30 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.81 | 15.13 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.00 | 1.80 | 0.00 | worse, within noise (57% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.62 | - | worse, within noise (80% of resamples) |
| buildings killed unanswered | 0.12 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.14 | - | ok |
| minutes without a land lab | 0.00 | 0.15 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1030.00 | -1250.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.36 | -9.24 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 18.83 | 8.79 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.34 | 0.23 | 0.00 | worse, within noise (53% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.31 | 0.72 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.38 | 0.48 | 0.00 | ok, short of aim |
| runs turned back | 0.05 | 0.07 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.92 | 11.02 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.52 | 0.62 | - | ok |
| air kills worth less than the plane | 0.63 | 0.60 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.21 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.14 | 0.00 | FAIL (worse than release, 92% of resamples) |
| ground given up share | 0.23 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.30 | -1.24 | - | ok |
| advanced lab copies before the gantry | 0.14 | 1.05 | 0.00 | ok, short of aim |
| first gantry order minute | 25.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.29 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.70 | - | ok |
| army share (neg) | 0.46 | 0.44 | - | ok |
| share of the game stalled on energy | 0.33 | 0.49 | - | ok |
| share of the game stalled on metal | 0.14 | 0.30 | - | ok |
| -log income at 20 | -4.65 | -4.63 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.57 | 4.85 | - | worse, within noise (76% of resamples) |
| heaviest units standing idle, longest min | - | 0.50 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.50 | 0.39 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.33 | 0.88 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.70 | 38.30 | - | ok |
| same costly building started again unpaid /10min | 0.96 | 1.00 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -7.74 | -4.14 | - | ok |
| largest unit type, share of army metal | 0.23 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1325.89 | 1389.64 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (6)** over 12 games (24 of our seats, 24 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
