<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "confirmation: a plant costs the generators its line will draw on", "games": 12, "W": 1, "L": 3, "w": 3, "l": 5, "inc20": 0.38, "verdict": "Holds on Red Comet, mixed on Carrot. All 12 per map vs HEAD's 12: Red Comet score 0.27 -> 0.51 (se 0.14), log2 income@20 -0.98 -> +0.38, extractors at minute 4 3.9 -> 5.3, jobs dropped 0.24 -> 0.21; Carrot score 0.20 -> 0.33 (se 0.06), jobs dropped 0.27 -> 0.17, but income@20 -0.72 -> -1.11 and extractors at minute 4 6.3 -> 5.5."} -->
# confirmation: a plant costs the generators its line will draw on

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** Six more games per map of 880766ca on lane-plant, to firm up the 6-game result before building on it.
- **Result:** 12 games: won 1, lost 3, timeouts ahead 3, behind 5; income at 20 min x0.38 ours/theirs
- **Verdict:** Holds on Red Comet, mixed on Carrot. All 12 per map vs HEAD's 12: Red Comet score 0.27 -> 0.51 (se 0.14), log2 income@20 -0.98 -> +0.38, extractors at minute 4 3.9 -> 5.3, jobs dropped 0.24 -> 0.21; Carrot score 0.20 -> 0.33 (se 0.06), jobs dropped 0.27 -> 0.17, but income@20 -0.72 -> -1.11 and extractors at minute 4 6.3 -> 5.5.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (6 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexplant-lane-plant-standard = `3a4eda4338+71e1fe390608` (12 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9004 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9004 | 0 | L | 24.43 | x0.08 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-204728-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 1 | Red Comet Remake 1.8 | Armada | 9004 | 1 | L | 14.63 | - | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-204959-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9005 | 0 | l | 30.0 | x0.15 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-205135-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 3 | Red Comet Remake 1.8 | Armada | 9005 | 1 | w | 30.0 | x1.25 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-205434-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 4 | Red Comet Remake 1.8 | Armada | 9006 | 0 | L | 21.96 | x0.09 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-205728-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 5 | Red Comet Remake 1.8 | Armada | 9006 | 1 | W | 25.45 | x4.03 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-205937-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 6 | Carrot Mountains v2.0 | Armada | 9014 | 0 | w | 25.0 | x1.80 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-210207-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Armada | 9014 | 1 | l | 25.0 | x0.02 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-210615-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 8 | Carrot Mountains v2.0 | Armada | 9015 | 0 | w | 25.0 | x0.83 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-210905-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Carrot Mountains v2.0 | Armada | 9015 | 1 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-211213-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 10 | Carrot Mountains v2.0 | Armada | 9016 | 0 | l | 25.0 | x0.90 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-211517-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Armada | 9016 | 1 | l | 25.0 | x0.28 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-211816-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.25 | 3.20 | - | worse, within noise (60% of resamples) |
| t2->4th moho (min) | 5.83 | 5.71 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.39 | 0.00 | worse, within noise (79% of resamples) |
| -income at T2 start | -26.86 | -37.79 | - | FAIL (worse than release, 90% of resamples) |
| adv plant frame x | - | 1.39 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.35 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 114.00 | 22.22 | 0.00 | ok, short of aim |
| oldest plant order min | 2.65 | 2.17 | - | ok |
| no t2 by minute 20 | 0.18 | 0.00 | - | worse, within noise (63% of resamples) |
| frozen minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.29 | 1.25 | - | ok |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| mex lost to ticks by 10 min | 2.00 | 2.58 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.55 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.82 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.04 | - | ok |
| second advanced plant framed before the first stood | 0.55 | 0.08 | 0.00 | FAIL (worse than release, 98% of resamples) |
| no anti-air standing when enemy air came | 0.08 | 0.17 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.25 | 2.08 | - | ok |
| metal in ground guns at home by minute 5 | 123.75 | 185.83 | - | ok |
| radars and ground guns standing by minute 2 | 0.08 | 1.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -363.33 | -501.25 | - | FAIL (worse than release, 90% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.83 | 0.50 | 0.00 | FAIL (worse than release, 91% of resamples) |
| extractor trips dropped by minute 5 | 2.17 | 0.17 | - | worse, within noise (80% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.17 | 0.06 | 0.00 | worse, within noise (54% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.00 | - | worse, within noise (55% of resamples) |
| constructors owed an escort that hold one (neg) | -0.49 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.82 | 0.27 | 0.00 | worse, within noise (49% of resamples) |
| seconds a fusion takes to build | 211.42 | 176.80 | - | worse, within noise (52% of resamples) |
| economy metal with no gun reaching it | 0.30 | 0.22 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.59 | - | ok |
| raider repeat kills /10min | 11.31 | 5.91 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.77 | -15.83 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.69 | 0.88 | - | ok |
| lost per killed | 2.55 | 1.27 | - | FAIL (worse than release, 96% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.12 | - | ok |
| bare-hands minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (68% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.39 | 0.46 | - | ok |
| army joins fights late | 0.27 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.35 | 9.07 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.82 | 2.10 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.78 | 0.91 | - | ok |
| buildings killed unanswered | 0.18 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.42 | 8.33 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.33 | -7.67 | - | FAIL (worse than release, 98% of resamples) |
| army when the advanced lab starts (neg) | -1720.00 | -1170.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.63 | -10.48 | - | worse, within noise (52% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.33 | 10.83 | 0.00 | worse, within noise (84% of resamples) |
| share of started buildings dropped | 0.21 | 0.09 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 2.33 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.45 | 1.67 | - | worse, within noise (86% of resamples) |
| defence under half its target while buildings die | 0.39 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.74 | 0.18 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.37 | 0.17 | 0.00 | worse, within noise (66% of resamples) |
| runs turned back | 0.00 | 0.08 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.97 | 5.44 | 0.00 | FAIL (worse than release, 94% of resamples) |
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
| air metal lost, share of air trade | 0.74 | 0.70 | - | ok |
| air kills worth less than the plane | 0.80 | 0.61 | - | FAIL (worse than release, 91% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.13 | 0.00 | worse, within noise (88% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.41 | 0.00 | ok, short of aim |
| ground given up share | 0.31 | 0.20 | 0.00 | worse, within noise (86% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.33 | -1.12 | - | ok |
| advanced lab copies before the gantry | 0.00 | 1.27 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.08 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.72 | - | ok |
| army share (neg) | 0.43 | 0.41 | - | ok |
| share of the game stalled on energy | 0.47 | 0.34 | - | worse, within noise (84% of resamples) |
| share of the first 4 minutes stalled on energy | 0.25 | 0.13 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on metal | 0.37 | 0.26 | - | worse, within noise (77% of resamples) |
| -log income at 20 | -4.02 | -5.20 | - | FAIL (worse than release, 94% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 4.00 | 7.07 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.08 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.17 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.42 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.58 | 41.39 | - | ok |
| same costly building started again unpaid /10min | 0.45 | 0.95 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.92 | -4.20 | - | worse, within noise (72% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 772.02 | 1031.25 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 12 games (12 of our seats, 12 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
