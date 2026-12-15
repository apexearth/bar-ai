<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: unclamp", "games": 8, "W": 0, "L": 3, "w": 2, "l": 3, "inc20": 0.61, "verdict": "0-3, 5 undecided; defence spend up early (13% at min 5) but outlying extractors bare 0.90 (release 0.24): towers went to the wall; a line slot with nothing in reach claimed the base behind it against a near-zero threat"} -->
# Carrot vs v0.5.28: unclamp

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Planner row weight unclamped (target share over share with the project bought, no [0.35, 2] bounds), on top of askHand
- **Result:** 8 games: won 0, lost 3, timeouts ahead 2, behind 3; income at 20 min x0.61 ours/theirs
- **Verdict:** 0-3, 5 undecided; defence spend up early (13% at min 5) but outlying extractors bare 0.90 (release 0.24): towers went to the wall; a line slot with nothing in reach claimed the base behind it against a near-zero threat
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+575ce826e618` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-081540-unclamp
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-081540-unclamp\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-21336 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 18.83 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 22.49 | x0.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.77 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.85 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 21.91 | x0.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+575ce826e618 | `tournaments/20261214-081540-unclamp/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.31 | 2.85 | - | FAIL (worse than release, 94% of resamples) |
| t2->4th moho (min) | 11.06 | 5.59 | 3.00 | FAIL (worse than release, 99% of resamples) |
| lab-job leaves/job | 0.50 | 0.27 | 0.00 | worse, within noise (78% of resamples) |
| -income at T2 start | -59.92 | -61.71 | - | ok |
| adv plant frame x | - | 3.54 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.18 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.12 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 611.07 | 31.06 | 0.00 | worse, within noise (70% of resamples) |
| oldest plant order min | 2.27 | 2.20 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.00 | 0.00 | - | worse, within noise (72% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 4.25 | 4.88 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.77 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.90 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.42 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.64 | 0.57 | - | ok |
| raider repeat kills /10min | 17.12 | 8.63 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -13.61 | -21.41 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.46 | 0.56 | - | ok |
| lost per killed | 1.99 | 0.88 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.11 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -8.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.41 | - | ok |
| army joins fights late | 0.30 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.95 | 10.73 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.13 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.70 | 0.93 | - | ok |
| buildings killed unanswered | 0.16 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2850.00 | -3870.00 | - | worse, within noise (84% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.58 | -9.97 | - | FAIL (worse than release, 96% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.12 | 11.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.25 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 3.50 | 6.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.62 | 2.62 | - | ok |
| defence under half its target while buildings die | 0.35 | 0.18 | 0.00 | worse, within noise (79% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.30 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.79 | 6.52 | 0.00 | worse, within noise (60% of resamples) |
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
| air metal lost, share of air trade | - | 0.30 | - | n/a |
| air kills worth less than the plane | - | 0.43 | - | n/a |
| strike wing size at first contact (neg) | - | -4.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.14 | 0.00 | n/a |
| ground given up share | 0.29 | 0.18 | 0.00 | worse, within noise (84% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.45 | -1.41 | - | ok |
| advanced lab copies before the gantry | 0.38 | 2.38 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 22.83 | - | worse, within noise (32% of resamples) |
| ground cleared then not built on | 0.50 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.83 | 0.81 | - | ok |
| army share (neg) | 0.65 | 0.58 | - | ok |
| share of the game stalled on energy | 0.29 | 0.23 | - | worse, within noise (54% of resamples) |
| share of the first 4 minutes stalled on energy | 0.08 | 0.05 | - | ok |
| share of the game stalled on metal | 0.14 | 0.11 | - | ok |
| -log income at 20 | -5.24 | -5.61 | - | worse, within noise (85% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 1.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.29 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.67 | 29.21 | - | ok |
| same costly building started again unpaid /10min | 0.05 | 0.95 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.90 | -4.04 | - | worse, within noise (78% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3525.19 | 2864.38 | 0.00 | worse, within noise (64% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 8 games (8 of our seats, 8 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
