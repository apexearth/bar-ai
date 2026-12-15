<!-- meta {"date": "2026-12-12", "topic": "base-planner", "title": "pn50 5v5 Hide and Seek at +50 against v0.5.28, starts in place", "games": 16, "W": 0, "L": 6, "w": 0, "l": 10, "inc20": 0.31, "verdict": "Lost: 0-6 decided, 10 timeouts. At minute 20, summed over our five seats: economy 12.6k metal vs 36.1k, energy income about a quarter of theirs late, 0 T2 labs vs 4, 3 advanced solars vs 41, 4 nanos vs 49, metal bank full 43-85% of samples from minute 6 (release 21-39%). Extractors equal (69 vs 70) and army close at minute 12 (27k vs 26k). Same cause as pn52: metal piles up with no energy to spend it, and nothing expensive is ever started."} -->
# pn50 5v5 Hide and Seek at +50 against v0.5.28, starts in place

- **Date:** 2026-12-12
- **Topic:** base-planner
- **Purpose:** Team-game check of the planner build with the bank-net queue and equal-power generator timing (no arrival crew), five seats a side, all at +50, map starts kept at 0.4 boxes so no seat is trapped.
- **Result:** 16 games: won 0, lost 6, timeouts ahead 0, behind 10; income at 20 min x0.31 ours/theirs
- **Verdict:** Lost: 0-6 decided, 10 timeouts. At minute 20, summed over our five seats: economy 12.6k metal vs 36.1k, energy income about a quarter of theirs late, 0 T2 labs vs 4, 3 advanced solars vs 41, 4 nanos vs 49, metal bank full 43-85% of samples from minute 6 (release 21-39%). Extractors equal (69 vs 70) and army close at minute 12 (27k vs 26k). Same cause as pn52: metal piles up with no energy to spend it, and nothing expensive is ever started.
- **Game build tested:** test-32189-2da8472 (16 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (16 games); Apexplant-lane-plant-standard = `7f1d6f0942+1e438f958f5f` (16 games)
- **Maps:** Hide and Seek 2.2.3
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261212-174157-pn50-hs5v5bank-0528-Cortex, tournaments\20261212-185445-pn50-hs5v5bank-0528-Armada
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Hide and Seek --minutes 30 --seed 911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261212-174157-pn50-hs5v5bank-0528-Cortex\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-46028 --per-side 5 --replay --boxes lr --box-size 0.4 --handicap 50 --sides Cortex,Cortex --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Hide and Seek 2.2.3 | Cortex | 911 | 0 | L | 29.27 | x0.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 1 | Hide and Seek 2.2.3 | Cortex | 911 | 1 | L | 24.05 | x0.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 2 | Hide and Seek 2.2.3 | Cortex | 912 | 0 | l | 30.0 | x0.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 3 | Hide and Seek 2.2.3 | Cortex | 912 | 1 | l | 30.0 | x0.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 4 | Hide and Seek 2.2.3 | Cortex | 913 | 0 | l | 30.0 | x0.78 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 5 | Hide and Seek 2.2.3 | Cortex | 913 | 1 | l | 30.0 | x0.32 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 6 | Hide and Seek 2.2.3 | Cortex | 914 | 0 | l | 30.0 | x0.37 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 7 | Hide and Seek 2.2.3 | Cortex | 914 | 1 | L | 25.91 | x0.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-174157-pn50-hs5v5bank-0528-Cortex/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 8 | Hide and Seek 2.2.3 | Armada | 911 | 0 | L | 29.25 | x0.14 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 9 | Hide and Seek 2.2.3 | Armada | 911 | 1 | L | 27.77 | x0.67 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 10 | Hide and Seek 2.2.3 | Armada | 912 | 0 | l | 30.0 | x0.44 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 11 | Hide and Seek 2.2.3 | Armada | 912 | 1 | L | 27.42 | x0.24 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 12 | Hide and Seek 2.2.3 | Armada | 913 | 0 | l | 30.0 | x0.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 13 | Hide and Seek 2.2.3 | Armada | 913 | 1 | l | 30.0 | x0.29 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |
| 14 | Hide and Seek 2.2.3 | Armada | 914 | 0 | l | 30.0 | x0.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Hide_and_Seek` |
| 15 | Hide and Seek 2.2.3 | Armada | 914 | 1 | l | 30.0 | x0.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+1e438f958f5f | `tournaments/20261212-185445-pn50-hs5v5bank-0528-Armada/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Hide_and_Seek` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.25 | 4.29 | - | ok |
| t2->4th moho (min) | 4.53 | 10.11 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.33 | 0.42 | 0.00 | ok, short of aim |
| adv plant frame x | 1.37 | 1.66 | 1.50 | ok |
| near-done /10k built | 0.06 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.66 | 3.50 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 1.20 | 0.00 | ok |
| lone t2 con minutes | 0.57 | 0.20 | 0.00 | ok, short of aim |
| base lost /covered min | 41.54 | 0.30 | 0.00 | ok, short of aim |
| oldest plant order min | 1.71 | 3.55 | - | ok |
| no t2 by minute 20 | 0.93 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 1.55 | 0.07 | 0.00 | worse, within noise (89% of resamples) |
| com minutes on their half | 0.46 | 1.38 | - | ok |
| com lost on their half | 0.04 | 0.04 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.16 | 0.24 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.43 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.34 | 0.32 | - | ok |
| gun metal guarding less than its cost | 0.68 | 0.47 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 5.33 | 1.89 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.67 | -7.78 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.75 | 1.35 | - | ok |
| lost per killed | 2.37 | 1.37 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.24 | - | ok |
| bare-hands minutes | 1.15 | 0.03 | 0.00 | worse, within noise (57% of resamples) |
| mex done by 3 min (neg) | -3.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.66 | 0.68 | - | ok |
| army joins fights late | 0.18 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 3.04 | 8.59 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.47 | 4.76 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.66 | - | ok |
| buildings killed unanswered | 0.30 | 0.26 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.26 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.37 | 0.33 | - | ok |
| minutes without a land lab | 0.89 | 0.15 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -4105.00 | -1815.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -20.96 | -15.33 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.34 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.17 | 0.47 | 0.00 | ok, short of aim |
| minutes without a converter | 1.42 | 0.23 | 0.00 | worse, within noise (57% of resamples) |
| wiped bomber runs | 0.49 | 0.52 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.16 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.01 | 0.00 | ok |
| army stuck /10min/1k army | 15.74 | 9.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.17 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.79 | 0.83 | - | ok |
| air kills worth less than the plane | 0.85 | 0.80 | - | worse, within noise (62% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.34 | 0.25 | 0.00 | worse, within noise (82% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.32 | 0.00 | ok, short of aim |
| ground given up share | 0.13 | 0.08 | 0.00 | worse, within noise (60% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.65 | -1.15 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.14 | 0.00 | ok |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.15 | 0.09 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.58 | 0.73 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.58 | 0.41 | - | ok |
| share of the game stalled on energy | 0.22 | 0.54 | - | ok |
| share of the game stalled on metal | 0.03 | 0.48 | - | ok |
| -log income at 20 | -2.74 | -4.06 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.05 | 0.00 | 0.00 | ok, short of aim |
| air idle late, longest min | 7.90 | 8.37 | - | ok |
| heaviest units standing idle, longest min | - | 0.17 | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.11 | 0.58 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.01 | 0.21 | - | ok |
| air plant before min 8, no enemy air seen | 0.12 | 0.20 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.05 | 0.96 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 6.17 | 72.88 | - | ok |
| same costly building started again unpaid /10min | 0.47 | 1.19 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.49 | - | ok |
| their basic towers killed /10min (neg) | -1.50 | -3.75 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.32 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 318.75 | 228.57 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 8 games (80 of our seats, 80 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
