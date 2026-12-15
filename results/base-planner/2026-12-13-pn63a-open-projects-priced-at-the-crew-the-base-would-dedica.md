<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn63a: open projects priced at the crew the base would dedicate (reverted)", "games": 24, "W": 9, "L": 10, "w": 3, "l": 2, "inc20": 0.48, "verdict": ""} -->
# pn63a: open projects priced at the crew the base would dedicate (reverted)

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Open projects sized on the full bank and build income instead of what running work left. vs v0.5.28: 9-10 with 5 timeouts (pn59a 10-6). T2 lab starts rose to 87/86 with 4/8 built: the lone hand still left the fresh frame. Reverted.
- **Result:** 24 games: won 9, lost 10, timeouts ahead 3, behind 2; income at 20 min x0.48 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+c99b64192b36` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-053914-pn63a-Cortex, tournaments\20261213-055259-pn63a-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-055259-pn63a-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-42648 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 13.4 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | w | 30.0 | x1.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 16.35 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | W | 21.62 | x3.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | L | 28.3 | x0.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | l | 30.0 | x0.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 10.28 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 21.35 | x0.18 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | L | 23.75 | x0.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 20.52 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 18.52 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 24.19 | x0.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-055259-pn63a-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Cortex | 911 | 0 | L | 20.75 | x0.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Cortex | 911 | 1 | W | 18.74 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Cortex | 912 | 0 | l | 30.0 | x0.51 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Cortex | 912 | 1 | w | 30.0 | x13.38 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 23.61 | x0.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | W | 13.26 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | L | 21.32 | x0.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | w | 30.0 | x1.79 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 8.5 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | W | 27.38 | x1.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 24.73 | x1.29 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 12.73 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+c99b64192b36 | `tournaments/20261213-053914-pn63a-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.07 | 2.23 | - | worse, within noise (64% of resamples) |
| t2->4th moho (min) | 5.67 | 5.68 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.33 | 0.00 | ok |
| adv plant frame x | 3.18 | 1.92 | 1.50 | worse, within noise (76% of resamples) |
| near-done /10k built | 0.00 | 0.21 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.89 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.63 | 0.00 | ok |
| base lost /covered min | 734.00 | 115.36 | 0.00 | worse, within noise (63% of resamples) |
| oldest plant order min | 2.69 | 2.36 | - | ok |
| no t2 by minute 20 | 0.56 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.31 | 1.06 | - | ok |
| com lost on their half | 0.04 | 0.04 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.75 | 1.04 | 0.00 | worse, within noise (61% of resamples) |
| extractors with no turret reaching them | 0.41 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.13 | 0.06 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.44 | - | ok |
| raider repeat kills /10min | 15.85 | 9.66 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.03 | -16.61 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.52 | 1.10 | - | ok |
| lost per killed | 3.45 | 1.01 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.22 | - | ok |
| bare-hands minutes | 0.17 | 0.33 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.44 | - | ok |
| army joins fights late | 0.25 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.03 | 14.20 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.30 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.68 | - | ok |
| buildings killed unanswered | 0.16 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.16 | 0.12 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1120.00 | -1290.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.48 | -9.17 | - | FAIL (worse than release, 91% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.38 | 8.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.38 | 0.17 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.57 | 0.99 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.34 | 0.40 | 0.00 | ok, short of aim |
| runs turned back | 0.07 | 0.07 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.04 | 0.00 | ok |
| army stuck /10min/1k army | 14.94 | 9.73 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.39 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.62 | 0.47 | - | worse, within noise (82% of resamples) |
| air kills worth less than the plane | 0.66 | 0.61 | - | worse, within noise (57% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.50 | - | worse, within noise (36% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.09 | 0.00 | worse, within noise (85% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.27 | 0.22 | 0.00 | worse, within noise (52% of resamples) |
| ground given up share | 0.21 | 0.18 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.21 | -1.43 | - | worse, within noise (84% of resamples) |
| advanced lab copies before the gantry | 0.11 | 1.11 | 0.00 | ok, short of aim |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.71 | - | worse, within noise (77% of resamples) |
| army share (neg) | 0.54 | 0.46 | - | ok |
| share of the game stalled on energy | 0.35 | 0.42 | - | ok |
| share of the game stalled on metal | 0.16 | 0.26 | - | ok |
| -log income at 20 | -3.91 | -4.94 | - | FAIL (worse than release, 96% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 6.17 | 5.82 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.08 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.33 | 0.96 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.36 | 37.33 | - | ok |
| same costly building started again unpaid /10min | 0.81 | 1.05 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.88 | -4.54 | - | ok |
| largest unit type, share of army metal | 0.28 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1398.21 | 845.00 | 0.00 | worse, within noise (74% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 12 games (24 of our seats, 24 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
