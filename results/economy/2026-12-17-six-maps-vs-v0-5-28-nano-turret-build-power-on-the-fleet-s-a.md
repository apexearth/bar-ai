<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs v0.5.28: nano turret build power on the fleet's assist scale", "games": 18, "W": 11, "L": 3, "w": 1, "l": 3, "inc20": 0.58, "verdict": "kept: 12/18 ahead (won 11, lost 3) vs 11/18 (won 7, lost 4); first nano median 3.8 -> 4.3 min, nano metal by 12 min unchanged (920 -> 907)"} -->
# Six maps vs v0.5.28: nano turret build power on the fleet's assist scale

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** The growth ladder added a nano turret's whole build power while the fleet's is counted at the assist share (EffBP), so one turret read as tripling the fleet. Now it adds its lathe times the assist share.
- **Result:** 18 games: won 11, lost 3, timeouts ahead 1, behind 3; income at 20 min x0.58 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexunlock-lane-unlock-standard = `309d28f304+b1dbabb016f9` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 11.6 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-224731-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | W | 34.86 | x1.54 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-231404-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Legion | None | 0 | W | 7.43 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-231654-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Great Divide V1 | Armada | None | 0 | W | 8.21 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-231750-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 10.27 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-231846-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 16.71 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-231949-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 20.22 | x4.90 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-232117-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | W | 17.2 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-232303-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 10.74 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-232431-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x1.03 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-232534-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | L | 20.95 | x0.09 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-224838-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.25 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-225028-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 20.12 | x0.01 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-225234-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.83 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-225428-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | W | 19.92 | - | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-225730-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 31.81 | x0.73 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-225918-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | l | 35.0 | x0.92 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-230341-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 31.64 | x3.30 | 309d28f304+b1dbabb016f9, 3808f5663a+9d4856ba76ea | `matches/20261217-230934-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.09 | 3.91 | - | ok |
| t2->4th moho (min) | 6.08 | 6.60 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.47 | 0.41 | 0.00 | ok, short of aim |
| -income at T2 start | -32.18 | -21.05 | - | ok |
| adv plant frame x | 7.13 | 2.17 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.73 | 0.00 | ok |
| lone t2 con minutes | 0.18 | 1.27 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 81.33 | 0.00 | ok |
| oldest plant order min | 2.01 | 2.11 | - | ok |
| no t2 by minute 20 | 0.10 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.94 | 1.58 | - | ok |
| com lost on their half | 0.00 | 0.22 | 0.00 | ok |
| commander lost anywhere | 0.06 | 0.56 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.44 | 3.33 | - | worse, within noise (59% of resamples) |
| mex lost to ticks by 10 min | 0.33 | 0.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.63 | 0.41 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.68 | 0.49 | 0.00 | worse, within noise (80% of resamples) |
| metal spilled from a full bank | 0.04 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 452.24 | 349.64 | - | worse, within noise (76% of resamples) |
| second advanced plant framed before the first stood | 0.00 | 0.06 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.50 | 0.33 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.78 | 1.61 | - | ok |
| metal in ground guns at home by minute 5 | 66.39 | 203.33 | - | ok |
| radars and ground guns standing by minute 2 | 0.56 | 1.11 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -371.67 | -393.89 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.40 | 2.00 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 5.52 | 6.52 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 338.33 | 229.17 | - | worse, within noise (77% of resamples) |
| extractors short of the opponent at minute 5 | 2.00 | 1.06 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.00 | 0.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.28 | 44.61 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.17 | 1.39 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.90 | 2.01 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.33 | -2.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.33 | -3.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.61 | 2.72 | - | ok |
| nano turrets started beside two open nano frames | 3.28 | 5.72 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.11 | 5.87 | - | ok |
| basic plants framed by minute 6 | 1.06 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.38 | 0.13 | 0.00 | FAIL (worse than release, 97% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.11 | - | ok |
| constructors owed an escort that hold one (neg) | -0.51 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.45 | 0.73 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 181.73 | 169.31 | - | ok |
| economy metal with no gun reaching it | 0.55 | 0.36 | - | FAIL (worse than release, 96% of resamples) |
| gun metal guarding less than its cost | 0.55 | 0.46 | - | ok |
| raider repeat kills /10min | 8.39 | 6.86 | 0.00 | worse, within noise (62% of resamples) |
| their mex killed /10min (neg) | -7.78 | -11.27 | - | worse, within noise (72% of resamples) |
| their army / ours, 8-12 min | 0.35 | 2.03 | - | ok |
| lost per killed | 1.17 | 0.88 | - | worse, within noise (68% of resamples) |
| reclaimed / killed (neg) | -0.30 | -0.24 | - | ok |
| bare-hands minutes | 0.11 | 0.11 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.29 | 0.34 | - | ok |
| army joins fights late | 0.30 | 0.21 | - | worse, within noise (78% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 73.40 | 12.94 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.70 | 2.09 | 0.00 | worse, within noise (85% of resamples) |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.00 | 0.06 | 0.00 | ok |
| buildings killed with the commander away | 0.78 | 0.69 | - | ok |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.35 | 0.56 | 0.00 | FAIL (worse than release, 95% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.62 | 0.55 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.74 | 0.00 | worse, within noise (62% of resamples) |
| tower frames started and never finished | 0.21 | 0.28 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.72 | 0.00 | 0.00 | worse, within noise (80% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.07 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.31 | 0.16 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.49 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 3.54 | 3.58 | - | ok |
| advanced constructor elections to repair or reclaim | 0.58 | 0.04 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.15 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.08 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 10.17 | 7.22 | - | FAIL (worse than release, 96% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 80.38 | 99.19 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -6.44 | - | worse, within noise (72% of resamples) |
| army when the advanced lab starts (neg) | -1300.00 | -810.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.71 | -8.84 | - | ok |
| own extractors reclaimed | 3.72 | 0.06 | 0.00 | worse, within noise (69% of resamples) |
| frames left unfinished to decay | 5.67 | 7.28 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.16 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.89 | 1.56 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.40 | 1.62 | - | ok |
| defence under half its target while buildings die | 0.22 | 0.12 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.11 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.69 | 0.04 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.48 | 0.33 | 0.00 | ok, short of aim |
| runs turned back | 0.11 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.45 | 7.00 | 0.00 | worse, within noise (73% of resamples) |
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
| nuke volleys that killed nothing | - | 0.25 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.47 | 0.56 | - | ok |
| air kills worth less than the plane | 0.49 | 0.75 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.14 | 0.09 | 0.00 | worse, within noise (49% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.36 | 0.00 | ok, short of aim |
| ground given up share | 0.20 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.07 | -0.99 | - | ok |
| advanced lab copies before the gantry | 0.15 | 0.77 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.06 | 0.22 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.71 | - | ok |
| army share (neg) | 0.57 | 0.48 | - | ok |
| share of the game stalled on energy | 0.35 | 0.51 | - | ok |
| share of the first 4 minutes stalled on energy | 0.19 | 0.19 | - | ok |
| share of the game stalled on metal | 0.28 | 0.37 | - | ok |
| -log income at 20 | -4.21 | -4.52 | - | worse, within noise (67% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 13.73 | 5.45 | - | FAIL (worse than release, 92% of resamples) |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.92 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 5.26 | 49.12 | - | ok |
| same costly building started again unpaid /10min | 0.21 | 0.78 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.51 | - | ok |
| enemy buildings on our half, min 5-20 | 1.50 | 2.83 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.81 | -3.44 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 452.50 | 265.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (10)** over 18 games (18 of our seats, 18 release seats); 48 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
