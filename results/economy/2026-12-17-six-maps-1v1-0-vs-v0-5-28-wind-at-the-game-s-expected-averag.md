<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps 1v1 +0 vs v0.5.28: wind at the game's expected average", "games": 18, "W": 4, "L": 6, "w": 5, "l": 3, "inc20": 0.72, "verdict": "kept (f33dcc25): our metal income at 20 min 80 -> 87; overall 9/9 ahead/behind (was 10/7), within noise"} -->
# Six maps 1v1 +0 vs v0.5.28: wind at the game's expected average

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** Wind turbines priced at the game's own expected wind (BAR's Monte Carlo table) instead of the midpoint of the map's range (DLL: CircuitDef makeE and the economy manager). Great Divide 0-20: 14.9 E for 10; Glacier 13.5 for 11; Carrot 9.7 for 9; Altair 20.8 for 19.5; the Comets 3 for 2.5. Same scripts as the head-of-plan batches.
- **Result:** 18 games: won 4, lost 6, timeouts ahead 5, behind 3; income at 20 min x0.72 ours/theirs
- **Verdict:** kept (f33dcc25): our metal income at 20 min 80 -> 87; overall 9/9 ahead/behind (was 10/7), within noise
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexnano-lane-nano-standard = `e82b1d5846+a6adb9bf38ee` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.23 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-115945-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | L | 7.25 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-120147-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.35 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-120238-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.44 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-120452-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-120736-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 21.0 | x0.01 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-121034-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 35.0 | x1.89 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-121234-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.59 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-121725-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | l | 35.0 | x1.12 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-122309-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Great Divide V1 | Cortex | None | 0 | L | 9.93 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-122853-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Great Divide V1 | Legion | None | 0 | W | 8.74 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-122957-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Great Divide V1 | Armada | None | 0 | W | 23.17 | x2.08 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-123057-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 23.29 | x10.51 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-123253-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | L | 23.36 | x0.99 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-123445-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | w | 30.0 | x0.93 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-123654-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | L | 21.97 | x0.03 | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-123920-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | L | 11.56 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-124101-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | W | 8.08 | - | 3808f5663a+9d4856ba76ea, e82b1d5846+a6adb9bf38ee | `matches/20261217-124205-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.95 | 3.67 | - | ok |
| t2->4th moho (min) | 7.25 | 7.70 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.14 | 0.46 | 0.00 | ok, short of aim |
| -income at T2 start | -37.94 | -26.95 | - | ok |
| adv plant frame x | 7.24 | 1.86 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.38 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.33 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 25.00 | 0.00 | ok |
| oldest plant order min | 2.64 | 2.42 | - | ok |
| no t2 by minute 20 | 0.08 | 0.15 | - | ok |
| frozen minutes | 0.00 | 0.33 | 0.00 | ok |
| com minutes on their half | 1.28 | 1.42 | - | ok |
| com lost on their half | 0.17 | 0.11 | 0.00 | worse, within noise (57% of resamples) |
| commander lost anywhere | 0.28 | 0.17 | 0.00 | worse, within noise (72% of resamples) |
| commander about-turns, minutes 0-10 | 4.22 | 3.61 | - | ok |
| mex lost to ticks by 10 min | 0.22 | 0.06 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.58 | 0.44 | - | worse, within noise (84% of resamples) |
| outlying extractors with no turret | 0.65 | 0.52 | 0.00 | worse, within noise (72% of resamples) |
| metal spilled from a full bank | 0.01 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 463.06 | 350.65 | - | worse, within noise (88% of resamples) |
| second advanced plant framed before the first stood | 0.15 | 0.12 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.44 | 0.44 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.83 | 1.83 | - | ok |
| metal in ground guns at home by minute 5 | 77.50 | 189.17 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 1.06 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -378.33 | -322.78 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.83 | 0.06 | 0.00 | FAIL (worse than release, 91% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.28 | - | ok |
| walkers called back before reaching their site by minute 15 | 40.50 | 52.06 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.28 | 1.39 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.77 | 2.70 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.88 | -3.00 | - | worse, within noise (48% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.50 | -3.57 | - | worse, within noise (46% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 4.72 | 4.61 | - | ok |
| nano turrets started beside two open nano frames | 2.28 | 6.56 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.32 | 6.79 | - | ok |
| basic plants framed by minute 6 | 1.06 | 1.06 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.36 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.22 | 0.11 | - | ok |
| constructors owed an escort that hold one (neg) | -0.48 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.38 | 0.62 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 189.21 | 165.20 | - | ok |
| economy metal with no gun reaching it | 0.51 | 0.45 | - | ok |
| gun metal guarding less than its cost | 0.50 | 0.52 | - | ok |
| raider repeat kills /10min | 7.08 | 8.10 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.28 | -8.52 | - | ok |
| their army / ours, 8-12 min | 0.49 | 1.34 | - | ok |
| lost per killed | 1.13 | 1.19 | - | ok |
| reclaimed / killed (neg) | -0.18 | -0.23 | - | worse, within noise (52% of resamples) |
| bare-hands minutes | 0.22 | 0.56 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.47 | - | ok |
| army joins fights late | 0.27 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 101.21 | 15.75 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.64 | 3.51 | 0.00 | worse, within noise (86% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.69 | 0.62 | - | ok |
| building metal killed beside an idle escort | 0.31 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.68 | 0.44 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.81 | 0.52 | 0.00 | worse, within noise (57% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.84 | 0.77 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.16 | 0.24 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.94 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.08 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.23 | 0.09 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.55 | 0.00 | worse, within noise (88% of resamples) |
| minutes until a lost extractor spot is retaken | 3.71 | 4.18 | - | ok |
| advanced constructor elections to repair or reclaim | 0.60 | 0.09 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.09 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.05 | - | ok |
| minutes without a land lab | 0.07 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.44 | 7.28 | - | worse, within noise (81% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 81.04 | 90.92 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.17 | -6.94 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1420.00 | -550.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.26 | -8.17 | - | ok |
| own extractors reclaimed | 0.72 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| frames left unfinished to decay | 6.83 | 8.39 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.13 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.78 | 0.89 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.00 | 1.62 | - | ok |
| defence under half its target while buildings die | 0.17 | 0.14 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.13 | 0.89 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.31 | 0.56 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.08 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.70 | 5.54 | 0.00 | FAIL (worse than release, 98% of resamples) |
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
| air metal lost, share of air trade | 0.69 | 0.72 | - | ok |
| air kills worth less than the plane | 0.67 | 0.80 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.15 | 0.32 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.23 | 0.00 | ok, short of aim |
| ground given up share | 0.26 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.14 | -1.09 | - | ok |
| advanced lab copies before the gantry | 0.31 | 3.15 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.28 | 0.06 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.68 | - | ok |
| army share (neg) | 0.52 | 0.43 | - | ok |
| share of the game stalled on energy | 0.35 | 0.57 | - | ok |
| share of the first 4 minutes stalled on energy | 0.16 | 0.20 | - | ok |
| share of the game stalled on metal | 0.27 | 0.38 | - | ok |
| -log income at 20 | -4.33 | -4.27 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 5.79 | 6.31 | - | ok |
| heaviest units standing idle, longest min | 0.33 | 2.67 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.78 | 0.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.72 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 4.48 | 40.18 | - | ok |
| same costly building started again unpaid /10min | 0.12 | 1.01 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.72 | -5.20 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 96.00 | 172.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (8)** over 18 games (18 of our seats, 18 release seats); 49 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
