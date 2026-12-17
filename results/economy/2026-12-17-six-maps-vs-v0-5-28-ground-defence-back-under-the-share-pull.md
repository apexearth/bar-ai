<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs v0.5.28: ground defence back under the share pull (reverted)", "games": 18, "W": 5, "L": 5, "w": 3, "l": 5, "inc20": 0.8, "verdict": "reverted: 8/18 ahead vs 11/18 for a283f17d, income x0.80"} -->
# Six maps vs v0.5.28: ground defence back under the share pull (reverted)

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** Ground defence put back under the planner's share pull (PnLossPriced true for anti-air only); defence held 0.12 of spend against a 0.21 share.
- **Result:** 18 games: won 5, lost 5, timeouts ahead 3, behind 5; income at 20 min x0.80 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexunlock-lane-unlock-standard = `a283f17dd1+1d25248966e5` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.38 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-210234-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 35.0 | x2.47 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-213016-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Legion | None | 0 | L | 24.91 | x0.39 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-213255-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Great Divide V1 | Armada | None | 0 | W | 12.98 | - | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-213500-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 30.0 | x0.27 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-213614-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | w | 30.0 | x0.23 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-213837-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 28.8 | x6.78 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-214107-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.66 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-214318-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 14.82 | - | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-214528-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | L | 10.2 | - | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-214645-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | L | 19.66 | - | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-210439-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.17 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-210621-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.77 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-210823-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | L | 19.8 | - | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-211043-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 19.86 | - | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-211244-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 35.0 | x1.42 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-211436-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | W | 33.67 | x2.25 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-212040-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 31.19 | x1.71 | 3808f5663a+9d4856ba76ea, a283f17dd1+1d25248966e5 | `matches/20261217-212559-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.80 | 4.76 | - | ok |
| t2->4th moho (min) | 7.50 | 7.94 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.08 | 0.51 | 0.00 | ok, short of aim |
| -income at T2 start | -37.19 | -20.81 | - | ok |
| adv plant frame x | 6.19 | 1.52 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.06 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.71 | 0.00 | ok, short of aim |
| base lost /covered min | 47.78 | 37.50 | 0.00 | ok, short of aim |
| oldest plant order min | 3.50 | 3.42 | - | ok |
| no t2 by minute 20 | 0.17 | 0.00 | - | worse, within noise (63% of resamples) |
| frozen minutes | 0.00 | 0.44 | 0.00 | ok |
| com minutes on their half | 1.22 | 1.36 | - | ok |
| com lost on their half | 0.00 | 0.11 | 0.00 | ok |
| commander lost anywhere | 0.28 | 0.22 | 0.00 | worse, within noise (53% of resamples) |
| commander about-turns, minutes 0-10 | 5.44 | 2.72 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.33 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.53 | 0.40 | - | worse, within noise (76% of resamples) |
| outlying extractors with no turret | 0.62 | 0.45 | 0.00 | worse, within noise (84% of resamples) |
| metal spilled from a full bank | 0.02 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 306.88 | 500.26 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.06 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.40 | 0.22 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.33 | 1.94 | - | ok |
| metal in ground guns at home by minute 5 | 120.83 | 251.39 | - | ok |
| radars and ground guns standing by minute 2 | 1.39 | 1.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -353.33 | -358.89 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.86 | 2.50 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 6.11 | 6.61 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 156.11 | 257.22 | - | ok |
| extractors short of the opponent at minute 5 | 2.39 | 0.22 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 0.44 | 0.28 | - | ok |
| walkers called back before reaching their site by minute 15 | 15.94 | 44.67 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.50 | 1.17 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.60 | 3.24 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.29 | -4.00 | - | worse, within noise (89% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.43 | -5.00 | - | FAIL (worse than release, 91% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.00 | 3.61 | - | ok |
| nano turrets started beside two open nano frames | 1.67 | 5.33 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.38 | 5.93 | - | ok |
| basic plants framed by minute 6 | 1.17 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.15 | 0.04 | 0.00 | worse, within noise (64% of resamples) |
| plants of ours sent for reclaim | 0.22 | 0.17 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.53 | 0.33 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 194.87 | 173.52 | - | ok |
| economy metal with no gun reaching it | 0.45 | 0.40 | - | ok |
| gun metal guarding less than its cost | 0.49 | 0.59 | - | ok |
| raider repeat kills /10min | 9.66 | 7.20 | 0.00 | worse, within noise (82% of resamples) |
| their mex killed /10min (neg) | -7.58 | -10.66 | - | worse, within noise (82% of resamples) |
| their army / ours, 8-12 min | 0.76 | 1.27 | - | ok |
| lost per killed | 1.92 | 1.33 | - | worse, within noise (70% of resamples) |
| reclaimed / killed (neg) | -0.31 | -0.27 | - | ok |
| bare-hands minutes | 0.00 | 0.22 | 0.00 | ok |
| mex done by 3 min (neg) | -2.50 | -4.00 | - | worse, within noise (89% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.28 | 0.40 | - | ok |
| army joins fights late | 0.25 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 193.39 | 14.99 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.50 | 1.97 | 0.00 | worse, within noise (80% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.01 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | 0.06 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.69 | 0.76 | - | ok |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.61 | 0.54 | 0.00 | FAIL (worse than release, 99% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.34 | 0.61 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.84 | 0.65 | 0.00 | FAIL (worse than release, 96% of resamples) |
| tower frames started and never finished | 0.19 | 0.18 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.33 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.10 | 0.09 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | 6475.00 | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.17 | 0.25 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.48 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes until a lost extractor spot is retaken | 3.79 | 4.29 | - | ok |
| advanced constructor elections to repair or reclaim | 0.65 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.12 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.24 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.83 | 7.44 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 80.78 | 94.21 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.28 | -6.44 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1175.00 | -650.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.00 | -8.06 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.56 | 10.61 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.11 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.56 | 0.78 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.57 | 1.67 | - | ok |
| defence under half its target while buildings die | 0.21 | 0.10 | 0.00 | worse, within noise (62% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.10 | 0.80 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.44 | 0.40 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.59 | 8.86 | 0.00 | FAIL (worse than release, 95% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.83 | 0.00 | 0.00 | ok, short of aim |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.70 | 0.61 | - | worse, within noise (65% of resamples) |
| air kills worth less than the plane | 0.71 | 0.71 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.27 | 0.16 | 0.00 | worse, within noise (80% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.38 | 0.22 | 0.00 | FAIL (worse than release, 90% of resamples) |
| ground given up share | 0.21 | 0.18 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.02 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.07 | 0.27 | 0.00 | ok, short of aim |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.28 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.73 | - | ok |
| army share (neg) | 0.53 | 0.38 | - | ok |
| share of the game stalled on energy | 0.41 | 0.50 | - | ok |
| share of the first 4 minutes stalled on energy | 0.26 | 0.23 | - | ok |
| share of the game stalled on metal | 0.31 | 0.40 | - | ok |
| -log income at 20 | -3.53 | -4.37 | - | FAIL (worse than release, 91% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.85 | 8.31 | - | ok |
| heaviest units standing idle, longest min | 1.17 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 1.67 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.06 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | 0.83 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.34 | 60.83 | - | ok |
| same costly building started again unpaid /10min | 0.11 | 0.70 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.78 | 0.76 | 0.00 | worse, within noise (52% of resamples) |
| their basic towers killed /10min (neg) | -3.93 | -5.28 | - | worse, within noise (68% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 131.07 | 139.29 | 0.00 | ok, short of aim |
| games won or ahead | 0.39 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (15)** over 18 games (18 of our seats, 18 release seats); 47 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
