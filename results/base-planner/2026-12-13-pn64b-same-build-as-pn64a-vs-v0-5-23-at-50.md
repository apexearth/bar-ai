<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn64b: same build as pn64a vs v0.5.23 at +50", "games": 24, "W": 9, "L": 10, "w": 3, "l": 2, "inc20": 1.08, "verdict": ""} -->
# pn64b: same build as pn64a vs v0.5.23 at +50

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Priced-crew split plus weighted open ground, against v0.5.23 (pn59b 7-11 with 6 timeouts).
- **Result:** 24 games: won 9, lost 10, timeouts ahead 3, behind 2; income at 20 min x1.08 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+725f362c1b8e` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-064852-pn64b-Cortex, tournaments\20261213-070704-pn64b-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-070704-pn64b-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-22724 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | W | 23.07 | x6.55 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | L | 24.65 | x0.20 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | w | 30.0 | x1.94 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | L | 19.02 | - | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 19.97 | - | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | L | 21.79 | x2.60 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | W | 10.11 | - | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 25.43 | x0.14 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | w | 30.0 | x1.10 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 14.09 | - | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | W | 22.99 | x1.72 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 24.41 | x0.24 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-070704-pn64b-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Cortex | 911 | 0 | w | 30.0 | x3.18 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Cortex | 911 | 1 | L | 28.52 | x0.50 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Cortex | 912 | 0 | L | 28.04 | x0.19 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 30.0 | x1.19 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 28.47 | x0.13 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | l | 30.0 | x0.74 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | W | 27.0 | x6.31 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | W | 28.24 | x1.98 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 20.81 | x0.93 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | L | 27.56 | x0.27 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | W | 22.82 | x9.70 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | W | 21.67 | x10.79 | 7f1d6f0942+725f362c1b8e, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-064852-pn64b-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.20 | 2.12 | - | ok |
| t2->4th moho (min) | 5.00 | 6.73 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | 0.34 | 0.00 | ok, short of aim |
| adv plant frame x | - | 2.31 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.21 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.55 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 1.27 | 0.00 | ok, short of aim |
| base lost /covered min | 431.60 | 206.88 | 0.00 | ok, short of aim |
| oldest plant order min | 2.35 | 2.60 | - | ok |
| no t2 by minute 20 | 0.60 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.00 | 1.10 | - | ok |
| com lost on their half | 0.00 | 0.04 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.62 | 1.08 | 0.00 | worse, within noise (52% of resamples) |
| extractors with no turret reaching them | 0.34 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.09 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.45 | - | ok |
| raider repeat kills /10min | 15.40 | 12.46 | 0.00 | worse, within noise (85% of resamples) |
| their mex killed /10min (neg) | -10.98 | -15.03 | - | FAIL (worse than release, 92% of resamples) |
| their army / ours, 8-12 min | 0.56 | 1.32 | - | ok |
| lost per killed | 2.89 | 1.23 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.22 | - | ok |
| bare-hands minutes | 0.42 | 0.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.41 | - | ok |
| army joins fights late | 0.26 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.50 | 15.86 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.18 | 2.30 | 0.00 | worse, within noise (67% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.74 | - | ok |
| buildings killed unanswered | 0.12 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.14 | - | ok |
| minutes without a land lab | 0.03 | 0.11 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1570.00 | -910.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.23 | -8.90 | - | worse, within noise (88% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.17 | 9.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.33 | 0.28 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.34 | 0.35 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.39 | 0.42 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.05 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.89 | 5.58 | 0.00 | FAIL (worse than release, 99% of resamples) |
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
| nuke volleys that killed nothing | - | 1.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.21 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.62 | 0.67 | - | ok |
| air kills worth less than the plane | 0.51 | 0.71 | - | ok |
| strike wing size at first contact (neg) | -1.25 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.14 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.27 | 0.24 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -1.29 | - | ok |
| advanced lab copies before the gantry | 0.18 | 0.50 | 0.00 | ok, short of aim |
| first gantry order minute | 25.00 | 24.16 | - | ok |
| ground cleared then not built on | 0.62 | 0.12 | 0.00 | FAIL (worse than release, 93% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.63 | 0.59 | - | ok |
| army share (neg) | 0.49 | 0.42 | - | ok |
| share of the game stalled on energy | 0.37 | 0.52 | - | ok |
| share of the game stalled on metal | 0.13 | 0.31 | - | ok |
| -log income at 20 | -4.61 | -4.52 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 8.47 | 7.16 | - | ok |
| heaviest units standing idle, longest min | - | 0.92 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.25 | 0.42 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.12 | 0.33 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.75 | 1.42 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 5.34 | 43.59 | - | ok |
| same costly building started again unpaid /10min | 0.65 | 1.41 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.98 | -5.66 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1516.88 | 1382.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (8)** over 12 games (24 of our seats, 24 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
