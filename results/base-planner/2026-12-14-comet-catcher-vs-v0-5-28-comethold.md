<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Comet Catcher vs v0.5.28: cometHold", "games": 8, "W": 0, "L": 6, "w": 0, "l": 2, "inc20": 0.13, "verdict": "WORSE, reverted: 0-6, income x0.13"} -->
# Comet Catcher vs v0.5.28: cometHold

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** A constructor inside the enemy reach gets no job until the builder guard has walked it out (on top of cometPull)
- **Result:** 8 games: won 0, lost 6, timeouts ahead 0, behind 2; income at 20 min x0.13 ours/theirs
- **Verdict:** WORSE, reverted. 0-6, income at min 20 x0.13; envelope drops a game 117-686 (cometPull 67-1,269); idle hands inside the reach cost more than the bounce.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+2675538f154f` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-040733-cometHold
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-040733-cometHold\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-44532 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 8911 | 0 | l | 25.0 | x0.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Armada | 8911 | 1 | L | 17.3 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Armada | 8912 | 0 | L | 19.04 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Armada | 8912 | 1 | l | 25.0 | x0.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 8913 | 0 | L | 23.81 | x0.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 8913 | 1 | L | 24.77 | x0.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Armada | 8914 | 0 | L | 20.8 | x0.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Armada | 8914 | 1 | L | 20.55 | x0.06 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+2675538f154f | `tournaments/20261214-040733-cometHold/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.20 | 2.20 | - | worse, within noise (57% of resamples) |
| t2->4th moho (min) | 7.05 | 5.10 | 3.00 | worse, within noise (76% of resamples) |
| lab-job leaves/job | 1.00 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -40.87 | -62.27 | - | worse, within noise (83% of resamples) |
| adv plant frame x | - | 4.03 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.29 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.75 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 3481.67 | 12.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.67 | 1.59 | - | worse, within noise (54% of resamples) |
| no t2 by minute 20 | 0.50 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 2.19 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| mex lost to ticks by 10 min | 2.88 | 2.88 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.49 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.21 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.40 | 0.52 | - | ok |
| raider repeat kills /10min | 21.73 | 4.95 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.07 | -19.23 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.53 | 0.72 | - | ok |
| lost per killed | 3.05 | 0.66 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.15 | - | ok |
| bare-hands minutes | 0.75 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.50 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.48 | 0.34 | - | FAIL (worse than release, 92% of resamples) |
| army joins fights late | 0.24 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.14 | 11.16 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 7.17 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.68 | 0.85 | - | ok |
| buildings killed unanswered | 0.11 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.01 | 0.02 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2940.00 | -3500.00 | - | worse, within noise (65% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.92 | -10.05 | - | worse, within noise (66% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.75 | 9.12 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.30 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 2.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.71 | 2.25 | - | ok |
| defence under half its target while buildings die | 0.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 3.47 | 0.33 | 0.00 | FAIL (worse than release, 98% of resamples) |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.74 | 6.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.80 | 0.33 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.81 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -4.00 | - | FAIL (worse than release, 99% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.16 | 0.00 | worse, within noise (49% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.11 | 0.00 | worse, within noise (75% of resamples) |
| ground given up share | 0.33 | 0.20 | 0.00 | FAIL (worse than release, 98% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.16 | -1.31 | - | worse, within noise (68% of resamples) |
| advanced lab copies before the gantry | 0.00 | 1.50 | 0.00 | ok |
| first gantry order minute | 21.00 | 21.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.77 | - | ok |
| army share (neg) | 0.56 | 0.46 | - | ok |
| share of the game stalled on energy | 0.44 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.14 | 0.17 | - | ok |
| share of the game stalled on metal | 0.28 | 0.12 | - | FAIL (worse than release, 94% of resamples) |
| -log income at 20 | -3.68 | -5.22 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.42 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.08 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.77 | 32.51 | - | ok |
| same costly building started again unpaid /10min | 1.11 | 1.53 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.59 | -6.43 | - | FAIL (worse than release, 97% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.17 | - | FAIL (worse than release, 94% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2546.67 | 1465.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 8 games (8 of our seats, 8 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
