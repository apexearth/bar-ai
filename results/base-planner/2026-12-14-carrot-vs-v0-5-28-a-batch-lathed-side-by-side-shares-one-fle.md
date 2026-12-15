<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: a batch lathed side by side shares one fleet", "games": 8, "W": 0, "L": 2, "w": 0, "l": 6, "inc20": 0.46, "verdict": "0-2, 6 undecided (both losses commander deaths at 23-24 min). Energy did not move: min 15 1,278 vs 2,163 E/s; min 20 1,894 vs 5,609; advanced solars 7 vs 26, plain solars 30 vs 14. T1 constructors 18 vs 57; the planner wanted 82 hands and had 24, and most constructor asks deferred to a plant with a better hand."} -->
# Carrot vs v0.5.28: a batch lathed side by side shares one fleet

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14 energy ask. The ladder lathed each unit of a batch at one build's measured crew, times every hand, so 16 solars read as 2 s and a plain solar beat every advanced solar and reactor. Each unit now gets its share of the fleet, in the batch step and the pool sort.
- **Result:** 8 games: won 0, lost 2, timeouts ahead 0, behind 6; income at 20 min x0.46 ours/theirs
- **Verdict:** 0-2, 6 undecided (both losses commander deaths at 23-24 min). Energy did not move: min 15 1,278 vs 2,163 E/s; min 20 1,894 vs 5,609; advanced solars 7 vs 26, plain solars 30 vs 14. T1 constructors 18 vs 57; the planner wanted 82 hands and had 24, and most constructor asks deferred to a plant with a better hand.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+557dba6fe1e2` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-122009-fleetshare
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-122009-fleetshare\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-41988 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | L | 23.36 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.69 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x1.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | L | 24.02 | x0.27 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.40 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+557dba6fe1e2 | `tournaments/20261214-122009-fleetshare/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.29 | 3.21 | - | ok |
| t2->4th moho (min) | 8.10 | 5.62 | 3.00 | worse, within noise (82% of resamples) |
| lab-job leaves/job | 0.00 | 0.34 | 0.00 | ok |
| -income at T2 start | -56.18 | -63.67 | - | worse, within noise (78% of resamples) |
| adv plant frame x | - | 2.78 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.50 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | 203.33 | 39.60 | 0.00 | ok, short of aim |
| oldest plant order min | 1.57 | 1.86 | - | ok |
| no t2 by minute 20 | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.75 | 0.12 | - | FAIL (worse than release, 91% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.62 | 3.75 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.77 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.94 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.35 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.36 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.46 | 0.55 | - | ok |
| raider repeat kills /10min | 16.33 | 6.74 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -10.83 | -24.03 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.71 | 0.35 | - | worse, within noise (76% of resamples) |
| lost per killed | 3.31 | 0.78 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.12 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 93% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.33 | - | worse, within noise (83% of resamples) |
| army joins fights late | 0.25 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.12 | 11.87 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.50 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.87 | - | ok |
| buildings killed unanswered | 0.22 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2585.00 | -3927.50 | - | worse, within noise (76% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.46 | -9.74 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 11.62 | 11.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.23 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 2.25 | 6.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.25 | 2.88 | - | ok |
| defence under half its target while buildings die | 0.34 | 0.10 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.86 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| wiped bomber runs | 0.25 | 0.12 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.35 | 6.80 | 0.00 | worse, within noise (65% of resamples) |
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
| air metal lost, share of air trade | 0.72 | 0.60 | - | worse, within noise (88% of resamples) |
| air kills worth less than the plane | 0.92 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -2.25 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.09 | 0.27 | 0.00 | ok, short of aim |
| ground given up share | 0.34 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.69 | -1.49 | - | ok |
| advanced lab copies before the gantry | 0.12 | 1.75 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.62 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.80 | 0.79 | - | ok |
| army share (neg) | 0.57 | 0.55 | - | ok |
| share of the game stalled on energy | 0.25 | 0.15 | - | FAIL (worse than release, 96% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.06 | - | worse, within noise (67% of resamples) |
| share of the game stalled on metal | 0.11 | 0.03 | - | FAIL (worse than release, 92% of resamples) |
| -log income at 20 | -5.12 | -5.86 | - | FAIL (worse than release, 98% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 1.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 1.00 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.45 | 27.82 | - | ok |
| same costly building started again unpaid /10min | 0.10 | 0.52 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.84 | -3.51 | - | worse, within noise (80% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.17 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3081.25 | 1623.75 | 0.00 | FAIL (worse than release, 95% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 8 games (8 of our seats, 8 release seats); 24 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
