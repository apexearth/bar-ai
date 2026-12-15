<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "a plant costs the generators its line will draw on", "games": 12, "W": 2, "L": 1, "w": 4, "l": 5, "inc20": 0.82, "verdict": "Kept. Red Comet: score 0.27 -> 0.73 (se 0.18), log2 income@20 -0.98 -> +1.52, extractors at minute 4 3.9 -> 6.2, jobs dropped 0.24 -> 0.19. Carrot: score 0.20 -> 0.34 (se 0.07), income@20 -0.72 -> -0.59, jobs dropped 0.27 -> 0.17, but extractors at minute 4 6.3 -> 4.8. Six games a map; confirmation batch follows."} -->
# a plant costs the generators its line will draw on

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** His 12-15 Red Comet watch: the commander built the lab on the starting bank, energy hit zero at minute 1, and the planner walked it off both home extractors for solars. A plant not yet started now carries the generators its average product draw needs beyond free income (cheapest generator metal per E/s) in its start score. 6 games Red Comet +0 vs v0.5.23, 6 Carrot +0 vs v0.5.28, compared with HEAD's 12 of each.
- **Result:** 12 games: won 2, lost 1, timeouts ahead 4, behind 5; income at 20 min x0.82 ours/theirs
- **Verdict:** Kept. Red Comet: score 0.27 -> 0.73 (se 0.18), log2 income@20 -0.98 -> +1.52, extractors at minute 4 3.9 -> 6.2, jobs dropped 0.24 -> 0.19. Carrot: score 0.20 -> 0.34 (se 0.07), income@20 -0.72 -> -0.59, jobs dropped 0.27 -> 0.17, but extractors at minute 4 6.3 -> 4.8. Six games a map; confirmation batch follows.
- **Game build tested:** test-32189-2da8472 (12 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (6 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `3a4eda4338+71e1fe390608` (6 games); Apexplant-lane-plant-standard = `3a4eda4338+71e1fe390608` (6 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.23:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --seed 9001 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 9001 | 0 | w | 30.0 | x4.46 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-202017-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 1 | Carrot Mountains v2.0 | Armada | 9011 | 0 | l | 25.0 | x0.64 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-202018-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | 9001 | 1 | l | 30.0 | x0.94 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-202315-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 3 | Carrot Mountains v2.0 | Armada | 9011 | 1 | w | 25.0 | x0.76 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-202422-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 4 | Red Comet Remake 1.8 | Armada | 9002 | 0 | W | 19.93 | - | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-202629-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 5 | Red Comet Remake 1.8 | Armada | 9002 | 1 | L | 27.16 | x0.21 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-202831-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 6 | Carrot Mountains v2.0 | Armada | 9012 | 0 | w | 25.0 | x1.41 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-202828-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | 9003 | 0 | w | 30.0 | x0.98 | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-203130-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 8 | Red Comet Remake 1.8 | Armada | 9003 | 1 | W | 13.37 | - | 3a4eda4338+71e1fe390608, d3bfae73d3+48ed861f3b3c | `matches/20261215-203511-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 9 | Carrot Mountains v2.0 | Armada | 9012 | 1 | l | 25.0 | x0.36 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-203316-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 10 | Carrot Mountains v2.0 | Armada | 9013 | 0 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-203736-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Armada | 9013 | 1 | l | 25.0 | x0.89 | 3808f5663a+9d4856ba76ea, 3a4eda4338+71e1fe390608 | `matches/20261215-204133-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.14 | 3.90 | - | ok |
| t2->4th moho (min) | 5.35 | 7.31 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.62 | 0.38 | 0.00 | worse, within noise (54% of resamples) |
| -income at T2 start | -25.57 | -38.46 | - | worse, within noise (67% of resamples) |
| adv plant frame x | - | 2.21 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.46 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.60 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.20 | 0.00 | ok, short of aim |
| base lost /covered min | 161.40 | 73.33 | 0.00 | ok, short of aim |
| oldest plant order min | 2.66 | 2.17 | - | ok |
| no t2 by minute 20 | 0.10 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.71 | 1.33 | - | ok |
| com lost on their half | 0.00 | 0.08 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.42 | 1.83 | 0.00 | worse, within noise (51% of resamples) |
| extractors with no turret reaching them | 0.56 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.70 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.04 | 0.05 | - | ok |
| second advanced plant framed before the first stood | 0.55 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.30 | 0.00 | ok |
| ground guns at home by minute 5 | 0.92 | 1.42 | - | ok |
| metal in ground guns at home by minute 5 | 95.42 | 158.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -554.17 | -447.50 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.83 | 0.58 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 1.92 | 0.42 | - | worse, within noise (66% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.11 | 0.12 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.25 | 0.08 | - | ok |
| constructors owed an escort that hold one (neg) | -0.43 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.82 | 0.09 | 0.00 | worse, within noise (74% of resamples) |
| seconds a fusion takes to build | 169.79 | 182.69 | - | ok |
| economy metal with no gun reaching it | 0.29 | 0.23 | - | ok |
| gun metal guarding less than its cost | 0.46 | 0.55 | - | ok |
| raider repeat kills /10min | 10.61 | 9.02 | 0.00 | worse, within noise (64% of resamples) |
| their mex killed /10min (neg) | -11.35 | -14.93 | - | worse, within noise (74% of resamples) |
| their army / ours, 8-12 min | 0.44 | 1.88 | - | ok |
| lost per killed | 1.66 | 1.26 | - | worse, within noise (72% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.19 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -6.00 | - | FAIL (worse than release, 97% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.02 | 0.00 | worse, within noise (74% of resamples) |
| army lost outgunned | 0.35 | 0.45 | - | ok |
| army joins fights late | 0.31 | 0.25 | - | worse, within noise (67% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 14.81 | 9.85 | - | worse, within noise (74% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.27 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.78 | - | ok |
| buildings killed unanswered | 0.13 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.29 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.46 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.08 | 7.00 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -8.75 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1670.00 | -1550.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.43 | -10.53 | - | worse, within noise (62% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 12.08 | 10.83 | 0.00 | worse, within noise (55% of resamples) |
| share of started buildings dropped | 0.18 | 0.11 | 0.00 | FAIL (worse than release, 92% of resamples) |
| minutes at 200+ metal income with no gantry | 1.33 | 1.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.27 | 1.45 | - | worse, within noise (86% of resamples) |
| defence under half its target while buildings die | 0.36 | 0.26 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.59 | 0.11 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.36 | 0.55 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.88 | 6.45 | 0.00 | worse, within noise (72% of resamples) |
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
| air metal lost, share of air trade | 0.62 | 0.57 | - | ok |
| air kills worth less than the plane | 0.68 | 0.71 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.30 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.29 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.19 | 0.00 | worse, within noise (70% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.19 | -1.04 | - | ok |
| advanced lab copies before the gantry | 0.18 | 2.27 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.69 | - | ok |
| army share (neg) | 0.44 | 0.47 | - | ok |
| share of the game stalled on energy | 0.40 | 0.37 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.11 | - | FAIL (worse than release, 91% of resamples) |
| share of the game stalled on metal | 0.31 | 0.28 | - | ok |
| -log income at 20 | -4.53 | -5.03 | - | worse, within noise (83% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 4.94 | 4.26 | - | ok |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.25 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.42 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.34 | 39.10 | - | ok |
| same costly building started again unpaid /10min | 0.78 | 0.79 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.36 | -3.70 | - | ok |
| largest unit type, share of army metal | 0.18 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 861.22 | 882.35 | 0.00 | ok, short of aim |
| games won or ahead | 0.42 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (9)** over 12 games (12 of our seats, 12 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
