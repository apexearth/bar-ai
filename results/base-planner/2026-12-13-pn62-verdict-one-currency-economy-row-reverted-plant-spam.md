<!-- meta {"date": "2026-12-13", "topic": "base-planner", "title": "pn62 verdict: one-currency economy row reverted (plant spam)", "games": 24, "W": 5, "L": 12, "w": 2, "l": 5, "inc20": 1.16, "verdict": ""} -->
# pn62 verdict: one-currency economy row reverted (plant spam)

- **Date:** 2026-12-13
- **Topic:** base-planner
- **Purpose:** The one-currency economy row built about 6 T1 plants a game (armvp 27, corlab 24, corvp 22 built over 24 games vs none before) and lost 5-12 to v0.5.28 against pn59a's 10-6 on the same maps, though income at 20 min rose to x1.16. Reverted. Same read found the T2 lab chosen early (median 6-7 min) but failing: 57 starts for 3 labs (Armada), 56 for 11 (Cortex), the lone hand leaving the fresh frame to decay.
- **Result:** 24 games: won 5, lost 12, timeouts ahead 2, behind 5; income at 20 min x1.16 ours/theirs
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexplant-lane-plant-standard = `7f1d6f0942+a1a00a9b6552` (24 games)
- **Maps:** Comet Catcher Remake 1.8, Glacier Pass 1.2, Mithril Mountain v2.0.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261213-045813-pn62a-Cortex, tournaments\20261213-051630-pn62a-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Glacier Pass 1.2 --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261213-051630-pn62a-Armada\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-48360 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Glacier Pass 1.2 | Armada | 911 | 0 | L | 21.29 | x0.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 1 | Glacier Pass 1.2 | Armada | 911 | 1 | W | 13.02 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 2 | Glacier Pass 1.2 | Armada | 912 | 0 | W | 23.1 | x7.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 3 | Glacier Pass 1.2 | Armada | 912 | 1 | L | 25.32 | x0.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 4 | Mithril Mountain v2.0.1 | Armada | 1911 | 0 | W | 27.96 | x6.94 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 5 | Mithril Mountain v2.0.1 | Armada | 1911 | 1 | w | 30.0 | x2.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 6 | Mithril Mountain v2.0.1 | Armada | 1912 | 0 | L | 27.28 | x0.71 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 7 | Mithril Mountain v2.0.1 | Armada | 1912 | 1 | L | 25.0 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 8 | Comet Catcher Remake 1.8 | Armada | 2911 | 0 | W | 21.84 | x151.27 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Armada | 2911 | 1 | L | 19.01 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 2912 | 0 | L | 15.66 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 2912 | 1 | L | 18.06 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-051630-pn62a-Armada/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 12 | Glacier Pass 1.2 | Cortex | 911 | 0 | L | 24.29 | x0.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 13 | Glacier Pass 1.2 | Cortex | 911 | 1 | L | 25.43 | x1.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 14 | Glacier Pass 1.2 | Cortex | 912 | 0 | l | 30.0 | x1.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Glacier Pass 1.2 | Cortex | 912 | 1 | l | 30.0 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass_1.2` |
| 16 | Mithril Mountain v2.0.1 | Cortex | 1911 | 0 | L | 16.97 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 17 | Mithril Mountain v2.0.1 | Cortex | 1911 | 1 | w | 30.0 | x0.72 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 18 | Mithril Mountain v2.0.1 | Cortex | 1912 | 0 | L | 17.03 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 19 | Mithril Mountain v2.0.1 | Cortex | 1912 | 1 | L | 16.0 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Mithril_Mountain_v2.0.1` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 2911 | 0 | W | 20.39 | x15.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Cortex | 2911 | 1 | l | 30.0 | x1.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 2912 | 0 | l | 30.0 | x0.57 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 2912 | 1 | l | 30.0 | x0.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+a1a00a9b6552 | `tournaments/20261213-045813-pn62a-Cortex/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.39 | 2.87 | - | ok |
| t2->4th moho (min) | 4.74 | 5.55 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.31 | 0.00 | ok, short of aim |
| adv plant frame x | - | 1.63 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.32 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.06 | 0.59 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.38 | 0.36 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | 67.50 | 0.00 | ok, short of aim |
| oldest plant order min | 3.05 | 2.31 | - | ok |
| no t2 by minute 20 | 0.24 | 0.06 | - | worse, within noise (78% of resamples) |
| frozen minutes | 0.00 | 0.08 | 0.00 | ok |
| com minutes on their half | 1.33 | 1.75 | - | ok |
| com lost on their half | 0.04 | 0.04 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.83 | 0.92 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.36 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.16 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.43 | - | ok |
| raider repeat kills /10min | 16.56 | 9.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.32 | -16.86 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.60 | 1.06 | - | ok |
| lost per killed | 2.51 | 0.95 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.23 | - | ok |
| bare-hands minutes | 0.42 | 0.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.39 | - | ok |
| army joins fights late | 0.24 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.18 | 14.00 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.27 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.75 | - | ok |
| buildings killed unanswered | 0.10 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.13 | - | ok |
| minutes without a land lab | 0.08 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1350.00 | -1225.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.62 | -10.13 | - | worse, within noise (75% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 19.08 | 6.79 | 0.00 | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.36 | 0.21 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.43 | 0.11 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.43 | 0.49 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.05 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.50 | 6.86 | 0.00 | FAIL (worse than release, 90% of resamples) |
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
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | 0.58 | - | worse, within noise (70% of resamples) |
| air kills worth less than the plane | 0.67 | 0.54 | - | worse, within noise (79% of resamples) |
| strike wing size at first contact (neg) | -1.25 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.13 | 0.00 | FAIL (worse than release, 93% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.22 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -1.29 | - | ok |
| advanced lab copies before the gantry | 0.09 | 1.18 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.42 | 0.12 | 0.00 | worse, within noise (53% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.68 | - | ok |
| army share (neg) | 0.54 | 0.43 | - | ok |
| share of the game stalled on energy | 0.37 | 0.48 | - | ok |
| share of the game stalled on metal | 0.18 | 0.27 | - | ok |
| -log income at 20 | -4.45 | -4.43 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 6.19 | 6.72 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.63 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.04 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.42 | 0.88 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.61 | 36.89 | - | ok |
| same costly building started again unpaid /10min | 0.62 | 1.01 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.63 | -5.21 | - | ok |
| largest unit type, share of army metal | 0.23 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1781.08 | 1276.44 | 0.00 | worse, within noise (66% of resamples) |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (9)** over 12 games (24 of our seats, 24 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
