<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Comet Catcher vs v0.5.28: cometE", "games": 8, "W": 1, "L": 4, "w": 1, "l": 2, "inc20": 0.48, "verdict": "see page"} -->
# Comet Catcher vs v0.5.28: cometE

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** The headE build on a second map, first check of generality
- **Result:** 8 games: won 1, lost 4, timeouts ahead 1, behind 2; income at 20 min x0.48 ours/theirs
- **Verdict:** see page
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+ac7222706998` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-025714-cometE
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-025714-cometE\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-5392 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 8911 | 0 | w | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Armada | 8911 | 1 | L | 17.39 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Armada | 8912 | 0 | W | 17.47 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Armada | 8912 | 1 | L | 16.77 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 8913 | 0 | l | 25.0 | x0.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 8913 | 1 | L | 19.3 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Armada | 8914 | 0 | L | 17.05 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Armada | 8914 | 1 | l | 25.0 | x0.54 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ac7222706998 | `tournaments/20261214-025714-cometE/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.82 | 2.56 | - | ok |
| t2->4th moho (min) | 4.23 | 5.12 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.29 | 0.00 | worse, within noise (74% of resamples) |
| -income at T2 start | -39.98 | -50.97 | - | worse, within noise (72% of resamples) |
| adv plant frame x | - | 1.99 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.25 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.29 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 96.67 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.91 | 1.67 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.19 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.50 | 2.25 | 0.00 | worse, within noise (71% of resamples) |
| extractors with no turret reaching them | 0.62 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.29 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.28 | 0.50 | - | ok |
| raider repeat kills /10min | 15.06 | 8.76 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -11.34 | -15.91 | - | worse, within noise (81% of resamples) |
| their army / ours, 8-12 min | 0.54 | 0.78 | - | ok |
| lost per killed | 2.05 | 0.88 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.22 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 94% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.43 | - | ok |
| army joins fights late | 0.28 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.68 | 14.24 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 4.87 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.82 | - | ok |
| buildings killed unanswered | 0.11 | 0.08 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.01 | 0.02 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1820.00 | -1730.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.51 | -8.46 | - | worse, within noise (36% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 11.50 | 5.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.27 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 1.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.14 | 1.75 | - | ok |
| defence under half its target while buildings die | 0.54 | 0.30 | 0.00 | worse, within noise (88% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.53 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | 0.00 | 0.14 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.42 | 10.48 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | - | 1.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.73 | 0.40 | - | worse, within noise (87% of resamples) |
| air kills worth less than the plane | 0.75 | 0.45 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.40 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.33 | 0.11 | 0.00 | worse, within noise (64% of resamples) |
| ground given up share | 0.27 | 0.27 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.28 | -1.27 | - | ok |
| advanced lab copies before the gantry | 0.12 | 1.25 | 0.00 | ok, short of aim |
| first gantry order minute | 17.00 | 16.79 | - | ok |
| ground cleared then not built on | 0.12 | 0.12 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.70 | - | ok |
| army share (neg) | 0.57 | 0.41 | - | ok |
| share of the game stalled on energy | 0.35 | 0.27 | - | worse, within noise (60% of resamples) |
| share of the first 4 minutes stalled on energy | 0.16 | 0.09 | - | worse, within noise (62% of resamples) |
| share of the game stalled on metal | 0.20 | 0.11 | - | worse, within noise (76% of resamples) |
| -log income at 20 | -4.56 | -5.53 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 1.67 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.50 | 24.78 | - | ok |
| same costly building started again unpaid /10min | 0.23 | 1.04 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.53 | -3.32 | - | ok |
| largest unit type, share of army metal | 0.28 | 0.23 | - | worse, within noise (48% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1817.19 | 1145.31 | 0.00 | worse, within noise (88% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 8 games (8 of our seats, 8 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
