<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "one ETA target per planner round (reverted)", "games": 24, "W": 3, "L": 6, "w": 1, "l": 14, "inc20": 0.38, "verdict": "Reverted on score. Advanced labs stopped failing after leaves (Red Comet armalab 9 done 2 failed, 1 after a leave; feed had 34 of 44 failures after a leave), frames left on Red Comet 6.9 vs release 6.8. But Red Comet 0.51 -> 0.26 (se 0.13), income@20 +0.38 -> -0.90; Carrot 0.33 -> 0.26, extractors at min 4 6.7 vs release 9.8. Found meanwhile: 1,400 extractor orders in 12 Red Comet games were dropped a median 2 s after being given (ExpandFarHold lets a walker go when its road risk reads any higher than the first reading) and re-sent to the same spot; to retry after that is fixed."} -->
# one ETA target per planner round (reverted)

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** A started project was priced with its own energy draw handed back, which unlocked metal and moved its ETA target out: an advanced lab read 640-900 s to a far line against rivals' 200-360 s to a near one, its worth fell from best to a third the round after it was framed, and its hand left. The round's snapshot now fixes one target (gSnTarget) that every project is measured to. 12 Red Comet +0 vs v0.5.23, 12 Carrot +0 vs v0.5.28, against the plant-feed build (880766ca).
- **Result:** 24 games: won 3, lost 6, timeouts ahead 1, behind 14; income at 20 min x0.38 ours/theirs
- **Verdict:** Reverted on score. Advanced labs stopped failing after leaves (Red Comet armalab 9 done 2 failed, 1 after a leave; feed had 34 of 44 failures after a leave), frames left on Red Comet 6.9 vs release 6.8. But Red Comet 0.51 -> 0.26 (se 0.13), income@20 +0.38 -> -0.90; Carrot 0.33 -> 0.26, extractors at min 4 6.7 vs release 9.8. Found meanwhile: 1,400 extractor orders in 12 Red Comet games were dropped a median 2 s after being given (ExpandFarHold lets a walker go when its road risk reads any higher than the first reading) and re-sent to the same spot; to retry after that is fixed.
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexnano-lane-nano-standard = `8d16a3c437+86b9a601ff64` (12 games); Apexplant-lane-plant-standard = `8d16a3c437+86b9a601ff64` (12 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9401 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9401 | 0 | l | 30.0 | x0.50 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-234246-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 1 | Carrot Mountains v2.0 | Armada | 9411 | 0 | l | 25.0 | x0.80 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261215-234247-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9401 | 1 | L | 17.41 | - | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-234519-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 3 | Red Comet Remake 1.8 | Armada | 9402 | 0 | W | 16.92 | - | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-234647-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 4 | Carrot Mountains v2.0 | Armada | 9411 | 1 | l | 25.0 | x0.45 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261215-234545-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 5 | Red Comet Remake 1.8 | Armada | 9402 | 1 | L | 27.48 | x0.38 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-234812-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 6 | Carrot Mountains v2.0 | Armada | 9412 | 0 | w | 25.0 | x1.74 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261215-234839-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | 9403 | 0 | W | 17.86 | - | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-235032-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 8 | Red Comet Remake 1.8 | Armada | 9403 | 1 | L | 21.49 | x0.08 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-235200-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 9 | Carrot Mountains v2.0 | Armada | 9412 | 1 | l | 25.0 | x0.71 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261215-235125-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 10 | Red Comet Remake 1.8 | Armada | 9404 | 0 | W | 28.74 | x0.43 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-235351-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 11 | Carrot Mountains v2.0 | Armada | 9413 | 0 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261215-235419-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 12 | Red Comet Remake 1.8 | Armada | 9404 | 1 | L | 20.71 | x0.04 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-235613-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 13 | Carrot Mountains v2.0 | Armada | 9413 | 1 | l | 25.0 | x0.18 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261215-235719-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 14 | Red Comet Remake 1.8 | Armada | 9405 | 0 | l | 30.0 | x0.60 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261215-235754-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 15 | Red Comet Remake 1.8 | Armada | 9405 | 1 | L | 25.12 | x0.16 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261216-000019-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 16 | Carrot Mountains v2.0 | Armada | 9414 | 0 | l | 25.0 | x0.91 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261216-000012-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 17 | Red Comet Remake 1.8 | Armada | 9406 | 0 | L | 29.87 | x0.50 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261216-000224-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 18 | Carrot Mountains v2.0 | Armada | 9414 | 1 | l | 25.0 | x0.24 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261216-000309-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 19 | Red Comet Remake 1.8 | Armada | 9406 | 1 | l | 30.0 | x0.21 | 8d16a3c437+86b9a601ff64, d3bfae73d3+48ed861f3b3c | `matches/20261216-000453-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 20 | Carrot Mountains v2.0 | Armada | 9415 | 0 | l | 25.0 | x0.22 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261216-000602-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 21 | Carrot Mountains v2.0 | Armada | 9415 | 1 | l | 25.0 | x0.51 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261216-000844-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 22 | Carrot Mountains v2.0 | Armada | 9416 | 0 | l | 25.0 | x0.55 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261216-001114-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 23 | Carrot Mountains v2.0 | Armada | 9416 | 1 | l | 25.0 | x0.65 | 3808f5663a+9d4856ba76ea, 8d16a3c437+86b9a601ff64 | `matches/20261216-001358-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.87 | 2.78 | - | worse, within noise (73% of resamples) |
| t2->4th moho (min) | 8.28 | 7.25 | 3.00 | worse, within noise (59% of resamples) |
| lab-job leaves/job | 1.00 | 0.32 | 0.00 | FAIL (worse than release, 94% of resamples) |
| -income at T2 start | -31.83 | -38.97 | - | FAIL (worse than release, 90% of resamples) |
| adv plant frame x | - | 1.74 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.17 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.67 | 0.00 | ok |
| lone t2 con minutes | 0.42 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | 31.67 | 0.00 | ok, short of aim |
| oldest plant order min | 2.81 | 1.83 | - | ok |
| no t2 by minute 20 | 0.38 | 0.05 | - | FAIL (worse than release, 98% of resamples) |
| frozen minutes | 0.17 | 0.25 | 0.00 | ok, short of aim |
| com minutes on their half | 0.29 | 1.17 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.33 | 2.54 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.54 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.75 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.04 | 0.06 | - | ok |
| second advanced plant framed before the first stood | 0.38 | 0.14 | 0.00 | worse, within noise (90% of resamples) |
| no anti-air standing when enemy air came | 0.14 | 0.30 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.42 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 124.79 | 149.38 | - | ok |
| radars and ground guns standing by minute 2 | 0.46 | 1.12 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -448.33 | -395.21 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.79 | 1.25 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.21 | 0.42 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.09 | 0.13 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.25 | 0.08 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.81 | 0.29 | 0.00 | worse, within noise (53% of resamples) |
| seconds a fusion takes to build | 200.07 | 135.46 | - | FAIL (worse than release, 98% of resamples) |
| economy metal with no gun reaching it | 0.32 | 0.20 | - | worse, within noise (59% of resamples) |
| gun metal guarding less than its cost | 0.41 | 0.53 | - | ok |
| raider repeat kills /10min | 10.23 | 6.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.58 | -11.28 | - | worse, within noise (74% of resamples) |
| their army / ours, 8-12 min | 0.52 | 1.18 | - | ok |
| lost per killed | 2.72 | 0.80 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.27 | -0.17 | - | ok |
| bare-hands minutes | 0.33 | 0.58 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | worse, within noise (79% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.46 | - | ok |
| army joins fights late | 0.27 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.23 | 10.29 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.24 | 3.14 | 0.00 | worse, within noise (75% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.83 | - | ok |
| buildings killed unanswered | 0.13 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.11 | 0.79 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 6.46 | 6.96 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.25 | -6.79 | - | worse, within noise (52% of resamples) |
| army when the advanced lab starts (neg) | -2895.00 | -1800.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.59 | -10.69 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 10.12 | 9.08 | 0.00 | worse, within noise (50% of resamples) |
| share of started buildings dropped | 0.15 | 0.07 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes at 200+ metal income with no gantry | 0.08 | 1.67 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.19 | 1.86 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.25 | 0.00 | ok |
| minutes without a converter | 1.51 | 0.41 | 0.00 | worse, within noise (54% of resamples) |
| wiped bomber runs | 0.39 | 0.32 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.05 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.04 | 0.00 | ok |
| army stuck /10min/1k army | 10.68 | 7.01 | 0.00 | FAIL (worse than release, 98% of resamples) |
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
| nuke volleys that killed nothing | - | 1.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.77 | 0.57 | - | FAIL (worse than release, 97% of resamples) |
| air kills worth less than the plane | 0.87 | 0.61 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.34 | 0.15 | 0.00 | FAIL (worse than release, 98% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.20 | 0.00 | ok, short of aim |
| ground given up share | 0.28 | 0.23 | 0.00 | worse, within noise (55% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.07 | -1.28 | - | worse, within noise (78% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.79 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.38 | 0.21 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.72 | - | ok |
| army share (neg) | 0.50 | 0.42 | - | ok |
| share of the game stalled on energy | 0.33 | 0.34 | - | ok |
| share of the first 4 minutes stalled on energy | 0.28 | 0.14 | - | FAIL (worse than release, 98% of resamples) |
| share of the game stalled on metal | 0.23 | 0.27 | - | ok |
| -log income at 20 | -3.97 | -5.13 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 7.09 | 5.16 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.28 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.17 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.04 | 0.46 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.08 | 36.16 | - | ok |
| same costly building started again unpaid /10min | 0.62 | 0.81 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.30 | -3.62 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1084.02 | 1165.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 24 games (24 of our seats, 24 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
