<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Current build vs BARb hard, both +50, Red Comet, 20 min", "games": 10, "W": 0, "L": 1, "w": 1, "l": 8, "inc20": 0.45, "verdict": "Unchanged from this morning: 0 won, 1 lost, 1 ahead, 8 behind, income at 20 x0.45 (morning x0.46). Level on extractors (13.8 vs 11.7 at 20) but BARb income 92 -> 146 from minute 14 to 20 on fewer extractors: its upgrades and conversion, which we still do not match."} -->
# Current build vs BARb hard, both +50, Red Comet, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** His question 12-17: how we do with bonus. Same build as the v0.5.28 batch (53be2a66), both sides +50.
- **Result:** 10 games: won 0, lost 1, timeouts ahead 1, behind 8; income at 20 min x0.45 ours/theirs
- **Verdict:** Unchanged from this morning: 0 won, 1 lost, 1 ahead, 8 behind, income at 20 x0.45 (morning x0.46). Level on extractors (13.8 vs 11.7 at 20) but BARb income 92 -> 146 from minute 14 to 20 on fewer extractors: its upgrades and conversion, which we still do not match.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `c23542b4a2+5d151df9a693` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.32 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-005044-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.40 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-005232-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.48 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-005412-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-005554-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.11 | - | ?, c23542b4a2+5d151df9a693 | `matches/20261217-005737-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.55 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-005915-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.24 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-010106-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.71 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-010302-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.35 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-010452-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.15 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-010640-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.73 | 8.44 | - | ok |
| t2->4th moho (min) | 5.59 | 8.44 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -49.43 | -50.77 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.89 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 13.33 | - | 0.00 | n/a |
| oldest plant order min | 1.95 | - | - | n/a |
| no t2 by minute 20 | 0.11 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.10 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| commander about-turns, minutes 0-10 | 4.40 | 6.10 | - | ok |
| mex lost to ticks by 10 min | 2.30 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.14 | 0.06 | - | ok |
| outlying extractors with no turret | 0.24 | 0.10 | 0.00 | FAIL (worse than release, 93% of resamples) |
| metal spilled from a full bank | 0.01 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 359.17 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 3.00 | 2.70 | - | ok |
| metal in ground guns at home by minute 5 | 255.00 | 229.50 | - | ok |
| radars and ground guns standing by minute 2 | 1.50 | 0.10 | 0.00 | FAIL (worse than release, 99% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -239.50 | -522.00 | - | FAIL (worse than release, 96% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.30 | 0.00 | - | worse, within noise (73% of resamples) |
| walkers called back before reaching their site by minute 15 | 67.30 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.10 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.49 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 1.50 | 0.00 | - | worse, within noise (78% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 1.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.30 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.54 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.47 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 121.40 | - | - | n/a |
| economy metal with no gun reaching it | 0.08 | 0.06 | - | ok |
| gun metal guarding less than its cost | 0.50 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 10.03 | 5.56 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -8.00 | -13.67 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.69 | - | - | n/a |
| lost per killed | 2.18 | 1.00 | - | worse, within noise (81% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.38 | - | ok |
| army joins fights late | 0.23 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 112.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.93 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.42 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.01 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.61 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.17 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.23 | 0.04 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.11 | 2.64 | - | ok |
| advanced constructor elections to repair or reclaim | 0.91 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 21.40 | 8.90 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 97.99 | 120.73 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.60 | -6.10 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3690.00 | -2320.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.33 | -8.55 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.20 | 1.90 | 0.00 | FAIL (worse than release, 93% of resamples) |
| share of started buildings dropped | 0.08 | 0.03 | 0.00 | worse, within noise (68% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.30 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.70 | - | - | n/a |
| air kills worth less than the plane | 0.46 | - | - | n/a |
| strike wing size at first contact (neg) | -3.25 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.09 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.11 | -1.87 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.20 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.82 | 0.07 | - | ok |
| army share (neg) | 0.62 | 0.29 | - | ok |
| share of the game stalled on energy | 0.32 | 0.44 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.21 | 0.28 | - | ok |
| -log income at 20 | -4.16 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.99 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.41 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.23 | -7.83 | - | FAIL (worse than release, 95% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1155.28 | 1868.06 | 0.00 | ok, short of aim |
| games won or ahead | 0.20 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 10 games (10 of our seats, 10 release seats); 22 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
