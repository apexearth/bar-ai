<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "a framed plant draws its line only after it stands (reverted)", "games": 24, "W": 1, "L": 8, "w": 2, "l": 12, "inc20": 0.38, "verdict": "Reverted, worse on both maps. Red Comet 0.51 -> 0.18 (se 0.09), income@20 +0.38 -> -1.16 log2, extractors at min 4 5.3 -> 3.4; Carrot 0.33 -> 0.22, extractors at min 4 5.5 -> 6.3 but frames left 15.5 -> 19.9 and jobs dropped 0.17 -> 0.24. Advanced labs failed as often (Red Comet 20 of 30, Carrot armavp 31 of 39). Discounting the first lab's draw in the opening read energy as free and cost the opening its solars. Of left advanced labs in the feed games, 20 of 38 finished anyway; the failures are mostly a hand that frames the lab and leaves it at 0% with nobody else sent."} -->
# a framed plant draws its line only after it stands (reverted)

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** The plan's best ETA jumped 160 -> 500-900 s the round an advanced lab was framed: LineDrainE counted every framed plant's dearest-product draw (375 E/s for armalab) from the moment of framing. ComDrawShare weighted that draw by the share of the plan's horizon left after the frame finishes. 12 Red Comet +0 vs v0.5.23 and 12 Carrot +0 vs v0.5.28 against the plant-feed build (880766ca).
- **Result:** 24 games: won 1, lost 8, timeouts ahead 2, behind 12; income at 20 min x0.38 ours/theirs
- **Verdict:** Reverted, worse on both maps. Red Comet 0.51 -> 0.18 (se 0.09), income@20 +0.38 -> -1.16 log2, extractors at min 4 5.3 -> 3.4; Carrot 0.33 -> 0.22, extractors at min 4 5.5 -> 6.3 but frames left 15.5 -> 19.9 and jobs dropped 0.17 -> 0.24. Advanced labs failed as often (Red Comet 20 of 30, Carrot armavp 31 of 39). Discounting the first lab's draw in the opening read energy as free and cost the opening its solars. Of left advanced labs in the feed games, 20 of 38 finished anyway; the failures are mostly a hand that frames the lab and leaves it at 0% with nobody else sent.
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexnano-lane-nano-standard = `ab0cf239a0+89e733d301cd` (12 games); Apexplant-lane-plant-standard = `ab0cf239a0+89e733d301cd` (12 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9301 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9301 | 0 | l | 30.0 | x0.65 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-224012-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 1 | Red Comet Remake 1.8 | Armada | 9301 | 1 | L | 29.42 | x0.63 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-224243-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9302 | 0 | L | 28.94 | x0.36 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-224517-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 3 | Red Comet Remake 1.8 | Armada | 9302 | 1 | L | 26.14 | x0.10 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-224733-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 4 | Red Comet Remake 1.8 | Armada | 9303 | 0 | L | 22.45 | x0.07 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-224939-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 5 | Red Comet Remake 1.8 | Armada | 9303 | 1 | L | 23.68 | x0.13 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-225135-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 6 | Red Comet Remake 1.8 | Armada | 9304 | 0 | L | 28.6 | x0.24 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-225330-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 7 | Red Comet Remake 1.8 | Armada | 9304 | 1 | l | 30.0 | x0.87 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-225556-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 8 | Red Comet Remake 1.8 | Armada | 9305 | 0 | W | 27.75 | x2.83 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-225831-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 9 | Red Comet Remake 1.8 | Armada | 9305 | 1 | l | 30.0 | x1.28 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-230051-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 10 | Red Comet Remake 1.8 | Armada | 9306 | 0 | l | 30.0 | x0.54 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-230314-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 11 | Red Comet Remake 1.8 | Armada | 9306 | 1 | L | 23.2 | x0.10 | ab0cf239a0+89e733d301cd, d3bfae73d3+48ed861f3b3c | `matches/20261215-230548-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 12 | Carrot Mountains v2.0 | Armada | 9311 | 0 | - | 25.0 | x0.02 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-224013-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 13 | Carrot Mountains v2.0 | Armada | 9311 | 1 | l | 25.0 | x0.61 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-224253-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 14 | Carrot Mountains v2.0 | Armada | 9312 | 0 | w | 25.0 | x1.40 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-224609-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Armada | 9312 | 1 | l | 25.0 | x0.21 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-224859-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 16 | Carrot Mountains v2.0 | Armada | 9313 | 0 | w | 25.0 | x1.75 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-225139-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | 9313 | 1 | l | 25.0 | x0.49 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-225451-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 18 | Carrot Mountains v2.0 | Armada | 9314 | 0 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-225756-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 19 | Carrot Mountains v2.0 | Armada | 9314 | 1 | l | 25.0 | x0.59 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-230106-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 20 | Carrot Mountains v2.0 | Armada | 9315 | 0 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-230411-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 21 | Carrot Mountains v2.0 | Armada | 9315 | 1 | L | 23.17 | x0.11 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-230711-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 22 | Carrot Mountains v2.0 | Armada | 9316 | 0 | l | 25.0 | x0.53 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-230938-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 23 | Carrot Mountains v2.0 | Armada | 9316 | 1 | l | 25.0 | x0.30 | 3808f5663a+9d4856ba76ea, ab0cf239a0+89e733d301cd | `matches/20261215-231228-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.12 | 3.15 | - | worse, within noise (76% of resamples) |
| t2->4th moho (min) | 6.82 | 7.07 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.64 | 0.39 | 0.00 | worse, within noise (67% of resamples) |
| -income at T2 start | -30.35 | -40.37 | - | worse, within noise (67% of resamples) |
| adv plant frame x | - | 1.82 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.55 | 0.00 | ok |
| lone t2 con minutes | 0.94 | 0.18 | 0.00 | ok, short of aim |
| base lost /covered min | 113.00 | 23.33 | 0.00 | ok, short of aim |
| oldest plant order min | 2.75 | 2.52 | - | ok |
| no t2 by minute 20 | 0.38 | 0.08 | - | FAIL (worse than release, 93% of resamples) |
| frozen minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.42 | 0.69 | - | ok |
| com lost on their half | 0.04 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.88 | 1.83 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.57 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.74 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.10 | 0.04 | - | worse, within noise (72% of resamples) |
| second advanced plant framed before the first stood | 0.43 | 0.17 | 0.00 | worse, within noise (85% of resamples) |
| no anti-air standing when enemy air came | 0.13 | 0.18 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.21 | 2.58 | - | ok |
| metal in ground guns at home by minute 5 | 111.46 | 241.46 | - | ok |
| radars and ground guns standing by minute 2 | 0.38 | 1.12 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -447.50 | -533.75 | - | worse, within noise (73% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 4.08 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.33 | - | worse, within noise (69% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.19 | 0.05 | 0.00 | worse, within noise (74% of resamples) |
| plants of ours sent for reclaim | 0.12 | 0.17 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.25 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 135.64 | 164.62 | - | ok |
| economy metal with no gun reaching it | 0.30 | 0.21 | - | ok |
| gun metal guarding less than its cost | 0.38 | 0.56 | - | ok |
| raider repeat kills /10min | 15.87 | 6.79 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.08 | -16.96 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.59 | 0.81 | - | ok |
| lost per killed | 3.17 | 0.84 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.18 | - | ok |
| bare-hands minutes | 0.83 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.37 | - | worse, within noise (57% of resamples) |
| army joins fights late | 0.22 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.11 | 8.99 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.81 | 2.63 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.87 | - | ok |
| buildings killed unanswered | 0.16 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.27 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.07 | - | ok |
| minutes without a land lab | 0.22 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.17 | 7.79 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.83 | -8.79 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1640.00 | -1300.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.84 | -10.13 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.00 | 9.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.22 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 2.08 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.29 | 1.75 | - | worse, within noise (54% of resamples) |
| defence under half its target while buildings die | 0.45 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.78 | 0.32 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.41 | 0.32 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.53 | 7.91 | 0.00 | worse, within noise (87% of resamples) |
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
| air metal lost, share of air trade | 0.69 | 0.56 | - | worse, within noise (83% of resamples) |
| air kills worth less than the plane | 0.79 | 0.67 | - | worse, within noise (85% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.44 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.18 | 0.24 | 0.00 | ok, short of aim |
| ground given up share | 0.30 | 0.23 | 0.00 | worse, within noise (76% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.26 | -1.21 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.67 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.42 | 0.17 | 0.00 | worse, within noise (44% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.70 | - | ok |
| army share (neg) | 0.45 | 0.37 | - | ok |
| share of the game stalled on energy | 0.47 | 0.35 | - | FAIL (worse than release, 95% of resamples) |
| share of the first 4 minutes stalled on energy | 0.30 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.38 | 0.29 | - | worse, within noise (81% of resamples) |
| -log income at 20 | -3.73 | -4.68 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.86 | 5.00 | - | ok |
| heaviest units standing idle, longest min | - | 0.17 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.89 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.12 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | 0.62 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.13 | 43.33 | - | ok |
| same costly building started again unpaid /10min | 0.71 | 1.33 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.69 | -4.82 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.18 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 829.35 | 781.82 | 0.00 | ok, short of aim |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 24 games (24 of our seats, 24 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
