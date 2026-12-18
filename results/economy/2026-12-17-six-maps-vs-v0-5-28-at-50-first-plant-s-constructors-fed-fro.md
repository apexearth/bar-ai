<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs v0.5.28 at +50: first plant's constructors fed from the bank (reverted)", "games": 17, "W": 6, "L": 4, "w": 1, "l": 6, "inc20": 1.04, "verdict": "reverted: inert on its target -- first lab start median 0.93 min as before (theirs 0.34); 7/17 ahead vs 10/18"} -->
# Six maps vs v0.5.28 at +50: first plant's constructors fed from the bank (reverted)

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** The first plant's constructors fed from the bank (over the energy lookahead) as well as income in the growth ladder's price of a plant, so the lab would read sooner than a solar beside a full bank.
- **Result:** 17 games: won 6, lost 4, timeouts ahead 1, behind 6; income at 20 min x1.04 ours/theirs
- **Game build tested:** test-32189-2da8472 (17 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (17 games); Apexnano-lane-nano-standard = `62afce9443+0e63d8d57f4b` (17 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Great Divide V1 --minutes 35 --handicap 50 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Great Divide V1 | Cortex | None | 0 | L | 19.73 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000555-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Legion | None | 0 | W | 20.16 | x64.81 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000747-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Armada | None | 0 | l | 35.0 | x0.88 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-000948-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 18.79 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001326-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 18.15 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001512-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 8.72 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001658-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.93 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-001756-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Legion | None | 0 | W | 17.7 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-002031-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Armada | None | 0 | W | 24.32 | x13.08 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261218-002209-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Red Comet Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.81 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233023-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | L | 20.1 | x0.01 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233249-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 16.89 | - | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233441-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.42 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233621-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 20.51 | x0.16 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-233949-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 35.0 | x1.06 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-234203-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x2.31 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-235031-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Armada | None | 0 | l | 35.0 | x1.75 | 3808f5663a+9d4856ba76ea, 62afce9443+0e63d8d57f4b | `matches/20261217-235945-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.86 | 2.47 | - | ok |
| t2->4th moho (min) | 5.50 | 5.59 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.60 | 0.44 | 0.00 | worse, within noise (87% of resamples) |
| -income at T2 start | -40.87 | -29.01 | - | ok |
| adv plant frame x | 5.36 | 1.97 | 1.50 | FAIL (worse than release, 99% of resamples) |
| near-done /10k built | 0.01 | 0.25 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.47 | 0.00 | ok |
| lone t2 con minutes | 0.27 | 0.13 | 0.00 | ok, short of aim |
| base lost /covered min | 638.92 | 219.67 | 0.00 | ok, short of aim |
| oldest plant order min | 2.97 | 2.48 | - | ok |
| no t2 by minute 20 | 0.00 | 0.09 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.76 | 1.24 | - | ok |
| com lost on their half | 0.00 | 0.06 | 0.00 | ok |
| commander lost anywhere | 0.18 | 0.35 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.29 | 4.35 | - | ok |
| mex lost to ticks by 10 min | 0.88 | 0.06 | 0.00 | worse, within noise (78% of resamples) |
| extractors with no turret reaching them | 0.63 | 0.42 | - | FAIL (worse than release, 98% of resamples) |
| outlying extractors with no turret | 0.68 | 0.47 | 0.00 | FAIL (worse than release, 96% of resamples) |
| metal spilled from a full bank | 0.06 | 0.04 | - | ok |
| mean metal banked, minutes 2 to 15 | 765.61 | 844.84 | - | ok |
| second advanced plant framed before the first stood | 0.07 | 0.29 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.22 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.76 | 3.06 | - | ok |
| metal in ground guns at home by minute 5 | 65.29 | 401.18 | - | ok |
| radars and ground guns standing by minute 2 | 0.59 | 1.06 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -375.88 | -621.18 | - | FAIL (worse than release, 90% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes past 30 with no anti-nuke | 4.00 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes 4-12 with nothing raiding | 5.07 | 5.94 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 422.06 | 326.18 | - | worse, within noise (66% of resamples) |
| extractors short of the opponent at minute 5 | 2.35 | 0.47 | 0.00 | worse, within noise (90% of resamples) |
| extractor trips dropped by minute 5 | 1.12 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 32.88 | 74.53 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.47 | 2.06 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.55 | 2.72 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -7.50 | -3.57 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -8.83 | -4.43 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 10.24 | 5.00 | - | FAIL (worse than release, 97% of resamples) |
| nano turrets started beside two open nano frames | 9.88 | 22.24 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.54 | 7.04 | - | ok |
| basic plants framed by minute 6 | 1.29 | 1.35 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.40 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.94 | 0.82 | - | ok |
| constructors owed an escort that hold one (neg) | -0.47 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.79 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 148.74 | 120.08 | - | ok |
| economy metal with no gun reaching it | 0.57 | 0.39 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.47 | - | ok |
| raider repeat kills /10min | 12.49 | 12.11 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -10.55 | -15.22 | - | worse, within noise (90% of resamples) |
| their army / ours, 8-12 min | 0.80 | 1.10 | - | ok |
| lost per killed | 1.45 | 1.05 | - | worse, within noise (80% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.18 | - | ok |
| bare-hands minutes | 0.24 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | FAIL (worse than release, 96% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.29 | 0.38 | - | ok |
| army joins fights late | 0.31 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 95.29 | 21.07 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.33 | 1.50 | 0.00 | FAIL (worse than release, 98% of resamples) |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | 0.12 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.83 | 0.73 | - | worse, within noise (48% of resamples) |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 3.32 | 0.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.72 | 1.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.74 | 0.00 | worse, within noise (86% of resamples) |
| tower frames started and never finished | 0.21 | 0.18 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.53 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.80 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.12 | 0.09 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.19 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.22 | 3.13 | - | worse, within noise (55% of resamples) |
| advanced constructor elections to repair or reclaim | 0.51 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 14.41 | 13.00 | - | worse, within noise (59% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 83.63 | 99.14 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.53 | -7.41 | - | FAIL (worse than release, 96% of resamples) |
| army when the advanced lab starts (neg) | -1810.00 | -1310.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.21 | -8.26 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.94 | 10.82 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.10 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 4.47 | 2.71 | 0.00 | worse, within noise (69% of resamples) |
| advanced plants standing before the first gantry | 1.80 | 2.18 | - | ok |
| defence under half its target while buildings die | 0.29 | 0.14 | 0.00 | worse, within noise (86% of resamples) |
| minutes 2-10 without a constructor | 0.12 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.13 | 0.28 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.40 | 0.52 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.08 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.06 | 7.87 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 1.67 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.71 | 0.64 | - | worse, within noise (53% of resamples) |
| air kills worth less than the plane | 0.81 | 0.76 | - | worse, within noise (49% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.18 | 0.07 | 0.00 | worse, within noise (86% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.43 | 0.15 | 0.00 | FAIL (worse than release, 94% of resamples) |
| ground given up share | 0.24 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.40 | -1.10 | - | ok |
| advanced lab copies before the gantry | 0.56 | 2.00 | 0.00 | ok, short of aim |
| first gantry order minute | 22.00 | 20.00 | - | worse, within noise (45% of resamples) |
| ground cleared then not built on | 0.24 | 0.41 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.62 | - | ok |
| army share (neg) | 0.52 | 0.46 | - | ok |
| share of the game stalled on energy | 0.42 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.13 | - | ok |
| share of the game stalled on metal | 0.23 | 0.23 | - | ok |
| -log income at 20 | -4.81 | -5.25 | - | worse, within noise (51% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.41 | 5.96 | - | ok |
| heaviest units standing idle, longest min | 0.17 | 1.03 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.00 | 0.75 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.18 | 1.29 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.41 | 38.37 | - | ok |
| same costly building started again unpaid /10min | 0.14 | 1.24 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.51 | - | ok |
| enemy buildings on our half, min 5-20 | 1.04 | 2.32 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -7.92 | -5.86 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 920.00 | 494.44 | 0.00 | worse, within noise (79% of resamples) |
| games won or ahead | 0.41 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 17 games (17 of our seats, 17 release seats); 53 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
