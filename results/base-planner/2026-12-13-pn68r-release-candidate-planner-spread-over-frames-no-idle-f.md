<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn68r release candidate (planner spread over frames, no idle fix) vs v0.5.28 at +50, new seeds", "games": 24, "W": 6, "L": 10, "w": 2, "l": 6, "inc20": 0.55, "verdict": ""} -->
# pn68r release candidate (planner spread over frames, no idle fix) vs v0.5.28 at +50, new seeds

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Confirmation of the spread-out planner alone on seeds none of the builds had seen (5311). It fell short of the release bar; the original planner is being run on the same seeds as pn68cr.
- **Result:** 24 games: won 6, lost 10, timeouts ahead 2, behind 6; income at 20 min x0.55 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+3f1d8c250194` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-132733-pn68r-Cortex, tournaments\20261213-134245-pn68r-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 5311 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-132733-pn68r-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-23864 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 5311 | 0 | w | 30.0 | x2.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 5311 | 1 | l | 30.0 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 5312 | 0 | L | 20.07 | x1.44 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 5312 | 1 | L | 23.3 | x0.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 6311 | 0 | w | 30.0 | x0.76 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 6311 | 1 | l | 30.0 | x0.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 6312 | 0 | W | 24.07 | x4.93 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 6312 | 1 | L | 28.21 | x0.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 7311 | 0 | W | 24.3 | x5.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 7311 | 1 | L | 25.52 | x0.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 7312 | 0 | W | 23.8 | x1.81 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 7312 | 1 | l | 30.0 | x0.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-132733-pn68r-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 5311 | 0 | W | 17.95 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 5311 | 1 | L | 24.01 | x0.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 5312 | 0 | L | 8.44 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 5312 | 1 | W | 6.96 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 6311 | 0 | l | 30.0 | x0.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 6311 | 1 | L | 18.54 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 6312 | 0 | W | 14.54 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 6312 | 1 | L | 21.8 | x0.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 7311 | 0 | l | 30.0 | x0.73 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 7311 | 1 | L | 17.29 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 7312 | 0 | l | 30.0 | x0.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 7312 | 1 | L | 22.28 | x0.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-134245-pn68r-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.20 | 2.72 | - | ok |
| t2->4th moho (min) | 4.68 | 5.80 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.31 | 0.00 | ok |
| adv plant frame x | - | 1.80 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.52 | 0.00 | ok |
| lone t2 con minutes | 0.35 | 0.48 | 0.00 | ok, short of aim |
| base lost /covered min | 911.67 | 66.67 | 0.00 | worse, within noise (58% of resamples) |
| oldest plant order min | 2.17 | 2.15 | - | ok |
| no t2 by minute 20 | 0.28 | 0.06 | - | worse, within noise (85% of resamples) |
| frozen minutes | 0.00 | 0.08 | 0.00 | ok |
| com minutes on their half | 0.79 | 1.42 | - | ok |
| com lost on their half | 0.04 | 0.08 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.25 | 0.92 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.37 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.13 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.44 | - | ok |
| raider repeat kills /10min | 15.69 | 8.98 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.21 | -15.48 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 0.71 | 1.05 | - | ok |
| lost per killed | 2.47 | 0.91 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.18 | - | ok |
| bare-hands minutes | 0.17 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.28 | 0.48 | - | ok |
| army joins fights late | 0.28 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.48 | 13.55 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 3.11 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.76 | - | ok |
| buildings killed unanswered | 0.16 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.19 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1170.00 | -1400.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.70 | -8.24 | - | worse, within noise (84% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.29 | 8.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.34 | 0.20 | 0.00 | worse, within noise (78% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.41 | 0.51 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.28 | 0.27 | 0.00 | ok, short of aim |
| runs turned back | 0.06 | 0.06 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.89 | 5.96 | 0.00 | worse, within noise (88% of resamples) |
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
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.61 | 0.64 | - | ok |
| air kills worth less than the plane | 0.56 | 0.60 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.10 | 0.00 | FAIL (worse than release, 93% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.33 | 0.22 | 0.00 | worse, within noise (75% of resamples) |
| ground given up share | 0.22 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.55 | -1.32 | - | ok |
| advanced lab copies before the gantry | 0.14 | 1.14 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.29 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.60 | - | ok |
| army share (neg) | 0.50 | 0.44 | - | ok |
| share of the game stalled on energy | 0.39 | 0.48 | - | ok |
| share of the game stalled on metal | 0.16 | 0.26 | - | ok |
| -log income at 20 | -4.42 | -5.00 | - | FAIL (worse than release, 98% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 8.94 | 6.34 | - | worse, within noise (64% of resamples) |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.62 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.62 | 0.67 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 5.02 | 38.45 | - | ok |
| same costly building started again unpaid /10min | 0.84 | 1.23 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.30 | -6.01 | - | worse, within noise (54% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1467.14 | 1063.75 | 0.00 | worse, within noise (55% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (8)** over 12 games (24 of our seats, 24 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
