<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn68cq original planner (no idle fix) vs v0.5.23 at +50 on the pn68 seeds", "games": 24, "W": 8, "L": 13, "w": 2, "l": 1, "inc20": 0.52, "verdict": ""} -->
# pn68cq original planner (no idle fix) vs v0.5.23 at +50 on the pn68 seeds

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The original planner on the seeds where the spread-out planner went 6-12 against v0.5.23 (pn68q).
- **Result:** 24 games: won 8, lost 13, timeouts ahead 2, behind 1; income at 20 min x0.52 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+8ed79528f3fe` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-142210-pn68cq-Cortex, tournaments\20261213-144858-pn68cq-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 30 --seed 5311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-142210-pn68cq-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-44612 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 5311 | 0 | L | 23.15 | x0.06 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 5311 | 1 | L | 22.99 | x0.31 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 5312 | 0 | L | 25.95 | x0.10 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 5312 | 1 | l | 30.0 | x0.40 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 6311 | 0 | L | 29.53 | x1.16 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 6311 | 1 | w | 30.0 | x0.87 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 6312 | 0 | L | 29.33 | x0.26 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 6312 | 1 | W | 19.92 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 7311 | 0 | L | 29.25 | x0.74 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 7311 | 1 | W | 16.8 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 7312 | 0 | w | 30.0 | x1.88 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 7312 | 1 | W | 22.07 | x17.66 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-142210-pn68cq-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 5311 | 0 | L | 24.68 | x0.21 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 5311 | 1 | W | 27.79 | x1.08 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 5312 | 0 | W | 19.09 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 5312 | 1 | W | 27.35 | x1.48 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 6311 | 0 | L | 25.41 | x0.11 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 6311 | 1 | W | 28.97 | x2.99 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 6312 | 0 | L | 17.22 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 6312 | 1 | W | 12.78 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 7311 | 0 | L | 26.89 | x0.37 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 7311 | 1 | L | 17.57 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 7312 | 0 | L | 22.45 | x0.07 | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 7312 | 1 | L | 19.11 | - | 7f1d6f0942+8ed79528f3fe, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-144858-pn68cq-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.15 | 2.72 | - | ok |
| t2->4th moho (min) | 4.84 | 7.19 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | 0.34 | 0.00 | ok, short of aim |
| adv plant frame x | 5.90 | 2.26 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.20 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.05 | 0.00 | ok |
| lone t2 con minutes | 0.17 | 0.67 | 0.00 | ok, short of aim |
| base lost /covered min | 71.83 | 169.57 | 0.00 | ok, short of aim |
| oldest plant order min | 2.27 | 2.77 | - | ok |
| no t2 by minute 20 | 0.41 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| frozen minutes | 0.08 | 0.08 | 0.00 | ok, short of aim |
| com minutes on their half | 0.98 | 1.33 | - | ok |
| com lost on their half | 0.04 | 0.04 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.96 | 0.62 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.36 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.12 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.36 | 0.44 | - | ok |
| raider repeat kills /10min | 16.51 | 11.84 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.38 | -16.37 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.51 | 1.35 | - | ok |
| lost per killed | 3.03 | 1.20 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.21 | - | ok |
| bare-hands minutes | 0.25 | 0.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.45 | - | ok |
| army joins fights late | 0.29 | 0.24 | - | worse, within noise (51% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.09 | 13.49 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.69 | 2.73 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.75 | - | ok |
| buildings killed unanswered | 0.13 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.13 | - | ok |
| minutes without a land lab | 0.00 | 0.22 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1530.00 | -810.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.79 | -8.70 | - | worse, within noise (54% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.67 | 8.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.32 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.32 | 0.28 | 0.00 | worse, within noise (53% of resamples) |
| wiped bomber runs | 0.53 | 0.57 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.01 | 5.87 | 0.00 | FAIL (worse than release, 99% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.08 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.12 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.63 | 0.66 | - | ok |
| air kills worth less than the plane | 0.61 | 0.64 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.35 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.35 | 0.25 | 0.00 | worse, within noise (66% of resamples) |
| ground given up share | 0.23 | 0.22 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.18 | -1.29 | - | worse, within noise (50% of resamples) |
| advanced lab copies before the gantry | 0.17 | 0.61 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.73 | - | ok |
| ground cleared then not built on | 0.54 | 0.04 | 0.00 | FAIL (worse than release, 92% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.59 | - | ok |
| army share (neg) | 0.53 | 0.43 | - | ok |
| share of the game stalled on energy | 0.38 | 0.49 | - | ok |
| share of the game stalled on metal | 0.14 | 0.30 | - | ok |
| -log income at 20 | -4.17 | -4.48 | - | worse, within noise (74% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.43 | 7.29 | - | ok |
| heaviest units standing idle, longest min | - | 0.58 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.39 | 0.42 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.08 | 0.38 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.79 | 0.92 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 6.12 | 43.68 | - | ok |
| same costly building started again unpaid /10min | 0.82 | 0.95 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.81 | -6.51 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1076.77 | 922.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 12 games (24 of our seats, 24 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
