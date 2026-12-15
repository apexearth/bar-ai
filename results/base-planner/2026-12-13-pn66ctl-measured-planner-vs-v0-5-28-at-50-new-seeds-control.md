<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn66ctl measured planner vs v0.5.28 at +50, new seeds (control)", "games": 24, "W": 8, "L": 7, "w": 6, "l": 3, "inc20": 1.11, "verdict": ""} -->
# pn66ctl measured planner vs v0.5.28 at +50, new seeds (control)

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** Control for pn66b: the measured planner script (as pn64) on a DLL without the per-hand idle fix, same seeds as pn66b. Result 8-7 (9 timeouts): still ahead of v0.5.28 on new seeds, smaller margin than pn64's 14-5.
- **Result:** 24 games: won 8, lost 7, timeouts ahead 6, behind 3; income at 20 min x1.11 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexnano-lane-nano-standard = `7f1d6f0942+8ed79528f3fe` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-105029-pn66ctl-Cortex, tournaments\20261213-114027-pn66ctl-Armada
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 1911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-105029-pn66ctl-Cortex\matches\t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-49588 --per-side 1 --replay --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Cortex | 1911 | 0 | w | 30.0 | x1.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Cortex | 1911 | 1 | W | 21.23 | x33.51 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Cortex | 1912 | 0 | W | 20.25 | x17.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Cortex | 1912 | 1 | W | 25.3 | x1.68 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Cortex | 2911 | 0 | W | 16.57 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Cortex | 2911 | 1 | w | 30.0 | x1.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Cortex | 2912 | 0 | l | 30.0 | x0.45 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Cortex | 2912 | 1 | w | 30.0 | x1.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3911 | 0 | L | 24.81 | x0.20 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 3911 | 1 | w | 30.0 | x1.57 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 3912 | 0 | w | 30.0 | x1.11 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 3912 | 1 | L | 27.99 | x0.43 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-105029-pn66ctl-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Armada | 1911 | 0 | L | 12.43 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t000-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Armada | 1911 | 1 | l | 30.0 | x1.00 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Armada | 1912 | 0 | W | 8.93 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t002-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Armada | 1912 | 1 | L | 18.63 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Armada | 2911 | 0 | w | 30.0 | x1.46 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t004-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Armada | 2911 | 1 | L | 24.19 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Armada | 2912 | 0 | W | 15.61 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t006-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Armada | 2912 | 1 | W | 12.38 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Armada | 3911 | 0 | W | 16.67 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t008-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 3911 | 1 | l | 30.0 | x0.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 3912 | 0 | L | 23.97 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t010-Apexnano_lane-nano_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 3912 | 1 | L | 14.13 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+8ed79528f3fe | `tournaments/20261213-114027-pn66ctl-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexnano_lane-nano_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.28 | 2.43 | - | ok |
| t2->4th moho (min) | 4.57 | 5.17 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | 0.30 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.76 | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.23 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.30 | 0.00 | ok |
| lone t2 con minutes | 0.46 | 0.70 | 0.00 | ok, short of aim |
| base lost /covered min | 75.00 | 102.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.22 | 2.39 | - | ok |
| no t2 by minute 20 | 0.56 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 1.21 | 1.69 | - | ok |
| com lost on their half | 0.08 | 0.08 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.08 | 0.54 | 0.00 | worse, within noise (50% of resamples) |
| extractors with no turret reaching them | 0.37 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.14 | 0.05 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.44 | - | ok |
| raider repeat kills /10min | 14.36 | 10.39 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -10.07 | -16.08 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.48 | 1.27 | - | ok |
| lost per killed | 2.52 | 0.93 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.24 | - | worse, within noise (87% of resamples) |
| bare-hands minutes | 0.08 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.42 | - | ok |
| army joins fights late | 0.27 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 13.52 | 17.53 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.37 | 3.13 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.71 | - | ok |
| buildings killed unanswered | 0.13 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.11 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1165.00 | -1260.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.63 | -9.41 | - | worse, within noise (88% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 18.88 | 7.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.28 | 0.22 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.10 | 0.41 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.47 | 0.35 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 14.09 | 6.76 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.55 | 0.57 | - | ok |
| air kills worth less than the plane | 0.61 | 0.62 | - | ok |
| strike wing size at first contact (neg) | -3.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.17 | 0.00 | worse, within noise (62% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.24 | 0.27 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.28 | -1.35 | - | ok |
| advanced lab copies before the gantry | 0.47 | 1.11 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 24.00 | - | worse, within noise (56% of resamples) |
| ground cleared then not built on | 0.62 | 0.04 | 0.00 | FAIL (worse than release, 96% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.68 | - | ok |
| army share (neg) | 0.49 | 0.43 | - | ok |
| share of the game stalled on energy | 0.35 | 0.45 | - | ok |
| share of the game stalled on metal | 0.13 | 0.22 | - | ok |
| -log income at 20 | -4.57 | -4.63 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 9.55 | 5.94 | - | worse, within noise (86% of resamples) |
| heaviest units standing idle, longest min | - | 1.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.23 | 0.56 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | 0.88 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 6.48 | 35.99 | - | ok |
| same costly building started again unpaid /10min | 0.95 | 0.80 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -7.01 | -5.67 | - | ok |
| largest unit type, share of army metal | 0.28 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1055.00 | 1026.34 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (8)** over 12 games (24 of our seats, 24 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
