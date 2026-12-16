<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "A constructor in enemy reach is not handed planner work", "games": 20, "W": 0, "L": 0, "w": 4, "l": 16, "inc20": 0.7, "verdict": "Guard evictions 106 -> 83 per game, 63 planner passes per game. Lab by minute 10 in 3 of 20. Income at 10 25.5 against 33.0."} -->
# A constructor in enemy reach is not handed planner work

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** One scout in the base cycled a constructor through four jobs a second: the planner handed it work and the DLL's builder guard pulled it off within frames. The planner now passes such a hand to the market election, which reads the reach envelope.
- **Result:** 20 games: won 0, lost 0, timeouts ahead 4, behind 16; income at 20 min x0.70 ours/theirs
- **Verdict:** Guard evictions 106 -> 83 per game, 63 planner passes per game. Lab by minute 10 in 3 of 20. Income at 10 25.5 against 33.0.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+8df35075e88c` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+8df35075e88c` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 10 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 10 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.05 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092632-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.51 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092632-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.51 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092730-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.63 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092730-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.45 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092826-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.84 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092827-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.61 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092922-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.39 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-092923-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.37 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093018-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.84 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093019-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.63 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093116-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.69 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093116-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.75 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093216-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.80 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093216-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.81 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093314-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.85 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093315-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.53 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093413-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.82 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093414-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.64 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093512-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.10 | ?, ec4a34cf6b+8df35075e88c | `matches/20261216-093513-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -20.36 | - | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | - | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.12 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.10 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.10 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 4.20 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.47 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.62 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 269.95 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.55 | 2.85 | - | ok |
| metal in ground guns at home by minute 5 | 46.75 | 242.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.10 | 0.30 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -143.00 | -602.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.25 | 0.25 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor trips dropped by minute 5 | 1.80 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| walkers called back before reaching their site by minute 15 | 17.05 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.17 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.15 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.81 | 0.00 | - | ok |
| basic plants framed by minute 6 | 1.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.87 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.63 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.35 | 0.16 | - | worse, within noise (88% of resamples) |
| gun metal guarding less than its cost | 0.22 | 0.38 | - | ok |
| raider repeat kills /10min | 3.75 | 0.56 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.55 | -11.56 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.45 | - | - | n/a |
| lost per killed | 2.01 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.29 | - | worse, within noise (83% of resamples) |
| army joins fights late | 0.23 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.50 | 0.00 | - | worse, within noise (74% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.69 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.02 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.02 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.07 | - | ok |
| minutes without a land lab | 0.13 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.35 | 11.40 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 76.57 | 67.81 | - | worse, within noise (88% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.20 | -6.20 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1940.00 | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | -9.41 | - | - | n/a |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.20 | 0.35 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.10 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | - | - | n/a |
| defence under half its target while buildings die | 0.29 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.02 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 17.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.00 | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.91 | -1.14 | - | FAIL (worse than release, 90% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.67 | 0.56 | - | ok |
| share of the game stalled on energy | 0.31 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.11 | 0.10 | - | ok |
| share of the game stalled on metal | 0.28 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.35 | - | - | n/a |
| largest unit type, share of army metal | 0.33 | 0.41 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (18)** over 20 games (20 of our seats, 20 release seats); 12 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
