<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "makemult: generator output read after the income multiplier, as extractor gains already were", "games": 8, "W": 0, "L": 2, "w": 1, "l": 5, "inc20": 0.51, "verdict": "0-2, 6 undecided. Fusion gain 12.93 -> 19.40. T2 hands: fusion starts 9 -> 19, upgrades 48 -> 31; 18 of 20 fusions finished; first fusion still minute 13-20. Metal at 20 min x0.62, energy x0.65 (was x1.06 / x0.83); extractors short of the opponent at minute 5 rose 2.88 -> 4.75. Build power checked: commander lab 16 s for 5000 bt at 300 BP, no bonus."} -->
# makemult: generator output read after the income multiplier, as extractor gains already were

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: fusion must be undervalued if upgrades and supers come first. At +50 every generator was priced at two-thirds of its output beside an extractor upgrade
- **Result:** 8 games: won 0, lost 2, timeouts ahead 1, behind 5; income at 20 min x0.51 ours/theirs
- **Verdict:** 0-2, 6 undecided. Fusion gain 12.93 -> 19.40. T2 hands: fusion starts 9 -> 19, upgrades 48 -> 31; 18 of 20 fusions finished; first fusion still minute 13-20. Metal at 20 min x0.62, energy x0.65 (was x1.06 / x0.83); extractors short of the opponent at minute 5 rose 2.88 -> 4.75. Build power checked: commander lab 16 s for 5000 bt at 300 BP, no bonus.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+4ab91d6d5dda` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-174018-makemult
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-174018-makemult\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-24612 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 23.79 | x0.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.75 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 23.95 | x0.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+4ab91d6d5dda | `tournaments/20261214-174018-makemult/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.45 | 2.79 | - | FAIL (worse than release, 94% of resamples) |
| t2->4th moho (min) | 6.47 | 5.36 | 3.00 | worse, within noise (43% of resamples) |
| lab-job leaves/job | 0.00 | 0.40 | 0.00 | ok |
| -income at T2 start | -39.40 | -56.24 | - | FAIL (worse than release, 94% of resamples) |
| adv plant frame x | - | 3.48 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.18 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 75.00 | 31.66 | 0.00 | ok, short of aim |
| oldest plant order min | 2.99 | 1.80 | - | worse, within noise (65% of resamples) |
| no t2 by minute 20 | 0.12 | 0.00 | - | worse, within noise (69% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 0.19 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.50 | 1.88 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.55 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.74 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.08 | 0.17 | - | ok |
| second advanced plant framed before the first stood | 0.88 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 2.25 | 0.38 | - | FAIL (worse than release, 98% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | 0.50 | 0.00 | ok |
| extractors short of the opponent at minute 5 | 4.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions short of the opponent at minute 20 | 1.75 | 0.25 | 0.00 | FAIL (worse than release, 90% of resamples) |
| seconds a fusion takes to build | 132.80 | 88.20 | - | worse, within noise (77% of resamples) |
| economy metal with no gun reaching it | 0.11 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.28 | 0.52 | - | ok |
| raider repeat kills /10min | 16.51 | 10.18 | 0.00 | FAIL (worse than release, 90% of resamples) |
| their mex killed /10min (neg) | -14.43 | -24.87 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.59 | 0.42 | - | ok |
| lost per killed | 1.59 | 1.15 | - | worse, within noise (82% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.50 | -4.50 | - | FAIL (worse than release, 94% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.36 | - | ok |
| army joins fights late | 0.23 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.57 | 8.72 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.30 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.90 | 0.95 | - | ok |
| buildings killed unanswered | 0.23 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1437.50 | -2515.00 | - | worse, within noise (87% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.93 | -9.37 | - | worse, within noise (78% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.38 | 14.88 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.06 | 0.00 | worse, within noise (86% of resamples) |
| minutes at 200+ metal income with no gantry | 1.50 | 7.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.38 | 3.62 | - | ok |
| defence under half its target while buildings die | 0.20 | 0.11 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.49 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.12 | 0.00 | ok |
| army stuck /10min/1k army | 5.73 | 6.66 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.25 | 0.67 | - | ok |
| nuke missiles fired past a volley's plan | 0.25 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.57 | 0.57 | - | ok |
| air kills worth less than the plane | 1.00 | 0.86 | - | FAIL (worse than release, 98% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.02 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 1.00 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.35 | 0.27 | 0.00 | worse, within noise (66% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.38 | -1.30 | - | ok |
| advanced lab copies before the gantry | 0.12 | 2.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.38 | 1.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.71 | - | ok |
| army share (neg) | 0.43 | 0.50 | - | worse, within noise (72% of resamples) |
| share of the game stalled on energy | 0.31 | 0.15 | - | FAIL (worse than release, 98% of resamples) |
| share of the first 4 minutes stalled on energy | 0.32 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.13 | 0.05 | - | worse, within noise (76% of resamples) |
| -log income at 20 | -5.43 | -5.81 | - | worse, within noise (81% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.93 | 2.17 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.42 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.12 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.43 | 26.83 | - | ok |
| same costly building started again unpaid /10min | 0.90 | 0.70 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.40 | -2.92 | - | worse, within noise (57% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.18 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2493.96 | 2277.29 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
