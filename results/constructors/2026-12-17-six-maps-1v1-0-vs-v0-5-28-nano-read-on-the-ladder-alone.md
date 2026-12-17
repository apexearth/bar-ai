<!-- meta {"date": "2026-12-17", "topic": "constructors", "title": "Six maps 1v1 +0 vs v0.5.28: nano read on the ladder alone", "games": 18, "W": 6, "L": 2, "w": 4, "l": 6, "inc20": 1.41, "verdict": "reverted: inert (nanos started before minute 5: 14 vs 18 in the batch before; extractor pace unchanged); 10/8 ahead/behind is noise"} -->
# Six maps 1v1 +0 vs v0.5.28: nano read on the ladder alone

- **Date:** 2026-12-17
- **Topic:** constructors
- **Purpose:** A nano's ladder score no longer multiplied by the build-power row's lag (its ETA already counts the build power it adds); on top of f33dcc25 with the wind DLL. 1v1 +0, 3 games each on six maps.
- **Result:** 18 games: won 6, lost 2, timeouts ahead 4, behind 6; income at 20 min x1.41 ours/theirs
- **Verdict:** reverted: inert (nanos started before minute 5: 14 vs 18 in the batch before; extractor pace unchanged); 10/8 ahead/behind is noise
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexnano-lane-nano-standard = `791214ae6a+9b07958556a1` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.34 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-124954-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.38 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-125157-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | w | 25.0 | x5.78 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-125409-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.04 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-125610-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.16 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-125830-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | W | 17.5 | - | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-130102-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 28.65 | x0.23 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-130247-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.48 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-130617-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | l | 35.0 | x1.32 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-131310-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Great Divide V1 | Cortex | None | 0 | l | 35.0 | x0.44 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-131822-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Great Divide V1 | Legion | None | 0 | L | 10.51 | - | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-132109-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Great Divide V1 | Armada | None | 0 | W | 33.22 | x2.34 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-132217-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 29.94 | x2.52 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-132500-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 20.17 | x1.96 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-132723-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 20.31 | x5.05 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-132910-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | W | 27.56 | x1.99 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-133055-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | l | 30.0 | x0.78 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-133259-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | l | 30.0 | x1.03 | 3808f5663a+9d4856ba76ea, 791214ae6a+9b07958556a1 | `matches/20261217-133521-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.46 | 3.41 | - | ok |
| t2->4th moho (min) | 8.07 | 9.00 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.55 | 0.00 | ok, short of aim |
| -income at T2 start | -26.12 | -23.47 | - | ok |
| adv plant frame x | - | 1.35 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.19 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.27 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.67 | 0.00 | ok, short of aim |
| base lost /covered min | 8.33 | 109.82 | 0.00 | ok, short of aim |
| oldest plant order min | 2.76 | 3.22 | - | ok |
| no t2 by minute 20 | 0.12 | 0.06 | - | ok |
| frozen minutes | 0.22 | 0.11 | 0.00 | ok, short of aim |
| com minutes on their half | 0.64 | 1.75 | - | ok |
| com lost on their half | 0.06 | 0.06 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.11 | 0.28 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.50 | 3.67 | - | ok |
| mex lost to ticks by 10 min | 0.11 | 0.11 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.56 | 0.38 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.58 | 0.40 | 0.00 | FAIL (worse than release, 92% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 470.23 | 413.79 | - | worse, within noise (52% of resamples) |
| second advanced plant framed before the first stood | 0.06 | 0.11 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.22 | 0.45 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.56 | 1.94 | - | ok |
| metal in ground guns at home by minute 5 | 53.61 | 252.22 | - | ok |
| radars and ground guns standing by minute 2 | 0.28 | 1.11 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -355.56 | -293.89 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | 1.00 | 0.00 | ok, short of aim |
| extractors short of the opponent at minute 5 | 2.17 | 0.28 | 0.00 | FAIL (worse than release, 92% of resamples) |
| extractor trips dropped by minute 5 | 1.61 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| walkers called back before reaching their site by minute 15 | 64.11 | 49.67 | - | worse, within noise (87% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.44 | 1.33 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.76 | 2.24 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -3.00 | - | FAIL (worse than release, 95% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -3.78 | - | FAIL (worse than release, 96% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.78 | 4.89 | - | ok |
| nano turrets started beside two open nano frames | 2.94 | 10.11 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.62 | 4.66 | - | ok |
| basic plants framed by minute 6 | 1.06 | 1.06 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.36 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.22 | 0.22 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.50 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 231.67 | 177.88 | - | worse, within noise (76% of resamples) |
| economy metal with no gun reaching it | 0.49 | 0.41 | - | ok |
| gun metal guarding less than its cost | 0.49 | 0.49 | - | ok |
| raider repeat kills /10min | 8.85 | 7.71 | 0.00 | worse, within noise (67% of resamples) |
| their mex killed /10min (neg) | -7.99 | -10.33 | - | worse, within noise (56% of resamples) |
| their army / ours, 8-12 min | 0.35 | 1.70 | - | ok |
| lost per killed | 1.43 | 1.66 | - | ok |
| reclaimed / killed (neg) | -0.24 | -0.23 | - | ok |
| bare-hands minutes | 0.00 | 0.11 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.24 | 0.40 | - | ok |
| army joins fights late | 0.27 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 121.05 | 18.20 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.97 | 2.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.01 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.11 | 0.06 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.83 | 0.66 | - | FAIL (worse than release, 94% of resamples) |
| building metal killed beside an idle escort | 0.17 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.82 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.14 | 0.56 | 0.00 | FAIL (worse than release, 91% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.84 | 0.64 | 0.00 | FAIL (worse than release, 95% of resamples) |
| tower frames started and never finished | 0.15 | 0.24 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.44 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 9.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.22 | 0.12 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.75 | 0.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.36 | 3.86 | - | ok |
| advanced constructor elections to repair or reclaim | 0.77 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.10 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.33 | 7.67 | - | worse, within noise (74% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 80.92 | 99.08 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.06 | -6.94 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -955.00 | -900.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.24 | -9.36 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.06 | 10.89 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.12 | 0.12 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.67 | 1.22 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.39 | 1.59 | - | ok |
| defence under half its target while buildings die | 0.22 | 0.21 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.37 | 0.48 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.44 | 0.56 | 0.00 | ok, short of aim |
| runs turned back | 0.08 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.75 | 6.05 | 0.00 | FAIL (worse than release, 90% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.17 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.65 | 0.74 | - | ok |
| air kills worth less than the plane | 0.60 | 0.83 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.15 | 0.24 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.29 | 0.00 | ok, short of aim |
| ground given up share | 0.20 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.30 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.53 | 0.00 | ok |
| first gantry order minute | 26.00 | 24.75 | - | worse, within noise (45% of resamples) |
| ground cleared then not built on | 0.00 | 0.22 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.71 | - | ok |
| army share (neg) | 0.52 | 0.43 | - | ok |
| share of the game stalled on energy | 0.43 | 0.57 | - | ok |
| share of the first 4 minutes stalled on energy | 0.17 | 0.22 | - | ok |
| share of the game stalled on metal | 0.31 | 0.41 | - | ok |
| -log income at 20 | -4.18 | -3.91 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 7.19 | 6.27 | - | ok |
| heaviest units standing idle, longest min | - | 1.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.83 | 1.50 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | 2.06 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.13 | 46.72 | - | ok |
| same costly building started again unpaid /10min | 0.28 | 0.95 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.41 | -4.26 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.25 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 448.75 | 407.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (18)** over 18 games (18 of our seats, 18 release seats); 47 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
