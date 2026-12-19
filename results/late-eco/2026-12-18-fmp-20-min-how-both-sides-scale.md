<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "FMP 20 min: how both sides scale", "games": 6, "W": 0, "L": 0, "w": 1, "l": 5, "inc20": 0.53, "verdict": "Behind on scale: even to minute 8, then v0.5.28 out-builds us on constructors and nanos; minute 20 metal 424-681 vs 534-876 (one Armada game ours). Cortex made no lab in both games (one commander walled in by flush extractors at 4.3 min)"} -->
# FMP 20 min: how both sides scale

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Full Metal Plate 20-minute games vs Apex:v0.5.28 at +50, Armada, Cortex, Legion; c9b4f809. His 12-19: see how far each side scales on that map
- **Result:** 6 games: won 0, lost 0, timeouts ahead 1, behind 5; income at 20 min x0.53 ours/theirs
- **Verdict:** Behind on scale: even to minute 8, then v0.5.28 out-builds us on constructors and nanos; minute 20 metal 424-681 vs 534-876 (one Armada game ours). Cortex made no lab in both games (one commander walled in by flush extractors at 4.3 min)
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexplant-lane-plant-standard = `c9b4f809df+16eae5016402` (3 games); Apexunlock-lane-unlock-standard = `c9b4f809df+16eae5016402` (3 games)
- **Maps:** Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.37 | 3808f5663a+9d4856ba76ea, c9b4f809df+16eae5016402 | `matches/20261219-003615-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.48 | 3808f5663a+9d4856ba76ea, c9b4f809df+16eae5016402 | `matches/20261219-003700-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.74 | 3808f5663a+9d4856ba76ea, c9b4f809df+16eae5016402 | `matches/20261219-003946-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | l | 20.0 | x0.41 | 3808f5663a+9d4856ba76ea, c9b4f809df+16eae5016402 | `matches/20261219-003656-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.13 | 3808f5663a+9d4856ba76ea, c9b4f809df+16eae5016402 | `matches/20261219-003941-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.86 | 3808f5663a+9d4856ba76ea, c9b4f809df+16eae5016402 | `matches/20261219-004026-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.95 | 4.24 | - | worse, within noise (88% of resamples) |
| t2->4th moho (min) | 10.05 | 6.44 | 3.00 | FAIL (worse than release, 99% of resamples) |
| lab-job leaves/job | - | 0.85 | 0.00 | n/a |
| -income at T2 start | -99.78 | -206.38 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 5.05 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.39 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 3.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.33 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.60 | 2.38 | - | ok |
| no t2 by minute 20 | 0.33 | - | - | n/a |
| frozen minutes | 4.67 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.00 | 6.17 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.85 | 0.58 | - | FAIL (worse than release, 97% of resamples) |
| outlying extractors with no turret | - | 0.50 | 0.00 | n/a |
| metal spilled from a full bank | 0.45 | 0.17 | - | FAIL (worse than release, 91% of resamples) |
| mean metal banked, minutes 2 to 15 | 2875.94 | 3797.15 | - | ok |
| second advanced plant framed before the first stood | 1.00 | 0.67 | 0.00 | FAIL (worse than release, 92% of resamples) |
| no anti-air standing when enemy air came | 0.50 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.17 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -40.00 | -198.33 | - | worse, within noise (70% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.50 | 3.67 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 556.67 | 828.33 | - | ok |
| extractors short of the opponent at minute 5 | 5.33 | 2.33 | 0.00 | worse, within noise (72% of resamples) |
| extractor trips dropped by minute 5 | 0.67 | 16.83 | - | ok |
| walkers called back before reaching their site by minute 15 | 2.00 | 0.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 4.50 | 6.67 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.19 | 8.41 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.25 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 0.17 | - | ok |
| nano turrets started beside two open nano frames | 8.83 | 49.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 8.77 | 18.80 | - | ok |
| basic plants framed by minute 6 | 2.67 | 3.67 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.35 | 0.07 | 0.00 | FAIL (worse than release, 94% of resamples) |
| plants of ours sent for reclaim | 0.50 | 3.33 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 55.83 | 18.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.50 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.33 | 1.83 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 91.90 | 118.25 | - | ok |
| economy metal with no gun reaching it | 0.88 | 0.54 | - | FAIL (worse than release, 98% of resamples) |
| gun metal guarding less than its cost | 0.39 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 2.08 | 1.02 | 0.00 | worse, within noise (68% of resamples) |
| their mex killed /10min (neg) | 0.00 | -8.70 | - | worse, within noise (67% of resamples) |
| their army / ours, 8-12 min | 0.20 | 0.10 | - | ok |
| lost per killed | 1.39 | 1.24 | - | worse, within noise (54% of resamples) |
| reclaimed / killed (neg) | -0.06 | -0.07 | - | ok |
| bare-hands minutes | 4.67 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| mex done by 3 min (neg) | -8.00 | -11.50 | - | worse, within noise (75% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.28 | - | worse, within noise (59% of resamples) |
| army joins fights late | 0.34 | 0.35 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 79.33 | 4.07 | - | FAIL (worse than release, 99% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.75 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
| buildings killed with the commander away | 0.99 | 0.98 | - | ok |
| building metal killed beside an idle escort | 0.07 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.08 | 1.02 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.33 | 0.09 | 0.00 | worse, within noise (56% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.95 | 0.92 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.27 | 0.08 | 0.00 | worse, within noise (80% of resamples) |
| half-built frames left with nobody building | 6.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | 2.00 | 0.00 | worse, within noise (70% of resamples) |
| share of energy spilled after minute 10 | 0.22 | 0.04 | 0.00 | FAIL (worse than release, 96% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 8.00 | 19.33 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.92 | 0.65 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.04 | - | - | n/a |
| advanced constructor elections to repair or reclaim | 0.19 | 0.01 | - | worse, within noise (86% of resamples) |
| buildings killed unanswered | 0.21 | 0.02 | 0.00 | FAIL (worse than release, 90% of resamples) |
| costly building metal lost with the army away | 0.15 | 0.02 | 0.00 | worse, within noise (61% of resamples) |
| army off the line | 0.14 | 0.26 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 23.00 | 55.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 134.61 | 141.58 | - | ok |
| basic extractors standing at minute 4 (neg) | -12.83 | -15.83 | - | worse, within noise (73% of resamples) |
| army when the advanced lab starts (neg) | -6630.00 | -11502.50 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.62 | -9.37 | - | worse, within noise (68% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.33 | 22.17 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.18 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 6.67 | 10.67 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 3.00 | 4.83 | - | ok |
| defence under half its target while buildings die | 0.04 | 0.00 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 3.33 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.85 | 4.60 | 0.00 | worse, within noise (64% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.92 | 0.80 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | - | 0.75 | - | n/a |
| strike wing size at first contact (neg) | - | -3.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.32 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.43 | 0.52 | 0.00 | ok, short of aim |
| ground given up share | 0.10 | 0.34 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.74 | -1.70 | - | ok |
| advanced lab copies before the gantry | 0.00 | 22.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 1.17 | 1.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.85 | 0.85 | - | ok |
| army share (neg) | 0.72 | 0.64 | - | ok |
| share of the game stalled on energy | 0.09 | 0.13 | - | ok |
| share of the first 4 minutes stalled on energy | 0.05 | 0.04 | - | ok |
| share of the game stalled on metal | 0.03 | 0.04 | - | ok |
| -log income at 20 | -5.93 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.33 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 1.58 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 12.88 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.09 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.58 | - | FAIL (worse than release, 99% of resamples) |
| enemy buildings on our half, min 5-20 | 0.00 | 0.05 | 0.00 | ok |
| their basic towers killed /10min (neg) | 0.00 | -0.83 | - | worse, within noise (68% of resamples) |
| largest unit type, share of army metal | 0.17 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (22)** over 6 games (6 of our seats, 6 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
