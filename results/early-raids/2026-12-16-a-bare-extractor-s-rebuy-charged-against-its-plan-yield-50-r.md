<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "A bare extractor's rebuy charged against its plan yield, +50, reverted", "games": 10, "W": 0, "L": 0, "w": 1, "l": 9, "inc20": 0.4, "verdict": "Inert on what advanced constructors build (+50: empty-spot advanced extractors still ~33% of their time, upgrades 5%); +0 income at minute 20 fell 50.5 -> 37 (within batch spread). Reverted."} -->
# A bare extractor's rebuy charged against its plan yield, +50, reverted

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Advanced extractors went onto empty raided spots over upgrading guarded ones. Charged an extractor or upgrade with no gun beside it its metal once per expected life against its yield on the plan's ladder. Both sides +50, 10 games, 20 min, Red Comet.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 1, behind 9; income at 20 min x0.40 ours/theirs
- **Verdict:** Inert on what advanced constructors build (+50: empty-spot advanced extractors still ~33% of their time, upgrades 5%); +0 income at minute 20 fell 50.5 -> 37 (within batch spread). Reverted.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+fc6b2552b23f` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.79 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-210749-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.04 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-210940-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-211128-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.89 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-211310-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.14 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-211459-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.40 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-211638-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.25 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-211817-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.35 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-211959-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.17 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-212141-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.27 | ?, ec4a34cf6b+fc6b2552b23f | `matches/20261216-212321-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.47 | 7.64 | - | ok |
| t2->4th moho (min) | 6.48 | 7.64 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -43.87 | -47.44 | - | worse, within noise (56% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.20 | - | - | n/a |
| no t2 by minute 20 | 0.10 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.05 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 1.70 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.14 | 0.07 | - | ok |
| outlying extractors with no turret | 0.28 | 0.11 | 0.00 | FAIL (worse than release, 90% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 300.45 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.11 | 0.00 | n/a |
| ground guns at home by minute 5 | 5.50 | 2.40 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 499.00 | 204.00 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.50 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -241.50 | -687.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.60 | 0.10 | 0.00 | worse, within noise (85% of resamples) |
| extractor trips dropped by minute 5 | 0.90 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 75.70 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.40 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.92 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.90 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| nano turrets started beside two open nano frames | 1.00 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 1.93 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.15 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.42 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.10 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 166.88 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.40 | 0.29 | - | worse, within noise (54% of resamples) |
| raider repeat kills /10min | 10.95 | 3.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.00 | -14.44 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.97 | - | - | n/a |
| lost per killed | 2.01 | 0.82 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.30 | -0.11 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.25 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 111.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.81 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.94 | - | - | n/a |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.45 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.95 | 0.22 | 0.00 | FAIL (worse than release, 98% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.65 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.76 | 2.52 | - | worse, within noise (68% of resamples) |
| advanced constructor elections to repair or reclaim | 0.80 | - | - | n/a |
| buildings killed unanswered | 0.05 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 17.30 | 12.10 | - | FAIL (worse than release, 92% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 104.39 | 122.90 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.70 | -6.20 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -2450.00 | -3260.00 | - | worse, within noise (74% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.71 | -9.24 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.80 | 2.00 | 0.00 | worse, within noise (81% of resamples) |
| share of started buildings dropped | 0.08 | 0.01 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.20 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.11 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.34 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.25 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.11 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.66 | - | - | n/a |
| air kills worth less than the plane | 0.66 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.08 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.17 | -1.87 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.37 | - | ok |
| army share (neg) | 0.58 | 0.34 | - | ok |
| share of the game stalled on energy | 0.29 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.20 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.18 | 0.21 | - | ok |
| -log income at 20 | -4.09 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.87 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.25 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.10 | -8.50 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1147.50 | 1565.28 | 0.00 | ok, short of aim |
| games won or ahead | 0.30 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 10 games (10 of our seats, 10 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
