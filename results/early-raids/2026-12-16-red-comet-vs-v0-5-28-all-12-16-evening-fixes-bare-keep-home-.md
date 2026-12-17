<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Red Comet vs v0.5.28: all 12-16 evening fixes (bare keep, home prior, spendable-metal ladder, gantry slot/row), +0, 20 min", "games": 10, "W": 0, "L": 2, "w": 4, "l": 4, "inc20": 0.83, "verdict": "Close to level, slightly behind: 2 lost, 4 ahead, 4 behind, x0.83. Extractors at 10/14/20 11.0/16.1/16.6 vs 14.2/13.2/13.9: we hold more ground from minute 14, they earn more per extractor. No committed-build baseline vs v0.5.28 on Red Comet yet."} -->
# Red Comet vs v0.5.28: all 12-16 evening fixes (bare keep, home prior, spendable-metal ladder, gantry slot/row), +0, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** First look at the release matchup on Red Comet with the current tree (before the energy-spill price and tier trade).
- **Result:** 10 games: won 0, lost 2, timeouts ahead 4, behind 4; income at 20 min x0.83 ours/theirs
- **Verdict:** Close to level, slightly behind: 2 lost, 4 ahead, 4 behind, x0.83. Extractors at 10/14/20 11.0/16.1/16.6 vs 14.2/13.2/13.9: we hold more ground from minute 14, they earn more per extractor. No committed-build baseline vs v0.5.28 on Red Comet yet.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (10 games); Apexplant-lane-plant-standard = `44c4f27531+ec6c973ec224` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.40 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-035513-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x9.16 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-040219-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.99 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-040447-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.41 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-040654-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.62 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-040904-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.74 | - | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-041149-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | L | 18.72 | - | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-041958-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.43 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-042158-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.03 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-042407-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.61 | 3808f5663a+9d4856ba76ea, 44c4f27531+ec6c973ec224 | `matches/20261217-043651-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.28 | 3.48 | - | ok |
| t2->4th moho (min) | 4.37 | 6.27 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.23 | 0.00 | ok |
| -income at T2 start | -31.28 | -29.53 | - | ok |
| adv plant frame x | - | 1.75 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.10 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.60 | 0.00 | ok, short of aim |
| base lost /covered min | 931.50 | 100.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.42 | 2.56 | - | ok |
| no t2 by minute 20 | 0.12 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.90 | 3.75 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.20 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| commander about-turns, minutes 0-10 | 4.40 | 4.20 | - | ok |
| mex lost to ticks by 10 min | 0.30 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.14 | 0.15 | - | ok |
| outlying extractors with no turret | 0.22 | 0.15 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 281.10 | 350.80 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.00 | 0.71 | 0.00 | ok |
| ground guns at home by minute 5 | 2.30 | 1.80 | - | ok |
| metal in ground guns at home by minute 5 | 206.00 | 188.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.60 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -426.00 | -364.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.90 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractor trips dropped by minute 5 | 1.40 | 0.50 | - | ok |
| walkers called back before reaching their site by minute 15 | 35.80 | 52.20 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.00 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.05 | 2.62 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 2.60 | - | ok |
| nano turrets started beside two open nano frames | 1.20 | 0.90 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.17 | 3.77 | - | ok |
| basic plants framed by minute 6 | 1.10 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.58 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.10 | - | ok |
| constructors owed an escort that hold one (neg) | -0.55 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.40 | 0.40 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 182.00 | 168.33 | - | ok |
| economy metal with no gun reaching it | 0.12 | 0.10 | - | ok |
| gun metal guarding less than its cost | 0.54 | 0.50 | - | ok |
| raider repeat kills /10min | 5.93 | 5.61 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -7.46 | -7.22 | - | ok |
| their army / ours, 8-12 min | 0.35 | 1.62 | - | ok |
| lost per killed | 1.50 | 1.12 | - | worse, within noise (75% of resamples) |
| reclaimed / killed (neg) | -0.28 | -0.35 | - | worse, within noise (81% of resamples) |
| bare-hands minutes | 0.20 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.23 | 0.42 | - | ok |
| army joins fights late | 0.23 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 99.99 | 18.56 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.93 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.75 | - | ok |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.56 | 0.67 | 0.00 | FAIL (worse than release, 96% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.41 | 0.83 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.53 | 0.53 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.14 | 0.21 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.34 | 0.33 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.91 | 3.28 | - | ok |
| advanced constructor elections to repair or reclaim | 0.76 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 10.90 | 7.70 | - | FAIL (worse than release, 96% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 99.36 | 112.59 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.60 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2775.00 | -595.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.67 | -7.42 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.00 | 5.40 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.17 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.40 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.34 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.25 | 0.00 | 0.00 | worse, within noise (79% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.05 | 8.99 | 0.00 | worse, within noise (84% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.61 | 0.44 | - | worse, within noise (86% of resamples) |
| air kills worth less than the plane | 0.69 | 0.63 | - | worse, within noise (57% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.28 | 0.11 | 0.00 | worse, within noise (86% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.03 | 0.00 | ok, short of aim |
| ground given up share | 0.25 | 0.15 | 0.00 | worse, within noise (67% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.70 | -1.19 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.77 | - | ok |
| army share (neg) | 0.52 | 0.39 | - | ok |
| share of the game stalled on energy | 0.38 | 0.54 | - | ok |
| share of the first 4 minutes stalled on energy | 0.17 | 0.19 | - | ok |
| share of the game stalled on metal | 0.25 | 0.46 | - | ok |
| -log income at 20 | -3.87 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.52 | 50.96 | - | ok |
| same costly building started again unpaid /10min | 0.30 | 0.89 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.91 | -5.44 | - | worse, within noise (48% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 550.00 | 558.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (12)** over 10 games (10 of our seats, 10 release seats); 32 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
