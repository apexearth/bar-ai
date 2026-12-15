<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "rowstep: one row weight per row, sliced hand matching, AA row prior, anti overflow", "games": 8, "W": 0, "L": 0, "w": 0, "l": 8, "inc20": 0.53, "verdict": "8 undecided. Freeze gone: planner's worst frame 7-19 ms (was 140-1,300). AA when air came 0% missing (was 71%). But the AA row prior read their whole force as the prior wave: AA target 12% of spend from minute 2, row at cap, metal at 20 min 174 vs 313. Fusion first at 15.6-19.3 min. Second advanced lab framed 8/8: a duplicate unlock priced as the plan alone still scored 0.64 of the row."} -->
# rowstep: one row weight per row, sliced hand matching, AA row prior, anti overflow

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Fusion scored 0.78 to wind 0.92 though soonest (row weight charged its whole bill); game freezes; no AA before bombers
- **Result:** 8 games: won 0, lost 0, timeouts ahead 0, behind 8; income at 20 min x0.53 ours/theirs
- **Verdict:** 8 undecided. Freeze gone: planner's worst frame 7-19 ms (was 140-1,300). AA when air came 0% missing (was 71%). But the AA row prior read their whole force as the prior wave: AA target 12% of spend from minute 2, row at cap, metal at 20 min 174 vs 313. Fusion first at 15.6-19.3 min. Second advanced lab framed 8/8: a duplicate unlock priced as the plan alone still scored 0.64 of the row.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+b2e91b6b88ca` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-133958-rowstep
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-133958-rowstep\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-21592 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.31 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x0.77 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.82 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.28 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x1.34 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.64 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+b2e91b6b88ca | `tournaments/20261214-133958-rowstep/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.29 | 2.74 | - | FAIL (worse than release, 97% of resamples) |
| t2->4th moho (min) | 6.92 | 5.79 | 3.00 | worse, within noise (46% of resamples) |
| lab-job leaves/job | 0.67 | 0.45 | 0.00 | worse, within noise (78% of resamples) |
| -income at T2 start | -33.82 | -60.41 | - | FAIL (worse than release, 98% of resamples) |
| adv plant frame x | - | 2.16 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.34 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 434.10 | 28.30 | 0.00 | ok, short of aim |
| oldest plant order min | 3.42 | 1.60 | - | worse, within noise (72% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.81 | 0.12 | - | worse, within noise (57% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.62 | 1.38 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.65 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.89 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.16 | 0.14 | - | ok |
| second advanced plant framed before the first stood | 1.00 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 2.25 | 0.88 | - | worse, within noise (68% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.38 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.24 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.33 | 0.49 | - | ok |
| raider repeat kills /10min | 18.59 | 6.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.90 | -20.36 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.56 | 0.29 | - | worse, within noise (58% of resamples) |
| lost per killed | 2.60 | 0.94 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | FAIL (worse than release, 91% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.39 | - | worse, within noise (55% of resamples) |
| army joins fights late | 0.30 | 0.34 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.96 | 3.44 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.73 | 2.33 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.80 | 0.93 | - | ok |
| buildings killed unanswered | 0.20 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.35 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1725.00 | -3637.50 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.71 | -9.88 | - | FAIL (worse than release, 96% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.75 | 11.75 | 0.00 | FAIL (worse than release, 91% of resamples) |
| share of started buildings dropped | 0.18 | 0.07 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes at 200+ metal income with no gantry | 0.75 | 8.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.62 | 3.62 | - | ok |
| defence under half its target while buildings die | 0.27 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.88 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
| wiped bomber runs | 0.00 | 0.38 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.63 | 6.48 | 0.00 | worse, within noise (50% of resamples) |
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
| air metal lost, share of air trade | 0.49 | 0.62 | - | ok |
| air kills worth less than the plane | 0.92 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | FAIL (worse than release, 98% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.09 | 0.00 | worse, within noise (61% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.75 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.34 | 0.21 | 0.00 | worse, within noise (90% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.51 | -1.50 | - | ok |
| advanced lab copies before the gantry | 0.00 | 7.12 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.88 | 1.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.79 | - | ok |
| army share (neg) | 0.42 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.41 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.30 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.19 | 0.06 | - | FAIL (worse than release, 99% of resamples) |
| -log income at 20 | -5.11 | -5.74 | - | FAIL (worse than release, 98% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.33 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 1.50 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.96 | 27.31 | - | ok |
| same costly building started again unpaid /10min | 1.04 | 0.10 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.73 | -5.57 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.17 | 0.16 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1653.75 | 1828.12 | 0.00 | ok, short of aim |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 8 games (8 of our seats, 8 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
