<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "Queue wait priced as time for every row; Pawns allowed as escorts (aaqueue)", "games": 8, "W": 0, "L": 3, "w": 2, "l": 3, "inc20": 0.3, "verdict": "pending read"} -->
# Queue wait priced as time for every row; Pawns allowed as escorts (aaqueue)

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** His 12-14 watch: ten bomber passes before any anti-air; Pawns never escorted
- **Result:** 8 games: won 0, lost 3, timeouts ahead 2, behind 3; income at 20 min x0.30 ours/theirs
- **Verdict:** pending read
- **Game build tested:** test-32189-2da8472 (8 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `7f1d6f0942+d68a5dcf0d99` (8 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** tournaments\20261214-223103-aaqueue
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --seed 8911 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-223103-aaqueue\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-34336 --per-side 1 --replay --handicap 50 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.75 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.73 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x0.98 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | L | 22.99 | x0.03 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | w | 25.0 | x1.41 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | L | 23.2 | x0.21 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.78 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 22.71 | x0.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+d68a5dcf0d99 | `tournaments/20261214-223103-aaqueue/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.56 | 4.01 | - | ok |
| t2->4th moho (min) | 6.31 | 5.69 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.38 | 0.00 | FAIL (worse than release, 99% of resamples) |
| -income at T2 start | -35.20 | -104.08 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 4.23 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.36 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.75 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 272.83 | 23.96 | 0.00 | ok, short of aim |
| oldest plant order min | 2.79 | 2.45 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.25 | 0.06 | - | worse, within noise (78% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.50 | 1.00 | 0.00 | worse, within noise (85% of resamples) |
| extractors with no turret reaching them | 0.64 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.88 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.09 | 0.11 | - | ok |
| second advanced plant framed before the first stood | 0.75 | 0.50 | 0.00 | worse, within noise (83% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 2.50 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 251.88 | 34.38 | - | FAIL (worse than release, 99% of resamples) |
| radars and ground guns standing by minute 2 | 1.50 | 0.88 | 0.00 | worse, within noise (64% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -495.00 | -576.25 | - | worse, within noise (56% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 4.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.75 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.12 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| plants of ours sent for reclaim | 1.62 | 0.38 | - | FAIL (worse than release, 91% of resamples) |
| constructors owed an escort that hold one (neg) | -0.32 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.38 | 0.12 | 0.00 | FAIL (worse than release, 96% of resamples) |
| seconds a fusion takes to build | 134.57 | 120.67 | - | ok |
| economy metal with no gun reaching it | 0.19 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.30 | 0.68 | - | ok |
| raider repeat kills /10min | 17.55 | 7.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -11.42 | -24.78 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.48 | 0.30 | - | ok |
| lost per killed | 2.03 | 0.88 | - | FAIL (worse than release, 96% of resamples) |
| reclaimed / killed (neg) | -0.14 | -0.09 | - | ok |
| bare-hands minutes | 0.75 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.00 | -4.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.51 | 0.34 | - | worse, within noise (82% of resamples) |
| army joins fights late | 0.30 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.29 | 5.42 | - | worse, within noise (60% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.30 | 2.85 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.82 | 0.94 | - | ok |
| buildings killed unanswered | 0.20 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.35 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1280.00 | -6332.50 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.41 | -11.48 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.75 | 9.12 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of started buildings dropped | 0.18 | 0.05 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 8.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.38 | 3.25 | - | ok |
| defence under half its target while buildings die | 0.44 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.09 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.65 | 6.23 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | - | 1.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 1.00 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | - | 0.60 | - | n/a |
| strike wing size at first contact (neg) | - | -2.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.07 | 0.00 | worse, within noise (61% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.25 | 0.00 | ok |
| ground given up share | 0.35 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.58 | -1.27 | - | ok |
| advanced lab copies before the gantry | 0.00 | 3.38 | 0.00 | ok |
| first gantry order minute | 24.00 | 23.89 | - | ok |
| ground cleared then not built on | 0.50 | 0.62 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.77 | - | ok |
| army share (neg) | 0.48 | 0.54 | - | worse, within noise (63% of resamples) |
| share of the game stalled on energy | 0.46 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.45 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.26 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.44 | -5.78 | - | FAIL (worse than release, 92% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 1.75 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.67 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.43 | 29.11 | - | ok |
| same costly building started again unpaid /10min | 0.85 | 0.62 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.31 | -6.54 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2713.12 | 2402.50 | 0.00 | worse, within noise (78% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 8 games (8 of our seats, 8 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
