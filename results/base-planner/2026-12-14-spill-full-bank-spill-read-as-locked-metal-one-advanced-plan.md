<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "spill: full-bank spill read as locked metal, one advanced plant, AA air prior", "games": 8, "W": 0, "L": 4, "w": 2, "l": 2, "inc20": 0.81, "verdict": "0-4, 4 undecided vs v0.5.28. Energy at 20 min 3,687 vs 5,041 (last three batches 2,500-3,000). Spill 0.24 vs 0.13. Two advanced labs 75% (a stale round price started the second; fixed at start time next). No AA when air came 71%: the AA row's target share read 0 until air was seen (row weight at floor 0.35). Fusion had the soonest ETA but scored 0.78 to wind 0.92: the row weight charged its whole bill. Freeze: free-hand matching 140-170 ms per round."} -->
# spill: full-bank spill read as locked metal, one advanced plant, AA air prior

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14: upgrades while metal overflows add nothing; energy first; two T2 labs at once; no AA before bombers
- **Result:** 8 games: won 0, lost 4, timeouts ahead 2, behind 2; income at 20 min x0.81 ours/theirs
- **Verdict:** 0-4, 4 undecided vs v0.5.28. Energy at 20 min 3,687 vs 5,041 (last three batches 2,500-3,000). Spill 0.24 vs 0.13. Two advanced labs 75% (a stale round price started the second; fixed at start time next). No AA when air came 71%: the AA row's target share read 0 until air was seen (row weight at floor 0.35). Fusion had the soonest ETA but scored 0.78 to wind 0.92: the row weight charged its whole bill. Freeze: free-hand matching 140-170 ms per round.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+5f78610decde` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-132646-spill
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-132646-spill\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-31828 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | L | 16.72 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | L | 20.51 | x1.17 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x1.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 16.8 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x1.05 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 22.14 | x0.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.81 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.87 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5f78610decde | `tournaments/20261214-132646-spill/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.92 | 2.99 | - | ok |
| t2->4th moho (min) | 3.28 | 4.66 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.41 | 0.00 | ok, short of aim |
| -income at T2 start | -53.38 | -66.00 | - | worse, within noise (73% of resamples) |
| adv plant frame x | - | 3.41 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.88 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 847.50 | 35.38 | 0.00 | worse, within noise (64% of resamples) |
| oldest plant order min | 1.47 | 1.68 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.81 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| mex lost to ticks by 10 min | 2.38 | 2.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.73 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.88 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.24 | 0.13 | - | FAIL (worse than release, 94% of resamples) |
| second advanced plant framed before the first stood | 0.75 | 0.38 | 0.00 | FAIL (worse than release, 97% of resamples) |
| no anti-air standing when enemy air came | 0.71 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| ground guns at home by minute 5 | 2.50 | 0.88 | - | worse, within noise (82% of resamples) |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.38 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.27 | 0.11 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.32 | 0.55 | - | ok |
| raider repeat kills /10min | 14.18 | 4.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.92 | -18.96 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.52 | 0.51 | - | ok |
| lost per killed | 1.89 | 0.97 | - | FAIL (worse than release, 95% of resamples) |
| reclaimed / killed (neg) | -0.14 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | FAIL (worse than release, 94% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.46 | - | ok |
| army joins fights late | 0.26 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 13.43 | 11.80 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.92 | 0.96 | - | ok |
| buildings killed unanswered | 0.20 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1645.00 | -3707.50 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.28 | -9.70 | - | FAIL (worse than release, 92% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.25 | 6.75 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.16 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 7.00 | 6.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.62 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.34 | 0.08 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.04 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.88 | 7.45 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | 0.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.40 | 0.60 | - | ok |
| air kills worth less than the plane | 0.25 | 0.55 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | worse, within noise (72% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.08 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.17 | 0.00 | ok |
| ground given up share | 0.26 | 0.24 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.53 | -1.45 | - | ok |
| advanced lab copies before the gantry | 0.00 | 2.88 | 0.00 | ok |
| first gantry order minute | 23.00 | 23.00 | - | ok |
| ground cleared then not built on | 0.62 | 1.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.81 | - | worse, within noise (86% of resamples) |
| army share (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on energy | 0.21 | 0.16 | - | worse, within noise (48% of resamples) |
| share of the first 4 minutes stalled on energy | 0.20 | 0.07 | - | FAIL (worse than release, 92% of resamples) |
| share of the game stalled on metal | 0.05 | 0.06 | - | ok |
| -log income at 20 | -5.71 | -5.69 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.67 | 18.65 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.47 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.09 | -3.17 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2502.50 | 2296.88 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (22)** over 8 games (8 of our seats, 8 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
