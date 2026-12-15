<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "stallwalk: a hand still walking is priced by the walk left and the build, not read as a stopped frame", "games": 8, "W": 0, "L": 2, "w": 2, "l": 4, "inc20": 0.75, "verdict": "0-2, 6 undecided. Extractor trips dropped by minute 5: 3.0 -> 1.25 per game (release 0.38); extractors started by minute 5: 7.2 -> 8.6 (release 10.5); short of the opponent at 5: 4.75 -> 2.75. Metal at 20 min x0.79, energy x0.72. Exposed a loop: the stall rule freed the commander from help on a generator frame every 4 s (56 interrupts by minute 5)."} -->
# stallwalk: a hand still walking is priced by the walk left and the build, not read as a stopped frame

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14 watch of the opening: extractor trips cancelled half-way; the energy-stall rule pulled the commander off fresh extractor walks
- **Result:** 8 games: won 0, lost 2, timeouts ahead 2, behind 4; income at 20 min x0.75 ours/theirs
- **Verdict:** 0-2, 6 undecided. Extractor trips dropped by minute 5: 3.0 -> 1.25 per game (release 0.38); extractors started by minute 5: 7.2 -> 8.6 (release 10.5); short of the opponent at 5: 4.75 -> 2.75. Metal at 20 min x0.79, energy x0.72. Exposed a loop: the stall rule freed the commander from help on a generator frame every 4 s (56 interrupts by minute 5).
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+7582468ed14a` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-180914-stallwalk
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-180914-stallwalk\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-13584 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x1.65 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | l | 25.0 | x1.53 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.34 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.89 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 22.28 | x0.25 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | w | 25.0 | x1.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 17.84 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+7582468ed14a | `tournaments/20261214-180914-stallwalk/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.11 | 2.46 | - | worse, within noise (61% of resamples) |
| t2->4th moho (min) | 6.44 | 4.63 | 3.00 | worse, within noise (82% of resamples) |
| lab-job leaves/job | 0.50 | 0.45 | 0.00 | ok, short of aim |
| -income at T2 start | -43.98 | -81.63 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 3.26 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.33 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.75 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 116.45 | 32.29 | 0.00 | ok, short of aim |
| oldest plant order min | 2.38 | 1.80 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| mex lost to ticks by 10 min | 2.62 | 2.38 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.63 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.77 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.12 | 0.14 | - | ok |
| second advanced plant framed before the first stood | 0.75 | 0.25 | 0.00 | FAIL (worse than release, 99% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 3.00 | 2.25 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 2.75 | 0.12 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor trips dropped by minute 5 | 1.25 | 0.38 | - | ok |
| fusions short of the opponent at minute 20 | 1.00 | 0.29 | 0.00 | worse, within noise (56% of resamples) |
| seconds a fusion takes to build | 125.69 | 130.72 | - | ok |
| economy metal with no gun reaching it | 0.17 | 0.15 | - | ok |
| gun metal guarding less than its cost | 0.29 | 0.52 | - | ok |
| raider repeat kills /10min | 14.92 | 9.21 | 0.00 | FAIL (worse than release, 95% of resamples) |
| their mex killed /10min (neg) | -13.98 | -22.05 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 0.60 | 0.42 | - | ok |
| lost per killed | 1.91 | 1.02 | - | worse, within noise (85% of resamples) |
| reclaimed / killed (neg) | -0.10 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (72% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.40 | - | ok |
| army joins fights late | 0.24 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.88 | 7.35 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.86 | 0.91 | - | ok |
| buildings killed unanswered | 0.16 | 0.26 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.33 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.21 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1427.50 | -3885.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.23 | -10.26 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.12 | 10.25 | 0.00 | FAIL (worse than release, 91% of resamples) |
| share of started buildings dropped | 0.13 | 0.06 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 6.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.00 | 2.38 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.07 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.28 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.60 | 6.05 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.33 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.33 | 0.00 | - | worse, within noise (56% of resamples) |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.54 | 0.52 | - | ok |
| air kills worth less than the plane | 0.50 | 0.64 | - | ok |
| strike wing size at first contact (neg) | -5.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.09 | 0.15 | 0.00 | ok, short of aim |
| ground given up share | 0.28 | 0.22 | 0.00 | worse, within noise (60% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.70 | -1.36 | - | ok |
| advanced lab copies before the gantry | 0.00 | 3.75 | 0.00 | ok |
| first gantry order minute | 24.00 | 22.97 | - | worse, within noise (50% of resamples) |
| ground cleared then not built on | 0.25 | 0.75 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.78 | - | ok |
| army share (neg) | 0.45 | 0.56 | - | FAIL (worse than release, 94% of resamples) |
| share of the game stalled on energy | 0.30 | 0.20 | - | worse, within noise (71% of resamples) |
| share of the first 4 minutes stalled on energy | 0.17 | 0.06 | - | worse, within noise (82% of resamples) |
| share of the game stalled on metal | 0.15 | 0.10 | - | ok |
| -log income at 20 | -5.74 | -5.97 | - | worse, within noise (56% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.33 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.68 | 27.16 | - | ok |
| same costly building started again unpaid /10min | 0.76 | 0.69 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.08 | -2.37 | - | ok |
| largest unit type, share of army metal | 0.18 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3745.74 | 2454.17 | 0.00 | FAIL (worse than release, 95% of resamples) |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 8 games (8 of our seats, 8 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
