<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: constructors sized on the energy the hands would have", "games": 8, "W": 0, "L": 3, "w": 3, "l": 2, "inc20": 0.83, "verdict": "0-3, 5 undecided (losses: commander at 22-24 min with the army beaten). Lab output: 6 constructors in the first 2.4 min (was 1 then army). Extractors at min 5 ours 4-8 vs 6-12 (was 3-6 vs 8-13). Energy at min 20 still 2,489 vs 5,587: advanced solars 8 vs 27, plain solars 30 vs 14, no fusion."} -->
# Carrot vs v0.5.28: constructors sized on the energy the hands would have

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14 watch: too slow to the extractors at the start. The constructor count read the energy the lab's army production left over, so the lab making army read every hand unneeded and made army for three minutes after its first constructor. Sized now on the builds' share of energy (income less conversion and upkeep, times one less the army share), as metal already was.
- **Result:** 8 games: won 0, lost 3, timeouts ahead 3, behind 2; income at 20 min x0.83 ours/theirs
- **Verdict:** 0-3, 5 undecided (losses: commander at 22-24 min with the army beaten). Lab output: 6 constructors in the first 2.4 min (was 1 then army). Extractors at min 5 ours 4-8 vs 6-12 (was 3-6 vs 8-13). Energy at min 20 still 2,489 vs 5,587: advanced solars 8 vs 27, plain solars 30 vs 14, no fusion.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+ef371a5f4143` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-130540-conshare
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-130540-conshare\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-11512 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x1.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 22.78 | x0.27 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 23.96 | x0.18 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x5.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 22.64 | x0.90 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+ef371a5f4143 | `tournaments/20261214-130540-conshare/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.80 | 3.03 | - | ok |
| t2->4th moho (min) | 4.68 | 6.05 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.39 | 0.00 | worse, within noise (85% of resamples) |
| -income at T2 start | -24.78 | -73.23 | - | FAIL (worse than release, 96% of resamples) |
| adv plant frame x | - | 3.66 | 1.50 | n/a |
| near-done /10k built | 0.04 | 0.38 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 3.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | 1276.05 | 59.33 | 0.00 | worse, within noise (84% of resamples) |
| oldest plant order min | 1.82 | 1.70 | - | ok |
| no t2 by minute 20 | 0.12 | 0.00 | - | worse, within noise (67% of resamples) |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.00 | 0.00 | - | worse, within noise (84% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.50 | 2.12 | 0.00 | worse, within noise (79% of resamples) |
| extractors with no turret reaching them | 0.72 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.91 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.33 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.27 | 0.11 | - | worse, within noise (88% of resamples) |
| gun metal guarding less than its cost | 0.29 | 0.56 | - | ok |
| raider repeat kills /10min | 17.39 | 9.46 | 0.00 | FAIL (worse than release, 94% of resamples) |
| their mex killed /10min (neg) | -11.56 | -21.65 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.68 | 0.51 | - | ok |
| lost per killed | 2.26 | 0.85 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.08 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.40 | - | ok |
| army joins fights late | 0.28 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.36 | 9.66 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 1.47 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.95 | - | ok |
| buildings killed unanswered | 0.18 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.23 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| minutes without a land lab | 0.21 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -975.00 | -2357.50 | - | worse, within noise (76% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.26 | -9.43 | - | worse, within noise (86% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.88 | 9.88 | 0.00 | FAIL (worse than release, 97% of resamples) |
| share of started buildings dropped | 0.20 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 6.25 | 6.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.12 | 3.62 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.70 | 0.80 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.34 | 5.24 | 0.00 | worse, within noise (82% of resamples) |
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
| air metal lost, share of air trade | - | 0.36 | - | n/a |
| air kills worth less than the plane | - | 0.50 | - | n/a |
| strike wing size at first contact (neg) | - | -3.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.08 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.16 | 0.00 | n/a |
| ground given up share | 0.29 | 0.21 | 0.00 | worse, within noise (61% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.54 | -1.46 | - | ok |
| advanced lab copies before the gantry | 0.25 | 3.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 23.03 | - | ok |
| ground cleared then not built on | 0.38 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.74 | - | ok |
| army share (neg) | 0.51 | 0.46 | - | ok |
| share of the game stalled on energy | 0.30 | 0.18 | - | worse, within noise (82% of resamples) |
| share of the first 4 minutes stalled on energy | 0.13 | 0.08 | - | worse, within noise (52% of resamples) |
| share of the game stalled on metal | 0.17 | 0.04 | - | FAIL (worse than release, 91% of resamples) |
| -log income at 20 | -5.52 | -5.57 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.29 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.44 | 29.87 | - | ok |
| same costly building started again unpaid /10min | 0.73 | 0.54 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.27 | -2.32 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2194.19 | 2212.08 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 8 games (8 of our seats, 8 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
