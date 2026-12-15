<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Idle constructors wait near the next job; helpers bounded by room; no early scout limit (idlehands)", "games": 8, "W": 0, "L": 2, "w": 2, "l": 4, "inc20": 0.7, "verdict": "Mixed. 0-2, 6 to time; metal income at 20 x0.80 (escort x0.72, gunneed x1.14 same seeds); Ticks made by 8 unchanged (2.1 vs 2.5); waiting fired a few times a game (the floor is rarely reached; the market's assist want takes idle hands first); escorts: 9,071 of 10,412 asks refused (the Pawn's scout attribute), 1,324 at the cap of 8"} -->
# Idle constructors wait near the next job; helpers bounded by room; no early scout limit (idlehands)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: 125 constructors on one helper; idle hands should wait where the next job is; more Ticks early
- **Result:** 8 games: won 0, lost 2, timeouts ahead 2, behind 4; income at 20 min x0.70 ours/theirs
- **Verdict:** Mixed. 0-2, 6 to time; metal income at 20 x0.80 (escort x0.72, gunneed x1.14 same seeds); Ticks made by 8 unchanged (2.1 vs 2.5); waiting fired a few times a game (the floor is rarely reached; the market's assist want takes idle hands first); escorts: 9,071 of 10,412 asks refused (the Pawn's scout attribute), 1,324 at the cap of 8
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+201f800355d6` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-221509-idlehands
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-221509-idlehands\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-46004 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | L | 20.46 | x0.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.99 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.81 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | w | 25.0 | x1.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 19.41 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+201f800355d6 | `tournaments/20261214-221509-idlehands/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.72 | 3.01 | - | ok |
| t2->4th moho (min) | 4.71 | 4.89 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.20 | 0.40 | 0.00 | ok, short of aim |
| -income at T2 start | -33.91 | -73.29 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 2.62 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.31 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.62 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 234.00 | 40.53 | 0.00 | ok, short of aim |
| oldest plant order min | 2.68 | 1.71 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 2.38 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.62 | 1.88 | 0.00 | worse, within noise (60% of resamples) |
| extractors with no turret reaching them | 0.68 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.83 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.08 | - | worse, within noise (88% of resamples) |
| second advanced plant framed before the first stood | 0.38 | 0.50 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.29 | 0.00 | 0.00 | worse, within noise (40% of resamples) |
| ground guns at home by minute 5 | 1.62 | 0.50 | - | worse, within noise (56% of resamples) |
| metal in ground guns at home by minute 5 | 203.75 | 42.50 | - | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -515.00 | -501.25 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.22 | 0.02 | 0.00 | worse, within noise (79% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.05 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.75 | 0.62 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 130.73 | 120.64 | - | ok |
| economy metal with no gun reaching it | 0.16 | 0.12 | - | ok |
| gun metal guarding less than its cost | 0.27 | 0.60 | - | ok |
| raider repeat kills /10min | 18.89 | 10.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -12.82 | -26.50 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.59 | 0.39 | - | ok |
| lost per killed | 1.34 | 1.30 | - | ok |
| reclaimed / killed (neg) | -0.12 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.45 | - | ok |
| army joins fights late | 0.31 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.16 | 9.86 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.96 | - | ok |
| buildings killed unanswered | 0.23 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1110.00 | -2960.00 | - | FAIL (worse than release, 95% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.42 | -9.52 | - | FAIL (worse than release, 96% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.00 | 8.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.04 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 6.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.88 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.07 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.38 | 0.00 | ok |
| wiped bomber runs | - | 0.12 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.12 | 0.00 | ok |
| army stuck /10min/1k army | 4.34 | 5.98 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.50 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.95 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | - | 0.74 | - | n/a |
| strike wing size at first contact (neg) | -2.00 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.07 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.34 | 0.35 | 0.00 | ok, short of aim |
| ground given up share | 0.35 | 0.22 | 0.00 | FAIL (worse than release, 91% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.29 | -1.43 | - | worse, within noise (63% of resamples) |
| advanced lab copies before the gantry | 0.12 | 2.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.98 | - | ok |
| ground cleared then not built on | 0.25 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.63 | 0.75 | - | FAIL (worse than release, 92% of resamples) |
| army share (neg) | 0.40 | 0.49 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on energy | 0.31 | 0.13 | - | FAIL (worse than release, 98% of resamples) |
| share of the first 4 minutes stalled on energy | 0.37 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.11 | 0.02 | - | worse, within noise (82% of resamples) |
| -log income at 20 | -5.73 | -5.88 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.54 | 0.17 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 0.44 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.22 | 30.34 | - | ok |
| same costly building started again unpaid /10min | 0.56 | 0.42 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.01 | -2.85 | - | worse, within noise (62% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.20 | - | worse, within noise (59% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3187.92 | 2447.92 | 0.00 | worse, within noise (69% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 8 games (8 of our seats, 8 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
