<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Carrot vs v0.5.28: the commander is staked where he builds", "games": 8, "W": 0, "L": 0, "w": 2, "l": 6, "inc20": 0.78, "verdict": "0-0, 8 undecided (10 of 10 losses before were commander deaths; none here). Commander minutes on their half 0.62 (was 1.5-3.2), lost per killed 1.65 vs 0.97. Economy still behind: min 20 energy 2,575 vs 5,235, no fusion, metal spilled 36% vs 10%."} -->
# Carrot vs v0.5.28: the commander is staked where he builds

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Every loss of 12-14 was our commander's death. The planner charged a walker only for road risk beyond the spot's own, so at a spot beside their base the commander (staked at the whole game) was charged nothing and sent to build there at 41% health. The hand is now staked on the larger of road and spot risk.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 2, behind 6; income at 20 min x0.78 ours/theirs
- **Verdict:** 0-0, 8 undecided (10 of 10 losses before were commander deaths; none here). Commander minutes on their half 0.62 (was 1.5-3.2), lost per killed 1.65 vs 0.97. Economy still behind: min 20 energy 2,575 vs 5,235, no fusion, metal spilled 36% vs 10%.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+18548c8d890c` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-114211-comstake
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-114211-comstake\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-23460 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.77 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.73 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | w | 25.0 | x2.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.79 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x1.36 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x1.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+18548c8d890c | `tournaments/20261214-114211-comstake/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.22 | 2.06 | - | worse, within noise (86% of resamples) |
| t2->4th moho (min) | 6.16 | 4.21 | 3.00 | worse, within noise (86% of resamples) |
| lab-job leaves/job | 0.27 | 0.33 | 0.00 | ok, short of aim |
| -income at T2 start | -60.39 | -60.57 | - | ok |
| adv plant frame x | - | 3.12 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.29 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 2.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.25 | 0.00 | ok |
| base lost /covered min | 458.97 | 48.64 | 0.00 | ok, short of aim |
| oldest plant order min | 1.73 | 1.57 | - | ok |
| no t2 by minute 20 | 0.25 | 0.00 | - | worse, within noise (89% of resamples) |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.62 | 0.00 | - | worse, within noise (61% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.88 | 5.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.73 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.86 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.36 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.31 | 0.10 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.31 | 0.48 | - | ok |
| raider repeat kills /10min | 12.66 | 10.05 | 0.00 | worse, within noise (64% of resamples) |
| their mex killed /10min (neg) | -14.38 | -16.72 | - | worse, within noise (56% of resamples) |
| their army / ours, 8-12 min | 0.55 | 0.50 | - | ok |
| lost per killed | 1.65 | 0.97 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.08 | -0.21 | - | worse, within noise (87% of resamples) |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.38 | - | ok |
| army joins fights late | 0.27 | 0.32 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 4.11 | 13.80 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | 5.53 | 0.00 | ok |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.88 | 0.85 | - | ok |
| buildings killed unanswered | 0.15 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.20 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -3270.00 | -2895.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.82 | -10.42 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 10.62 | 11.12 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.19 | 0.05 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 6.75 | 5.00 | 0.00 | worse, within noise (66% of resamples) |
| advanced plants standing before the first gantry | 2.75 | 2.38 | - | ok |
| defence under half its target while buildings die | 0.21 | 0.20 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.92 | 0.60 | 0.00 | worse, within noise (62% of resamples) |
| wiped bomber runs | 0.50 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.20 | 6.15 | 0.00 | worse, within noise (88% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.60 | 0.49 | - | worse, within noise (75% of resamples) |
| air kills worth less than the plane | 0.82 | 0.59 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.54 | 0.09 | 0.00 | FAIL (worse than release, 91% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.26 | 0.00 | ok, short of aim |
| ground given up share | 0.23 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.52 | -1.57 | - | ok |
| advanced lab copies before the gantry | 0.25 | 2.38 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.62 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.73 | - | ok |
| army share (neg) | 0.54 | 0.49 | - | ok |
| share of the game stalled on energy | 0.24 | 0.22 | - | ok |
| share of the first 4 minutes stalled on energy | 0.16 | 0.07 | - | worse, within noise (71% of resamples) |
| share of the game stalled on metal | 0.10 | 0.04 | - | worse, within noise (54% of resamples) |
| -log income at 20 | -5.53 | -5.51 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.92 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.25 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.30 | 24.37 | - | ok |
| same costly building started again unpaid /10min | 0.10 | 0.47 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.80 | -2.81 | - | ok |
| largest unit type, share of army metal | 0.21 | 0.18 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3571.88 | 2759.79 | 0.00 | worse, within noise (74% of resamples) |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (9)** over 8 games (8 of our seats, 8 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
