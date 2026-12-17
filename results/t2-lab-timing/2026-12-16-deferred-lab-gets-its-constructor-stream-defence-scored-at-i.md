<!-- meta {"date": "2026-12-16", "topic": "t2-lab-timing", "title": "Deferred lab gets its constructor stream; defence scored at its prevented loss", "games": 20, "W": 0, "L": 0, "w": 7, "l": 13, "inc20": 0.6, "verdict": "Lab by minute 10 in 7 of 20. Metal killed 134-183 -> 378 per game; BARb lost 478 against about 200."} -->
# Deferred lab gets its constructor stream; defence scored at its prevented loss

- **Date:** 2026-12-16
- **Topic:** t2-lab-timing
- **Purpose:** Two changes: the later path's lab makes constructors from the moment it stands, as the lab-now path's does; and a bug from the defence share removal (towers scored at 0.35 of their prevented loss) fixed to 1.
- **Result:** 20 games: won 0, lost 0, timeouts ahead 7, behind 13; income at 20 min x0.60 ours/theirs
- **Verdict:** Lab by minute 10 in 7 of 20. Metal killed 134-183 -> 378 per game; BARb lost 478 against about 200.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `ec4a34cf6b+7db309f306c5` (10 games); Apexplant-lane-plant-standard = `ec4a34cf6b+7db309f306c5` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 10 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 10 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.41 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085212-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.80 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085212-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.47 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085308-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.15 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085309-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.73 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085403-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.96 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085404-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.30 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085459-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.61 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085500-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.60 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085556-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.66 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085557-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.62 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085651-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.14 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085653-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.09 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085746-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.98 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085749-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.05 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085842-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | w | 10.0 | x1.35 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085845-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.13 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085938-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.20 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-085941-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.08 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-090034-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 10.0 | x0.56 | ?, ec4a34cf6b+7db309f306c5 | `matches/20261216-090037-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -19.07 | - | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | - | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.04 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.20 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.23 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 3.50 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.58 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.62 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 325.18 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.65 | 2.95 | - | ok |
| metal in ground guns at home by minute 5 | 55.25 | 250.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.15 | 0.55 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -139.00 | -591.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.10 | 0.25 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor trips dropped by minute 5 | 3.90 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 16.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.27 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.38 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| basic plants framed by minute 6 | 1.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.86 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.62 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.50 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.46 | 0.33 | - | worse, within noise (66% of resamples) |
| raider repeat kills /10min | 4.70 | 0.56 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.65 | -10.00 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.67 | - | - | n/a |
| lost per killed | 2.52 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.10 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.32 | - | ok |
| army joins fights late | 0.19 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.00 | 0.00 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| buildings killed unanswered | 0.05 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.06 | - | ok |
| minutes without a land lab | 0.37 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.20 | 11.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 78.86 | 88.02 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.70 | -6.55 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1280.00 | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | -8.38 | - | - | n/a |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.65 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.14 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | - | - | n/a |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 13.91 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.74 | - | - | n/a |
| air kills worth less than the plane | 1.00 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.00 | - | 0.00 | n/a |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.96 | -1.21 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.65 | 0.57 | - | ok |
| share of the game stalled on energy | 0.27 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.14 | 0.09 | - | worse, within noise (50% of resamples) |
| share of the game stalled on metal | 0.24 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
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
| their basic towers killed /10min (neg) | -0.80 | - | - | n/a |
| largest unit type, share of army metal | 0.32 | 0.43 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 0.00 | 0.00 | 0.00 | ok |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (20)** over 20 games (20 of our seats, 20 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
