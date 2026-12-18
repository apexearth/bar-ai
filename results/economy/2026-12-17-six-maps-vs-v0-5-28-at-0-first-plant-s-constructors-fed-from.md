<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs v0.5.28 at +0: first plant's constructors fed from the bank (reverted)", "games": 18, "W": 2, "L": 8, "w": 5, "l": 3, "inc20": 0.86, "verdict": "reverted: first lab start 1.02 min as before; 7/18 ahead vs 12/18 for 62afce94"} -->
# Six maps vs v0.5.28 at +0: first plant's constructors fed from the bank (reverted)

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** The first plant's constructors fed from the bank (over the energy lookahead) as well as income in the growth ladder's price of a plant, so the lab would read sooner than a solar beside a full bank.
- **Result:** 18 games: won 2, lost 8, timeouts ahead 5, behind 3; income at 20 min x0.86 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexunlock-lane-unlock-standard = `62afce9443+0e63d8d57f4b` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.52 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233022-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | L | 31.84 | x0.80 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-235830-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Legion | None | 0 | L | 26.28 | x0.61 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000109-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Great Divide V1 | Armada | None | 0 | w | 35.0 | x2.47 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000330-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 30.0 | x1.63 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000621-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 9.45 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000849-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | w | 30.0 | x2.86 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000952-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | L | 28.4 | x0.19 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001226-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 18.56 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001437-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | L | 10.76 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001614-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | L | 10.35 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233226-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.68 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233328-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.72 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233536-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | L | 23.61 | x0.77 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233756-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 22.34 | x0.07 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-234032-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 22.35 | x0.99 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-234238-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x2.19 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-234522-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | w | 35.0 | x1.87 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-235252-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.11 | 3.35 | - | worse, within noise (67% of resamples) |
| t2->4th moho (min) | 8.33 | 7.68 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.47 | 0.00 | ok |
| -income at T2 start | -31.30 | -25.55 | - | ok |
| adv plant frame x | 6.13 | 1.27 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.01 | 0.22 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.21 | 0.00 | ok |
| lone t2 con minutes | 0.86 | 0.71 | 0.00 | ok, short of aim |
| base lost /covered min | 21.25 | 43.25 | 0.00 | ok, short of aim |
| oldest plant order min | 3.28 | 3.10 | - | ok |
| no t2 by minute 20 | 0.07 | 0.00 | - | ok |
| frozen minutes | 0.44 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.47 | 1.83 | - | ok |
| com lost on their half | 0.11 | 0.06 | 0.00 | worse, within noise (57% of resamples) |
| commander lost anywhere | 0.39 | 0.11 | 0.00 | FAIL (worse than release, 95% of resamples) |
| commander about-turns, minutes 0-10 | 4.94 | 3.78 | - | worse, within noise (57% of resamples) |
| mex lost to ticks by 10 min | 0.11 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.58 | 0.41 | - | FAIL (worse than release, 90% of resamples) |
| outlying extractors with no turret | 0.65 | 0.47 | 0.00 | worse, within noise (88% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 436.54 | 425.44 | - | ok |
| second advanced plant framed before the first stood | 0.07 | 0.06 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.09 | 0.44 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.83 | 1.83 | - | ok |
| metal in ground guns at home by minute 5 | 77.22 | 235.56 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 1.11 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -327.22 | -346.11 | - | ok |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 1.33 | 2.00 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 6.67 | 6.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 228.33 | 171.11 | - | worse, within noise (53% of resamples) |
| extractors short of the opponent at minute 5 | 2.50 | 0.33 | 0.00 | FAIL (worse than release, 95% of resamples) |
| extractor trips dropped by minute 5 | 0.61 | 0.39 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.00 | 45.39 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.83 | 1.28 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.96 | 3.12 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.40 | -6.71 | - | FAIL (worse than release, 92% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.80 | -8.00 | - | FAIL (worse than release, 93% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 4.33 | 5.17 | - | ok |
| nano turrets started beside two open nano frames | 3.17 | 5.89 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.74 | 6.32 | - | ok |
| basic plants framed by minute 6 | 1.06 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.44 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.11 | 0.11 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.13 | 0.60 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 227.69 | 228.55 | - | ok |
| economy metal with no gun reaching it | 0.47 | 0.40 | - | ok |
| gun metal guarding less than its cost | 0.49 | 0.53 | - | ok |
| raider repeat kills /10min | 8.52 | 6.70 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -7.58 | -10.95 | - | worse, within noise (82% of resamples) |
| their army / ours, 8-12 min | 0.49 | 1.07 | - | ok |
| lost per killed | 1.66 | 1.16 | - | worse, within noise (83% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.19 | - | ok |
| bare-hands minutes | 0.44 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (67% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.39 | - | ok |
| army joins fights late | 0.30 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 68.51 | 15.21 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 10.08 | 3.55 | 0.00 | FAIL (worse than release, 99% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.01 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.74 | 0.70 | - | ok |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.67 | 0.59 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.35 | 0.40 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.73 | 0.00 | worse, within noise (88% of resamples) |
| tower frames started and never finished | 0.21 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.83 | 0.00 | 0.00 | worse, within noise (84% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 0.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.10 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 3600.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.22 | 0.30 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.82 | 4.22 | - | ok |
| advanced constructor elections to repair or reclaim | 0.65 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 8.72 | 6.94 | - | worse, within noise (81% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 79.92 | 95.57 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.33 | -7.50 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1200.00 | -760.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.05 | -8.44 | - | ok |
| own extractors reclaimed | 3.94 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| frames left unfinished to decay | 7.28 | 7.72 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.08 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.33 | 1.33 | 0.00 | worse, within noise (45% of resamples) |
| advanced plants standing before the first gantry | 1.57 | 1.56 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.16 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.25 | 0.37 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.40 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.07 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.36 | 6.38 | 0.00 | worse, within noise (84% of resamples) |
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
| nuke volleys that killed nothing | - | 0.50 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.66 | 0.63 | - | ok |
| air kills worth less than the plane | 0.74 | 0.79 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.25 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.29 | 0.17 | 0.00 | worse, within noise (89% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.30 | 0.30 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.17 | -1.18 | - | ok |
| advanced lab copies before the gantry | 0.07 | 0.93 | 0.00 | ok, short of aim |
| first gantry order minute | 26.00 | 24.85 | - | worse, within noise (42% of resamples) |
| ground cleared then not built on | 0.00 | 0.17 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.69 | - | ok |
| army share (neg) | 0.47 | 0.42 | - | ok |
| share of the game stalled on energy | 0.42 | 0.52 | - | ok |
| share of the first 4 minutes stalled on energy | 0.18 | 0.16 | - | ok |
| share of the game stalled on metal | 0.34 | 0.41 | - | ok |
| -log income at 20 | -3.99 | -4.40 | - | worse, within noise (78% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 8.27 | 6.45 | - | ok |
| heaviest units standing idle, longest min | 0.00 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.58 | 0.00 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.17 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.47 | 68.22 | - | ok |
| same costly building started again unpaid /10min | 0.10 | 0.86 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.53 | - | worse, within noise (89% of resamples) |
| enemy buildings on our half, min 5-20 | 2.21 | 1.90 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.63 | -4.12 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 137.03 | 347.92 | 0.00 | ok, short of aim |
| games won or ahead | 0.44 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (15)** over 18 games (18 of our seats, 18 release seats); 50 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
