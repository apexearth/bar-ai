<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn66b planner spread over frames plus idle fix vs v0.5.28 at +50, new seeds", "games": 24, "W": 2, "L": 11, "w": 5, "l": 6, "inc20": 0.46, "verdict": ""} -->
# pn66b planner spread over frames plus idle fix vs v0.5.28 at +50, new seeds

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Same seeds as the pn66ctl control. The planner cycle split across frames (lazy matching, refusal memo) plus the C++ fix that drops a hand from a task it cannot build. Result 2-11 (11 timeouts) vs the control's 8-7: clearly worse; with pn66a (9-11) this build is not shipped. Next: split the two changes.
- **Result:** 24 games: won 2, lost 11, timeouts ahead 5, behind 6; income at 20 min x0.46 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+3f1d8c250194` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-105029-pn66b-Cortex, tournaments\20261213-113438-pn66b-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 1911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-105029-pn66b-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-26784 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 1911 | 0 | w | 30.0 | x2.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 1911 | 1 | W | 11.33 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 1912 | 0 | l | 30.0 | x0.73 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 1912 | 1 | w | 30.0 | x0.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 2911 | 0 | L | 24.75 | x0.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 2911 | 1 | L | 19.2 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 2912 | 0 | w | 30.0 | x0.80 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 2912 | 1 | l | 30.0 | x0.82 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3911 | 0 | L | 25.11 | x0.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 3911 | 1 | w | 30.0 | x0.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 3912 | 0 | L | 28.41 | x0.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 3912 | 1 | L | 20.51 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-105029-pn66b-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 1911 | 0 | l | 30.0 | x0.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 1911 | 1 | L | 17.6 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 1912 | 0 | L | 27.36 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 1912 | 1 | L | 22.13 | x0.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 2911 | 0 | W | 17.92 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 2911 | 1 | L | 23.8 | x0.34 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 2912 | 0 | l | 30.0 | x1.00 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 2912 | 1 | l | 30.0 | x0.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 3911 | 0 | l | 30.0 | x0.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 3911 | 1 | L | 26.01 | x0.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 3912 | 0 | L | 20.01 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 3912 | 1 | w | 30.0 | x1.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-113438-pn66b-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.64 | 3.24 | - | ok |
| t2->4th moho (min) | 5.82 | 6.03 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | 0.24 | 0.00 | ok, short of aim |
| adv plant frame x | 2.34 | 2.13 | 1.50 | ok, short of aim |
| near-done /10k built | 0.03 | 0.32 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.35 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.35 | 0.00 | ok, short of aim |
| base lost /covered min | 345.00 | 70.83 | 0.00 | ok, short of aim |
| oldest plant order min | 2.33 | 2.64 | - | ok |
| no t2 by minute 20 | 0.60 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.08 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 2.00 | 1.08 | - | worse, within noise (81% of resamples) |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (58% of resamples) |
| mex lost to ticks by 10 min | 1.00 | 0.79 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.31 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.12 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.46 | - | ok |
| raider repeat kills /10min | 16.65 | 10.64 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.44 | -16.94 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.67 | 0.96 | - | ok |
| lost per killed | 2.91 | 0.86 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.21 | - | ok |
| bare-hands minutes | 0.33 | 0.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (83% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.48 | - | ok |
| army joins fights late | 0.27 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.39 | 17.93 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 10.20 | 3.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.78 | - | ok |
| buildings killed unanswered | 0.12 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.16 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1080.00 | -1685.00 | - | worse, within noise (72% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.12 | -9.55 | - | FAIL (worse than release, 96% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 20.62 | 7.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.34 | 0.23 | 0.00 | worse, within noise (66% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.16 | 0.03 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.33 | 0.60 | 0.00 | ok, short of aim |
| runs turned back | 0.13 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.69 | 5.91 | 0.00 | worse, within noise (89% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.25 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.75 | 0.63 | - | FAIL (worse than release, 97% of resamples) |
| air kills worth less than the plane | 0.75 | 0.63 | - | worse, within noise (85% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.12 | 0.00 | FAIL (worse than release, 96% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.31 | 0.32 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.23 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.35 | -1.32 | - | ok |
| advanced lab copies before the gantry | 0.17 | 0.83 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 24.00 | - | worse, within noise (80% of resamples) |
| ground cleared then not built on | 0.46 | 0.33 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.64 | - | ok |
| army share (neg) | 0.50 | 0.41 | - | ok |
| share of the game stalled on energy | 0.38 | 0.45 | - | ok |
| share of the game stalled on metal | 0.13 | 0.25 | - | ok |
| -log income at 20 | -3.93 | -5.04 | - | FAIL (worse than release, 96% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 9.42 | 5.80 | - | FAIL (worse than release, 94% of resamples) |
| heaviest units standing idle, longest min | - | 0.94 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.33 | 0.52 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.04 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.71 | 1.42 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 3.94 | 43.95 | - | ok |
| same costly building started again unpaid /10min | 0.60 | 1.62 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.80 | -6.48 | - | worse, within noise (83% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1317.02 | 1890.89 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 12 games (24 of our seats, 24 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
