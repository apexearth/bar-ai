<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Front line across the middle, first version: commander walked across the map", "games": 20, "W": 0, "L": 6, "w": 0, "l": 14, "inc20": 0.13, "verdict": "Broken, fixed before the next batch. In every game the commander's first build was an extractor at the far north edge (1824,144, ~3,300 from home) at minute 1.6 instead of solar and extractor at home; with the line call off the opening was normal. The line refreshed the spot table at frame 0, and was valued for every spot on our half, built or not, so it outbid the extractors it protects. Metal at 10/14/20 20.0/18.0/13.6 (previous 25.7/46.0/58.4); middle share of gun metal 0.07."} -->
# Front line across the middle, first version: commander walked across the map

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** A planned line of light-tower slots across the midpoint, each valued at its share of our half's extractor income, thickened by gun metal against their wave; guards behind the line worth what its weakest slot lets through. +0 vs BARb hard, Red Comet, 20 min.
- **Result:** 20 games: won 0, lost 6, timeouts ahead 0, behind 14; income at 20 min x0.13 ours/theirs
- **Verdict:** Broken, fixed before the next batch. In every game the commander's first build was an extractor at the far north edge (1824,144, ~3,300 from home) at minute 1.6 instead of solar and extractor at home; with the line call off the opening was normal. The line refreshed the spot table at frame 0, and was valued for every spot on our half, built or not, so it outbid the extractors it protects. Metal at 10/14/20 20.0/18.0/13.6 (previous 25.7/46.0/58.4); middle share of gun metal 0.07.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `c23542b4a2+f9e04046b3f7` (10 games); Apexplant-lane-plant-standard = `c23542b4a2+f9e04046b3f7` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.22 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001148-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.08 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001149-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001319-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | L | 18.62 | - | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001322-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.24 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001447-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.24 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001452-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.13 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001618-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.94 | - | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001624-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.14 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001748-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.10 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001755-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.98 | - | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001919-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.22 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-001925-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.03 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002050-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.08 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002112-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.42 | - | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002221-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.29 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002245-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | L | 13.32 | - | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002352-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.77 | - | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002420-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.16 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002503-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.04 | ?, c23542b4a2+f9e04046b3f7 | `matches/20261217-002552-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | 4.11 | - | n/a |
| t2->4th moho (min) | - | 4.11 | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -21.50 | -44.56 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | 0.00 | 0.00 | n/a |
| lone t2 con minutes | - | 0.00 | 0.00 | n/a |
| base lost /covered min | 16.67 | - | 0.00 | n/a |
| oldest plant order min | 1.45 | - | - | n/a |
| no t2 by minute 20 | 1.00 | - | - | n/a |
| frozen minutes | 0.10 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.05 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| mex lost to ticks by 10 min | 0.80 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| extractors with no turret reaching them | 0.16 | 0.07 | - | ok |
| outlying extractors with no turret | 0.22 | 0.07 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.03 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 364.75 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.05 | 2.70 | - | ok |
| metal in ground guns at home by minute 5 | 4.25 | 229.50 | - | ok |
| radars and ground guns standing by minute 2 | 1.95 | 0.85 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -28.00 | -148.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 5.85 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.05 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.05 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.18 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.10 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.70 | 0.00 | - | ok |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.56 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.34 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.47 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.19 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.29 | 0.66 | - | ok |
| raider repeat kills /10min | 7.37 | 0.78 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.26 | -7.68 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.53 | - | - | n/a |
| lost per killed | 5.10 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.42 | -0.04 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -1.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.60 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.23 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 49.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.67 | - | - | n/a |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.28 | 0.07 | 0.00 | worse, within noise (52% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.57 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.17 | 0.07 | 0.00 | worse, within noise (55% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.72 | 1.08 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.17 | 0.02 | 0.00 | FAIL (worse than release, 97% of resamples) |
| costly building metal lost with the army away | 0.13 | 0.01 | 0.00 | worse, within noise (77% of resamples) |
| army off the line | 0.04 | 0.05 | - | ok |
| minutes without a land lab | 0.48 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 5.30 | 10.15 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 90.63 | 114.32 | - | ok |
| basic extractors standing at minute 4 (neg) | -1.05 | -6.90 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2230.00 | -3830.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -18.37 | -12.30 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.35 | 0.70 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.07 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | - | 1.00 | - | n/a |
| defence under half its target while buildings die | 0.22 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 3.60 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes without a converter | 1.37 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.04 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.41 | - | - | n/a |
| air kills worth less than the plane | 0.76 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.00 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.91 | -1.53 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.20 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.70 | - | ok |
| army share (neg) | 0.68 | 0.34 | - | ok |
| share of the game stalled on energy | 0.39 | 0.26 | - | FAIL (worse than release, 99% of resamples) |
| share of the first 4 minutes stalled on energy | 0.06 | 0.07 | - | ok |
| share of the game stalled on metal | 0.30 | 0.22 | - | worse, within noise (81% of resamples) |
| -log income at 20 | -2.51 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -0.93 | -7.36 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.33 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 642.50 | 388.89 | 0.00 | worse, within noise (56% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 20 games (20 of our seats, 20 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
