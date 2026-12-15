<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "the job a hand leaves for draws on the same income (reverted)", "games": 18, "W": 2, "L": 5, "w": 5, "l": 6, "inc20": 0.63, "verdict": "Reverted. Leaves 77 -> 65 a game and same-def leaves roughly halved, but Red Comet got worse on every measure: score 0.51 -> 0.38, log2 income@20 +0.38 -> +0.04, extractors at minute 4 5.3 -> 4.7, jobs dropped 0.21 -> 0.31, frames left to decay 9.9 -> 14.3. Carrot 0.33 -> 0.34, income@20 -1.11 -> -0.33, dropped 0.17 -> 0.14."} -->
# the job a hand leaves for draws on the same income (reverted)

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** Leaves with staying priced at zero while lathing were 27% of all leaves: income-bound, leaving read as no later for the frame. PnStay now charged the job left for as drawing on the same income (its bill, up to the frame's, over metal income; its energy draw off the off-case energy share). 12 Red Comet +0 vs v0.5.23, 6 Carrot +0 vs v0.5.28, against the plant-feed build (880766ca).
- **Result:** 18 games: won 2, lost 5, timeouts ahead 5, behind 6; income at 20 min x0.63 ours/theirs
- **Verdict:** Reverted. Leaves 77 -> 65 a game and same-def leaves roughly halved, but Red Comet got worse on every measure: score 0.51 -> 0.38, log2 income@20 +0.38 -> +0.04, extractors at minute 4 5.3 -> 4.7, jobs dropped 0.21 -> 0.31, frames left to decay 9.9 -> 14.3. Carrot 0.33 -> 0.34, income@20 -1.11 -> -0.33, dropped 0.17 -> 0.14.
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `0bce3c3ecd+d5ec8f30ad82` (10 games); Apexplant-lane-plant-standard = `0bce3c3ecd+d5ec8f30ad82` (8 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9101 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9101 | 0 | W | 19.45 | - | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-212525-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 1 | Carrot Mountains v2.0 | Armada | 9111 | 0 | l | 25.0 | x0.34 | 0bce3c3ecd+d5ec8f30ad82, 3808f5663a+9d4856ba76ea | `matches/20261215-212526-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9101 | 1 | w | 30.0 | x0.93 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-212709-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 3 | Carrot Mountains v2.0 | Armada | 9111 | 1 | l | 25.0 | x1.14 | 0bce3c3ecd+d5ec8f30ad82, 3808f5663a+9d4856ba76ea | `matches/20261215-212827-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 4 | Red Comet Remake 1.8 | Armada | 9102 | 0 | w | 30.0 | x1.85 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-213000-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 5 | Carrot Mountains v2.0 | Armada | 9112 | 0 | w | 25.0 | x1.04 | 0bce3c3ecd+d5ec8f30ad82, 3808f5663a+9d4856ba76ea | `matches/20261215-213138-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Armada | 9102 | 1 | l | 30.0 | x0.51 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-213237-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 7 | Red Comet Remake 1.8 | Armada | 9103 | 0 | L | 23.47 | x0.21 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-213520-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 8 | Carrot Mountains v2.0 | Armada | 9112 | 1 | w | 25.0 | x1.06 | 0bce3c3ecd+d5ec8f30ad82, 3808f5663a+9d4856ba76ea | `matches/20261215-213515-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 9 | Red Comet Remake 1.8 | Armada | 9103 | 1 | L | 14.46 | - | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-213717-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 10 | Carrot Mountains v2.0 | Armada | 9113 | 0 | l | 25.0 | x0.59 | 0bce3c3ecd+d5ec8f30ad82, 3808f5663a+9d4856ba76ea | `matches/20261215-213823-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Armada | 9113 | 1 | l | 25.0 | x0.44 | 0bce3c3ecd+d5ec8f30ad82, 3808f5663a+9d4856ba76ea | `matches/20261215-214120-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 12 | Red Comet Remake 1.8 | Armada | 9106 | 0 | W | 14.85 | - | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-214456-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 13 | Red Comet Remake 1.8 | Armada | 9104 | 0 | L | 22.97 | x0.15 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-214456-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 14 | Red Comet Remake 1.8 | Armada | 9106 | 1 | w | 30.0 | x2.25 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-214616-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 15 | Red Comet Remake 1.8 | Armada | 9104 | 1 | l | 30.0 | x1.58 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-214648-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 16 | Red Comet Remake 1.8 | Armada | 9105 | 0 | L | 22.63 | x0.12 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-214921-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 17 | Red Comet Remake 1.8 | Armada | 9105 | 1 | L | 29.5 | x0.67 | 0bce3c3ecd+d5ec8f30ad82, d3bfae73d3+48ed861f3b3c | `matches/20261215-215115-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.64 | 3.46 | - | ok |
| t2->4th moho (min) | 5.98 | 6.23 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.46 | 0.33 | 0.00 | worse, within noise (57% of resamples) |
| -income at T2 start | -27.13 | -27.61 | - | ok |
| adv plant frame x | 7.72 | 1.73 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.17 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.35 | 0.00 | ok |
| lone t2 con minutes | 0.46 | 0.35 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 27.50 | 0.00 | ok |
| oldest plant order min | 3.06 | 2.55 | - | ok |
| no t2 by minute 20 | 0.27 | 0.00 | - | FAIL (worse than release, 93% of resamples) |
| frozen minutes | 0.11 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.58 | 1.11 | - | ok |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| mex lost to ticks by 10 min | 1.56 | 0.72 | 0.00 | worse, within noise (72% of resamples) |
| extractors with no turret reaching them | 0.50 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.70 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.03 | - | ok |
| second advanced plant framed before the first stood | 0.24 | 0.06 | 0.00 | worse, within noise (82% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.29 | 0.00 | ok |
| ground guns at home by minute 5 | 0.83 | 2.39 | - | ok |
| metal in ground guns at home by minute 5 | 70.83 | 246.11 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -400.00 | -523.89 | - | worse, within noise (80% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.22 | 0.28 | 0.00 | FAIL (worse than release, 91% of resamples) |
| extractor trips dropped by minute 5 | 2.22 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.08 | 0.05 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.50 | 0.00 | - | worse, within noise (86% of resamples) |
| constructors owed an escort that hold one (neg) | -0.40 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.75 | 0.06 | 0.00 | worse, within noise (79% of resamples) |
| seconds a fusion takes to build | 148.19 | 248.57 | - | ok |
| economy metal with no gun reaching it | 0.25 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.46 | 0.51 | - | ok |
| raider repeat kills /10min | 11.92 | 7.01 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -9.31 | -13.62 | - | FAIL (worse than release, 93% of resamples) |
| their army / ours, 8-12 min | 0.44 | 1.31 | - | ok |
| lost per killed | 2.11 | 1.44 | - | worse, within noise (85% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.13 | - | ok |
| bare-hands minutes | 0.11 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.39 | 0.39 | - | ok |
| army joins fights late | 0.25 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.08 | 8.93 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.46 | 2.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.80 | - | ok |
| buildings killed unanswered | 0.11 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.07 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 6.94 | 6.78 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.89 | -6.83 | - | FAIL (worse than release, 98% of resamples) |
| army when the advanced lab starts (neg) | -1790.00 | -790.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.10 | -7.73 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.00 | 9.78 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.25 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.89 | 1.56 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.06 | 1.53 | - | worse, within noise (57% of resamples) |
| defence under half its target while buildings die | 0.38 | 0.21 | 0.00 | worse, within noise (84% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.94 | 0.48 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.54 | 0.40 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.90 | 5.83 | 0.00 | FAIL (worse than release, 93% of resamples) |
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
| air metal lost, share of air trade | 0.59 | 0.66 | - | ok |
| air kills worth less than the plane | 0.54 | 0.60 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.31 | 0.21 | 0.00 | worse, within noise (76% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.24 | 0.24 | 0.00 | ok, short of aim |
| ground given up share | 0.26 | 0.20 | 0.00 | worse, within noise (64% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.45 | -1.12 | - | ok |
| advanced lab copies before the gantry | 0.12 | 0.88 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.22 | 0.06 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.67 | - | ok |
| army share (neg) | 0.43 | 0.39 | - | ok |
| share of the game stalled on energy | 0.46 | 0.47 | - | ok |
| share of the first 4 minutes stalled on energy | 0.29 | 0.21 | - | worse, within noise (78% of resamples) |
| share of the game stalled on metal | 0.37 | 0.37 | - | ok |
| -log income at 20 | -4.18 | -4.28 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 9.36 | 4.00 | - | FAIL (worse than release, 95% of resamples) |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.25 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.11 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.11 | 0.89 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.55 | 54.31 | - | ok |
| same costly building started again unpaid /10min | 0.54 | 1.44 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.04 | -4.23 | - | ok |
| largest unit type, share of army metal | 0.20 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 827.27 | 535.49 | 0.00 | worse, within noise (53% of resamples) |
| games won or ahead | 0.28 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (15)** over 18 games (18 of our seats, 18 release seats); 36 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
