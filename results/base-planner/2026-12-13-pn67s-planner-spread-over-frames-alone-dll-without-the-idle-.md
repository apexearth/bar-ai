<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn67s planner spread over frames alone (DLL without the idle fix) vs v0.5.28 at +50", "games": 24, "W": 7, "L": 5, "w": 9, "l": 3, "inc20": 1.19, "verdict": ""} -->
# pn67s planner spread over frames alone (DLL without the idle fix) vs v0.5.28 at +50

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Splits pn66b: only the planner cycle spread across frames, on lane nano's DLL without the C++ idle fix, same seeds as pn66ctl/pn66b. Result 7-5 (12 timeouts) against the control's 8-7: the spread-out planner alone plays like the measured one. 8 Cortex games were re-run on their own seeds after a failed launch (Cortex2 folder).
- **Result:** 24 games: won 7, lost 5, timeouts ahead 9, behind 3; income at 20 min x1.19 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+3f1d8c250194` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-122114-pn67s-Cortex, tournaments\20261213-123718-pn67s-Armada, tournaments\20261213-125115-pn67s-Cortex2
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 1911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-122114-pn67s-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-29220 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 1911 | 0 | W | 23.44 | x8.68 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-122114-pn67s-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 1911 | 1 | w | 30.0 | x0.40 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-122114-pn67s-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 1912 | 0 | w | 30.0 | x0.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-122114-pn67s-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 1912 | 1 | w | 30.0 | x4.38 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-122114-pn67s-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 2911 | 0 | L | 13.71 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 2911 | 1 | w | 30.0 | x4.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 2912 | 0 | W | 18.47 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 2912 | 1 | w | 30.0 | x0.96 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3911 | 0 | w | 30.0 | x0.84 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 3911 | 1 | w | 30.0 | x1.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 3912 | 0 | W | 15.65 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 3912 | 1 | l | 30.0 | x0.83 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-125115-pn67s-Cortex2/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 1911 | 0 | l | 30.0 | x0.79 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 1911 | 1 | W | 26.92 | x2.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 1912 | 0 | W | 23.0 | x6.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 1912 | 1 | W | 29.32 | x2.58 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 2911 | 0 | W | 22.89 | x1.27 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 2911 | 1 | L | 27.33 | x0.64 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 2912 | 0 | w | 30.0 | x0.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 2912 | 1 | l | 30.0 | x1.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 3911 | 0 | w | 30.0 | x1.35 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 3911 | 1 | L | 19.29 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 3912 | 0 | L | 29.44 | x0.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 3912 | 1 | L | 24.0 | x0.08 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+3f1d8c250194 | `tournaments/20261213-123718-pn67s-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.87 | 3.06 | - | ok |
| t2->4th moho (min) | 3.97 | 6.67 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.46 | 0.00 | ok |
| adv plant frame x | 16.90 | 1.95 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.02 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.38 | 0.00 | ok |
| lone t2 con minutes | 0.12 | 1.90 | 0.00 | ok, short of aim |
| base lost /covered min | 10.62 | 454.50 | 0.00 | ok, short of aim |
| oldest plant order min | 2.15 | 2.58 | - | ok |
| no t2 by minute 20 | 0.50 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.08 | 0.00 | ok |
| com minutes on their half | 2.31 | 0.92 | - | FAIL (worse than release, 96% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.00 | 0.83 | 0.00 | worse, within noise (90% of resamples) |
| extractors with no turret reaching them | 0.35 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.12 | 0.05 | - | ok |
| gun metal guarding less than its cost | 0.46 | 0.42 | - | ok |
| raider repeat kills /10min | 14.79 | 13.37 | 0.00 | worse, within noise (63% of resamples) |
| their mex killed /10min (neg) | -11.61 | -16.14 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.57 | 1.15 | - | ok |
| lost per killed | 1.81 | 1.52 | - | worse, within noise (64% of resamples) |
| reclaimed / killed (neg) | -0.17 | -0.24 | - | worse, within noise (84% of resamples) |
| bare-hands minutes | 0.08 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.43 | - | ok |
| army joins fights late | 0.31 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.02 | 17.97 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.00 | 2.50 | 0.00 | worse, within noise (68% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.68 | - | ok |
| buildings killed unanswered | 0.11 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.16 | 0.12 | - | ok |
| minutes without a land lab | 0.00 | 0.17 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1270.00 | -1135.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.55 | -9.46 | - | FAIL (worse than release, 92% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 23.46 | 11.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.30 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.04 | 0.35 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.27 | 0.28 | 0.00 | ok, short of aim |
| runs turned back | 0.05 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.37 | 7.34 | 0.00 | worse, within noise (84% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | 0.17 | 0.00 | ok |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.65 | 0.68 | - | ok |
| air kills worth less than the plane | 0.65 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.23 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.24 | 0.30 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.24 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.42 | -1.35 | - | ok |
| advanced lab copies before the gantry | 0.14 | 0.68 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 27.53 | - | ok |
| ground cleared then not built on | 0.33 | 0.46 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.69 | - | ok |
| army share (neg) | 0.47 | 0.43 | - | ok |
| share of the game stalled on energy | 0.38 | 0.50 | - | ok |
| share of the game stalled on metal | 0.16 | 0.27 | - | ok |
| -log income at 20 | -4.57 | -4.50 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 8.30 | 7.84 | - | ok |
| heaviest units standing idle, longest min | 0.17 | 0.42 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.29 | 0.50 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.33 | 1.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 5.13 | 43.47 | - | ok |
| same costly building started again unpaid /10min | 1.35 | 1.05 | 0.00 | worse, within noise (56% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -7.63 | -5.12 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1555.36 | 1713.89 | 0.00 | ok, short of aim |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (7)** over 20 games (24 of our seats, 24 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
