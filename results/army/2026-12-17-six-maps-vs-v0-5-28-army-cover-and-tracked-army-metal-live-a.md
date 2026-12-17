<!-- meta {"date": "2026-12-17", "topic": "army", "title": "Six maps vs v0.5.28: army cover and tracked army metal live again", "games": 18, "W": 7, "L": 4, "w": 4, "l": 3, "inc20": 1.05, "verdict": "kept: 11/18 ahead (won 7, lost 4) vs 12/18 for 3b65388e, within noise"} -->
# Six maps vs v0.5.28: army cover and tracked army metal live again

- **Date:** 2026-12-17
- **Topic:** army
- **Purpose:** The army-cover sample (our army at home and the commander's trips as tower cover) and the tracked army metal ran only inside the withdraw pass, which the stock army silenced: unitCover read 0 in every defence price and OurArmyNow fell back to TeamArmyCost. Both now run every 2 s from the combat roll call (0.05 ms).
- **Result:** 18 games: won 7, lost 4, timeouts ahead 4, behind 3; income at 20 min x1.05 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexunlock-lane-unlock-standard = `3b65388e04+45fc9003c7cc` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.26 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-201247-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | W | 12.74 | - | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-204116-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Legion | None | 0 | L | 20.06 | x0.16 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-204228-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Great Divide V1 | Armada | None | 0 | w | 35.0 | x1.05 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-204415-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 19.89 | - | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-204705-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 22.15 | x3.98 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-204843-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 23.11 | x1.88 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-205045-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | W | 27.12 | x18.66 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-205243-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 20.31 | x1.58 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-205446-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x0.83 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-205624-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | L | 24.16 | x0.37 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-201456-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | L | 24.44 | x0.27 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-201707-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 20.02 | - | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-201909-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-202057-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.95 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-202325-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 35.0 | x1.09 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-202549-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x2.12 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-203031-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 34.76 | x1.62 | 3808f5663a+9d4856ba76ea, 3b65388e04+45fc9003c7cc | `matches/20261217-203617-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.75 | 4.22 | - | ok |
| t2->4th moho (min) | 6.97 | 7.83 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.53 | 0.39 | 0.00 | worse, within noise (47% of resamples) |
| -income at T2 start | -29.29 | -24.78 | - | ok |
| adv plant frame x | 2.34 | 1.42 | 1.50 | worse, within noise (83% of resamples) |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.67 | 0.00 | ok |
| lone t2 con minutes | 0.13 | 1.07 | 0.00 | ok, short of aim |
| base lost /covered min | 60.38 | 57.83 | 0.00 | ok, short of aim |
| oldest plant order min | 2.77 | 3.33 | - | ok |
| no t2 by minute 20 | 0.06 | 0.19 | - | ok |
| frozen minutes | 0.11 | 0.33 | 0.00 | ok, short of aim |
| com minutes on their half | 1.58 | 1.58 | - | ok |
| com lost on their half | 0.00 | 0.06 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.22 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.72 | 4.28 | - | ok |
| mex lost to ticks by 10 min | 0.22 | 0.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.60 | 0.41 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.68 | 0.54 | 0.00 | worse, within noise (68% of resamples) |
| metal spilled from a full bank | 0.02 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 356.45 | 467.37 | - | ok |
| second advanced plant framed before the first stood | 0.11 | 0.13 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.50 | 0.27 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.67 | 1.44 | - | ok |
| metal in ground guns at home by minute 5 | 57.50 | 154.44 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 1.11 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -367.22 | -437.22 | - | worse, within noise (60% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.80 | 4.50 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 5.78 | 6.89 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 256.11 | 157.50 | - | worse, within noise (73% of resamples) |
| extractors short of the opponent at minute 5 | 1.83 | 0.83 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.39 | 0.17 | - | worse, within noise (64% of resamples) |
| walkers called back before reaching their site by minute 15 | 18.78 | 53.89 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.83 | 1.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.94 | 2.18 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -3.90 | -2.80 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -4.50 | -3.20 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 6.11 | 4.33 | - | worse, within noise (65% of resamples) |
| nano turrets started beside two open nano frames | 2.72 | 5.17 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.47 | 4.30 | - | ok |
| basic plants framed by minute 6 | 1.22 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.35 | 0.10 | 0.00 | FAIL (worse than release, 92% of resamples) |
| plants of ours sent for reclaim | 0.83 | 0.28 | - | worse, within noise (72% of resamples) |
| constructors owed an escort that hold one (neg) | -0.53 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.35 | 0.65 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 150.21 | 190.68 | - | ok |
| economy metal with no gun reaching it | 0.47 | 0.43 | - | ok |
| gun metal guarding less than its cost | 0.53 | 0.44 | - | ok |
| raider repeat kills /10min | 8.77 | 9.28 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.70 | -10.20 | - | ok |
| their army / ours, 8-12 min | 0.44 | 2.50 | - | ok |
| lost per killed | 1.15 | 2.04 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.21 | - | ok |
| bare-hands minutes | 0.44 | 0.56 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.50 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.41 | - | ok |
| army joins fights late | 0.27 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 117.51 | 17.14 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.99 | 5.67 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | 0.06 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.82 | 0.60 | - | FAIL (worse than release, 94% of resamples) |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.91 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.72 | 0.47 | 0.00 | worse, within noise (57% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.73 | 0.00 | worse, within noise (69% of resamples) |
| tower frames started and never finished | 0.26 | 0.25 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.10 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.15 | 0.27 | - | worse, within noise (56% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.70 | 0.57 | 0.00 | worse, within noise (74% of resamples) |
| minutes until a lost extractor spot is retaken | 4.15 | 4.24 | - | ok |
| advanced constructor elections to repair or reclaim | 0.59 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.77 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 10.06 | 7.83 | - | worse, within noise (77% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 81.90 | 96.27 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.56 | -6.56 | - | worse, within noise (74% of resamples) |
| army when the advanced lab starts (neg) | -1105.00 | -915.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.64 | -9.29 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.89 | 11.89 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.15 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.22 | 1.00 | 0.00 | worse, within noise (58% of resamples) |
| advanced plants standing before the first gantry | 1.53 | 1.87 | - | ok |
| defence under half its target while buildings die | 0.20 | 0.16 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.11 | 0.22 | 0.00 | ok, short of aim |
| minutes without a converter | 0.39 | 0.57 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.31 | 0.32 | 0.00 | ok, short of aim |
| runs turned back | 0.07 | 0.10 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.44 | 6.33 | 0.00 | worse, within noise (77% of resamples) |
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
| nuke volleys that killed nothing | - | 0.50 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.60 | 0.52 | - | worse, within noise (52% of resamples) |
| air kills worth less than the plane | 0.62 | 0.68 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.50 | - | worse, within noise (53% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.29 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.18 | 0.00 | ok, short of aim |
| ground given up share | 0.30 | 0.20 | 0.00 | worse, within noise (88% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.08 | -1.17 | - | ok |
| advanced lab copies before the gantry | 0.53 | 1.65 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.22 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.80 | 0.70 | - | ok |
| army share (neg) | 0.51 | 0.44 | - | ok |
| share of the game stalled on energy | 0.39 | 0.54 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.18 | - | ok |
| share of the game stalled on metal | 0.29 | 0.38 | - | ok |
| -log income at 20 | -4.01 | -4.26 | - | worse, within noise (66% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 8.58 | 6.96 | - | ok |
| heaviest units standing idle, longest min | 0.50 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.44 | 0.08 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.22 | 1.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.18 | 43.11 | - | ok |
| same costly building started again unpaid /10min | 0.29 | 0.79 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.51 | - | ok |
| enemy buildings on our half, min 5-20 | 1.09 | 3.38 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -7.38 | -4.13 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 377.08 | 183.57 | 0.00 | ok, short of aim |
| games won or ahead | 0.61 | 0.50 | - | ok |

Contract: **FAIL (7)** over 18 games (18 of our seats, 18 release seats); 52 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
