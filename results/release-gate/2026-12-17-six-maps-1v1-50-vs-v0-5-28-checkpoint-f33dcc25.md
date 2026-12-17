<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Six maps 1v1 +50 vs v0.5.28: checkpoint f33dcc25", "games": 18, "W": 7, "L": 5, "w": 3, "l": 3, "inc20": 1.24, "verdict": "10 ahead / 8 behind (7-5 decisive): slightly ahead, as at +0 (40/31 over 71 games); Altair 3/0, the Comets and Carrot 1/2"} -->
# Six maps 1v1 +50 vs v0.5.28: checkpoint f33dcc25

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Checkpoint f33dcc25 (hands by the head of the plan, wind table DLL, anti-nuke/shield pricing, threat per seat), both sides +50. 1v1, 3 games each on six maps.
- **Result:** 18 games: won 7, lost 5, timeouts ahead 3, behind 3; income at 20 min x1.24 ours/theirs
- **Verdict:** 10 ahead / 8 behind (7-5 decisive): slightly ahead, as at +0 (40/31 over 71 games); Altair 3/0, the Comets and Carrot 1/2
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexnano-lane-nano-standard = `04945df456+16eae5016402` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.64 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-133940-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | L | 18.63 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-134156-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | L | 14.47 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-134352-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.01 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-134516-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.88 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-134758-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 17.03 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-135100-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 17.64 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-135244-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.96 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-135431-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | L | 32.33 | x0.69 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-140159-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Great Divide V1 | Cortex | None | 0 | W | 23.82 | x1.92 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-140759-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Great Divide V1 | Legion | None | 0 | W | 21.78 | x2.14 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-141018-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Great Divide V1 | Armada | None | 0 | l | 35.0 | x0.82 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-141222-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 22.68 | x0.86 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-141540-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 9.04 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-141747-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 16.59 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-141846-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.74 | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-142020-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | W | 6.3 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-142248-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | W | 13.07 | - | 04945df456+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261217-142335-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.66 | 3.84 | - | worse, within noise (62% of resamples) |
| t2->4th moho (min) | 5.89 | 6.17 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.67 | 0.21 | 0.00 | FAIL (worse than release, 93% of resamples) |
| -income at T2 start | -51.99 | -55.14 | - | worse, within noise (54% of resamples) |
| adv plant frame x | 12.50 | 2.23 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.01 | 0.23 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.20 | 0.00 | ok |
| lone t2 con minutes | 0.46 | 0.80 | 0.00 | ok, short of aim |
| base lost /covered min | 282.50 | 128.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.33 | 3.49 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.11 | 0.00 | ok |
| com minutes on their half | 0.53 | 0.72 | - | ok |
| com lost on their half | 0.00 | 0.06 | 0.00 | ok |
| commander lost anywhere | 0.22 | 0.28 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.39 | 4.50 | - | ok |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.57 | 0.43 | - | worse, within noise (85% of resamples) |
| outlying extractors with no turret | 0.64 | 0.53 | 0.00 | worse, within noise (55% of resamples) |
| metal spilled from a full bank | 0.09 | 0.03 | - | worse, within noise (57% of resamples) |
| mean metal banked, minutes 2 to 15 | 619.64 | 709.36 | - | ok |
| second advanced plant framed before the first stood | 0.07 | 0.07 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.50 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.17 | 2.11 | - | ok |
| metal in ground guns at home by minute 5 | 105.83 | 273.06 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -581.11 | -610.56 | - | ok |
| anti-nukes short of their volley for a minute | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractors short of the opponent at minute 5 | 2.78 | 0.22 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor trips dropped by minute 5 | 2.94 | 0.44 | - | FAIL (worse than release, 99% of resamples) |
| walkers called back before reaching their site by minute 15 | 69.44 | 64.67 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.61 | 1.22 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.14 | 2.89 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.43 | -3.56 | - | worse, within noise (51% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.29 | -4.67 | - | worse, within noise (55% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 5.94 | 4.17 | - | worse, within noise (68% of resamples) |
| nano turrets started beside two open nano frames | 8.44 | 14.39 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.90 | 3.75 | - | ok |
| basic plants framed by minute 6 | 1.22 | 1.61 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.52 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.56 | 0.00 | - | worse, within noise (69% of resamples) |
| constructors owed an escort that hold one (neg) | -0.47 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.27 | 0.91 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 143.37 | 149.46 | - | ok |
| economy metal with no gun reaching it | 0.47 | 0.36 | - | worse, within noise (61% of resamples) |
| gun metal guarding less than its cost | 0.39 | 0.41 | - | ok |
| raider repeat kills /10min | 9.04 | 7.24 | 0.00 | worse, within noise (80% of resamples) |
| their mex killed /10min (neg) | -8.17 | -11.49 | - | worse, within noise (76% of resamples) |
| their army / ours, 8-12 min | 0.66 | 1.32 | - | ok |
| lost per killed | 1.80 | 1.18 | - | worse, within noise (79% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.24 | - | ok |
| bare-hands minutes | 0.33 | 0.11 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.37 | - | ok |
| army joins fights late | 0.28 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 63.50 | 17.78 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 10.62 | 4.32 | 0.00 | FAIL (worse than release, 97% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.11 | 0.06 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.76 | 0.69 | - | ok |
| building metal killed beside an idle escort | 0.34 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.68 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.14 | 0.52 | 0.00 | worse, within noise (82% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.83 | 0.75 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.29 | 0.28 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.44 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.11 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.31 | 0.17 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.91 | 3.28 | - | ok |
| advanced constructor elections to repair or reclaim | 0.71 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.16 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.07 | - | ok |
| minutes without a land lab | 0.06 | 0.02 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 16.88 | 12.67 | - | FAIL (worse than release, 91% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 89.27 | 107.48 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.78 | -7.33 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1990.00 | -1370.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.26 | -9.12 | - | ok |
| own extractors reclaimed | 2.22 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| frames left unfinished to decay | 6.78 | 9.33 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.08 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.78 | 2.33 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.87 | 1.67 | - | ok |
| defence under half its target while buildings die | 0.22 | 0.17 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.56 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| minutes without a converter | 0.20 | 0.12 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.43 | 0.65 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.07 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.06 | 0.00 | ok |
| army stuck /10min/1k army | 10.19 | 8.66 | 0.00 | worse, within noise (56% of resamples) |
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
| nuke volleys that killed nothing | - | 0.42 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.64 | 0.60 | - | ok |
| air kills worth less than the plane | 0.65 | 0.56 | - | worse, within noise (62% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.24 | 0.14 | 0.00 | worse, within noise (63% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.31 | 0.31 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.50 | -1.40 | - | ok |
| advanced lab copies before the gantry | 0.14 | 1.50 | 0.00 | ok, short of aim |
| first gantry order minute | 23.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.39 | 0.33 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.70 | - | ok |
| army share (neg) | 0.58 | 0.45 | - | ok |
| share of the game stalled on energy | 0.34 | 0.45 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.19 | - | ok |
| share of the game stalled on metal | 0.18 | 0.28 | - | ok |
| -log income at 20 | -5.23 | -4.93 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.43 | 4.62 | - | worse, within noise (66% of resamples) |
| heaviest units standing idle, longest min | 0.00 | 0.42 | 0.00 | ok |
| armed aircraft held at home, longest min | 0.70 | 0.61 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.61 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.22 | 35.19 | - | ok |
| same costly building started again unpaid /10min | 0.34 | 0.92 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.29 | -5.78 | - | ok |
| largest unit type, share of army metal | 0.22 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 744.79 | 765.91 | 0.00 | ok, short of aim |
| games won or ahead | 0.61 | 0.50 | - | ok |

Contract: **FAIL (13)** over 18 games (18 of our seats, 18 release seats); 50 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
