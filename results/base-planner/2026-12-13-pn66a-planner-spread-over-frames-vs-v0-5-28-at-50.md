<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn66a: planner spread over frames, vs v0.5.28 at +50", "games": 24, "W": 9, "L": 11, "w": 1, "l": 2, "inc20": 0.48, "verdict": ""} -->
# pn66a: planner spread over frames, vs v0.5.28 at +50

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The release candidate with the planner's 2 s pass spread one step a frame, the hand-project match scoring a crowd lazily, refusal/failed-site checks once per project per frame, and the C++ idle fix (a hand past the task's retries on a framed task is released). On Supreme Isthmus vs v0.5.28 the AI's script cost fell from 3.7 s to 1.3 s per game-minute (v0.5.28 1.7 s) and its worst frame from 325 ms to 25 ms (v0.5.28 25 ms), his game running in both. This batch checks the play held: same setup as pn64a (14-5, 5 timeouts).
- **Result:** 24 games: won 9, lost 11, timeouts ahead 1, behind 2; income at 20 min x0.48 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+3f1d8c250194` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-100049-pn66a-Cortex, tournaments\20261213-102543-pn66a-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-100049-pn66a-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-39048 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 911 | 0 | W | 18.53 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 911 | 1 | w | 30.0 | x1.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 912 | 0 | W | 28.02 | x15.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 912 | 1 | L | 25.34 | x0.43 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 18.52 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | L | 22.8 | x0.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 18.84 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | W | 27.42 | x1.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | l | 30.0 | x1.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 23.8 | x0.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | - | 30.0 | x2.70 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | L | 25.51 | x0.29 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-100049-pn66a-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 25.3 | x1.44 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 22.94 | x0.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 912 | 0 | L | 22.69 | x0.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 912 | 1 | l | 30.0 | x0.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 20.28 | x13.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | W | 25.94 | x5.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 16.85 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 23.72 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 9.52 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 20.1 | x0.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 22.43 | x0.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 21.21 | x0.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-102543-pn66a-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.53 | 3.20 | - | ok |
| t2->4th moho (min) | 3.74 | 5.78 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.10 | 0.36 | 0.00 | ok, short of aim |
| adv plant frame x | - | 3.07 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.26 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.47 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.42 | 0.00 | ok, short of aim |
| base lost /covered min | 45.00 | 50.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.13 | 2.22 | - | ok |
| no t2 by minute 20 | 0.42 | 0.11 | - | FAIL (worse than release, 92% of resamples) |
| frozen minutes | 0.17 | 0.42 | 0.00 | ok, short of aim |
| com minutes on their half | 2.10 | 1.02 | - | worse, within noise (79% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.50 | 0.38 | 0.00 | FAIL (worse than release, 93% of resamples) |
| extractors with no turret reaching them | 0.34 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.12 | 0.06 | - | ok |
| gun metal guarding less than its cost | 0.38 | 0.40 | - | ok |
| raider repeat kills /10min | 15.71 | 9.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.98 | -16.30 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.56 | 1.20 | - | ok |
| lost per killed | 2.73 | 1.21 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.23 | - | ok |
| bare-hands minutes | 0.25 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.40 | - | ok |
| army joins fights late | 0.23 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.54 | 13.14 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.93 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.67 | - | ok |
| buildings killed unanswered | 0.13 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.13 | - | ok |
| minutes without a land lab | 0.05 | 0.13 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1090.00 | -980.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.78 | -8.79 | - | worse, within noise (70% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 18.79 | 7.92 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.33 | 0.20 | 0.00 | worse, within noise (73% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.49 | 0.10 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | 0.41 | 0.00 | ok, short of aim |
| runs turned back | 0.13 | 0.12 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.38 | 7.35 | 0.00 | worse, within noise (86% of resamples) |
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
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.61 | 0.55 | - | worse, within noise (53% of resamples) |
| air kills worth less than the plane | 0.60 | 0.66 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.17 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.28 | 0.27 | 0.00 | ok, short of aim |
| ground given up share | 0.26 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.09 | -1.40 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab copies before the gantry | 0.09 | 0.78 | 0.00 | ok, short of aim |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.38 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.63 | - | ok |
| army share (neg) | 0.52 | 0.44 | - | ok |
| share of the game stalled on energy | 0.34 | 0.45 | - | ok |
| share of the game stalled on metal | 0.12 | 0.25 | - | ok |
| -log income at 20 | -4.08 | -4.84 | - | FAIL (worse than release, 94% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 11.08 | 4.18 | - | FAIL (worse than release, 100% of resamples) |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.00 | 0.25 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.04 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.38 | 0.88 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.58 | 36.63 | - | ok |
| same costly building started again unpaid /10min | 0.79 | 0.96 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.82 | -5.95 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1361.67 | 1491.86 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (11)** over 12 games (24 of our seats, 24 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
