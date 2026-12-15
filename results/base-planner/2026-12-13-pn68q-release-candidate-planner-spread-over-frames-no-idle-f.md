<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn68q release candidate (planner spread over frames, no idle fix) vs v0.5.23 at +50, new seeds", "games": 24, "W": 6, "L": 12, "w": 3, "l": 3, "inc20": 0.55, "verdict": ""} -->
# pn68q release candidate (planner spread over frames, no idle fix) vs v0.5.23 at +50, new seeds

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The same build and seeds as pn68r, against v0.5.23. The original planner on these seeds is pn68cq.
- **Result:** 24 games: won 6, lost 12, timeouts ahead 3, behind 3; income at 20 min x0.55 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.23-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+3f1d8c250194` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-135441-pn68q-Cortex, tournaments\20261213-140727-pn68q-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Glacier Pass 1.2 --minutes 30 --seed 5311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-135441-pn68q-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-23376 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 5311 | 0 | l | 30.0 | x0.98 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 5311 | 1 | l | 30.0 | x0.37 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 5312 | 0 | w | 30.0 | x1.89 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 5312 | 1 | L | 29.09 | x0.44 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 6311 | 0 | L | 13.85 | - | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 6311 | 1 | L | 29.1 | x0.44 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 6312 | 0 | L | 26.03 | x0.22 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 6312 | 1 | L | 19.66 | - | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 7311 | 0 | L | 20.77 | x0.03 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 7311 | 1 | W | 24.09 | x2.82 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 7312 | 0 | W | 14.95 | - | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 7312 | 1 | L | 24.25 | x0.13 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-135441-pn68q-Cortex/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 5311 | 0 | L | 13.3 | - | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 5311 | 1 | l | 30.0 | x0.31 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t001-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 5312 | 0 | L | 24.97 | x0.48 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 5312 | 1 | w | 30.0 | x2.21 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t003-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 6311 | 0 | W | 22.69 | x2.09 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 6311 | 1 | L | 21.69 | x0.06 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t005-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 6312 | 0 | W | 28.39 | x0.55 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 6312 | 1 | W | 29.35 | x1.67 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t007-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 7311 | 0 | W | 22.69 | x1.97 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 7311 | 1 | L | 29.47 | x0.39 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t009-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 7312 | 0 | L | 23.3 | x0.32 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.23_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 7312 | 1 | w | 30.0 | x2.30 | 7f1d6f0942+3f1d8c250194, d3bfae73d3+48ed861f3b3c | `tournaments/20261213-140727-pn68q-Armada/matches/t011-Apex_v0.5.23_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.62 | 2.71 | - | ok |
| t2->4th moho (min) | 3.99 | 6.05 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.20 | 0.18 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.70 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.07 | 0.43 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.57 | 0.00 | ok |
| base lost /covered min | 45.00 | 16.67 | 0.00 | ok, short of aim |
| oldest plant order min | 2.07 | 2.39 | - | ok |
| no t2 by minute 20 | 0.50 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.77 | 1.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.08 | 1.04 | 0.00 | worse, within noise (86% of resamples) |
| extractors with no turret reaching them | 0.39 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.17 | 0.04 | - | worse, within noise (84% of resamples) |
| gun metal guarding less than its cost | 0.40 | 0.40 | - | ok |
| raider repeat kills /10min | 17.20 | 9.64 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.87 | -15.07 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.70 | 1.03 | - | ok |
| lost per killed | 3.22 | 1.04 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.20 | - | ok |
| bare-hands minutes | 0.33 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.28 | 0.48 | - | ok |
| army joins fights late | 0.28 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.82 | 11.51 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.80 | 4.91 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.64 | 0.75 | - | ok |
| buildings killed unanswered | 0.11 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.15 | - | ok |
| minutes without a land lab | 0.00 | 0.23 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1495.00 | -1240.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.54 | -9.10 | - | worse, within noise (65% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 22.17 | 7.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.39 | 0.24 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.22 | 0.37 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.59 | 0.53 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.18 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.29 | 6.89 | 0.00 | worse, within noise (89% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.03 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.08 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.69 | 0.65 | - | ok |
| air kills worth less than the plane | 0.59 | 0.67 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.09 | 0.00 | FAIL (worse than release, 99% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.33 | 0.31 | 0.00 | ok, short of aim |
| ground given up share | 0.22 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.29 | -1.41 | - | worse, within noise (52% of resamples) |
| advanced lab copies before the gantry | 0.19 | 0.67 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.61 | - | ok |
| army share (neg) | 0.48 | 0.43 | - | ok |
| share of the game stalled on energy | 0.36 | 0.43 | - | ok |
| share of the game stalled on metal | 0.14 | 0.25 | - | ok |
| -log income at 20 | -4.14 | -4.95 | - | worse, within noise (90% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.76 | 6.34 | - | ok |
| heaviest units standing idle, longest min | - | 1.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.67 | 0.70 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.42 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.46 | 1.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.12 | 44.76 | - | ok |
| same costly building started again unpaid /10min | 0.51 | 1.08 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.38 | -6.22 | - | worse, within noise (66% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1050.89 | 1094.48 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (9)** over 12 games (24 of our seats, 24 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
