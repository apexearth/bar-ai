<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "a frame that decays or dies wastes its energy (reverted)", "games": 24, "W": 5, "L": 4, "w": 4, "l": 11, "inc20": 0.58, "verdict": "Reverted: what it aimed at got worse on both maps. Red Comet score 0.51 -> 0.59, income@20 +0.38 -> +0.88 log2, but jobs dropped 0.21 -> 0.27 and frames left 9.9 -> 11.9; Carrot score 0.33 -> 0.17 (se 0.05), jobs dropped 0.17 -> 0.22, frames left 15.5 -> 20.3. Advanced labs still fail (38 of 54): a lone hand leaves them at 0% done, where no energy is in them yet; the cause is the plan's best ETA swinging 160 <-> 900 s round to round as owed energy jumps (8k -> 33k when a big frame starts)."} -->
# a frame that decays or dies wastes its energy (reverted)

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** His 12-15 remark: frames that die are pure wasted energy (the metal comes back). PnStay now added the energy in progress that decays or is given up, at the pool's metal per energy, on the project's own scale. 12 Red Comet +0 vs v0.5.23 and 12 Carrot +0 vs v0.5.28 against the plant-feed build (880766ca).
- **Result:** 24 games: won 5, lost 4, timeouts ahead 4, behind 11; income at 20 min x0.58 ours/theirs
- **Verdict:** Reverted: what it aimed at got worse on both maps. Red Comet score 0.51 -> 0.59, income@20 +0.38 -> +0.88 log2, but jobs dropped 0.21 -> 0.27 and frames left 9.9 -> 11.9; Carrot score 0.33 -> 0.17 (se 0.05), jobs dropped 0.17 -> 0.22, frames left 15.5 -> 20.3. Advanced labs still fail (38 of 54): a lone hand leaves them at 0% done, where no energy is in them yet; the cause is the plan's best ETA swinging 160 <-> 900 s round to round as owed energy jumps (8k -> 33k when a big frame starts).
- **Game build tested:** test-32189-2da8472 (24 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (12 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexnano-lane-nano-standard = `b8b38b79e5+ea3243c6f525` (12 games); Apexplant-lane-plant-standard = `b8b38b79e5+ea3243c6f525` (12 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9201 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9201 | 0 | w | 30.0 | x1.12 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-215814-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 1 | Carrot Mountains v2.0 | Armada | 9211 | 0 | l | 25.0 | x0.29 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-215814-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9201 | 1 | L | 22.21 | x0.07 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-220058-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 3 | Carrot Mountains v2.0 | Armada | 9211 | 1 | l | 25.0 | x0.29 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-220104-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 4 | Red Comet Remake 1.8 | Armada | 9202 | 0 | W | 19.1 | - | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-220252-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 5 | Red Comet Remake 1.8 | Armada | 9202 | 1 | L | 22.99 | x0.10 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-220429-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 6 | Carrot Mountains v2.0 | Armada | 9212 | 0 | l | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-220421-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | 9203 | 0 | w | 30.0 | x2.08 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-220634-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 8 | Carrot Mountains v2.0 | Armada | 9212 | 1 | l | 25.0 | x0.59 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-220705-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 9 | Red Comet Remake 1.8 | Armada | 9203 | 1 | W | 22.83 | x1.12 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-220906-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 10 | Red Comet Remake 1.8 | Armada | 9204 | 0 | W | 23.91 | x13.20 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-221106-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 11 | Carrot Mountains v2.0 | Armada | 9213 | 0 | l | 25.0 | x0.63 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-221032-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 12 | Red Comet Remake 1.8 | Armada | 9204 | 1 | w | 30.0 | x1.00 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-221313-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 13 | Carrot Mountains v2.0 | Armada | 9213 | 1 | l | 25.0 | x0.41 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-221344-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 14 | Red Comet Remake 1.8 | Armada | 9205 | 0 | W | 15.94 | - | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-221554-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 15 | Carrot Mountains v2.0 | Armada | 9214 | 0 | L | 20.16 | x0.12 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-221641-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 16 | Red Comet Remake 1.8 | Armada | 9205 | 1 | L | 19.48 | - | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-221720-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 17 | Red Comet Remake 1.8 | Armada | 9206 | 0 | W | 18.69 | - | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-221904-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 18 | Carrot Mountains v2.0 | Armada | 9214 | 1 | w | 25.0 | x0.54 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-221859-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 19 | Red Comet Remake 1.8 | Armada | 9206 | 1 | l | 30.0 | x0.50 | b8b38b79e5+ea3243c6f525, d3bfae73d3+48ed861f3b3c | `matches/20261215-222038-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 20 | Carrot Mountains v2.0 | Armada | 9215 | 0 | l | 25.0 | x0.80 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-222217-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 21 | Carrot Mountains v2.0 | Armada | 9215 | 1 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-222532-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 22 | Carrot Mountains v2.0 | Armada | 9216 | 0 | l | 25.0 | x0.78 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-222832-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 23 | Carrot Mountains v2.0 | Armada | 9216 | 1 | l | 25.0 | x0.57 | 3808f5663a+9d4856ba76ea, b8b38b79e5+ea3243c6f525 | `matches/20261215-223131-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.99 | 3.01 | - | worse, within noise (79% of resamples) |
| t2->4th moho (min) | 6.10 | 6.19 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.83 | 0.41 | 0.00 | FAIL (worse than release, 94% of resamples) |
| -income at T2 start | -31.87 | -32.70 | - | ok |
| adv plant frame x | - | 1.86 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.27 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.05 | 0.45 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.11 | 0.40 | 0.00 | ok, short of aim |
| base lost /covered min | 51.25 | 25.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.51 | 2.13 | - | ok |
| no t2 by minute 20 | 0.25 | 0.05 | - | worse, within noise (82% of resamples) |
| frozen minutes | 0.08 | 0.42 | 0.00 | ok, short of aim |
| com minutes on their half | 0.33 | 0.73 | - | ok |
| com lost on their half | 0.04 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.50 | 0.83 | 0.00 | worse, within noise (69% of resamples) |
| extractors with no turret reaching them | 0.59 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.76 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.07 | 0.07 | - | ok |
| second advanced plant framed before the first stood | 0.43 | 0.10 | 0.00 | FAIL (worse than release, 97% of resamples) |
| no anti-air standing when enemy air came | 0.15 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.08 | 1.92 | - | ok |
| metal in ground guns at home by minute 5 | 92.08 | 171.67 | - | ok |
| radars and ground guns standing by minute 2 | 0.12 | 1.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -377.92 | -479.79 | - | worse, within noise (79% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.79 | 0.62 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor trips dropped by minute 5 | 1.42 | 0.29 | - | worse, within noise (60% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.17 | 0.17 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.42 | 0.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.32 | 0.09 | 0.00 | FAIL (worse than release, 99% of resamples) |
| seconds a fusion takes to build | 150.32 | 162.34 | - | ok |
| economy metal with no gun reaching it | 0.29 | 0.24 | - | ok |
| gun metal guarding less than its cost | 0.37 | 0.57 | - | ok |
| raider repeat kills /10min | 12.90 | 7.67 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -8.57 | -15.78 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.42 | 0.97 | - | ok |
| lost per killed | 2.33 | 1.47 | - | worse, within noise (82% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.12 | - | ok |
| bare-hands minutes | 0.17 | 0.67 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (74% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.47 | - | ok |
| army joins fights late | 0.24 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.26 | 8.11 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.87 | 3.91 | 0.00 | worse, within noise (69% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.81 | - | ok |
| buildings killed unanswered | 0.14 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.07 | 0.78 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.04 | 7.38 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.46 | -7.62 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1735.00 | -1455.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.17 | -9.33 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 16.12 | 8.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.24 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.42 | 2.42 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.77 | 1.76 | - | ok |
| defence under half its target while buildings die | 0.41 | 0.17 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.50 | 1.18 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.38 | 0.42 | 0.00 | ok, short of aim |
| runs turned back | 0.11 | 0.06 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.05 | 5.72 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.62 | 0.58 | - | ok |
| air kills worth less than the plane | 0.67 | 0.61 | - | worse, within noise (56% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.27 | 0.14 | 0.00 | worse, within noise (80% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.21 | 0.00 | ok, short of aim |
| ground given up share | 0.33 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.32 | -1.25 | - | ok |
| advanced lab copies before the gantry | 0.09 | 1.13 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.50 | 0.21 | 0.00 | worse, within noise (56% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.71 | - | ok |
| army share (neg) | 0.47 | 0.41 | - | ok |
| share of the game stalled on energy | 0.46 | 0.37 | - | worse, within noise (82% of resamples) |
| share of the first 4 minutes stalled on energy | 0.30 | 0.15 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on metal | 0.37 | 0.28 | - | worse, within noise (88% of resamples) |
| -log income at 20 | -4.44 | -5.06 | - | FAIL (worse than release, 98% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 5.98 | 5.34 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.67 | 0.17 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | 0.46 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.13 | 46.68 | - | ok |
| same costly building started again unpaid /10min | 0.30 | 1.19 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.22 | -3.85 | - | worse, within noise (58% of resamples) |
| largest unit type, share of army metal | 0.18 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 744.32 | 780.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.29 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (17)** over 24 games (24 of our seats, 24 release seats); 39 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
