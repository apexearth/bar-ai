<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Six maps vs BARb hard at +50: a283f17d", "games": 18, "W": 7, "L": 3, "w": 6, "l": 2, "inc20": 1.05, "verdict": "13/18 ahead (won 7, lost 3)"} -->
# Six maps vs BARb hard at +50: a283f17d

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** a283f17d (current best) at +50 for both sides, the handicap check of the goal.
- **Result:** 18 games: won 7, lost 3, timeouts ahead 6, behind 2; income at 20 min x1.05 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `e2c1a92cc6+16eae5016402` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.05 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-214932-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Great Divide V1 | Cortex | None | 0 | L | 24.87 | x0.56 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-221246-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Great Divide V1 | Legion | None | 0 | W | 7.96 | - | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-221444-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Great Divide V1 | Armada | None | 0 | L | 28.9 | x0.68 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-221537-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 27.11 | x2.80 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-221755-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 10.76 | - | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-222010-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | L | 18.66 | - | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-222111-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | W | 23.4 | x5.00 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-222244-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 17.84 | - | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-222438-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x0.45 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-222611-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.24 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-215142-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.25 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-215350-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x0.80 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-215550-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.74 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-215801-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.89 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-220032-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 20.46 | x4.74 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-220250-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x0.90 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-220512-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 22.84 | x2.53 | ?, e2c1a92cc6+16eae5016402 | `matches/20261217-221006-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.22 | 13.61 | - | ok |
| t2->4th moho (min) | 5.84 | 13.61 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.25 | - | 0.00 | n/a |
| -income at T2 start | -47.75 | -39.64 | - | ok |
| adv plant frame x | 3.15 | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 155.00 | - | 0.00 | n/a |
| oldest plant order min | 2.34 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.14 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.31 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| commander about-turns, minutes 0-10 | 5.83 | 4.00 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 1.72 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.58 | 0.40 | - | FAIL (worse than release, 95% of resamples) |
| outlying extractors with no turret | 0.63 | 0.40 | 0.00 | FAIL (worse than release, 96% of resamples) |
| metal spilled from a full bank | 0.05 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 636.20 | - | - | n/a |
| second advanced plant framed before the first stood | 0.11 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.08 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.00 | 1.11 | - | ok |
| metal in ground guns at home by minute 5 | 92.50 | 96.94 | - | ok |
| radars and ground guns standing by minute 2 | 0.61 | 0.22 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -189.44 | -651.67 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 4.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 4.39 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 622.22 | 364.72 | - | FAIL (worse than release, 99% of resamples) |
| extractors short of the opponent at minute 5 | 1.11 | 0.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.72 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| walkers called back before reaching their site by minute 15 | 35.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.28 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.41 | 0.00 | - | worse, within noise (85% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -5.30 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -6.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 7.06 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 8.56 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.45 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.83 | 0.00 | - | worse, within noise (88% of resamples) |
| constructors owed an escort that hold one (neg) | -0.37 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.93 | 0.67 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 158.48 | - | - | n/a |
| economy metal with no gun reaching it | 0.46 | 0.38 | - | ok |
| gun metal guarding less than its cost | 0.42 | 0.34 | - | ok |
| raider repeat kills /10min | 14.29 | 3.93 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.47 | -16.02 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.85 | - | - | n/a |
| lost per killed | 1.82 | 0.98 | - | worse, within noise (88% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.42 | - | ok |
| army joins fights late | 0.30 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 97.57 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.26 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.83 | - | - | n/a |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.75 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.60 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.59 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.11 | 0.00 | worse, within noise (87% of resamples) |
| half-built frames left with nobody building | 0.83 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.10 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.15 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.78 | 3.65 | - | ok |
| advanced constructor elections to repair or reclaim | 0.68 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.07 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 17.28 | 17.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 86.86 | 111.22 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.89 | -5.50 | - | worse, within noise (58% of resamples) |
| army when the advanced lab starts (neg) | -1580.00 | -3097.50 | - | FAIL (worse than release, 92% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.54 | -9.11 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.56 | 4.17 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.08 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 3.00 | 0.22 | 0.00 | FAIL (worse than release, 99% of resamples) |
| advanced plants standing before the first gantry | 1.88 | 1.06 | - | FAIL (worse than release, 93% of resamples) |
| defence under half its target while buildings die | 0.30 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.05 | - | 0.00 | n/a |
| wiped bomber runs | 0.40 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 8.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air kills worth less than the plane | 0.67 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.16 | - | 0.00 | n/a |
| ground given up share | 0.22 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.35 | -1.67 | - | FAIL (worse than release, 91% of resamples) |
| advanced lab copies before the gantry | 0.19 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.22 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.52 | - | ok |
| army share (neg) | 0.56 | 0.40 | - | ok |
| share of the game stalled on energy | 0.33 | 0.40 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.06 | - | ok |
| share of the game stalled on metal | 0.22 | 0.18 | - | ok |
| -log income at 20 | -4.97 | -4.92 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 7.80 | - | - | n/a |
| heaviest units standing idle, longest min | 0.17 | 0.07 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.24 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.59 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.53 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.55 | 0.45 | - | ok |
| enemy buildings on our half, min 5-20 | 0.73 | 2.74 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.47 | -5.82 | - | FAIL (worse than release, 93% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 916.24 | 1613.24 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (28)** over 18 games (18 of our seats, 18 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
