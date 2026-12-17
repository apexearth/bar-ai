<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs BARb hard at +0: nano turret build power on the fleet's assist scale", "games": 18, "W": 6, "L": 3, "w": 7, "l": 2, "inc20": 1.62, "verdict": "kept: 13/18 ahead (won 6, lost 3) vs 12/18 for a283f17d, income x1.62 vs x1.39; first nano median 4.5 -> 4.7 min, nano metal by 12 min 843 -> 779: a small move"} -->
# Six maps vs BARb hard at +0: nano turret build power on the fleet's assist scale

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** The growth ladder added a nano turret's whole build power while the fleet's is counted at the assist share (EffBP), so one turret read as tripling the fleet. Now it adds its lathe times the assist share.
- **Result:** 18 games: won 6, lost 3, timeouts ahead 7, behind 2; income at 20 min x1.62 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `309d28f304+b1dbabb016f9` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x3.31 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-224730-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 35.0 | x0.98 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-231008-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Great Divide V1 | Legion | None | 0 | L | 7.21 | - | 309d28f304+b1dbabb016f9, ? | `matches/20261217-231249-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Great Divide V1 | Armada | None | 0 | L | 26.65 | x0.37 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-231341-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 30.0 | x6.14 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-231538-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 25.7 | x7.38 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-231802-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | L | 22.31 | x0.28 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-232008-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.84 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-232153-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 21.9 | x0.91 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-232357-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x1.36 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-232537-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | W | 22.99 | x1.83 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-224923-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | w | 25.0 | x3.03 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-225112-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.33 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-225309-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.52 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-225519-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.01 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-225734-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 26.2 | x3.75 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-225945-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | W | 32.33 | x1.99 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-230236-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 30.89 | x2.62 | 309d28f304+b1dbabb016f9, ? | `matches/20261217-230645-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.20 | 10.21 | - | ok |
| t2->4th moho (min) | 6.72 | 10.21 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -27.23 | -31.46 | - | worse, within noise (67% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.27 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.75 | - | - | n/a |
| no t2 by minute 20 | 0.29 | 0.18 | - | worse, within noise (56% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.86 | 0.00 | - | worse, within noise (87% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| commander about-turns, minutes 0-10 | 4.28 | 3.28 | - | ok |
| mex lost to ticks by 10 min | 1.22 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| extractors with no turret reaching them | 0.57 | 0.40 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.61 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 361.52 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.09 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.11 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 107.50 | 131.94 | - | ok |
| radars and ground guns standing by minute 2 | 0.44 | 0.44 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -104.44 | -476.11 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 1.00 | 0.00 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 6.11 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 252.50 | 166.67 | - | worse, within noise (72% of resamples) |
| extractors short of the opponent at minute 5 | 1.28 | 0.72 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.61 | 0.00 | - | worse, within noise (88% of resamples) |
| walkers called back before reaching their site by minute 15 | 24.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.22 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.79 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.56 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.67 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 6.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 4.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.07 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.17 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.39 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.33 | 0.00 | - | worse, within noise (68% of resamples) |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.24 | 0.41 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 196.73 | - | - | n/a |
| economy metal with no gun reaching it | 0.48 | 0.37 | - | worse, within noise (68% of resamples) |
| gun metal guarding less than its cost | 0.48 | 0.53 | - | ok |
| raider repeat kills /10min | 9.80 | 4.84 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.47 | -13.36 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.77 | - | - | n/a |
| lost per killed | 1.74 | 0.88 | - | FAIL (worse than release, 94% of resamples) |
| reclaimed / killed (neg) | -0.35 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.34 | - | ok |
| army joins fights late | 0.29 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 152.06 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.17 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.11 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.78 | - | - | n/a |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.43 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.16 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.81 | 0.56 | 0.00 | FAIL (worse than release, 99% of resamples) |
| tower frames started and never finished | 0.16 | 0.06 | 0.00 | worse, within noise (56% of resamples) |
| half-built frames left with nobody building | 0.67 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.04 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.20 | 0.22 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.78 | 0.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.76 | 3.48 | - | ok |
| advanced constructor elections to repair or reclaim | 0.87 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.10 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.16 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.39 | 16.39 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 76.04 | 82.46 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -5.56 | - | worse, within noise (49% of resamples) |
| army when the advanced lab starts (neg) | -1925.00 | -2760.00 | - | worse, within noise (73% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.54 | -14.13 | - | worse, within noise (73% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.83 | 3.22 | 0.00 | FAIL (worse than release, 95% of resamples) |
| share of started buildings dropped | 0.07 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 1.78 | 0.00 | 0.00 | worse, within noise (77% of resamples) |
| advanced plants standing before the first gantry | 1.62 | 1.00 | - | worse, within noise (70% of resamples) |
| defence under half its target while buildings die | 0.29 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.11 | 0.33 | 0.00 | ok, short of aim |
| minutes without a converter | 0.03 | - | 0.00 | n/a |
| wiped bomber runs | 0.37 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.97 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.63 | - | - | n/a |
| air kills worth less than the plane | 0.71 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.13 | - | 0.00 | n/a |
| ground given up share | 0.19 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.99 | -1.45 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.79 | - | ok |
| army share (neg) | 0.51 | 0.41 | - | ok |
| share of the game stalled on energy | 0.34 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.21 | 0.11 | - | worse, within noise (85% of resamples) |
| share of the game stalled on metal | 0.26 | 0.29 | - | ok |
| -log income at 20 | -4.53 | -3.83 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.60 | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.12 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.96 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.16 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 1.68 | 2.17 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.96 | -4.82 | - | ok |
| largest unit type, share of army metal | 0.23 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 534.13 | 783.24 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (23)** over 18 games (18 of our seats, 18 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
