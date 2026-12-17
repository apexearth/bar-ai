<!-- meta {"date": "2026-12-17", "topic": "constructors", "title": "Six maps 1v1 +0 vs BARb hard: nano read on the ladder alone", "games": 18, "W": 1, "L": 5, "w": 6, "l": 6, "inc20": 1.02, "verdict": "reverted: inert (nanos before minute 5: 12 vs 12); 7/11 ahead/behind against 9/9 with nearly the same code shows the noise of 18 games"} -->
# Six maps 1v1 +0 vs BARb hard: nano read on the ladder alone

- **Date:** 2026-12-17
- **Topic:** constructors
- **Purpose:** A nano's ladder score no longer multiplied by the build-power row's lag (its ETA already counts the build power it adds); on top of f33dcc25 with the wind DLL. 1v1 +0, 3 games each on six maps.
- **Result:** 18 games: won 1, lost 5, timeouts ahead 6, behind 6; income at 20 min x1.02 ours/theirs
- **Verdict:** reverted: inert (nanos before minute 5: 12 vs 12); 7/11 ahead/behind against 9/9 with nearly the same code shows the noise of 18 games
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `791214ae6a+9b07958556a1` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.56 | 791214ae6a+9b07958556a1, ? | `matches/20261217-125014-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | l | 25.0 | x1.35 | 791214ae6a+9b07958556a1, ? | `matches/20261217-125202-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.31 | 791214ae6a+9b07958556a1, ? | `matches/20261217-125400-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.95 | 791214ae6a+9b07958556a1, ? | `matches/20261217-125550-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.32 | 791214ae6a+9b07958556a1, ? | `matches/20261217-125802-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.76 | 791214ae6a+9b07958556a1, ? | `matches/20261217-130011-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 35.0 | x3.82 | 791214ae6a+9b07958556a1, ? | `matches/20261217-130221-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | W | 22.88 | x5.94 | 791214ae6a+9b07958556a1, ? | `matches/20261217-130634-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | w | 35.0 | x3.25 | 791214ae6a+9b07958556a1, ? | `matches/20261217-130909-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Great Divide V1 | Cortex | None | 0 | L | 24.9 | x0.20 | 791214ae6a+9b07958556a1, ? | `matches/20261217-131328-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Great Divide V1 | Legion | None | 0 | w | 35.0 | x1.40 | 791214ae6a+9b07958556a1, ? | `matches/20261217-131519-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Great Divide V1 | Armada | None | 0 | L | 32.22 | x0.53 | 791214ae6a+9b07958556a1, ? | `matches/20261217-131811-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | L | 15.42 | - | 791214ae6a+9b07958556a1, ? | `matches/20261217-132034-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | L | 8.03 | - | 791214ae6a+9b07958556a1, ? | `matches/20261217-132149-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | w | 30.0 | x0.54 | 791214ae6a+9b07958556a1, ? | `matches/20261217-132239-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.60 | 791214ae6a+9b07958556a1, ? | `matches/20261217-132454-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | L | 24.83 | x0.50 | 791214ae6a+9b07958556a1, ? | `matches/20261217-132702-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x1.59 | 791214ae6a+9b07958556a1, ? | `matches/20261217-132850-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.24 | 10.61 | - | ok |
| t2->4th moho (min) | 6.69 | 10.61 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -22.65 | -31.98 | - | FAIL (worse than release, 96% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.59 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 3.47 | - | - | n/a |
| no t2 by minute 20 | 0.06 | 0.06 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.89 | 0.00 | - | worse, within noise (84% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| commander lost anywhere | 0.22 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 4.33 | 3.67 | - | ok |
| mex lost to ticks by 10 min | 0.67 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| extractors with no turret reaching them | 0.59 | 0.39 | - | FAIL (worse than release, 98% of resamples) |
| outlying extractors with no turret | 0.64 | 0.40 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.02 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 476.46 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.12 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.67 | 1.56 | - | ok |
| metal in ground guns at home by minute 5 | 57.78 | 136.39 | - | ok |
| radars and ground guns standing by minute 2 | 0.44 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -45.56 | -405.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.00 | 0.83 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.94 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 65.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.28 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.14 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -3.67 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -4.08 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 5.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 3.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.42 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.44 | 0.00 | - | worse, within noise (84% of resamples) |
| constructors owed an escort that hold one (neg) | -0.44 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.25 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 216.30 | - | - | n/a |
| economy metal with no gun reaching it | 0.53 | 0.38 | - | worse, within noise (78% of resamples) |
| gun metal guarding less than its cost | 0.44 | 0.57 | - | ok |
| raider repeat kills /10min | 10.64 | 3.73 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.30 | -11.28 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.85 | - | - | n/a |
| lost per killed | 2.47 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.51 | -0.12 | - | ok |
| bare-hands minutes | 0.11 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.34 | - | ok |
| army joins fights late | 0.28 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 92.79 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.04 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.77 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.96 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.89 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.08 | 0.00 | FAIL (worse than release, 95% of resamples) |
| half-built frames left with nobody building | 0.72 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.07 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.11 | 0.16 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.08 | 5.06 | - | ok |
| advanced constructor elections to repair or reclaim | 0.69 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.13 | - | ok |
| minutes without a land lab | 0.01 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.78 | 15.28 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 76.06 | 87.42 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.44 | -5.61 | - | ok |
| army when the advanced lab starts (neg) | -1080.00 | -2330.00 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.94 | -13.61 | - | FAIL (worse than release, 94% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 8.28 | 2.72 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 1.11 | 0.11 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.82 | 1.00 | - | FAIL (worse than release, 96% of resamples) |
| defence under half its target while buildings die | 0.28 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.11 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.33 | - | 0.00 | n/a |
| wiped bomber runs | 0.44 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.59 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.75 | - | - | n/a |
| air kills worth less than the plane | 0.84 | - | - | n/a |
| strike wing size at first contact (neg) | -1.75 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.24 | - | 0.00 | n/a |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.07 | -1.57 | - | FAIL (worse than release, 98% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.71 | - | ok |
| army share (neg) | 0.50 | 0.38 | - | ok |
| share of the game stalled on energy | 0.41 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.19 | 0.08 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on metal | 0.34 | 0.30 | - | ok |
| -log income at 20 | -3.93 | -4.02 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 8.45 | 19.00 | - | ok |
| heaviest units standing idle, longest min | 0.92 | 0.00 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.33 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.88 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.10 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.37 | -5.14 | - | worse, within noise (57% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 769.12 | 612.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (29)** over 18 games (18 of our seats, 18 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
