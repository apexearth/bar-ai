<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "plannoff: today's build with the base planner off (control)", "games": 8, "W": 1, "L": 0, "w": 3, "l": 4, "inc20": 1.09, "verdict": "1-0, 7 undecided. Planner off: energy at 20 min 6,281 vs 4,705, metal 321 vs 278, fusions 2 vs 1, advanced solars 24 vs 23, no cloaked extractors, nano turrets 12-61 (release 20-48), towers 12-49. The planner is the drag; the shared pricing with today's fixes out-builds the release."} -->
# plannoff: today's build with the base planner off (control)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Every planner batch today read 0.5-0.83x the release's economy; is the planner the drag or the shared pricing?
- **Result:** 8 games: won 1, lost 0, timeouts ahead 3, behind 4; income at 20 min x1.09 ours/theirs
- **Verdict:** 1-0, 7 undecided. Planner off: energy at 20 min 6,281 vs 4,705, metal 321 vs 278, fusions 2 vs 1, advanced solars 24 vs 23, no cloaked extractors, nano turrets 12-61 (release 20-48), towers 12-49. The planner is the drag; the shared pricing with today's fixes out-builds the release.
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+5092ee250eb5` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-142454-plannoff
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-142454-plannoff\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-41888 --per-side 1 --replay --handicap 50 --sides Armada,Armada --ai-option apex_planner=0`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | W | 24.99 | x1.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x2.59 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.47 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x1.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.80 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.95 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | l | 25.0 | x0.52 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-142454-plannoff/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.20 | 2.59 | - | ok |
| t2->4th moho (min) | 4.79 | 5.88 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.46 | 0.34 | 0.00 | worse, within noise (59% of resamples) |
| -income at T2 start | -41.95 | -78.70 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 2.31 | 4.27 | 1.50 | ok, short of aim |
| near-done /10k built | 0.17 | 0.20 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.75 | 1.25 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 38.73 | 86.94 | 0.00 | ok, short of aim |
| oldest plant order min | 1.81 | 1.62 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.31 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.00 | 1.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.21 | 0.28 | - | ok |
| outlying extractors with no turret | 0.23 | 0.32 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.08 | 0.11 | - | ok |
| second advanced plant framed before the first stood | 1.00 | 0.62 | 0.00 | FAIL (worse than release, 98% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.25 | 0.00 | ok |
| ground guns at home by minute 5 | 1.12 | 1.12 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 0.62 | 1.25 | 0.00 | ok, short of aim |
| economy metal with no gun reaching it | 0.12 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.55 | 0.62 | - | ok |
| raider repeat kills /10min | 10.31 | 15.10 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -16.25 | -17.34 | - | ok |
| their army / ours, 8-12 min | 0.52 | 0.38 | - | ok |
| lost per killed | 0.93 | 2.12 | - | ok |
| reclaimed / killed (neg) | -0.13 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.45 | - | ok |
| army joins fights late | 0.27 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.35 | 13.33 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.00 | 2.53 | 0.00 | worse, within noise (75% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.89 | - | ok |
| buildings killed unanswered | 0.15 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.18 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -2037.50 | -3642.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.42 | -10.98 | - | worse, within noise (82% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 12.00 | 12.25 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 5.50 | 6.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 4.00 | 3.38 | - | worse, within noise (61% of resamples) |
| defence under half its target while buildings die | 0.12 | 0.10 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.64 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.00 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.61 | 5.11 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 1.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.72 | 0.66 | - | worse, within noise (58% of resamples) |
| air kills worth less than the plane | 0.70 | 0.66 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -3.00 | - | worse, within noise (64% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.20 | 0.00 | worse, within noise (62% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.24 | 0.28 | 0.00 | ok, short of aim |
| ground given up share | 0.30 | 0.23 | 0.00 | worse, within noise (65% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.57 | -1.28 | - | ok |
| advanced lab copies before the gantry | 3.62 | 3.25 | 0.00 | worse, within noise (52% of resamples) |
| first gantry order minute | 22.74 | 24.00 | - | ok |
| ground cleared then not built on | 0.88 | 0.88 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.71 | - | ok |
| army share (neg) | 0.47 | 0.51 | - | worse, within noise (66% of resamples) |
| share of the game stalled on energy | 0.33 | 0.21 | - | worse, within noise (80% of resamples) |
| share of the first 4 minutes stalled on energy | 0.15 | 0.15 | - | ok |
| share of the game stalled on metal | 0.07 | 0.07 | - | ok |
| -log income at 20 | -5.65 | -5.65 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.00 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.42 | 0.50 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.38 | 0.00 | 0.00 | worse, within noise (50% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 32.03 | 25.30 | - | ok |
| same costly building started again unpaid /10min | 1.56 | 0.42 | 0.00 | FAIL (worse than release, 90% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.74 | -5.62 | - | worse, within noise (58% of resamples) |
| largest unit type, share of army metal | 0.15 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3222.71 | 2521.88 | 0.00 | worse, within noise (64% of resamples) |
| games won or ahead | 0.62 | 0.50 | - | ok |

Contract: **FAIL (4)** over 8 games (8 of our seats, 8 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
