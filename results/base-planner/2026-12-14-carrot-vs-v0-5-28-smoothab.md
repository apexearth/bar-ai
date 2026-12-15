<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: smoothAB", "games": 8, "W": 0, "L": 5, "w": 0, "l": 3, "inc20": 0.59, "verdict": "0-5, 3 undecided"} -->
# Carrot vs v0.5.28: smoothAB

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Smoothed spare metal and pull only (control for floorAB)
- **Result:** 8 games: won 0, lost 5, timeouts ahead 0, behind 3; income at 20 min x0.59 ours/theirs
- **Verdict:** 0-5, 3 undecided
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `7f1d6f0942+d2b1bd3c1d2f` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-014837-smoothAB
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-014837-smoothAB\matches\t000-Apexunlock_lane-unlock_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-16240 --per-side 1 --replay --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t000-Apexunlock_lane-unlock_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 22.3 | x0.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t001-Apex_v0.5.28_standard_vs_Apexunlock_lane-unlock_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | L | 23.71 | x1.09 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t002-Apexunlock_lane-unlock_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 22.05 | x0.25 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t003-Apex_v0.5.28_standard_vs_Apexunlock_lane-unlock_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.58 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t004-Apexunlock_lane-unlock_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 15.55 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t005-Apex_v0.5.28_standard_vs_Apexunlock_lane-unlock_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x1.38 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t006-Apexunlock_lane-unlock_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 14.63 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d2b1bd3c1d2f | `tournaments/20261214-014837-smoothAB/matches/t007-Apex_v0.5.28_standard_vs_Apexunlock_lane-unlock_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.92 | 2.09 | - | ok |
| t2->4th moho (min) | 1.92 | 4.90 | 3.00 | ok |
| lab-job leaves/job | 0.75 | 0.34 | 0.00 | FAIL (worse than release, 96% of resamples) |
| -income at T2 start | -189.19 | -60.56 | - | ok |
| adv plant frame x | 1.54 | 2.90 | 1.50 | ok, short of aim |
| near-done /10k built | 0.02 | 0.17 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.29 | 0.00 | ok, short of aim |
| base lost /covered min | 1018.75 | 81.21 | 0.00 | FAIL (worse than release, 96% of resamples) |
| oldest plant order min | 1.45 | 2.33 | - | ok |
| no t2 by minute 20 | 0.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.81 | 0.31 | - | FAIL (worse than release, 99% of resamples) |
| com lost on their half | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| mex lost to ticks by 10 min | 6.00 | 3.38 | 0.00 | FAIL (worse than release, 91% of resamples) |
| extractors with no turret reaching them | 0.74 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.33 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.62 | 0.54 | - | ok |
| raider repeat kills /10min | 21.63 | 7.97 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -11.40 | -27.04 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.69 | 0.43 | - | worse, within noise (47% of resamples) |
| lost per killed | 1.75 | 1.04 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.12 | -0.28 | - | FAIL (worse than release, 99% of resamples) |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.50 | -7.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.35 | - | worse, within noise (76% of resamples) |
| army joins fights late | 0.21 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.82 | 9.21 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.89 | 0.88 | - | ok |
| buildings killed unanswered | 0.26 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.22 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.33 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -5022.50 | -3525.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -17.05 | -9.62 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.50 | 9.38 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.16 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 4.75 | 4.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.75 | 2.50 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.14 | 0.00 | worse, within noise (83% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.36 | 0.93 | 0.00 | worse, within noise (64% of resamples) |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.07 | 8.15 | 0.00 | worse, within noise (66% of resamples) |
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
| air metal lost, share of air trade | - | 0.36 | - | n/a |
| air kills worth less than the plane | - | 0.52 | - | n/a |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.16 | 0.00 | n/a |
| ground given up share | 0.31 | 0.23 | 0.00 | worse, within noise (76% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.79 | -1.13 | - | ok |
| advanced lab copies before the gantry | 0.33 | 3.83 | 0.00 | ok, short of aim |
| first gantry order minute | 23.00 | 21.05 | - | worse, within noise (54% of resamples) |
| ground cleared then not built on | 0.12 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.69 | - | ok |
| army share (neg) | 0.56 | 0.48 | - | ok |
| share of the game stalled on energy | 0.25 | 0.15 | - | worse, within noise (76% of resamples) |
| share of the first 4 minutes stalled on energy | 0.10 | 0.05 | - | worse, within noise (58% of resamples) |
| share of the game stalled on metal | 0.04 | 0.04 | - | ok |
| -log income at 20 | -5.48 | -5.76 | - | worse, within noise (60% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 3.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.01 | 23.83 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.60 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.10 | -6.28 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.19 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2072.12 | 1724.35 | 0.00 | worse, within noise (48% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
